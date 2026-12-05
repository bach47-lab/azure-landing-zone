# ADR 0008: Apply one resource at a time

Status: accepted

## Context
Creating five policy exemptions in parallel failed twice with HTTP 409 CheckAccessPrincipalCreationConcurrencyError. Azure asked to retry after 60 seconds, but a retry sends the same five requests at once and fails the same way.

## Decision
The apply job runs terraform apply with -parallelism=1.

## Consequences
Applies are slower, but they no longer overload Azure's authorization service. Plans are unaffected. If the repository grows large, this can be revisited.
