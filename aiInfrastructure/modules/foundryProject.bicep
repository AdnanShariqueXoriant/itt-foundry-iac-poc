@description('Name of the project')
param name string

@description('Azure region for deployment')
param location string

@description('Tags to apply')
param tags object = {}

@description('Name of the parent Foundry resource')
param foundryResourceName string

resource aiFoundry 'Microsoft.CognitiveServices/accounts@2025-06-01' existing = {
  name: foundryResourceName
}

resource project 'Microsoft.CognitiveServices/accounts/projects@2025-06-01' = {
  name: name
  parent: aiFoundry
  location: location
  tags: tags
  identity: {
    type: 'SystemAssigned'
  }
  properties: {}
}

output id string = project.id
output name string = project.name
