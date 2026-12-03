locals {
  # The apps reach both databases through their private endpoints, so the firewall rules only cover clients
  # outside the VNet: developers, and the oed Studio app in Altinn's cluster (dd database only).
  dd_pg_whitelist_map    = { for rule in var.static_whitelist : rule.name => rule }
  authz_pg_whitelist_map = { for rule in var.static_whitelist : rule.name => rule if !rule.dd_only }

  # eks. ["10.0.0.1","10.0.0.1",.....]
  whitelist_array = flatten([
    for rule in var.static_whitelist : (
      rule.start_ip != rule.end_ip && rule.end_ip != null ?
      [rule.start_ip, rule.end_ip] :
      [rule.start_ip]
    )
  ])
}

output "whitelist_ips" {
  description = "Alle IP-adresser som blir whitelistet (inkludert end_ip hvis forskjellig)"
  value       = local.whitelist_array
}