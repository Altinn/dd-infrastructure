resource "azurerm_linux_web_app" "testapp-linux" {
  name                  = "oed-testapp-app-linux"
  location              = var.alt_location
  resource_group_name   = azurerm_resource_group.rg.name
  service_plan_id       = azurerm_service_plan.authz_linux.id
  depends_on            = [azurerm_service_plan.authz_linux]
  https_only            = true

  lifecycle {
    ignore_changes = [
      app_settings["AuthSettings__CloudEventSecret"],
    ]
  }

  app_settings = {
    AUTO_APPROVE_SUBMITTED_DECLARATIONS             = "true"
    APPINSIGHTS_INSTRUMENTATIONKEY                  = azurerm_application_insights.testapp_ai.instrumentation_key
    APPLICATIONINSIGHTS_CONNECTION_STRING           = azurerm_application_insights.testapp_ai.connection_string
    "AltinnSettings__Password"                       = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.kv.name};SecretName=Secrets--TestTokenGenerator--Password)"
    "AltinnSettings__PlatformUrl"                    = "https://platform.tt02.altinn.no"
    "AltinnSettings__TokenGeneratorUrl"              = "https://altinn-testtools-token-generator.azurewebsites.net"
    "AltinnSettings__Username"                       = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.kv.name};SecretName=Secrets--TestTokenGenerator--Username)"
    ApplicationInsightsAgent_EXTENSION_VERSION      = "disabled"
    "AuthSettings__CloudEventQueryParamName"         = "code"
    "AuthSettings__Password"                         = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.kv.name};SecretName=Secrets--oed-testapp-password)"
    "AuthSettings__Username"                         = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.kv.name};SecretName=Secrets--oed-testapp-username)"
    "MaskinportenSettings__ClientId"                 = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.kv.name};SecretName=OedConfig--MaskinportenSettings--ClientId)"
    "MaskinportenSettings__EncodedJwk"               = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.kv.name};SecretName=OedConfig--MaskinportenSettings--EncodedJwk)"
    "MaskinportenSettings__Environment"              = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.kv.name};SecretName=OedConfig--MaskinportenSettings--Environment)"
    "MaskinportenSettings__TokenExchangeEnvironment" = "tt02"
    "OedEventsSettings__BaseAddress"                 = "https://digdir.apps.tt02.altinn.no"
  }
  
  tags = {
    "hidden-link: /app-insights-conn-string"         = azurerm_application_insights.testapp_ai.connection_string
    "hidden-link: /app-insights-instrumentation-key" = azurerm_application_insights.testapp_ai.instrumentation_key
    "hidden-link: /app-insights-resource-id"         = azurerm_application_insights.testapp_ai.id
  }

  identity {
    type         = "SystemAssigned, UserAssigned"
    identity_ids = ["/subscriptions/7b6f8f15-3a3e-43a2-b6ac-8eb6c06ad103/resourceGroups/altinn-digdir-oed-tt02-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/oed-kv-principal"]
  }

  # Basic auth off for FTP and SCM: the oed-testdata-app workflow deploys over GitHub OIDC.
  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  site_config {
    always_on                         = false
    minimum_tls_version               = "1.2"
    health_check_eviction_time_in_min = 10
    health_check_path                 = "/health"
    http2_enabled                     = true

    application_stack {
      dotnet_version = "11.0"
    }
  }
}

# The oed-testdata-app workflow logs in as this identity (GitHub OIDC, no secret) to deploy, instead of a publish profile.
resource "azurerm_user_assigned_identity" "testapp_deploy" {
  name                = "oed-testapp-github-deploy"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags = {
    costcenter = "altinn3"
    solution   = "apps"
  }
}

# The workflow's deploy job runs in the GitHub environment `test`, which puts it in the subject.
resource "azurerm_federated_identity_credential" "testapp_deploy_github_test" {
  name                      = "github-oed-testdata-app-test"
  user_assigned_identity_id = azurerm_user_assigned_identity.testapp_deploy.id
  issuer                    = "https://token.actions.githubusercontent.com"
  audience                  = ["api://AzureADTokenExchange"]
  subject                   = "repo:Altinn/oed-testdata-app:environment:test"
}

# Covers the test app, and nothing else.
resource "azurerm_role_assignment" "testapp_deploy_website_contributor" {
  scope                = azurerm_linux_web_app.testapp-linux.id
  role_definition_name = "Website Contributor"
  principal_id         = azurerm_user_assigned_identity.testapp_deploy.principal_id
}

output "testapp_deploy_client_id" {
  description = "Set as the AZURE_CLIENT_ID variable of the Test environment in Altinn/oed-testdata-app."
  value       = azurerm_user_assigned_identity.testapp_deploy.client_id
}
