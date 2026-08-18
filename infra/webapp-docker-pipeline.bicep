@description('Name der Web App (muss global eindeutig sein)')
param webAppName string

@description('Name der ACR (liegt in DERSELBEN Resource Group wie diese Web-App)')
param acrName string

@description('Docker Image-Name inkl. Tag, z.B. eshopweb:20179a7')
param imageNameAndTag string

@description('Use the Resource Group Location')
param location string = resourceGroup().location

// "existing" funktioniert hier ohne Probleme, weil ACR und WebApp
// in DERSELBEN Resource Group deployed werden (rg-eshop-iac-lab).
resource acr 'Microsoft.ContainerRegistry/registries@2021-09-01' existing = {
  name: acrName
}

resource appServicePlan 'Microsoft.Web/serverfarms@2022-03-01' = {
  name: 'asp-${webAppName}'
  location: location
  kind: 'linux'
  properties: {
    reserved: true
  }
  sku: {
    name: 'B1'
  }
}

resource webApp 'Microsoft.Web/sites@2022-03-01' = {
  name: webAppName
  location: location
  tags: {}
  properties: {
    siteConfig: {
      acrUseManagedIdentityCreds: true
      appSettings: [
        {
          name: 'UseOnlyInMemoryDatabase'
          value: 'true'
        }
        {
          name: 'ASPNETCORE_ENVIRONMENT'
          value: 'Docker'
        }
        {
          name: 'WEBSITES_PORT'
          value: '8080'
        }
      ]
      linuxFxVersion: 'DOCKER|${acr.properties.loginServer}/${imageNameAndTag}'
    }
    serverFarmId: appServicePlan.id
  }
  identity: {
    type: 'SystemAssigned'
  }
}

// Rollenzuweisung kann jetzt DIREKT hier in Bicep passieren,
// weil ACR und WebApp in derselben Resource Group liegen.
@description('AcrPull Role Definition ID (built-in Azure role)')
var acrPullRoleDefinitionID = '7f951dda-4ed3-4680-a7ca-43fe172d538d'

resource webAppToAcrRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: acr
  name: guid(webApp.id, acrPullRoleDefinitionID, acr.id)
  properties: {
    roleDefinitionId: resourceId('Microsoft.Authorization/roleDefinitions', acrPullRoleDefinitionID)
    principalId: webApp.identity.principalId
    principalType: 'ServicePrincipal'
  }
}

output webAppUrl string = 'https://${webApp.properties.defaultHostName}'
