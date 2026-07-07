param location string
param environment string
param projectCode string
param storageAccountName string
param eventGridTopicId string
param keyVaultUri string
param tags object

var logicAppName = 'la-${projectCode}-ingest-${environment}'

resource logicApp 'Microsoft.Logic/workflows@2019-05-01' = {
  name: logicAppName
  location: location
  tags: tags
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    state: 'Enabled'
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      contentVersion: '1.0.0.0'
      parameters: {
        storageAccountName: {
          type: 'String'
          defaultValue: storageAccountName
        }
        keyVaultUri: {
          type: 'String'
          defaultValue: keyVaultUri
        }
      }
      triggers: {
        When_a_blob_is_added: {
          type: 'ApiConnectionWebhook'
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'azureblob\'].connectionId'
              }
            }
            method: 'get'
            path: '/v2/datasets/@{encodeURIComponent(encodeURIComponent(parameters(\'storageAccountName\')))}/triggers/batch/onupdatedfile'
          }
        }
      }
      actions: {
        Validate_schema: {
          runAfter: {}
          type: 'ParseJson'
          inputs: {
            content: '@triggerBody()'
            schema: {
              type: 'object'
              properties: {
                Name: { type: 'string' }
                Path: { type: 'string' }
                Length: { type: 'integer' }
              }
              required: [ 'Name', 'Path' ]
            }
          }
        }
        Move_to_silver_or_quarantine: {
          runAfter: {
            Validate_schema: [ 'Succeeded', 'Failed' ]
          }
          type: 'If'
          expression: {
            equals: [ '@outputs(\'Validate_schema\')[\'statusCode\']', 200 ]
          }
          actions: {
            Copy_to_silver: {
              type: 'ApiConnection'
              inputs: {
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'azureblob\'].connectionId'
                  }
                }
                method: 'post'
                path: '/v2/datasets/@{encodeURIComponent(encodeURIComponent(parameters(\'storageAccountName\')))}/CopyFile'
                body: {
                  source: '@triggerBody()?[\'Path\']'
                  destination: '/silver/@{triggerBody()?[\'Name\']}'
                  overwrite: true
                }
              }
            }
          }
          else: {
            actions: {
              Copy_to_quarantine: {
                type: 'ApiConnection'
                inputs: {
                  host: {
                    connection: {
                      name: '@parameters(\'$connections\')[\'azureblob\'].connectionId'
                    }
                  }
                  method: 'post'
                  path: '/v2/datasets/@{encodeURIComponent(encodeURIComponent(parameters(\'storageAccountName\')))}/CopyFile'
                  body: {
                    source: '@triggerBody()?[\'Path\']'
                    destination: '/quarantine/@{triggerBody()?[\'Name\']}'
                    overwrite: true
                  }
                }
              }
            }
          }
        }
      }
    }
    parameters: {
      '$connections': {
        value: {}
      }
    }
  }
}

output logicAppName string = logicApp.name
