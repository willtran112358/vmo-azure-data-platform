param location string
param environment string
param projectCode string
param tags object

var vaultName = 'kv-${projectCode}-${environment}'

resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: vaultName
  location: location
  tags: tags
  properties: {
    tenantId: subscription().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    enableRbacAuthorization: true
    enabledForTemplateDeployment: true
    publicNetworkAccess: 'Enabled'
  }
}

output vaultUri string = keyVault.properties.vaultUri
output keyVaultName string = keyVault.name
