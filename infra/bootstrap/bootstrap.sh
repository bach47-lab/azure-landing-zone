#!/usr/bin/env bash
# One-time bootstrap: Terraform state storage, pipeline identities (OIDC), GitHub settings.
# Safe to run again. Needs: az logged in as Owner of the subscription, gh logged in.
set -euo pipefail

LOCATION=francecentral
REPO=bach47-lab/azure-landing-zone
RG=rg-alz-tfstate
ENVFILE="$HOME/.alz-bootstrap.env"
PREFIX=$(gh api repos/$REPO/actions/oidc/customization/sub --jq .sub_claim_prefix)

SUB=$(az account show --query id -o tsv)
TENANT=$(az account show --query tenantId -o tsv)
ME=$(az ad signed-in-user show --query id -o tsv)

if [ -f "$ENVFILE" ]; then source "$ENVFILE"; fi
SA=${SA:-stalztf$(openssl rand -hex 4)}

assign() { # principal-id principal-type role scope
  if [ -z "$(az role assignment list --assignee "$1" --role "$3" --scope "$4" --query '[0].id' -o tsv)" ]; then
    az role assignment create --assignee-object-id "$1" --assignee-principal-type "$2" --role "$3" --scope "$4" -o none
  fi
}

identity() { # display-name -> prints appId
  local appid
  appid=$(az ad app list --display-name "$1" --query "[0].appId" -o tsv)
  if [ -z "$appid" ]; then appid=$(az ad app create --display-name "$1" --query appId -o tsv); fi
  if ! az ad sp show --id "$appid" >/dev/null 2>&1; then az ad sp create --id "$appid" -o none; fi
  echo "$appid"
}

fedcred() { # appId name subject
  if [ -z "$(az ad app federated-credential list --id "$1" --query "[?name=='$2'].name" -o tsv)" ]; then
    az ad app federated-credential create --id "$1" --parameters \
      "{\"name\":\"$2\",\"issuer\":\"https://token.actions.githubusercontent.com\",\"subject\":\"$3\",\"audiences\":[\"api://AzureADTokenExchange\"]}" -o none
  fi
}

echo "== state storage"
az group create --name "$RG" --location "$LOCATION" --tags project=azure-landing-zone purpose=terraform-state environment=platform owner=bach47-lab -o none
if ! az storage account show --name "$SA" --resource-group "$RG" >/dev/null 2>&1; then
  az storage account create --name "$SA" --resource-group "$RG" --location "$LOCATION" \
    --sku Standard_LRS --kind StorageV2 --min-tls-version TLS1_2 \
    --allow-blob-public-access false --allow-shared-key-access false \
    --tags project=azure-landing-zone purpose=terraform-state environment=platform owner=bach47-lab -o none
fi
az storage account blob-service-properties update --account-name "$SA" --resource-group "$RG" \
  --enable-versioning true --enable-delete-retention true --delete-retention-days 14 -o none
SA_ID=$(az storage account show --name "$SA" --resource-group "$RG" --query id -o tsv)

assign "$ME" User "Storage Blob Data Contributor" "$SA_ID"
for i in 1 2 3 4 5 6 7 8 9 10; do
  if az storage container create --name tfstate --account-name "$SA" --auth-mode login -o none 2>/dev/null; then break; fi
  echo "waiting for role to propagate ($i/10)"; sleep 20
done

echo "== pipeline identities"
PLAN_APPID=$(identity alz-github-plan)
APPLY_APPID=$(identity alz-github-apply)
fedcred "$PLAN_APPID" github-pull-request "$PREFIX:pull_request"
fedcred "$APPLY_APPID" github-env-production "$PREFIX:environment:production"
sleep 20
PLAN_SP=$(az ad sp show --id "$PLAN_APPID" --query id -o tsv)
APPLY_SP=$(az ad sp show --id "$APPLY_APPID" --query id -o tsv)

assign "$PLAN_SP" ServicePrincipal Reader "/subscriptions/$SUB"
assign "$PLAN_SP" ServicePrincipal "Storage Blob Data Contributor" "$SA_ID"
assign "$APPLY_SP" ServicePrincipal "Storage Blob Data Contributor" "$SA_ID"

echo "== github settings"
for kv in "AZURE_TENANT_ID=$TENANT" "AZURE_SUBSCRIPTION_ID=$SUB" \
          "AZURE_CLIENT_ID_PLAN=$PLAN_APPID" "AZURE_CLIENT_ID_APPLY=$APPLY_APPID" \
          "TFSTATE_RESOURCE_GROUP=$RG" "TFSTATE_STORAGE_ACCOUNT=$SA" "TFSTATE_CONTAINER=tfstate"; do
  gh variable set "${kv%%=*}" --body "${kv#*=}" --repo "$REPO"
done
GHID=$(gh api user -q .id)
printf '{"reviewers":[{"type":"User","id":%s}],"deployment_branch_policy":{"protected_branches":true,"custom_branch_policies":false}}' "$GHID" \
  | gh api -X PUT "repos/$REPO/environments/production" --input - >/dev/null

cat > "$ENVFILE" <<EOF
SA=$SA
PLAN_APPID=$PLAN_APPID
APPLY_APPID=$APPLY_APPID
PLAN_SP=$PLAN_SP
APPLY_SP=$APPLY_SP
EOF
echo "== done. state storage: $SA"
