# ADR 0002: Deployment region

Status: accepted

## Decision
Deploy all resources to francecentral.

## Why
The Azure for Students subscription only allows polandcentral, italynorth, switzerlandnorth, francecentral and norwayeast. francecentral is in the allowed list, in the EU, and offers the services this project needs.

## Consequences
Every module takes the region as a variable, and a policy restricts the platform to this region. Changing it later is one variable and one policy parameter.
