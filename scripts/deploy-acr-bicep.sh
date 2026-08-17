#!/usr/bin/env bash
#
# deploy-acr-bicep.sh
# Validiert und deployed infra/acr.bicep in die Resource Group rg-eshop-iac-lab.
#
# Verwendung (vom Repo-Root aus):
#   ./scripts/deploy-acr-bicep.sh

RESOURCE_GROUP="rg-eshop-iac-lab"
TEMPLATE_FILE="infra/acr.bicep"

echo "==> Validiere Bicep-Template..."
az deployment group validate \
  --resource-group "${RESOURCE_GROUP}" \
  --template-file "${TEMPLATE_FILE}"

echo "==> Deploye Bicep-Template..."
az deployment group create \
  --resource-group "${RESOURCE_GROUP}" \
  --template-file "${TEMPLATE_FILE}"