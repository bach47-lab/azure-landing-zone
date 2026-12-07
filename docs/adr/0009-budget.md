# ADR 0009: Monthly budget with email alerts

Status: accepted

## Decision
A subscription budget of 15 (billing currency) per month alerts at 50 and 90 percent of actual spend. The email address is a GitHub secret and a sensitive Terraform variable, so it appears neither in the public repository nor in logs.

## Why
Costs in this project come from short-lived demo resources. An alert catches a forgotten one early. The subscription also has a spending limit, which disables resources when the credit is used up.

## Consequences
A budget only notifies. The real protection is the teardown workflow and the spending limit.
