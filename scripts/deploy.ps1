#Requires -Version 7

<#
.SYNOPSIS
    Deploys Azure Data Factory resources using ARM template.

.DESCRIPTION
    This script deploys the Azure Data Factory factory, pipelines, datasets, linked services, and data flows
    defined in the ARM template to the specified resource group.

.PARAMETER SubscriptionId
    The Azure subscription ID where the resources will be deployed.

.PARAMETER ResourceGroupName
    The name of the resource group where the Data Factory will be deployed.

.PARAMETER TemplateFilePath
    The path to the ARM template file.

.PARAMETER ParametersFilePath
    The path to the ARM parameters file.

.EXAMPLE
    .\deploy.ps1 -SubscriptionId "12345678-1234-1234-1234-123456789012" -ResourceGroupName "myResourceGroup"
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$SubscriptionId,

    [Parameter(Mandatory = $true)]
    [string]$ResourceGroupName,

    [string]$TemplateFilePath = ".\arm-templates\template.json",

    [string]$ParametersFilePath = ".\arm-templates\parameters.json"
)

# Set the Azure context to the specified subscription
Set-AzContext -SubscriptionId $SubscriptionId

# Check if the resource group exists, create if not
$rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
if (-not $rg) {
    Write-Host "Resource group '$ResourceGroupName' does not exist. Creating..."
    New-AzResourceGroup -Name $ResourceGroupName -Location "East US"
}

# Deploy the ARM template
Write-Host "Deploying ARM template..."
New-AzResourceGroupDeployment `
    -ResourceGroupName $ResourceGroupName `
    -TemplateFile $TemplateFilePath `
    -TemplateParameterFile $ParametersFilePath `
    -Mode Incremental

Write-Host "Deployment completed successfully."