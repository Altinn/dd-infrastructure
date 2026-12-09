environment                = "test"
alt_environment            = "tt02"
rg_name                    = "altinn-digdir-oed-tt02-rg"
rg_location                = "norwayeast"
alt_location               = "westeurope"
tenant_id                  = "cd0026d8-283b-4a55-9bfa-d0ef4a8ba21c"
subscription_id            = "7b6f8f15-3a3e-43a2-b6ac-8eb6c06ad103"
cluster_fqdn               = "digdir.apps.tt02.altinn.no"
platform_fqdn              = "platform.tt02.altinn.no"
maskinporten_fqdn          = "test.maskinporten.no"
domstol_fqdn               = "oppgjoer-etter-doedsfall.apps.ocp.test.domstol.no"
digdir_altinn3_law_id      = "/subscriptions/7b6f8f15-3a3e-43a2-b6ac-8eb6c06ad103/resourceGroups/monitor-digdir-tt02-rg/providers/Microsoft.OperationalInsights/workspaces/application-digdir-tt02-law"
support_email              = "digitalt-dodsbo-test-aaaapwt4zc7waueeb6s5s6j2qi@digdir.slack.com"
altinn_apps_digdir_kv_name = "digdir-tt02-apps-kv"
altinn_apps_digdir_rg_name = "altinnapps-digdir-tt02-rg"
github_action_oid          = "b59ab7b9-db38-4bd3-8614-e6d10ad70b11"
admin_app_user_group_id    = "717e682e-95a1-4b0e-a120-d47ebbf6109c"
static_whitelist = [
  {
    name     = "Oekern_office"
    start_ip = "78.41.45.0"
    end_ip   = "78.41.45.7"
  },
  {
    # Altinn's cluster, where the oed Studio app runs. It only uses the dd database.
    name     = "aks"
    start_ip = "51.13.16.142"
    end_ip   = "51.13.16.143"
    dd_only  = true
  },
  {
    # New AKS egress after the move to Sweden Central (172.130.12.192/28).
    # Keep the "aks" entry above until Digdir confirms the move is done.
    name     = "aks-swedencentral"
    start_ip = "172.130.12.192"
    end_ip   = "172.130.12.207"
    dd_only  = true
  }
]
fd_sku_name         = "Standard_AzureFrontDoor"
authz_custom_domain = "digitaltdodsbo.tt02.altinn.no"

# Entra ID Configuration - Replace with your actual group object IDs
entraid_admin_group_object_id = "bca4ee4e-c588-4787-b03b-8f7611d208f1"
entraid_read_group_object_id  = "f44bf7de-74fe-4604-ad60-2b5abb55a27a"
entraid_app_name_suffix       = "adminapp"
entraid_app_name_prefix       = "digdir-dd"
entraid_app_description       = "Digital estate management application with Admin and Read roles"

# SPA Authentication Configuration
entraid_spa_redirect_uri_localhost  = "https://localhost:60475/redirect"
entraid_spa_redirect_uri_production = "https://dd-test-admin-app.azurewebsites.net/redirect"

# Temporarily S1 with a staging slot, to test deploy-to-slot and swap for oed-authz before prod.
# Afterwards: first authz_staging_slot = false (the slot must be gone before scaling down), then authz_plan_sku = "B2".
# The test is done (Altinn/oed#1959): the slot is off; B2 follows in a separate apply.
# Done: the slot was removed in #163, and the plan is back on B2.
authz_plan_sku     = "B2"
authz_staging_slot = false
