using './main.bicep'

param aiFoundryName = 'itt-foundry-test'
param suffix = readEnvironmentVariable('FOUNDRY_SUFFIX')
param location = 'eastus'
param disableLocalAuth = false

param storageAccountPrefix = 'stittest'
param storageContainers = [
  'hr-documents'
  'processed-output'
  'audit-logs'
]
param logAnalyticsName = 'log-itt-test'

param openAiDeployments = [
  {
    model: {
      name: 'gpt-4.1'
      format: 'OpenAI'
      version: '2025-04-14'
    }
    sku: {
      name: 'GlobalStandard'
      capacity: 10
    }
  }
]

param tags = {
  environment: 'test'
  managedBy: 'github-actions-bicep'
  promotedFrom: 'development'
}
