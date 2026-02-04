# Azure Data Factory Automated Parameterized Ingestion Solution

This project provides a complete Azure Data Factory (ADF) setup for automated data ingestion from multiple sources, including SFTP locations, on-premise data sources, and APIs. The solution performs data validation and standardization, loads curated data into Azure SQL Database, and stores both raw and curated data in Azure Data Lake Storage (ADLS) Gen2 using Delta Lake format.

## Architecture Overview

The solution includes:

- **Parameterized Pipelines**: Flexible pipelines that accept parameters for source paths, dates, and other configurations.
- **Linked Services**: Connections to SFTP, on-premise SQL (via Self-hosted Integration Runtime), APIs, Azure SQL Database, and ADLS Gen2.
- **Datasets**: Configured for various source types (Binary, SQL Server, JSON) and destinations (Delta Lake, Azure SQL).
- **Data Flow**: Performs validation and standardization on ingested data.
- **Integration Runtime**: Self-hosted IR for on-premise connectivity.
- **ARM Templates**: Infrastructure-as-Code for deploying all ADF resources.
- **Deployment Scripts**: PowerShell and Azure CLI scripts for automated deployment.

## Prerequisites

- Azure subscription with appropriate permissions
- Azure CLI or PowerShell installed
- Access to source systems (SFTP, on-premise SQL, APIs)
- Azure resources: Storage Account (ADLS Gen2), SQL Database
- Self-hosted Integration Runtime installed for on-premise access

## Project Structure

```
├── arm-templates/
│   ├── template.json          # ARM template defining all ADF resources
│   └── parameters.json        # Parameter values for deployment
├── scripts/
│   ├── deploy.ps1             # PowerShell deployment script
│   └── deploy.sh              # Azure CLI deployment script
└── README.md                  # This documentation
```

## Deployment

### Using PowerShell

1. Update the `arm-templates/parameters.json` file with your specific values:
   - SFTP connection details
   - On-premise SQL Server information
   - API endpoints and authentication
   - Azure SQL Database details
   - ADLS Gen2 account and file system names

2. Run the deployment script:

   ```powershell
   .\scripts\deploy.ps1 -SubscriptionId "your-subscription-id" -ResourceGroupName "your-resource-group"
   ```

### Using Azure CLI

1. Update the `arm-templates/parameters.json` file with your specific values.

2. Make the script executable and run it:

   ```bash
   chmod +x scripts/deploy.sh
   ./scripts/deploy.sh "your-subscription-id" "your-resource-group"
   ```

## Configuration

### Linked Services

The template creates the following linked services:

- **SftpLinkedService**: Connects to SFTP server for file ingestion
- **OnPremSqlLinkedService**: Connects to on-premise SQL Server (requires Self-hosted IR)
- **HttpLinkedService**: Connects to REST APIs
- **AzureSqlLinkedService**: Connects to Azure SQL Database
- **AdlsGen2LinkedService**: Connects to ADLS Gen2 storage

### Datasets

- **SftpBinaryDataset**: For binary files from SFTP
- **OnPremSqlDataset**: For SQL Server tables
- **HttpJsonDataset**: For JSON data from APIs
- **AzureSqlDataset**: For Azure SQL tables
- **AdlsRawDeltaDataset**: Delta Lake dataset for raw data in ADLS
- **AdlsCuratedDeltaDataset**: Delta Lake dataset for curated data in ADLS

### Pipeline

The main pipeline `IngestionPipeline` includes:

1. **CopyFromSftp**: Copies files from SFTP to raw ADLS Delta Lake
2. **CopyFromOnPrem**: Copies data from on-premise SQL to raw ADLS Delta Lake
3. **CopyFromApi**: Copies JSON data from API to raw ADLS Delta Lake
4. **DataFlowActivity**: Validates and standardizes data using Mapping Data Flow
5. **CopyToSql**: Loads curated data from ADLS Delta Lake to Azure SQL Database

### Data Flow

`DataValidationStandardizationFlow` performs:

- Data validation (removes null values)
- Data standardization (lowercases strings - example transformation)

## Usage

After deployment:

1. **Configure Self-hosted IR**: If using on-premise sources, register the Self-hosted Integration Runtime in your ADF.

2. **Trigger Pipelines**: Use ADF triggers or manual execution with parameters:
   - `sourceFileName`: Name of file to ingest from SFTP
   - `sourceFolderPath`: Folder path on SFTP
   - `sourceTable`: Table name for on-premise SQL
   - `sqlQuery`: Custom SQL query for on-premise data
   - `apiEndpoint`: Relative URL for API calls
   - `targetTable`: Target table in Azure SQL

3. **Monitor**: Use ADF Monitoring hub to track pipeline runs and data flows.

## Best Practices

- Use Key Vault for sensitive connection strings and passwords
- Implement proper error handling and retry logic
- Set up alerts for pipeline failures
- Use incremental loading for large datasets
- Regularly review and optimize data flows for performance
- Implement data quality checks beyond basic validation

## Security Considerations

- Store secrets in Azure Key Vault and reference them in linked services
- Use Managed Identity where possible for Azure services
- Restrict access using RBAC and network security groups
- Enable encryption at rest and in transit
- Regularly rotate credentials

## Troubleshooting

- Check ADF logs in the Monitoring section
- Verify network connectivity for on-premise sources
- Ensure correct permissions on storage accounts and databases
- Validate parameter values and dataset configurations

## Contributing

Please follow Azure Data Factory best practices when modifying pipelines or data flows. Test changes in a development environment before deploying to production.