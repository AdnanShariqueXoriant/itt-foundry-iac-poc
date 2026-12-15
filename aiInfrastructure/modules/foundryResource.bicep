@description('Name of the Foundry resource')
param name string

@description('Azure region for deployment')
param location string

@description('Tags to apply to all resources')
param tags object = {}

@description('Whether to disable local key-based auth')
param disableLocalAuth bool = false

@description('Model deployments to create')
param deployments array = []

resource aiFoundry 'Microsoft.CognitiveServices/accounts@2025-06-01' = {
  name: name
  location: location
  tags: tags
  identity: {
    type: 'SystemAssigned'
  }
  sku: {
    name: 'S0'
  }
  kind: 'AIServices'
  properties: {
    allowProjectManagement: true
    customSubDomainName: name
    disableLocalAuth: disableLocalAuth
  }
}

@batchSize(1)
resource modelDeployment 'Microsoft.CognitiveServices/accounts/deployments@2025-06-01' = [
  for deployment in deployments: {
    parent: aiFoundry
    name: deployment.model.name
    sku: {
      capacity: deployment.sku.capacity ?? 1
      name: deployment.sku.name ?? 'GlobalStandard'
    }
    properties: {
      model: {
        format: deployment.model.?format ?? 'OpenAI'
        name: deployment.model.name
        version: deployment.model.version
      }
    }
  }
]

output id string = aiFoundry.id
output name string = aiFoundry.name
output endpoint string = aiFoundry.properties.endpoint
