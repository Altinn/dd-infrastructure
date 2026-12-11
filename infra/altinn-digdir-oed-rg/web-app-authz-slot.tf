# Deploys go to this slot, which is then swapped with production, so the app never runs half-deployed files.
# Identities, IP restrictions, Always On, logs and VNet integration are not swapped, so the slot sets its own.
resource "azurerm_linux_web_app_slot" "authz_staging" {
  name           = "staging"
  app_service_id = azurerm_linux_web_app.authz_linux.id
  https_only     = true

  virtual_network_subnet_id = azurerm_subnet.app["authz"].id

  app_settings = local.authz_app_settings
  tags         = azurerm_linux_web_app.authz_linux.tags

  identity {
    type = "SystemAssigned"
  }

  logs {
    detailed_error_messages = true
    failed_request_tracing  = false
    http_logs {
      file_system {
        retention_in_days = 5
        retention_in_mb   = 35
      }
    }
  }

  # Basic auth off for FTP and SCM: the oed-authz workflow deploys over GitHub OIDC.
  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  site_config {
    always_on                         = true
    minimum_tls_version               = "1.2"
    health_check_eviction_time_in_min = 10
    health_check_path                 = "/health"
    http2_enabled                     = true
    ip_restriction_default_action     = "Deny"
    vnet_route_all_enabled            = true

    application_stack {
      dotnet_version = "11.0"
    }

    ip_restriction {
      name        = "Allow-FrontDoor"
      description = "Allow-FrontDoor"
      service_tag = "AzureFrontDoor.Backend"
      action      = "Allow"
      headers {
        x_azure_fdid = [azurerm_cdn_frontdoor_profile.fd_profile.resource_guid]
      }
      priority = 10
    }
  }
}

resource "azurerm_key_vault_access_policy" "authz_staging" {
  key_vault_id       = azurerm_key_vault.kv.id
  tenant_id          = data.azurerm_client_config.current.tenant_id
  object_id          = azurerm_linux_web_app_slot.authz_staging.identity[0].principal_id
  secret_permissions = ["Get"]
}

# The oed-authz workflow logs in as this identity (GitHub OIDC, no secret) to deploy to the slot and swap.
resource "azurerm_user_assigned_identity" "authz_deploy" {
  name                = "oed-authz-github-deploy"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

# GitHub puts the environment name into the subject as the workflow writes it (lowercase), as tt02 showed.
resource "azurerm_federated_identity_credential" "authz_deploy_github_production" {
  name                      = "github-oed-authz-production"
  user_assigned_identity_id = azurerm_user_assigned_identity.authz_deploy.id
  issuer                    = "https://token.actions.githubusercontent.com"
  audience                  = ["api://AzureADTokenExchange"]
  subject                   = "repo:Altinn/oed-authz:environment:production"
}

# Covers the app and its slots, and nothing else.
resource "azurerm_role_assignment" "authz_deploy_website_contributor" {
  scope                = azurerm_linux_web_app.authz_linux.id
  role_definition_name = "Website Contributor"
  principal_id         = azurerm_user_assigned_identity.authz_deploy.principal_id
}

output "authz_deploy_client_id" {
  description = "Set as the AZURE_CLIENT_ID variable of the Production environment in Altinn/oed-authz."
  value       = azurerm_user_assigned_identity.authz_deploy.client_id
}
