param location string
param storageAccountId string
param tags object

resource topic 'Microsoft.EventGrid/systemTopics@2023-12-15-preview' = {
  name: 'eg-storage-blob-created'
  location: location
  tags: tags
  properties: {
    source: storageAccountId
    topicType: 'Microsoft.Storage.StorageAccounts'
  }
}

output topicId string = topic.id
