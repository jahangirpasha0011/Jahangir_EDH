#!/bin/bash

# Azure CLI Deployment Script for Azure Data Factory
# Usage: ./deploy.sh <subscription-id> <resource-group-name> [template-file] [parameters-file]

set -e

SUBSCRIPTION_ID=$1
RESOURCE_GROUP_NAME=$2
TEMPLATE_FILE=${3:-"./arm-templates/template.json"}
PARAMETERS_FILE=${4:-"./arm-templates/parameters.json"}

if [ -z "$SUBSCRIPTION_ID" ] || [ -z "$RESOURCE_GROUP_NAME" ]; then
    echo "Usage: $0 <subscription-id> <resource-group-name> [template-file] [parameters-file]"
    exit 1
fi

# Set the subscription
az account set --subscription $SUBSCRIPTION_ID

# Check if resource group exists, create if not
if ! az group show --name $RESOURCE_GROUP_NAME &> /dev/null; then
    echo "Resource group '$RESOURCE_GROUP_NAME' does not exist. Creating..."
    az group create --name $RESOURCE_GROUP_NAME --location "East US"
fi

# Deploy the ARM template
echo "Deploying ARM template..."
az deployment group create \
    --resource-group $RESOURCE_GROUP_NAME \
    --template-file $TEMPLATE_FILE \
    --parameters $PARAMETERS_FILE \
    --mode Incremental

echo "Deployment completed successfully."