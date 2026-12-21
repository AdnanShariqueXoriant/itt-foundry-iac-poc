@description('Name of the AI Foundry resource')
param aiFoundryName string

@description('Azure region for deployment')
param location string = 'eastus'

@description('Whether to disable local auth')
param disableLocalAuth bool = false

@description('Model deployments')
param openAiDeployments array = []

@description('Tags to apply to all resources')
param tags object = {}

param storageAccountPrefix string
param storageContainers array = []
param logAnalyticsName string

// 7-character unique suffix derived from the target Resource Group ID
@description('7-digit suffix passed from GitHub Actions')
param suffix string

var uniqueFoundryName = '${aiFoundryName}-${suffix}'
var uniqueProjectName = '${uniqueFoundryName}-proj'

module foundryResource 'modules/foundryResource.bicep' = {
  name: 'foundry-resource-${suffix}'
  params: {
    name: uniqueFoundryName
    location: location
    tags: tags
    disableLocalAuth: disableLocalAuth
    deployments: openAiDeployments
  }
}

module foundryProject 'modules/foundryProject.bicep' = {
  name: 'foundry-project-${suffix}'
  params: {
    name: uniqueProjectName
    location: location
    tags: tags
    foundryResourceName: foundryResource.outputs.name
  }
}

module storage './modules/storageAccount.bicep' = {
  name: 'storageDeployment'
  params: {
    storageAccountName: toLower('${storageAccountPrefix}${suffix}')
    location: location
    containers: storageContainers
    tags: tags
  }
}

module logAnalytics './modules/logAnalytics.bicep' = {
  name: 'logAnalyticsDeployment'
  params: {
    workspaceName: '${logAnalyticsName}-${suffix}'
    location: location
    tags: tags
  }
}

// --- Add to your output block at the bottom ---
output storageAccountName string = storage.outputs.storageAccountName
output storageContainers array = storage.outputs.containerNames
output logAnalyticsWorkspaceName string = logAnalytics.outputs.workspaceName

output foundryResourceName string = foundryResource.outputs.name
output foundryEndpoint string = foundryResource.outputs.endpoint
output projectName string = foundryProject.outputs.name
