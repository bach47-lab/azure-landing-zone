# ADR 0005: Federated credentials use GitHub's immutable subject

Status: accepted

## Context
The first pipeline run failed with AADSTS700213. GitHub sends an ID-based subject (repository and owner IDs) for this repository, not the readable owner/name form the bootstrap script created.

## Decision
Azure federated credentials match the subject returned by GitHub's sub_claim_prefix setting, plus the suffix for pull requests or the production environment.

## Why
The IDs stay bound to this repository even if its name is later reused by another account, so a renamed or deleted repository cannot be impersonated.

## Consequences
The bootstrap script reads the prefix from the GitHub API. If the repository is deleted and recreated, the credentials must be recreated too.
