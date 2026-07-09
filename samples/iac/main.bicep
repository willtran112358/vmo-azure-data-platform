@description('Enterprise Azure Data Platform — core integration landing zone')
param location string = resourceGroup().location
param environment string = 'dev'
param projectCode string = 'dtx-dp'

var tags = {
  company: 'DigitalTransformTech'
  project: projectCode
  environment: environment
  managedBy: 'bicep'
}

module storage 'modules/storage.bicep' = {
  name: 'storage-${environment}'
  params: {
    location: location
    environment: environment
    projectCode: projectCode
    tags: tags
  }
}

module keyVault 'modules/keyvault.bicep' = {
  name: 'kv-${environment}'
  params: {
    location: location
    environment: environment
    projectCode: projectCode
    tags: tags
  }
}

module eventGrid 'modules/eventgrid.bicep' = {
  name: 'eg-${environment}'
  params: {
    location: location
    storageAccountId: storage.outputs.storageAccountId
    tags: tags
  }
}

module logicApp 'modules/logicapp.bicep' = {
  name: 'la-${environment}'
  params: {
    location: location
    environment: environment
    projectCode: projectCode
    storageAccountName: storage.outputs.storageAccountName
    eventGridTopicId: eventGrid.outputs.topicId
    keyVaultUri: keyVault.outputs.vaultUri
    tags: tags
  }
}

output storageAccountName string = storage.outputs.storageAccountName
output logicAppName string = logicApp.outputs.logicAppName
output keyVaultName string = keyVault.outputs.keyVaultName
