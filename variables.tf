variable "location" {
  type        = string
  description = "Azure region where the resource should be deployed."
  nullable    = false
}

variable "name" {
  type        = string
  description = "The name which should be used for the App Service."
  nullable    = false
}

variable "parent_id" {
  type        = string
  description = "The resource ID of the Resource Group where the App Service will be deployed."
  nullable    = false

  validation {
    error_message = "The value must be a valid Azure Resource Group resource ID. e.g. `/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}`"
    condition     = can(regex("^/subscriptions/[a-f0-9-]+/resourceGroups/[a-zA-Z0-9._-]+$", var.parent_id))
  }
}

variable "service_plan_resource_id" {
  type        = string
  description = "The resource ID of the App Service Plan to deploy the App Service in."
  nullable    = false

  validation {
    error_message = "The value must be a valid Azure App Service Plan resource ID. e.g. `/subscriptions/{subscriptionId}/resourceGroups/{resourceGroupName}/providers/Microsoft.Web/serverFarms/{serverFarmName}`"
    condition     = can(regex("^/subscriptions/[a-f0-9-]+/resourceGroups/[a-zA-Z0-9._-]+/providers/Microsoft.Web/[sS]erver[fF]arms/[a-zA-Z0-9._-]+$", var.service_plan_resource_id))
  }
}

variable "all_child_resources_inherit_tags" {
  type        = bool
  default     = true
  description = "Should child resources inherit tags from the parent resource? Defaults to `true`."
}

variable "always_ready" {
  type = map(object({
    name           = optional(string)
    instance_count = optional(number, 0)
  }))
  default     = {}
  description = <<DESCRIPTION
A map of always-ready instances for Flex Consumption Function Apps.
- `name`: The trigger type or function name. Valid values: `http`, `blob`, `durable`, `function:<target-function-app-name>`.
- `instance_count`: The number of always-ready instances. Defaults to `0`.
DESCRIPTION
  nullable    = false
}

variable "app_service_active_slot" {
  type = object({
    slot_key                 = optional(string)
    overwrite_network_config = optional(bool, true)
  })
  default     = null
  description = <<DESCRIPTION
Object that sets the active slot for the App Service.

- `slot_key` - The key of the slot object to set as active.
- `overwrite_network_config` - Determines if the network configuration should be overwritten. Defaults to `true`.
DESCRIPTION
}

variable "app_settings" {
  type        = map(string)
  default     = {}
  description = <<DESCRIPTION
A map of key-value pairs for App Settings and custom values to assign to the App Service.
These are set via the `Microsoft.Web/sites/config` (name: `appsettings`) sub-resource.
DESCRIPTION

  validation {
    condition = (
      length([
        for key, value in coalesce(var.app_settings, {}) : value
        if lower(key) == "azurewebjobsstorage__clientid"
      ]) <= 1 &&
      alltrue([
        for key, value in coalesce(var.app_settings, {}) :
        value == trimspace(value) && can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", value))
        if lower(key) == "azurewebjobsstorage__clientid"
      ])
    )
    error_message = "`app_settings` must contain at most one case-insensitive `AzureWebJobsStorage__clientId` entry, and its value must be a valid client ID UUID."
  }
}

variable "application_insights_connection_string" {
  type        = string
  default     = null
  description = "The Application Insights connection string. Provide this from an externally managed Application Insights resource."
  sensitive   = true
}

variable "application_insights_key" {
  type        = string
  default     = null
  description = "The Application Insights instrumentation key. Provide this from an externally managed Application Insights resource."
  sensitive   = true
}

variable "auth_settings" {
  type = object({
    additional_login_parameters    = optional(map(string))
    allowed_external_redirect_urls = optional(list(string))
    default_provider               = optional(string)
    enabled                        = optional(bool, false)
    issuer                         = optional(string)
    runtime_version                = optional(string)
    token_refresh_extension_hours  = optional(number, 72)
    token_store_enabled            = optional(bool, false)
    unauthenticated_client_action  = optional(string)
    active_directory = optional(object({
      client_id                  = optional(string)
      allowed_audiences          = optional(list(string))
      client_secret              = optional(string)
      client_secret_setting_name = optional(string)
    }))
    facebook = optional(object({
      app_id                  = optional(string)
      app_secret              = optional(string)
      app_secret_setting_name = optional(string)
      oauth_scopes            = optional(list(string))
    }))
    github = optional(object({
      client_id                  = optional(string)
      client_secret              = optional(string)
      client_secret_setting_name = optional(string)
      oauth_scopes               = optional(list(string))
    }))
    google = optional(object({
      client_id                  = optional(string)
      client_secret              = optional(string)
      client_secret_setting_name = optional(string)
      oauth_scopes               = optional(list(string))
    }))
    microsoft = optional(object({
      client_id                  = optional(string)
      client_secret              = optional(string)
      client_secret_setting_name = optional(string)
      oauth_scopes               = optional(list(string))
    }))
    twitter = optional(object({
      consumer_key                 = optional(string)
      consumer_secret              = optional(string)
      consumer_secret_setting_name = optional(string)
    }))
  })
  default     = null
  description = <<DESCRIPTION
A map of authentication settings to assign to the App Service.

- `additional_login_parameters` - (Optional) A map of additional login parameters.
- `allowed_external_redirect_urls` - (Optional) A list of allowed external redirect URLs.
- `default_provider` - (Optional) The default authentication provider.
- `enabled` - (Optional) Is authentication enabled? Defaults to `false`.
- `issuer` - (Optional) The issuer URI.
- `runtime_version` - (Optional) The runtime version of the authentication module.
- `token_refresh_extension_hours` - (Optional) Hours before token expiry to refresh. Defaults to `72`.
- `token_store_enabled` - (Optional) Should the token store be enabled? Defaults to `false`.
- `unauthenticated_client_action` - (Optional) The action to take for unauthenticated requests.
- `active_directory` - (Optional) An Active Directory authentication block.
  - `client_id` - (Optional) The Client ID of the Azure AD application.
  - `allowed_audiences` - (Optional) A list of allowed audience values.
  - `client_secret` - (Optional) The Client Secret of the Azure AD application.
  - `client_secret_setting_name` - (Optional) The app setting name that contains the client secret.
- `facebook` - (Optional) A Facebook authentication block.
  - `app_id` - (Optional) The App ID of the Facebook application.
  - `app_secret` - (Optional) The App Secret of the Facebook application.
  - `app_secret_setting_name` - (Optional) The app setting name that contains the app secret.
  - `oauth_scopes` - (Optional) A list of OAuth scopes to request.
- `github` - (Optional) A GitHub authentication block.
  - `client_id` - (Optional) The Client ID of the GitHub application.
  - `client_secret` - (Optional) The Client Secret of the GitHub application.
  - `client_secret_setting_name` - (Optional) The app setting name that contains the client secret.
  - `oauth_scopes` - (Optional) A list of OAuth scopes to request.
- `google` - (Optional) A Google authentication block.
  - `client_id` - (Optional) The Client ID of the Google application.
  - `client_secret` - (Optional) The Client Secret of the Google application.
  - `client_secret_setting_name` - (Optional) The app setting name that contains the client secret.
  - `oauth_scopes` - (Optional) A list of OAuth scopes to request.
- `microsoft` - (Optional) A Microsoft authentication block.
  - `client_id` - (Optional) The Client ID of the Microsoft application.
  - `client_secret` - (Optional) The Client Secret of the Microsoft application.
  - `client_secret_setting_name` - (Optional) The app setting name that contains the client secret.
  - `oauth_scopes` - (Optional) A list of OAuth scopes to request.
- `twitter` - (Optional) A Twitter authentication block.
  - `consumer_key` - (Optional) The consumer key of the Twitter application.
  - `consumer_secret` - (Optional) The consumer secret of the Twitter application.
  - `consumer_secret_setting_name` - (Optional) The app setting name that contains the consumer secret.
DESCRIPTION
}

variable "auth_settings_v2" {
  type = object({
    auth_enabled                           = optional(bool, false)
    config_file_path                       = optional(string)
    excluded_paths                         = optional(list(string))
    forward_proxy_convention               = optional(string, "NoProxy")
    forward_proxy_custom_host_header_name  = optional(string)
    forward_proxy_custom_proto_header_name = optional(string)
    http_route_api_prefix                  = optional(string, "/.auth")
    redirect_to_provider                   = optional(string)
    require_authentication                 = optional(bool, false)
    require_https                          = optional(bool, true)
    runtime_version                        = optional(string, "~1")
    unauthenticated_client_action          = optional(string, "RedirectToLoginPage")
    identity_providers = optional(object({
      apple = optional(object({
        enabled = optional(bool)
        login = optional(object({
          scopes = optional(list(string))
        }))
        registration = optional(object({
          client_id                  = optional(string)
          client_secret_setting_name = optional(string)
        }))
      }))
      azure_active_directory = optional(object({
        enabled             = optional(bool)
        is_auto_provisioned = optional(bool)
        login = optional(object({
          disable_www_authenticate = optional(bool)
          login_parameters         = optional(list(string))
        }))
        registration = optional(object({
          client_id                                          = optional(string)
          client_secret_certificate_issuer                   = optional(string)
          client_secret_certificate_subject_alternative_name = optional(string)
          client_secret_certificate_thumbprint               = optional(string)
          client_secret_setting_name                         = optional(string)
          open_id_issuer                                     = optional(string)
        }))
        validation = optional(object({
          allowed_audiences = optional(list(string))
          default_authorization_policy = optional(object({
            allowed_applications = optional(list(string))
            allowed_principals = optional(object({
              groups     = optional(list(string))
              identities = optional(list(string))
            }))
          }))
          jwt_claim_checks = optional(object({
            allowed_client_applications = optional(list(string))
            allowed_groups              = optional(list(string))
          }))
        }))
      }))
      azure_static_web_apps = optional(object({
        enabled = optional(bool)
        registration = optional(object({
          client_id = optional(string)
        }))
      }))
      custom_open_id_connect_providers = optional(map(object({
        enabled = optional(bool)
        login = optional(object({
          name_claim_type = optional(string)
          scopes          = optional(list(string))
        }))
        registration = optional(object({
          client_id = optional(string)
          client_credential = optional(object({
            method                     = optional(string)
            client_secret_setting_name = optional(string)
          }))
          open_id_connect_configuration = optional(object({
            authorization_endpoint           = optional(string)
            certification_uri                = optional(string)
            issuer                           = optional(string)
            token_endpoint                   = optional(string)
            well_known_open_id_configuration = optional(string)
          }))
        }))
      })))
      facebook = optional(object({
        enabled           = optional(bool)
        graph_api_version = optional(string)
        login = optional(object({
          scopes = optional(list(string))
        }))
        registration = optional(object({
          app_id                  = optional(string)
          app_secret_setting_name = optional(string)
        }))
      }))
      github = optional(object({
        enabled = optional(bool)
        login = optional(object({
          scopes = optional(list(string))
        }))
        registration = optional(object({
          client_id                  = optional(string)
          client_secret_setting_name = optional(string)
        }))
      }))
      google = optional(object({
        enabled = optional(bool)
        login = optional(object({
          scopes = optional(list(string))
        }))
        registration = optional(object({
          client_id                  = optional(string)
          client_secret_setting_name = optional(string)
        }))
        validation = optional(object({
          allowed_audiences = optional(list(string))
        }))
      }))
      legacy_microsoft_account = optional(object({
        enabled = optional(bool)
        login = optional(object({
          scopes = optional(list(string))
        }))
        registration = optional(object({
          client_id                  = optional(string)
          client_secret_setting_name = optional(string)
        }))
        validation = optional(object({
          allowed_audiences = optional(list(string))
        }))
      }))
      twitter = optional(object({
        enabled = optional(bool)
        registration = optional(object({
          consumer_key                 = optional(string)
          consumer_secret_setting_name = optional(string)
        }))
      }))
    }))
    login = optional(object({
      allowed_external_redirect_urls = optional(list(string))
      cookie_expiration = optional(object({
        convention         = optional(string, "FixedTime")
        time_to_expiration = optional(string, "08:00:00")
      }))
      nonce = optional(object({
        nonce_expiration_interval = optional(string, "00:05:00")
        validate_nonce            = optional(bool, true)
      }))
      preserve_url_fragments_for_logins = optional(bool, false)
      routes = optional(object({
        logout_endpoint = optional(string)
      }))
      token_store = optional(object({
        azure_blob_storage = optional(object({
          sas_url_setting_name = optional(string)
        }))
        enabled = optional(bool, false)
        file_system = optional(object({
          directory = optional(string)
        }))
        token_refresh_extension_hours = optional(number, 72)
      }))
    }))
  })
  default     = null
  description = <<DESCRIPTION
Authentication settings V2 configuration for the App Service. Mirrors the API structure.

- `auth_enabled` - (Optional) Is authentication enabled? Defaults to `false`.
- `config_file_path` - (Optional) The path to the auth configuration file.
- `excluded_paths` - (Optional) A list of paths excluded from authentication.
- `forward_proxy_convention` - (Optional) The convention for forwarding proxy headers. Defaults to `NoProxy`.
- `forward_proxy_custom_host_header_name` - (Optional) The custom host header name for the forward proxy.
- `forward_proxy_custom_proto_header_name` - (Optional) The custom proto header name for the forward proxy.
- `http_route_api_prefix` - (Optional) The prefix for the HTTP route API. Defaults to `/.auth`.
- `redirect_to_provider` - (Optional) The default authentication provider when multiple providers are configured.
- `require_authentication` - (Optional) Should authentication be required? Defaults to `false`.
- `require_https` - (Optional) Should HTTPS be required? Defaults to `true`.
- `runtime_version` - (Optional) The runtime version of the auth module. Defaults to `~1`.
- `unauthenticated_client_action` - (Optional) The action for unauthenticated requests. Defaults to `RedirectToLoginPage`.
- `identity_providers` - (Optional) The identity providers configuration. See variable description in the submodule for full details.
- `login` - (Optional) The login configuration. See variable description in the submodule for full details.
DESCRIPTION
}

variable "auto_generated_domain_name_label_scope" {
  type        = string
  default     = null
  description = "(Optional) The scope of the auto-generated domain name label. Possible values are `NoReuse`, `ResourceGroupReuse`, `SubscriptionReuse`, and `TenantReuse`."

  validation {
    error_message = "The value must be one of: `NoReuse`, `ResourceGroupReuse`, `SubscriptionReuse`, or `TenantReuse`."
    condition     = var.auto_generated_domain_name_label_scope == null || can(index(["NoReuse", "ResourceGroupReuse", "SubscriptionReuse", "TenantReuse"], var.auto_generated_domain_name_label_scope))
  }
}

variable "backup" {
  type = map(object({
    enabled             = optional(bool, true)
    name                = optional(string)
    storage_account_url = optional(string)
    schedule = optional(map(object({
      frequency_interval       = optional(number)
      frequency_unit           = optional(string)
      keep_at_least_one_backup = optional(bool)
      retention_period_days    = optional(number)
      start_time               = optional(string)
    })))
  }))
  default     = {}
  description = <<DESCRIPTION
A map of backup settings for the App Service.

- `enabled` - (Optional) Is backup enabled? Defaults to `true`.
- `name` - (Optional) The name of the backup.
- `storage_account_url` - (Optional) The SAS URL to the Storage Account container for backup.
- `schedule` - (Optional) A map of backup schedule settings.
  - `frequency_interval` - (Optional) How often the backup should be executed.
  - `frequency_unit` - (Optional) The unit of time for the backup frequency. Possible values are `Day` and `Hour`.
  - `keep_at_least_one_backup` - (Optional) Should at least one backup always be kept?
  - `retention_period_days` - (Optional) The number of days to retain backups.
  - `start_time` - (Optional) The start time for the backup schedule.
DESCRIPTION
  nullable    = false
}

variable "builtin_logging_enabled" {
  type        = bool
  default     = true
  description = "Should builtin logging be enabled for the Function App? Defaults to `true`."
}

variable "bundle_version" {
  type        = string
  default     = "[1.*, 2.0.0)"
  description = "The version of the extension bundle to use. Defaults to `[1.*, 2.0.0)`. (Logic App)"
}

variable "certificates" {
  type = map(object({
    name                  = optional(string)
    key_vault_id          = optional(string)
    key_vault_secret_name = optional(string)
    pfx_blob              = optional(string)
    password              = optional(string)
    host_names            = optional(list(string))
    tags                  = optional(map(string))
  }))
  default     = {}
  description = <<DESCRIPTION
A map of `Microsoft.Web/certificates` resources to create on the App Service
plan. Each entry materialises a certificate that can be referenced from a
`custom_domains` entry (on the main site or any slot) via `certificate_key`,
removing the need for callers to invoke the `certificate` submodule directly.

Either `key_vault_id` + `key_vault_secret_name` (Key Vault sourced) or
`pfx_blob` (+ optional `password`) (inline upload) must be supplied; the two
modes are mutually exclusive. When sourcing from Key Vault the App Service
first-party service principal (`abfa0a7c-a6b6-4736-8310-5855508787cd`) must
have the `Key Vault Certificate User` role on the vault scope.

- `name` - (Optional) The name of the certificate resource. Defaults to the map key.
- `key_vault_id` - (Optional) The resource ID of the Key Vault holding the certificate.
- `key_vault_secret_name` - (Optional) The Key Vault secret/certificate name.
- `pfx_blob` - (Optional) Base64-encoded PFX contents.
- `password` - (Optional) Password for the supplied PFX blob.
- `host_names` - (Optional) Hostnames the certificate applies to.
- `tags` - (Optional) Tags applied to the certificate resource.
DESCRIPTION
  nullable    = false
}

variable "client_affinity_enabled" {
  type        = bool
  default     = false
  description = "Should client affinity be enabled for the App Service? Defaults to `false`."
}

variable "client_affinity_partitioning_enabled" {
  type        = bool
  default     = null
  description = "(Optional) Should client affinity partitioning (CHIPS cookie partitioning) be enabled? When enabled, the affinity cookie uses the CHIPS partitioned attribute."
}

variable "client_affinity_proxy_enabled" {
  type        = bool
  default     = null
  description = "(Optional) Should client affinity proxy be enabled? When enabled, the `X-Forwarded-Host` header overrides the host value used for affinity cookie routing."
}

variable "client_certificate_enabled" {
  type        = bool
  default     = false
  description = "Should client certificate be enabled for the App Service? Defaults to `false`."
}

variable "client_certificate_exclusion_paths" {
  type        = string
  default     = null
  description = "The client certificate exclusion paths for the App Service."
}

variable "client_certificate_mode" {
  type        = string
  default     = "Required"
  description = "The client certificate mode for the App Service. Possible values are `Required`, `Optional`, and `OptionalInteractiveUser`. Defaults to `Required`."
}

variable "connection_strings" {
  type = map(object({
    name  = optional(string)
    type  = optional(string)
    value = optional(string)
  }))
  default     = {}
  description = <<DESCRIPTION
A map of connection strings to assign to the App Service. An empty map still updates the connection strings endpoint when `manage_connection_strings` is `true`.
- `name` - (Optional) The name of the connection string.
- `type` - (Optional) The type of the connection string.
- `value` - (Optional) The value of the connection string.
DESCRIPTION
  nullable    = false
}

variable "container_size" {
  type        = number
  default     = null
  description = "(Optional) The size of the function container in MB. Only applicable to Function Apps under a Consumption plan."
}

variable "content_share_force_disabled" {
  type        = bool
  default     = false
  description = "Should content share be force disabled for the Function App? Defaults to `false`. Ignored when `function_app_uses_fc1` is `true`: Flex Consumption apps have no content share, and `WEBSITE_CONTENTSHARE` is deprecated there."
}

variable "custom_domains" {
  type = map(object({
    hostname        = string
    ssl_state       = optional(string)
    thumbprint      = optional(string)
    certificate_key = optional(string)
  }))
  default     = {}
  description = <<DESCRIPTION
A map of custom domains to bind to the main App Service site.

To bind a custom domain to a deployment slot instead, set
`custom_domains` on the corresponding entry in `var.deployment_slots`.

This module only creates the hostname binding. It does **not** create the
underlying DNS records – those must be provisioned separately (for example
with `Azure/avm-res-network-dnszone/azurerm`) before the binding is applied.
Certificates may either be provisioned out of band and referenced by
`thumbprint`, or declared inline via `var.certificates` and referenced by
`certificate_key`.

### DNS prerequisites

Azure validates ownership of the custom hostname when the binding is created.
At least one of the following DNS records must already exist and be
resolvable, otherwise the binding will fail with errors such as
`A TXT record pointing from asuid.{0} to {1} was not found.`:

- A `CNAME` record for the custom hostname pointing to
  `<site-name>.azurewebsites.net` (the module exposes this value via the
  `resource_uri` output), **or**
- A `TXT` record at `asuid.<custom-hostname>` whose value is the App Service's
  custom domain verification ID. This module exposes that value via the
  `custom_domain_verification_id` output.

### Field reference

- `hostname` - (Required) The custom domain hostname to bind.
- `ssl_state` - (Optional) The SSL state. Possible values are `IpBasedEnabled` and `SniEnabled`.
- `thumbprint` - (Optional) The thumbprint of a certificate already uploaded to the App Service. Mutually exclusive with `certificate_key`.
- `certificate_key` - (Optional) The map key of an entry in `var.certificates` whose thumbprint should be used for this binding. Mutually exclusive with `thumbprint`.
DESCRIPTION
  nullable    = false

  validation {
    error_message = "Each `custom_domains` entry must set at most one of `thumbprint` or `certificate_key`."
    condition     = alltrue([for d in var.custom_domains : !(d.thumbprint != null && d.certificate_key != null)])
  }
}

variable "daily_memory_time_quota" {
  type        = number
  default     = 0
  description = "(Optional) The amount of memory in gigabyte-seconds that your application is allowed to consume per day. Setting this value only affects Function Apps under the consumption plan. Defaults to `0`."
}

variable "dapr_config" {
  type = object({
    app_id                = optional(string)
    app_port              = optional(number)
    enable_api_logging    = optional(bool)
    enabled               = optional(bool)
    http_max_request_size = optional(number)
    http_read_buffer_size = optional(number)
    log_level             = optional(string)
  })
  default     = null
  description = <<DESCRIPTION
(Optional) Dapr configuration for the App Service. Only applicable to apps hosted in Azure Container Apps environments.

- `app_id` - (Optional) The Dapr app identifier.
- `app_port` - (Optional) The port the application is listening on.
- `enable_api_logging` - (Optional) Should API logging be enabled for Dapr?
- `enabled` - (Optional) Is Dapr enabled?
- `http_max_request_size` - (Optional) The maximum size of HTTP request body in MB.
- `http_read_buffer_size` - (Optional) The maximum size of HTTP header read buffer in KB.
- `log_level` - (Optional) The Dapr log level. Possible values are `debug`, `error`, `info`, and `warn`.
DESCRIPTION

  validation {
    error_message = "The log_level must be one of: `debug`, `error`, `info`, or `warn`."
    condition     = var.dapr_config == null || try(var.dapr_config.log_level, null) == null || can(index(["debug", "error", "info", "warn"], var.dapr_config.log_level))
  }
}

variable "delete_empty_service_plan" {
  type        = bool
  default     = true
  description = <<DESCRIPTION
(Optional) Should the App Service Plan be deleted when this app is deleted and it was the last app on that plan? Defaults to `true`, which matches the Azure REST API default.

Set this to `false` to keep an empty App Service Plan, for example when the plan is shared with apps managed elsewhere, or is managed by a separate Terraform configuration.

This maps to the `deleteEmptyServerFarm` query parameter on the `Microsoft.Web/sites` delete operation. See <https://learn.microsoft.com/rest/api/appservice/web-apps/delete>.
DESCRIPTION
  nullable    = false
}

variable "deployment_slots" {
  type = map(object({
    name                                   = optional(string)
    auto_generated_domain_name_label_scope = optional(string)
    client_affinity_enabled                = optional(bool, false)
    client_affinity_partitioning_enabled   = optional(bool)
    client_affinity_proxy_enabled          = optional(bool)
    client_certificate_enabled             = optional(bool, false)
    client_certificate_exclusion_paths     = optional(string, null)
    client_certificate_mode                = optional(string, "Required")
    container_size                         = optional(number)
    dapr_config = optional(object({
      app_id                = optional(string)
      app_port              = optional(number)
      enable_api_logging    = optional(bool)
      enabled               = optional(bool)
      http_max_request_size = optional(number)
      http_read_buffer_size = optional(number)
      log_level             = optional(string)
    }))
    dns_configuration = optional(object({
      dns_alt_server            = optional(string)
      dns_max_cache_timeout     = optional(number)
      dns_retry_attempt_count   = optional(number)
      dns_retry_attempt_timeout = optional(number)
      dns_servers               = optional(list(string))
    }))
    enabled                                  = optional(bool, true)
    end_to_end_encryption_enabled            = optional(bool)
    ftp_publish_basic_authentication_enabled = optional(bool, false)
    hosting_environment_id                   = optional(string)
    host_names_disabled                      = optional(bool)
    https_only                               = optional(bool, true)
    hyper_v                                  = optional(bool)
    ip_mode                                  = optional(string)
    key_vault_reference_identity             = optional(string, null)
    managed_environment_id                   = optional(string)
    managed_identities = optional(object({
      system_assigned            = optional(bool, false)
      user_assigned_resource_ids = optional(set(string), [])
    }), {})
    public_network_access_enabled = optional(bool, false)
    redundancy_mode               = optional(string)
    resource_config = optional(object({
      cpu    = optional(number)
      memory = optional(string)
    }))
    scm_site_also_stopped                          = optional(bool)
    server_farm_id                                 = optional(string, null)
    ssh_enabled                                    = optional(bool)
    storage_account_required                       = optional(bool)
    tags                                           = optional(map(string))
    virtual_network_subnet_id                      = optional(string, null)
    vnet_route_all_traffic                         = optional(bool, false)
    vnet_application_traffic_enabled               = optional(bool, false)
    vnet_backup_restore_enabled                    = optional(bool, false)
    vnet_content_share_enabled                     = optional(bool, false)
    vnet_image_pull_enabled                        = optional(bool, false)
    webdeploy_publish_basic_authentication_enabled = optional(bool, false)
    workload_profile_name                          = optional(string)
    app_settings                                   = optional(map(string), {})
    site_config = optional(object({
      always_on             = optional(bool, true)
      api_definition_url    = optional(string)
      api_management_api_id = optional(string)
      app_command_line      = optional(string)
      app_scale_limit       = optional(number)
      auto_heal_enabled     = optional(bool)
      auto_heal_rules = optional(object({
        actions = optional(object({
          action_type = string
          custom_action = optional(object({
            exe        = string
            parameters = optional(string)
          }))
          min_process_execution_time = optional(string, "00:00:00")
        }))
        triggers = optional(object({
          private_bytes_in_kb = optional(number)
          requests = optional(object({
            count         = number
            time_interval = string
          }))
          slow_requests = optional(object({
            count         = number
            time_interval = string
            time_taken    = string
            path          = optional(string)
          }))
          slow_requests_with_path = optional(list(object({
            count         = number
            time_interval = string
            time_taken    = string
            path          = optional(string)
          })), [])
          status_codes = optional(list(object({
            count         = number
            time_interval = string
            status        = number
            path          = optional(string)
            sub_status    = optional(number)
            win32_status  = optional(number)
          })), [])
          status_codes_range = optional(list(object({
            count         = number
            time_interval = string
            status_codes  = string
            path          = optional(string)
          })), [])
        }))
      }))
      auto_swap_slot_name                           = optional(string)
      container_registry_managed_identity_client_id = optional(string)
      container_registry_use_managed_identity       = optional(bool)
      cors = optional(object({
        allowed_origins     = optional(list(string))
        support_credentials = optional(bool, false)
      }))
      default_documents              = optional(list(string))
      detailed_error_logging_enabled = optional(bool)
      document_root                  = optional(string)
      dotnet_framework_version       = optional(string)
      elastic_instance_minimum       = optional(number)
      elastic_web_app_scale_limit    = optional(number)
      experiments = optional(object({
        ramp_up_rules = optional(list(object({
          action_host_name             = optional(string)
          change_decision_callback_url = optional(string)
          change_interval_in_minutes   = optional(number)
          change_step                  = optional(number)
          max_reroute_percentage       = optional(number)
          min_reroute_percentage       = optional(number)
          name                         = optional(string)
          reroute_percentage           = optional(number)
        })), [])
      }))
      ftps_state = optional(string, "FtpsOnly")
      handler_mappings = optional(list(object({
        arguments        = optional(string)
        extension        = optional(string)
        script_processor = optional(string)
      })))
      health_check_path    = optional(string)
      http2_enabled        = optional(bool, false)
      http20_proxy_flag    = optional(number)
      http_logging_enabled = optional(bool)
      ip_restriction = optional(list(object({
        action                    = optional(string, "Allow")
        ip_address                = optional(string)
        name                      = optional(string)
        priority                  = optional(number, 65000)
        service_tag               = optional(string)
        virtual_network_subnet_id = optional(string)
        headers = optional(object({
          x_azure_fdid      = optional(list(string))
          x_fd_health_probe = optional(list(string))
          x_forwarded_for   = optional(list(string))
          x_forwarded_host  = optional(list(string))
        }))
      })), [])
      ip_restriction_default_action = optional(string, "Allow")
      java_container                = optional(string)
      java_container_version        = optional(string)
      java_version                  = optional(string)
      limits = optional(object({
        max_disk_size_in_mb = optional(number)
        max_memory_in_mb    = optional(number)
        max_percentage_cpu  = optional(number)
      }))
      linux_fx_version          = optional(string)
      load_balancing_mode       = optional(string, "LeastRequests")
      local_mysql_enabled       = optional(bool, false)
      logs_directory_size_limit = optional(number)
      managed_pipeline_mode     = optional(string, "Integrated")
      metadata = optional(list(object({
        name  = string
        value = string
      })))
      min_tls_cipher_suite             = optional(string)
      minimum_tls_version              = optional(string, "1.3")
      node_version                     = optional(string)
      php_version                      = optional(string)
      powershell_version               = optional(string)
      pre_warmed_instance_count        = optional(number)
      python_version                   = optional(string)
      remote_debugging_enabled         = optional(bool, false)
      remote_debugging_version         = optional(string)
      request_tracing_enabled          = optional(bool)
      request_tracing_expiration_time  = optional(string)
      runtime_scale_monitoring_enabled = optional(bool)
      scm_ip_restriction = optional(list(object({
        action                    = optional(string, "Allow")
        ip_address                = optional(string)
        name                      = optional(string)
        priority                  = optional(number, 65000)
        service_tag               = optional(string)
        virtual_network_subnet_id = optional(string)
        headers = optional(object({
          x_azure_fdid      = optional(list(string))
          x_fd_health_probe = optional(list(string))
          x_forwarded_for   = optional(list(string))
          x_forwarded_host  = optional(list(string))
        }))
      })), [])
      scm_ip_restriction_default_action      = optional(string, "Allow")
      scm_minimum_tls_version                = optional(string, "1.2")
      scm_type                               = optional(string, "None")
      scm_use_main_ip_restriction            = optional(bool, false)
      tracing_options                        = optional(string)
      use_32_bit_worker                      = optional(bool, false)
      vnet_private_ports_count               = optional(number)
      vnet_route_all_enabled                 = optional(bool, false)
      website_time_zone                      = optional(string)
      websockets_enabled                     = optional(bool, false)
      windows_fx_version                     = optional(string)
      worker_count                           = optional(number)
      application_insights_connection_string = optional(string)
      application_insights_key               = optional(string)
      application_stack = optional(object({
        docker = optional(object({
          docker_image_name   = optional(string)
          docker_registry_url = optional(string)
          docker_image_tag    = optional(string, "latest")
        }))
        dotnet = optional(object({
          dotnet_version              = optional(string)
          current_stack               = optional(string)
          use_custom_runtime          = optional(bool, false)
          use_dotnet_isolated_runtime = optional(bool, false)
        }))
        java = optional(object({
          java_version           = optional(string)
          java_container         = optional(string)
          java_container_version = optional(string)
        }))
        node = optional(object({
          node_version = optional(string)
        }))
        php = optional(object({
          php_version = optional(string)
        }))
        python = optional(object({
          python_version = optional(string)
        }))
        powershell = optional(object({
          powershell_version = optional(string)
        }))
      }))
      virtual_application = optional(list(object({
        physical_path   = optional(string, "site\\wwwroot")
        preload_enabled = optional(bool, false)
        virtual_path    = optional(string, "/")
        virtual_directory = optional(list(object({
          physical_path = optional(string)
          virtual_path  = optional(string)
        })), [])
      })), [])
    }), {})
    lock = optional(object({
      kind = string
      name = optional(string, null)
    }), null)
    private_endpoints = optional(map(object({
      name = optional(string, null)
      role_assignments = optional(map(object({
        name                                   = optional(string, null)
        role_definition_id_or_name             = string
        principal_id                           = string
        description                            = optional(string, null)
        skip_service_principal_aad_check       = optional(bool, false)
        condition                              = optional(string, null)
        condition_version                      = optional(string, null)
        delegated_managed_identity_resource_id = optional(string, null)
        principal_type                         = optional(string, null)
      })), {})
      lock = optional(object({
        kind  = string
        name  = optional(string, null)
        notes = optional(string, null)
      }), null)
      tags                                    = optional(map(string), null)
      subnet_resource_id                      = string
      subresource_name                        = optional(string, null)
      private_dns_zone_group_name             = optional(string, "default")
      private_dns_zone_resource_ids           = optional(set(string), [])
      application_security_group_associations = optional(map(string), {})
      private_service_connection_name         = optional(string, null)
      network_interface_name                  = optional(string, null)
      location                                = optional(string, null)
      resource_group_name                     = optional(string, null)
      ip_configurations = optional(map(object({
        name               = string
        private_ip_address = string
        member_name        = optional(string, null)
      })), {})
    })), {})
    role_assignments = optional(map(object({
      role_definition_id_or_name             = string
      principal_id                           = string
      description                            = optional(string, null)
      skip_service_principal_aad_check       = optional(bool, false)
      condition                              = optional(string, null)
      condition_version                      = optional(string, null)
      delegated_managed_identity_resource_id = optional(string, null)
      principal_type                         = optional(string, null)
    })), {})
    storage_shares_to_mount = optional(map(object({
      account_name = string
      mount_path   = string
      name         = string
      share_name   = string
      type         = optional(string, "AzureFiles")
    })), {})
    connection_strings = optional(map(object({
      name  = optional(string)
      type  = optional(string)
      value = optional(string)
    })), {})
    manage_connection_strings = optional(bool, true)
    zip_deploy_file           = optional(string)
    zip_deploy_wait_duration  = optional(string, "60s")
    custom_domains = optional(map(object({
      hostname        = string
      ssl_state       = optional(string)
      thumbprint      = optional(string)
      certificate_key = optional(string)
    })), {})
  }))
  default     = {}
  description = <<DESCRIPTION
A map of deployment slots to create for the App Service.

- `name` - (Optional) The name of the slot.
- `auto_generated_domain_name_label_scope` - (Optional) The scope of the auto-generated domain name label.
- `client_affinity_enabled` - (Optional) Should client affinity be enabled? Defaults to `false`.
- `client_affinity_partitioning_enabled` - (Optional) Should client affinity partitioning (CHIPS) be enabled?
- `client_affinity_proxy_enabled` - (Optional) Should client affinity proxy be enabled?
- `client_certificate_enabled` - (Optional) Should client certificates be enabled? Defaults to `false`.
- `client_certificate_exclusion_paths` - (Optional) Paths to exclude from client certificate authentication.
- `client_certificate_mode` - (Optional) The client certificate mode. Defaults to `Required`.
- `manage_connection_strings` - (Optional) Whether to manage the slot's connection strings. Defaults to `true`, even for an empty map. Set to `false` to leave them unmanaged and skip the slot config endpoint. Switching from `true` to `false` removes the update resource from Terraform state without deleting connection strings in Azure.
- `container_size` - (Optional) The size of the function container in MB.
- `dapr_config` - (Optional) Dapr configuration object.
- `dns_configuration` - (Optional) DNS configuration object.
- `enabled` - (Optional) Is the slot enabled? Defaults to `true`.
- `end_to_end_encryption_enabled` - (Optional) Should end-to-end encryption be enabled?
- `ftp_publish_basic_authentication_enabled` - (Optional) Should FTP basic authentication be enabled? Defaults to `false`.
- `hosting_environment_id` - (Optional) The resource ID of the App Service Environment.
- `host_names_disabled` - (Optional) Should public hostnames be disabled?
- `https_only` - (Optional) Should the slot only be accessible over HTTPS? Defaults to `true`.
- `hyper_v` - (Optional) Should the slot run in Hyper-V isolation?
- `ip_mode` - (Optional) The IP mode. Possible values: `IPv4`, `IPv4AndIPv6`, `IPv6`.
- `key_vault_reference_identity` - (Optional) The identity to use for Key Vault references.
- `managed_environment_id` - (Optional) The Azure Container Apps managed environment ID.
- `managed_identities` - (Optional) Controls the Managed Identity configuration on the deployment slot. Each slot has its own independent identity configuration.
  - `system_assigned` - (Optional) Specifies if the System Assigned Managed Identity should be enabled. Defaults to `false`.
  - `user_assigned_resource_ids` - (Optional) Specifies a set of User Assigned Managed Identity resource IDs to be assigned. Defaults to `[]`.
- `public_network_access_enabled` - (Optional) Should public network access be enabled? Defaults to `false`.
- `redundancy_mode` - (Optional) The site redundancy mode.
- `resource_config` - (Optional) Resource config for Container App environment hosted apps.
- `scm_site_also_stopped` - (Optional) Should the SCM site also be stopped?
- `server_farm_id` - (Optional) The server farm resource ID to use for the slot.
- `ssh_enabled` - (Optional) Should SSH be enabled?
- `storage_account_required` - (Optional) Should a storage account be required?
- `tags` - (Optional) Tags to apply to the slot.
- `virtual_network_subnet_id` - (Optional) The subnet ID for VNet integration.
- `vnet_route_all_traffic` - (Optional) Should all outbound traffic use VNet routing? When `true`, the four per-traffic-type options below are also sent as `true`. Defaults to `false`.
- `vnet_application_traffic_enabled` - (Optional) Should application traffic use VNet routing? Always `true` when `vnet_route_all_traffic` is `true`. Defaults to `false`.
- `vnet_backup_restore_enabled` - (Optional) Should backup/restore traffic use VNet routing? Always `true` when `vnet_route_all_traffic` is `true`. Defaults to `false`.
- `vnet_content_share_enabled` - (Optional) Should content share traffic use VNet routing? Always `true` when `vnet_route_all_traffic` is `true`. Defaults to `false`.
- `vnet_image_pull_enabled` - (Optional) Should image pull traffic use VNet routing? Always `true` when `vnet_route_all_traffic` is `true`. Defaults to `false`.
- `webdeploy_publish_basic_authentication_enabled` - (Optional) Should WebDeploy basic authentication be enabled? Defaults to `false`.
- `workload_profile_name` - (Optional) The workload profile name.
- `app_settings` - (Optional) App settings for the slot.
- `site_config` - (Optional) Site configuration for the slot.
  - `always_on` - (Optional) Should the slot always be on? Defaults to `true`.
  - `api_definition_url` - (Optional) The URL of the API definition.
  - `api_management_api_id` - (Optional) The ID of the API Management API.
  - `app_command_line` - (Optional) The App command line to launch.
  - `app_scale_limit` - (Optional) The number of workers this function app can scale out to.
  - `auto_swap_slot_name` - (Optional) The name of the slot to auto swap with.
  - `container_registry_managed_identity_client_id` - (Optional) The Client ID of the MSI for Azure Container Registry.
  - `container_registry_use_managed_identity` - (Optional) Should connections for Azure Container Registry use MSI.
  - `default_documents` - (Optional) Specifies a list of Default Documents.
  - `detailed_error_logging_enabled` - (Optional) Should detailed error logging be enabled?
  - `document_root` - (Optional) The document root path.
  - `elastic_instance_minimum` - (Optional) The number of minimum instances for Elastic Premium plans.
  - `elastic_web_app_scale_limit` - (Optional) The maximum number of workers for Elastic scale.
  - `ftps_state` - (Optional) State of FTP / FTPS service. Defaults to `FtpsOnly`.
  - `handler_mappings` - (Optional) A list of handler mappings (Windows IIS).
    - `arguments` - (Optional) The arguments to pass to the script processor.
    - `extension` - (Optional) The file extension to handle.
    - `script_processor` - (Optional) The path to the script processor executable.
  - `health_check_path` - (Optional) The path to be checked for health.
  - `http2_enabled` - (Optional) Enable HTTP2 protocol. Defaults to `false`.
  - `http_logging_enabled` - (Optional) Should HTTP logging be enabled?
  - `ip_restriction_default_action` - (Optional) Default action for IP restrictions. Defaults to `Allow`.
  - `limits` - (Optional) Resource limits.
    - `max_disk_size_in_mb` - (Optional) The maximum disk size in MB.
    - `max_memory_in_mb` - (Optional) The maximum memory in MB.
    - `max_percentage_cpu` - (Optional) The maximum CPU percentage.
  - `load_balancing_mode` - (Optional) The Site load balancing mode. Defaults to `LeastRequests`.
  - `logs_directory_size_limit` - (Optional) The HTTP log directory size limit in MB.
  - `managed_pipeline_mode` - (Optional) Managed pipeline mode. Defaults to `Integrated`.
  - `metadata` - (Optional) A list of name-value pairs for siteConfig metadata (e.g. `CURRENT_STACK`). Auto-computed from `application_stack` if not specified. User-supplied entries take precedence.
    - `name` - (Required) The metadata key.
    - `value` - (Required) The metadata value.
  - `min_tls_cipher_suite` - (Optional) The minimum TLS cipher suite.
  - `minimum_tls_version` - (Optional) The minimum TLS version. Defaults to `1.3`.
  - `pre_warmed_instance_count` - (Optional) The number of pre-warmed instances.
  - `remote_debugging_enabled` - (Optional) Should Remote Debugging be enabled? Defaults to `false`.
  - `remote_debugging_version` - (Optional) The Remote Debugging Version.
  - `request_tracing_enabled` - (Optional) Should request tracing be enabled?
  - `request_tracing_expiration_time` - (Optional) The expiration time for request tracing.
  - `runtime_scale_monitoring_enabled` - (Optional) Should runtime scale monitoring be enabled? Applies to Function Apps and Logic Apps.
  - `scm_ip_restriction_default_action` - (Optional) Default action for SCM IP restrictions. Defaults to `Allow`.
  - `scm_minimum_tls_version` - (Optional) SCM minimum TLS version. Defaults to `1.2`.
  - `scm_use_main_ip_restriction` - (Optional) Should SCM use the main IP restriction? Defaults to `false`.
  - `tracing_options` - (Optional) Azure tracing options.
  - `use_32_bit_worker` - (Optional) Use a 32-bit worker process. Defaults to `false`.
  - `vnet_private_ports_count` - (Optional) The number of private ports for VNet integration.
  - `vnet_route_all_enabled` - (Optional) Route all outbound traffic through VNet. Defaults to `false`.
  - `website_time_zone` - (Optional) The time zone for the website.
  - `websockets_enabled` - (Optional) Enable Web Sockets. Defaults to `false`.
  - `worker_count` - (Optional) The number of Workers.
  - `application_insights_connection_string` - (Optional) The connection string for Application Insights.
  - `application_insights_key` - (Optional) The instrumentation key for Application Insights.
  - `application_stack` - (Optional) Application stack configuration.
    - `docker` - (Optional) Docker configuration with `docker_image_name`, `docker_registry_url`, and `docker_image_tag`.
    - `dotnet` - (Optional) .NET configuration with `dotnet_version`, `current_stack`, `use_custom_runtime`, and `use_dotnet_isolated_runtime`.
    - `java` - (Optional) Java configuration with `java_version`, `java_container`, and `java_container_version`.
    - `node` - (Optional) Node.js configuration with `node_version`.
    - `php` - (Optional) PHP configuration with `php_version`.
    - `python` - (Optional) Python configuration with `python_version`.
    - `powershell` - (Optional) PowerShell configuration with `powershell_version`.
- `lock` - (Optional) The lock to apply to the slot.
  - `kind` - (Required) The type of lock. Possible values are `CanNotDelete` and `ReadOnly`.
  - `name` - (Optional) The name of the lock.
- `private_endpoints` - (Optional) Private endpoints for the slot.
  - `name` - (Optional) The name of the private endpoint.
  - `role_assignments` - (Optional) A map of role assignments for the private endpoint.
    - `name` - (Optional) The role assignment UUID. If omitted, a random UUID is generated.
    - `role_definition_id_or_name` - (Required) The ID or name of the role definition.
    - `principal_id` - (Required) The ID of the principal.
    - `description` - (Optional) The description of the role assignment.
    - `skip_service_principal_aad_check` - (Optional) Skip the AAD check. Defaults to `false`.
    - `condition` - (Optional) The condition for the role assignment.
    - `condition_version` - (Optional) The condition version.
    - `delegated_managed_identity_resource_id` - (Optional) The delegated managed identity resource ID.
    - `principal_type` - (Optional) The type of the principal.
  - `lock` - (Optional) The lock for the private endpoint.
    - `kind` - (Required) The type of lock.
    - `name` - (Optional) The name of the lock.
    - `notes` - (Optional) Notes stored on the endpoint lock.
  - `tags` - (Optional) Tags for the private endpoint.
  - `subnet_resource_id` - (Required) The resource ID of the subnet.
  - `subresource_name` - (Optional) The private link group ID. Defaults to `sites-<slot-name>`.
  - `private_dns_zone_group_name` - (Optional) The private DNS zone group name. Defaults to `default`.
  - `private_dns_zone_resource_ids` - (Optional) A set of private DNS zone resource IDs.
  - `application_security_group_associations` - (Optional) A map of application security group associations.
  - `private_service_connection_name` - (Optional) The private service connection name.
  - `network_interface_name` - (Optional) The network interface name.
  - `location` - (Optional) The Azure location.
  - `resource_group_name` - (Optional) The resource group to deploy the private endpoint into. Accepts either a bare resource group name or a full resource group ID (`/subscriptions/{sub}/resourceGroups/{rg}`). Defaults to the resource group of the app.
  - `ip_configurations` - (Optional) A map of IP configurations.
    - `name` - (Required) The name of the IP configuration.
    - `private_ip_address` - (Required) The private IP address.
    - `member_name` - (Optional) The IP configuration member name. Defaults to `sites-<slot-name>`.
- `role_assignments` - (Optional) Role assignments for the slot.
  - `role_definition_id_or_name` - (Required) The ID or name of the role definition.
  - `principal_id` - (Required) The ID of the principal.
  - `description` - (Optional) The description of the role assignment.
  - `skip_service_principal_aad_check` - (Optional) Skip the AAD check. Defaults to `false`.
  - `condition` - (Optional) The condition for the role assignment.
  - `condition_version` - (Optional) The condition version.
  - `delegated_managed_identity_resource_id` - (Optional) The delegated managed identity resource ID.
  - `principal_type` - (Optional) The type of the principal.
- `storage_shares_to_mount` - (Optional) A map of storage shares to mount to the deployment slot.
  - `account_name` - (Required) The name of the Storage Account.
  - `mount_path` - (Required) The path to mount the share at.
  - `name` - (Required) The name of the storage mount.
  - `share_name` - (Required) The name of the file share.
  - `type` - (Optional) The type of storage. Defaults to `AzureFiles`.
- `connection_strings` - (Optional) A map of connection strings for the slot. An empty map still updates the connection strings endpoint when `manage_connection_strings` is `true`.
  - `name` - (Optional) The name of the connection string.
  - `type` - (Optional) The type of the connection string.
  - `value` - (Optional) The value of the connection string.
- `zip_deploy_file` - (Optional) The path to the zip file to deploy to the slot.
- `zip_deploy_wait_duration` - (Optional) The duration to wait after the slot is configured before triggering zip deploy. Defaults to `60s`.
- `custom_domains` - (Optional) A map of custom domains to bind to this deployment slot. The same DNS prerequisites described on the top-level `custom_domains` variable apply.
  - `hostname` - (Required) The custom domain hostname to bind.
  - `ssl_state` - (Optional) The SSL state. Possible values are `IpBasedEnabled` and `SniEnabled`.
  - `thumbprint` - (Optional) The thumbprint of a certificate already uploaded to the App Service.
DESCRIPTION
  nullable    = false
}

variable "deployment_slots_inherit_lock" {
  type        = bool
  default     = true
  description = "Whether to inherit the lock from the parent resource for the deployment slots. Defaults to `true`."
}

variable "diagnostic_settings" {
  type = map(object({
    name = optional(string, null)
    logs = optional(set(object({
      category       = optional(string, null)
      category_group = optional(string, null)
      enabled        = optional(bool, true)
      retention_policy = optional(object({
        days    = optional(number, 0)
        enabled = optional(bool, false)
      }), {})
    })), [])
    metrics = optional(set(object({
      category = optional(string, null)
      enabled  = optional(bool, true)
      retention_policy = optional(object({
        days    = optional(number, 0)
        enabled = optional(bool, false)
      }), {})
    })), [])
    log_analytics_destination_type           = optional(string, "Dedicated")
    workspace_resource_id                    = optional(string, null)
    storage_account_resource_id              = optional(string, null)
    event_hub_authorization_rule_resource_id = optional(string, null)
    event_hub_name                           = optional(string, null)
    marketplace_partner_resource_id          = optional(string, null)
  }))
  default     = {}
  description = <<DESCRIPTION
  A map of diagnostic settings to create on the App Service Environment (ASE). The map key is deliberately arbitrary to avoid issues where map keys maybe unknown at plan time.

  - `name` - (Optional) The name of the diagnostic setting. One will be generated if not set, however this will not be unique if you want to create multiple diagnostic setting resources.
  - `logs` - (Optional) A set of log configuration blocks.
    - `category` - (Optional) The log category.
    - `category_group` - (Optional) The log category group.
    - `enabled` - (Optional) Is the log enabled? Defaults to `true`.
    - `retention_policy` - (Optional) A retention policy block.
      - `days` - (Optional) The number of days to retain. Defaults to `0`.
      - `enabled` - (Optional) Is the retention policy enabled? Defaults to `false`.
  - `metrics` - (Optional) A set of metric configuration blocks.
    - `category` - (Optional) The metric category.
    - `enabled` - (Optional) Is the metric enabled? Defaults to `true`.
    - `retention_policy` - (Optional) A retention policy block.
      - `days` - (Optional) The number of days to retain. Defaults to `0`.
      - `enabled` - (Optional) Is the retention policy enabled? Defaults to `false`.
  - `log_analytics_destination_type` - (Optional) The destination type for the diagnostic setting. Possible values are `Dedicated` and `AzureDiagnostics`. Defaults to `Dedicated`.
  - `workspace_resource_id` - (Optional) The resource ID of the log analytics workspace to send logs and metrics to.
  - `storage_account_resource_id` - (Optional) The resource ID of the storage account to send logs and metrics to.
  - `event_hub_authorization_rule_resource_id` - (Optional) The resource ID of the event hub authorization rule to send logs and metrics to.
  - `event_hub_name` - (Optional) The name of the event hub. If none is specified, the default event hub will be selected.
  - `marketplace_partner_resource_id` - (Optional) The full ARM resource ID of the Marketplace resource to which you would like to send Diagnostic Logs.
  DESCRIPTION
  nullable    = false

  validation {
    condition     = alltrue([for _, v in var.diagnostic_settings : contains(["Dedicated", "AzureDiagnostics"], v.log_analytics_destination_type)])
    error_message = "Log analytics destination type must be one of: 'Dedicated', 'AzureDiagnostics'."
  }
  validation {
    condition = alltrue(
      [
        for _, v in var.diagnostic_settings :
        v.workspace_resource_id != null || v.storage_account_resource_id != null || v.event_hub_authorization_rule_resource_id != null || v.marketplace_partner_resource_id != null
      ]
    )
    error_message = "At least one of `workspace_resource_id`, `storage_account_resource_id`, `marketplace_partner_resource_id`, or `event_hub_authorization_rule_resource_id`, must be set."
  }
}

variable "dns_configuration" {
  type = object({
    dns_alt_server            = optional(string)
    dns_max_cache_timeout     = optional(number)
    dns_retry_attempt_count   = optional(number)
    dns_retry_attempt_timeout = optional(number)
    dns_servers               = optional(list(string))
  })
  default     = null
  description = <<DESCRIPTION
(Optional) DNS configuration for the App Service.

- `dns_alt_server` - (Optional) Alternate DNS server to be used by the App Service.
- `dns_max_cache_timeout` - (Optional) Custom time for DNS to be cached in seconds.
- `dns_retry_attempt_count` - (Optional) Total number of retries for DNS lookup.
- `dns_retry_attempt_timeout` - (Optional) Timeout for a single DNS lookup in seconds.
- `dns_servers` - (Optional) List of custom DNS servers to be used by the App Service.
DESCRIPTION
}

variable "enable_telemetry" {
  type        = bool
  default     = true
  description = <<DESCRIPTION
This variable controls whether or not telemetry is enabled for the module.
For more information see <https://aka.ms/avm/telemetryinfo>.
If it is set to false, then no telemetry will be collected.
DESCRIPTION
  nullable    = false
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Is the App Service enabled? Defaults to `true`."
}

variable "end_to_end_encryption_enabled" {
  type        = bool
  default     = null
  description = "(Optional) Should end-to-end encryption be enabled between the App Service front ends and the workers?"
}

variable "fc1_runtime_name" {
  type        = string
  default     = null
  description = "The Runtime of the Flex Consumption Function App. Possible values are `node`, `dotnet-isolated`, `powershell`, `python`, `java`. Required when `function_app_uses_fc1` is `true`, otherwise ignored."

  validation {
    condition     = var.function_app_uses_fc1 != true || var.fc1_runtime_name != null
    error_message = "`fc1_runtime_name` is required when `function_app_uses_fc1` is `true`. Possible values are `node`, `dotnet-isolated`, `powershell`, `python` and `java`."
  }
  validation {
    condition     = var.fc1_runtime_name == null || contains(["node", "dotnet-isolated", "powershell", "python", "java"], lower(coalesce(var.fc1_runtime_name, "node")))
    error_message = "`fc1_runtime_name` must be one of `node`, `dotnet-isolated`, `powershell`, `python` or `java`."
  }
}

variable "fc1_runtime_version" {
  type        = string
  default     = null
  description = "The Runtime version of the Flex Consumption Function App. Required when `function_app_uses_fc1` is `true`, otherwise ignored."

  validation {
    condition     = var.function_app_uses_fc1 != true || var.fc1_runtime_version != null
    error_message = "`fc1_runtime_version` is required when `function_app_uses_fc1` is `true`. Set it to the language version your Flex Consumption Function App targets, for example `20` for `node`."
  }
}

variable "ftp_publish_basic_authentication_enabled" {
  type        = bool
  default     = false
  description = "Should basic authentication be enabled for FTP publish? Defaults to `false`."
}

variable "function_app_uses_fc1" {
  type        = bool
  default     = false
  description = <<DESCRIPTION
Should this Function App run on a Flex Consumption Plan? Defaults to `false`.

When `true`, these variables become required: `fc1_runtime_name`, `fc1_runtime_version`, `storage_authentication_type` and `storage_container_endpoint`. `storage_user_assigned_identity_id` is also required when `storage_authentication_type` is `UserAssignedIdentity`.
DESCRIPTION
  nullable    = false
}

variable "functions_extension_version" {
  type        = string
  default     = "~4"
  description = <<DESCRIPTION
The version of the Azure Functions runtime to use, set through the `FUNCTIONS_EXTENSION_VERSION` app setting. Defaults to `~4`.

Ignored when `function_app_uses_fc1` is `true`. Flex Consumption deprecates `FUNCTIONS_EXTENSION_VERSION` and the backend sets the value itself, so the module stops volunteering it. That governs what the module writes: an app that already carries the setting keeps its existing value, which Flex Consumption ignores regardless.

If you set both this variable and `FUNCTIONS_EXTENSION_VERSION` in `var.app_settings`, the `var.app_settings` entry wins, under any casing — Azure treats app setting names as case-insensitive. That is also how you pin the setting on a Flex Consumption app despite the gate above. (Function App)
DESCRIPTION
}

variable "host_names_disabled" {
  type        = bool
  default     = null
  description = "(Optional) Should the public hostnames of the app be disabled? When `true`, the app is only accessible via the API management process."
}

variable "hosting_environment_id" {
  type        = string
  default     = null
  description = "(Optional) The resource ID of the App Service Environment to host this App Service in."
}

variable "https_only" {
  type        = bool
  default     = true
  description = "Should the App Service only be accessible over HTTPS? Defaults to `true`."
}

variable "hyper_v" {
  type        = bool
  default     = null
  description = "(Optional) Should the App Service run in Hyper-V isolation?"
}

variable "ignore_body_changes" {
  type = object({
    authorization_locks                               = optional(list(string), [])
    authorization_role_assignments                    = optional(list(string), [])
    insights_diagnostic_settings                      = optional(list(string), [])
    network_private_endpoints                         = optional(list(string), [])
    network_private_endpoints_private_dns_zone_groups = optional(list(string), [])
    web_sites                                         = optional(list(string), [])

    certificate = optional(object({
      web_certificates = optional(list(string), [])
    }), {})
    config_appsettings = optional(object({
      web_sites_config       = optional(list(string), [])
      web_sites_slots_config = optional(list(string), [])
    }), {})
    config_authsettings = optional(object({
      web_sites_config = optional(list(string), [])
    }), {})
    config_authsettingsv2 = optional(object({
      web_sites_config = optional(list(string), [])
    }), {})
    config_azurestorageaccounts = optional(object({
      web_sites       = optional(list(string), [])
      web_sites_slots = optional(list(string), [])
    }), {})
    config_backup = optional(object({
      web_sites_config = optional(list(string), [])
    }), {})
    config_connectionstrings = optional(object({
      web_sites_config       = optional(list(string), [])
      web_sites_slots_config = optional(list(string), [])
    }), {})
    config_logs = optional(object({
      web_sites_config = optional(list(string), [])
    }), {})
    config_metadata = optional(object({
      web_sites_config       = optional(list(string), [])
      web_sites_slots_config = optional(list(string), [])
    }), {})
    config_slotconfignames = optional(object({
      web_sites_config = optional(list(string), [])
    }), {})
    extensions_zipdeploy = optional(object({
      web_sites       = optional(list(string), [])
      web_sites_slots = optional(list(string), [])
    }), {})
    hostname_binding = optional(object({
      web_sites_host_name_bindings       = optional(list(string), [])
      web_sites_slots_host_name_bindings = optional(list(string), [])
    }), {})
    publishing_credential_policy = optional(object({
      web_sites_basic_publishing_credentials_policies       = optional(list(string), [])
      web_sites_slots_basic_publishing_credentials_policies = optional(list(string), [])
    }), {})
    slot = optional(object({
      authorization_locks                               = optional(list(string), [])
      authorization_role_assignments                    = optional(list(string), [])
      network_private_endpoints                         = optional(list(string), [])
      network_private_endpoints_private_dns_zone_groups = optional(list(string), [])
      web_sites_slots                                   = optional(list(string), [])

      config_appsettings = optional(object({
        web_sites_config       = optional(list(string), [])
        web_sites_slots_config = optional(list(string), [])
      }), {})
      config_azurestorageaccounts = optional(object({
        web_sites       = optional(list(string), [])
        web_sites_slots = optional(list(string), [])
      }), {})
      config_connectionstrings = optional(object({
        web_sites_config       = optional(list(string), [])
        web_sites_slots_config = optional(list(string), [])
      }), {})
      config_metadata = optional(object({
        web_sites_config       = optional(list(string), [])
        web_sites_slots_config = optional(list(string), [])
      }), {})
      extensions_zipdeploy = optional(object({
        web_sites       = optional(list(string), [])
        web_sites_slots = optional(list(string), [])
      }), {})
      publishing_credential_policy = optional(object({
        web_sites_basic_publishing_credentials_policies       = optional(list(string), [])
        web_sites_slots_basic_publishing_credentials_policies = optional(list(string), [])
      }), {})
    }), {})
  })
  default     = {}
  description = <<DESCRIPTION
Body-relative paths whose changes are ignored, keyed by AzAPI resource type for resources this module declares, and by submodule name for resources its submodules declare. Paths use dot notation, and a change takes effect only after an apply. Configuration at an ignored path is not sent to Azure until the path is removed.

The AzAPI provider exposes `ignore_body_changes` on `azapi_resource` only, so the fields belonging to submodules that manage their resource through `azapi_update_resource` or `azapi_resource_action` exist for interface consistency. Setting a non-empty value on one of those fails the plan with an explicit error rather than being silently ignored.

- `authorization_locks` - Paths ignored on the management locks.
- `authorization_role_assignments` - Paths ignored on the role assignments.
- `insights_diagnostic_settings` - Paths ignored on the diagnostic settings.
- `network_private_endpoints` - Paths ignored on the private endpoints.
- `network_private_endpoints_private_dns_zone_groups` - Paths ignored on the private DNS zone groups.
- `web_sites` - Paths ignored on the App Service site.
- `certificate` - Paths passed to the certificate submodule.
- `config_appsettings` - Paths passed to the app settings submodule.
- `config_authsettings` - Paths passed to the v1 auth settings submodule.
- `config_authsettingsv2` - Paths passed to the v2 auth settings submodule.
- `config_azurestorageaccounts` - Paths passed to the storage account mounts submodule.
- `config_backup` - Paths passed to the backup submodule.
- `config_connectionstrings` - Paths passed to the connection strings submodule.
- `config_logs` - Paths passed to the logs submodule.
- `config_metadata` - Paths passed to the site metadata submodule.
- `config_slotconfignames` - Paths passed to the sticky settings submodule.
- `extensions_zipdeploy` - Paths passed to the zip deployment submodule.
- `hostname_binding` - Paths passed to the hostname binding submodules.
- `publishing_credential_policy` - Paths passed to the publishing credential policy submodules.
- `slot` - Paths passed to the deployment slot submodule.
DESCRIPTION
  nullable    = false
}

variable "instance_memory_in_mb" {
  type        = number
  default     = 2048
  description = "The amount of memory to allocate for Flex Consumption instances. Defaults to `2048`."

  validation {
    error_message = "The value must be one of: `512`, `2048`, or `4096`"
    condition     = contains([512, 2048, 4096], var.instance_memory_in_mb)
  }
}

variable "ip_mode" {
  type        = string
  default     = null
  description = "(Optional) Specifies the IP mode of the app. Possible values are `IPv4`, `IPv4AndIPv6`, and `IPv6`."

  validation {
    error_message = "The value must be one of: `IPv4`, `IPv4AndIPv6`, or `IPv6`."
    condition     = var.ip_mode == null || can(index(["IPv4", "IPv4AndIPv6", "IPv6"], var.ip_mode))
  }
}

variable "key_vault_reference_identity" {
  type        = string
  default     = null
  description = "The identity to use for Key Vault references."
}

variable "kind" {
  type        = string
  default     = "webapp"
  description = <<DESCRIPTION
The type of App Service to deploy. This maps to the ARM API `kind` property.
Possible values are `functionapp`, `webapp` and `logicapp`. Defaults to `webapp`.
DESCRIPTION
  nullable    = false

  validation {
    error_message = "The value must be one of: `functionapp`, `webapp` or `logicapp`"
    condition     = contains(["functionapp", "webapp", "logicapp"], var.kind)
  }
}

variable "lock" {
  type = object({
    kind = string
    name = optional(string, null)
  })
  default     = null
  description = <<DESCRIPTION
The lock level to apply.

- `kind` - (Required) The type of lock. Possible values are `CanNotDelete` and `ReadOnly`.
- `name` - (Optional) The name of the lock.
DESCRIPTION

  validation {
    condition     = var.lock != null ? contains(["CanNotDelete", "ReadOnly"], var.lock.kind) : true
    error_message = "The lock level must be one of: `CanNotDelete`, or `ReadOnly`."
  }
}

variable "logic_app_node_version" {
  type        = string
  default     = "~22"
  description = <<DESCRIPTION
The Node.js version that the Logic App runtime uses on Windows, set through the `WEBSITE_NODE_DEFAULT_VERSION` app setting. Defaults to `~22`. Use a tilde so that Azure selects the latest available minor version within that major version.

If you set both this variable and `WEBSITE_NODE_DEFAULT_VERSION` in `var.app_settings`, the `var.app_settings` entry wins, under any casing — Azure treats app setting names as case-insensitive. Setting this variable to `null` also drops the key from the module's Logic App defaults. (Logic App)
DESCRIPTION

  validation {
    condition     = var.logic_app_node_version == null ? true : can(regex("^~?\\d+(\\.\\d+){0,2}$", var.logic_app_node_version))
    error_message = "The `logic_app_node_version` must be a Node.js version such as `~22` or `22.11.0`."
  }
}

variable "logic_app_runtime_version" {
  type        = string
  default     = "~4"
  description = "The runtime version for the Logic App. Defaults to `~4`."
}

variable "logs" {
  type = map(object({
    application_logs = optional(map(object({
      azure_blob_storage = optional(object({
        level             = optional(string, "Off")
        retention_in_days = optional(number, 0)
        sas_url           = string
      }))
      file_system = optional(object({
        level = optional(string, "Off")
      }), {})
    })), {})
    detailed_error_messages = optional(bool, false)
    failed_requests_tracing = optional(bool, false)
    http_logs = optional(map(object({
      azure_blob_storage = optional(object({
        retention_in_days = optional(number, 0)
        sas_url           = string
      }))
      file_system = optional(object({
        retention_in_days = optional(number, 0)
        retention_in_mb   = number
      }))
    })), {})
  }))
  default     = {}
  description = <<DESCRIPTION
A map of logs configuration for the App Service.

- `application_logs` - (Optional) A map of application log settings.
  - `azure_blob_storage` - (Optional) Azure Blob Storage configuration for application logs.
    - `level` - (Optional) The log level. Defaults to `Off`.
    - `retention_in_days` - (Optional) The retention period in days. Defaults to `0`.
    - `sas_url` - (Required) The SAS URL to the Azure Blob Storage container.
  - `file_system` - (Optional) File system configuration for application logs.
    - `level` - (Optional) The file system log level. Defaults to `Off`.
- `detailed_error_messages` - (Optional) Should detailed error messages be enabled? Defaults to `false`.
- `failed_requests_tracing` - (Optional) Should failed request tracing be enabled? Defaults to `false`.
- `http_logs` - (Optional) A map of HTTP log settings.
  - `azure_blob_storage` - (Optional) Azure Blob Storage configuration for HTTP logs.
    - `retention_in_days` - (Optional) The retention period in days. Defaults to `0`.
    - `sas_url` - (Required) The SAS URL to the Azure Blob Storage container.
  - `file_system` - (Optional) File system configuration for HTTP logs.
    - `retention_in_days` - (Optional) The retention period in days. Defaults to `0`.
    - `retention_in_mb` - (Required) The maximum size in MB before being rotated.
DESCRIPTION
  nullable    = false
}

variable "manage_connection_strings" {
  type        = bool
  default     = true
  description = "Whether to manage the site's connection strings. Defaults to `true`, including when `connection_strings` is empty. Set to `false` to leave connection strings unmanaged and skip the config endpoint. Switching from `true` to `false` removes the update resource from Terraform state without deleting connection strings in Azure."
  nullable    = false
}

variable "managed_environment_id" {
  type        = string
  default     = null
  description = "(Optional) The Azure Resource Manager ID of the Azure Container Apps managed environment to host this App Service in."
}

variable "managed_identities" {
  type = object({
    system_assigned            = optional(bool, false)
    user_assigned_resource_ids = optional(set(string), [])
  })
  default     = {}
  description = <<DESCRIPTION
Managed identities to be created for the resource.

- `system_assigned` - (Optional) Should a system-assigned managed identity be created? Defaults to `false`.
- `user_assigned_resource_ids` - (Optional) A set of user-assigned managed identity resource IDs to assign. Defaults to `[]`.
DESCRIPTION
  nullable    = false

  # `storage_uses_managed_identity` names an identity the Functions host must
  # authenticate as, but on its own it does not create one. Without these guards a
  # consumer can emit `AzureWebJobsStorage__credential = managedidentity` for an
  # app that has no identity at all, which is the #367 startup failure reached by
  # a different route. The failure surfaces at runtime, so the plan has to catch
  # it.
  #
  # Supplying `AzureWebJobsStorage__clientId` through `var.app_settings` selects
  # an identity just as well as the input does. The case-insensitive extraction
  # in `locals.app_settings.tf` validates that path before allowing it to satisfy
  # the identity requirement.
  #
  # `AzureWebJobsStorage__credential` deliberately does not count. It says *how*
  # to authenticate, not *which* identity to authenticate as, so a caller who
  # supplies it has told us no more than `storage_uses_managed_identity` already
  # did. `__clientId` is the only key that names an identity.
  validation {
    condition     = !var.storage_uses_managed_identity || var.kind == "logicapp" || var.managed_identities.system_assigned || var.storage_user_assigned_identity_client_id != null || length(local.storage_user_assigned_identity_client_ids) == 1
    error_message = "`storage_uses_managed_identity` is `true` but the app has no identity to authenticate as. Set `managed_identities.system_assigned = true`, select a user-assigned identity with `storage_user_assigned_identity_client_id`, or supply `AzureWebJobsStorage__clientId` yourself through `app_settings`. With none of those, the Functions host is told to use a managed identity that does not exist and fails to start."
  }
  # `AzureWebJobsStorage__clientId` selects among the identities assigned to the
  # app. Client IDs and resource IDs are not comparable, so this can prove only
  # that at least one user-assigned identity is attached, not that the selected
  # client ID belongs to that identity.
  validation {
    condition     = (var.storage_user_assigned_identity_client_id == null && length(local.storage_user_assigned_identity_client_ids) == 0) || length(var.managed_identities.user_assigned_resource_ids) > 0
    error_message = "`storage_user_assigned_identity_client_id` and `app_settings.AzureWebJobsStorage__clientId` select a user-assigned identity, so at least one must be attached to the app in `managed_identities.user_assigned_resource_ids`. The module cannot compare a client ID with those ARM resource IDs; ensure the selected client ID belongs to an attached identity."
  }
  # Standard Logic Apps support only a user-assigned identity for host storage.
  validation {
    condition     = var.kind != "logicapp" || !var.storage_uses_managed_identity || var.storage_user_assigned_identity_id != null || length(var.managed_identities.user_assigned_resource_ids) == 1 || contains(local.app_settings_keys, "azurewebjobsstorage__managedidentityresourceid")
    error_message = "A Logic App with `storage_uses_managed_identity = true` needs a user-assigned identity for its host storage connection. Attach exactly one identity in `managed_identities.user_assigned_resource_ids`, select one with `storage_user_assigned_identity_id`, or supply `AzureWebJobsStorage__managedIdentityResourceId` through `app_settings`."
  }
  validation {
    condition     = var.kind != "logicapp" || !var.storage_uses_managed_identity || var.storage_user_assigned_identity_id == null || contains([for id in var.managed_identities.user_assigned_resource_ids : lower(id)], lower(coalesce(var.storage_user_assigned_identity_id, "-")))
    error_message = "`storage_user_assigned_identity_id` must be one of the identities in `managed_identities.user_assigned_resource_ids`. A Logic App can authenticate to host storage only as an identity that is attached to it."
  }
}

variable "maximum_instance_count" {
  type        = number
  default     = null
  description = "The number of workers this function app can scale out to."
}

variable "os_type" {
  type        = string
  default     = "Linux"
  description = "The operating system type. `Linux` sets `reserved = true` on the ARM resource. Defaults to `Linux`."
  nullable    = false

  validation {
    error_message = "The value must be one of: `Linux` or `Windows`"
    condition     = contains(["Linux", "Windows"], var.os_type)
  }
}

variable "private_endpoints" {
  type = map(object({
    name = optional(string, null)
    role_assignments = optional(map(object({
      name                                   = optional(string, null)
      role_definition_id_or_name             = string
      principal_id                           = string
      description                            = optional(string, null)
      skip_service_principal_aad_check       = optional(bool, false)
      condition                              = optional(string, null)
      condition_version                      = optional(string, null)
      delegated_managed_identity_resource_id = optional(string, null)
      principal_type                         = optional(string, null)
    })), {})
    lock = optional(object({
      kind  = string
      name  = optional(string, null)
      notes = optional(string, null)
    }), null)
    tags                                    = optional(map(string), null)
    subnet_resource_id                      = string
    subresource_name                        = optional(string, null)
    private_dns_zone_group_name             = optional(string, "default")
    private_dns_zone_resource_ids           = optional(set(string), [])
    application_security_group_associations = optional(map(string), {})
    private_service_connection_name         = optional(string, null)
    network_interface_name                  = optional(string, null)
    location                                = optional(string, null)
    resource_group_name                     = optional(string, null)
    ip_configurations = optional(map(object({
      name               = string
      private_ip_address = string
      member_name        = optional(string, null)
    })), {})
  }))
  default     = {}
  description = <<DESCRIPTION
A map of private endpoints to create on this resource. The map key is deliberately arbitrary to avoid issues where map keys maybe unknown at plan time.

- `name` - (Optional) The name of the private endpoint. One will be generated if not set.
- `role_assignments` - (Optional) A map of role assignments to create on the private endpoint.
  - `name` - (Optional) The role assignment UUID. If omitted, a random UUID is generated. Changing it replaces the assignment.
  - `role_definition_id_or_name` - (Required) The ID or name of the role definition.
  - `principal_id` - (Required) The ID of the principal.
  - `description` - (Optional) The description of the role assignment.
  - `skip_service_principal_aad_check` - (Optional) Skip the AAD check. Defaults to `false`.
  - `condition` - (Optional) The condition for the role assignment.
  - `condition_version` - (Optional) The condition version.
  - `delegated_managed_identity_resource_id` - (Optional) The delegated managed identity resource ID.
  - `principal_type` - (Optional) The type of the principal.
- `lock` - (Optional) The lock level to apply to the private endpoint.
  - `kind` - (Required) The type of lock. Possible values are `CanNotDelete` and `ReadOnly`.
  - `name` - (Optional) The name of the lock.
  - `notes` - (Optional) Notes stored on the endpoint lock.
- `tags` - (Optional) A mapping of tags to assign to the private endpoint.
- `subnet_resource_id` - The resource ID of the subnet to deploy the private endpoint in.
- `subresource_name` - (Optional) The private link group ID. Defaults to `sites`; slot endpoints default to `sites-<slot-name>`.
- `private_dns_zone_group_name` - (Optional) The name of the private DNS zone group.
- `private_dns_zone_resource_ids` - (Optional) A set of resource IDs of private DNS zones to associate.
- `application_security_group_associations` - (Optional) A map of resource IDs of application security groups.
- `private_service_connection_name` - (Optional) The name of the private service connection.
- `network_interface_name` - (Optional) The name of the network interface.
- `location` - (Optional) The Azure location. Defaults to the resource group location.
- `resource_group_name` - (Optional) The resource group to deploy the private endpoint into. Accepts either a bare resource group name or a full resource group ID (`/subscriptions/{sub}/resourceGroups/{rg}`). Defaults to the resource group of this resource.
- `ip_configurations` - (Optional) A map of IP configurations for the private endpoint.
  - `name` - (Required) The name of the IP configuration.
  - `private_ip_address` - (Required) The private IP address.
  - `member_name` - (Optional) The IP configuration member name. Defaults to `default` for the site and `sites-<slot-name>` for slots.
DESCRIPTION
  nullable    = false

  validation {
    condition = alltrue([
      for rg in [for _, pe in var.private_endpoints : pe.resource_group_name if pe.resource_group_name != null] :
      !startswith(rg, "/") || can(regex("^/subscriptions/[^/]+/resourceGroups/[^/]+$", rg))
    ])
    error_message = "Each `private_endpoints[*].resource_group_name` must be either a bare resource group name or a full resource group ID of the form `/subscriptions/{sub}/resourceGroups/{rg}`."
  }
  # Deliberately a second block rather than another clause on the one above. An
  # empty string passes that check (it does not start with "/", so the shape
  # test never runs) and then reads as a bare name, producing a `parent_id` of
  # `/subscriptions/{sub}/resourceGroups/` that only fails deep inside ARM.
  # Separate blocks let the error name the actual problem instead of restating
  # the general shape rule at someone who did not get the shape wrong.
  validation {
    condition = alltrue([
      for rg in [for _, pe in var.private_endpoints : pe.resource_group_name if pe.resource_group_name != null] :
      trimspace(rg) != ""
    ])
    error_message = "Each `private_endpoints[*].resource_group_name` must be non-empty when set. Omit it or set it to `null` to default to the resource group of this resource."
  }
}

variable "private_endpoints_inherit_lock" {
  type        = bool
  default     = true
  description = "Should the private endpoints inherit the lock from the parent resource? Defaults to `true`."
}

variable "private_endpoints_manage_dns_zone_group" {
  type        = bool
  default     = true
  description = "Whether to manage private DNS zone groups with this module. If set to false, you must manage private DNS zone groups externally. Defaults to `true`."
  nullable    = false
}

variable "public_network_access_enabled" {
  type        = bool
  default     = false
  description = "Should the App Service be accessible from the public network? Defaults to `false`."
}

variable "redundancy_mode" {
  type        = string
  default     = null
  description = "(Optional) The site redundancy mode. Possible values are `ActiveActive`, `Failover`, `GeoRedundant`, `Manual`, and `None`."

  validation {
    error_message = "The value must be one of: `ActiveActive`, `Failover`, `GeoRedundant`, `Manual`, or `None`."
    condition     = var.redundancy_mode == null || can(index(["ActiveActive", "Failover", "GeoRedundant", "Manual", "None"], var.redundancy_mode))
  }
}

variable "resource_config" {
  type = object({
    cpu    = optional(number)
    memory = optional(string)
  })
  default     = null
  description = <<DESCRIPTION
(Optional) Function app resource requirements for Container App environment hosted apps.

- `cpu` - (Optional) The required number of CPU cores.
- `memory` - (Optional) The required memory size (e.g. `1.0Gi`).
DESCRIPTION
}

variable "resource_types" {
  type = object({
    authorization_locks                               = optional(string, "Microsoft.Authorization/locks@2020-05-01")
    authorization_role_assignments                    = optional(string, "Microsoft.Authorization/roleAssignments@2022-04-01")
    insights_diagnostic_settings                      = optional(string, "Microsoft.Insights/diagnosticSettings@2021-05-01-preview")
    network_private_endpoints                         = optional(string, "Microsoft.Network/privateEndpoints@2024-05-01")
    network_private_endpoints_private_dns_zone_groups = optional(string, "Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01")
    web_sites                                         = optional(string, "Microsoft.Web/sites@2025-03-01")

    certificate = optional(object({
      web_certificates = optional(string)
    }), {})
    config_appsettings = optional(object({
      web_sites_config       = optional(string)
      web_sites_slots_config = optional(string)
    }), {})
    config_authsettings = optional(object({
      web_sites_config = optional(string)
    }), {})
    config_authsettingsv2 = optional(object({
      web_sites_config = optional(string)
    }), {})
    config_azurestorageaccounts = optional(object({
      web_sites       = optional(string)
      web_sites_slots = optional(string)
    }), {})
    config_backup = optional(object({
      web_sites_config = optional(string)
    }), {})
    config_connectionstrings = optional(object({
      web_sites_config       = optional(string)
      web_sites_slots_config = optional(string)
    }), {})
    config_logs = optional(object({
      web_sites_config = optional(string)
    }), {})
    config_metadata = optional(object({
      web_sites_config       = optional(string)
      web_sites_slots_config = optional(string)
    }), {})
    config_slotconfignames = optional(object({
      web_sites_config = optional(string)
    }), {})
    extensions_zipdeploy = optional(object({
      web_sites       = optional(string)
      web_sites_slots = optional(string)
    }), {})
    hostname_binding = optional(object({
      web_sites_host_name_bindings       = optional(string)
      web_sites_slots_host_name_bindings = optional(string)
    }), {})
    publishing_credential_policy = optional(object({
      web_sites_basic_publishing_credentials_policies       = optional(string)
      web_sites_slots_basic_publishing_credentials_policies = optional(string)
    }), {})
    slot = optional(object({
      authorization_locks                               = optional(string)
      authorization_role_assignments                    = optional(string)
      network_private_endpoints                         = optional(string)
      network_private_endpoints_private_dns_zone_groups = optional(string)
      web_sites_slots                                   = optional(string)

      config_appsettings = optional(object({
        web_sites_config       = optional(string)
        web_sites_slots_config = optional(string)
      }), {})
      config_azurestorageaccounts = optional(object({
        web_sites       = optional(string)
        web_sites_slots = optional(string)
      }), {})
      config_connectionstrings = optional(object({
        web_sites_config       = optional(string)
        web_sites_slots_config = optional(string)
      }), {})
      config_metadata = optional(object({
        web_sites_config       = optional(string)
        web_sites_slots_config = optional(string)
      }), {})
      extensions_zipdeploy = optional(object({
        web_sites       = optional(string)
        web_sites_slots = optional(string)
      }), {})
      publishing_credential_policy = optional(object({
        web_sites_basic_publishing_credentials_policies       = optional(string)
        web_sites_slots_basic_publishing_credentials_policies = optional(string)
      }), {})
    }), {})
  })
  default     = {}
  description = <<DESCRIPTION
AzAPI resource types and API versions, keyed by resource type for resources this module declares, and by submodule name for resources its submodules declare. Each submodule owns the API-version defaults for its own resources, so nested fields have no defaults here.

- `authorization_locks` - Resource type and API version for the management locks.
- `authorization_role_assignments` - Resource type and API version for the role assignments.
- `insights_diagnostic_settings` - Resource type and API version for the diagnostic settings.
- `network_private_endpoints` - Resource type and API version for the private endpoints.
- `network_private_endpoints_private_dns_zone_groups` - Resource type and API version for the private DNS zone groups.
- `web_sites` - Resource type and API version for the App Service site.
- `certificate` - Resource-type overrides passed to the certificate submodule.
- `config_appsettings` - Resource-type overrides passed to the app settings submodule.
- `config_authsettings` - Resource-type overrides passed to the v1 auth settings submodule.
- `config_authsettingsv2` - Resource-type overrides passed to the v2 auth settings submodule.
- `config_azurestorageaccounts` - Resource-type overrides passed to the storage account mounts submodule.
- `config_backup` - Resource-type overrides passed to the backup submodule.
- `config_connectionstrings` - Resource-type overrides passed to the connection strings submodule.
- `config_logs` - Resource-type overrides passed to the logs submodule.
- `config_metadata` - Resource-type overrides passed to the site metadata submodule.
- `config_slotconfignames` - Resource-type overrides passed to the sticky settings submodule.
- `extensions_zipdeploy` - Resource-type overrides passed to the zip deployment submodule.
- `hostname_binding` - Resource-type overrides passed to the hostname binding submodules.
- `publishing_credential_policy` - Resource-type overrides passed to the publishing credential policy submodules.
- `slot` - Resource-type overrides passed to the deployment slot submodule.
DESCRIPTION
  nullable    = false
}

variable "retry" {
  type = object({
    error_message_regex  = optional(list(string), ["Cannot modify this site because another operation is in progress"])
    interval_seconds     = optional(number, 10)
    max_interval_seconds = optional(number)
  })
  default     = {}
  description = <<DESCRIPTION
Retry configuration for the AzAPI resources declared by this module and its submodules. Defaults to retrying the conflict Azure returns while another operation on the site is in progress.

This variable is deliberately nullable: setting it to `null` is meaningful and distinct from the default. `null` disables retries entirely on every AzAPI resource this module and its submodules declare, whereas leaving it unset (or passing `{}`) applies the default retry-on-conflict behavior described below.

- `error_message_regex` - (Optional) A list of regular expressions matched against error messages. A match triggers a retry.
- `interval_seconds` - (Optional) The initial interval in seconds between retries.
- `max_interval_seconds` - (Optional) The maximum interval in seconds between retries.
DESCRIPTION
}

variable "role_assignments" {
  type = map(object({
    role_definition_id_or_name             = string
    principal_id                           = string
    description                            = optional(string, null)
    skip_service_principal_aad_check       = optional(bool, false)
    condition                              = optional(string, null)
    condition_version                      = optional(string, null)
    delegated_managed_identity_resource_id = optional(string, null)
    principal_type                         = optional(string, null)
  }))
  default     = {}
  description = <<DESCRIPTION
A map of role assignments to create on this resource. The map key is deliberately arbitrary to avoid issues where map keys maybe unknown at plan time.

- `role_definition_id_or_name` - The ID or name of the role definition to assign to the principal.
- `principal_id` - The ID of the principal to assign the role to.
- `description` - The description of the role assignment.
- `skip_service_principal_aad_check` - If set to true, skips the Azure Active Directory check for the service principal in the tenant.
- `condition` - The condition which will be used to scope the role assignment.
- `condition_version` - The version of the condition syntax. Valid values are `2.0`.
- `delegated_managed_identity_resource_id` - The delegated Azure Resource Id which contains a Managed Identity.
- `principal_type` - The type of the `principal_id`. Possible values are `User`, `Group` and `ServicePrincipal`.
DESCRIPTION
  nullable    = false
}

variable "scm_publish_basic_authentication_enabled" {
  type        = bool
  default     = true
  description = "Should basic authentication be enabled for SCM publish? Defaults to `true`."
}

variable "scm_site_also_stopped" {
  type        = bool
  default     = null
  description = "(Optional) Should the SCM site also be stopped when the app is stopped? Defaults to `false`."
}

variable "site_config" {
  type = object({
    always_on             = optional(bool, true)
    api_definition_url    = optional(string)
    api_management_api_id = optional(string)
    app_command_line      = optional(string)
    app_scale_limit       = optional(number)
    auto_heal_enabled     = optional(bool)
    auto_heal_rules = optional(object({
      actions = optional(object({
        action_type = string
        custom_action = optional(object({
          exe        = string
          parameters = optional(string)
        }))
        min_process_execution_time = optional(string, "00:00:00")
      }))
      triggers = optional(object({
        private_bytes_in_kb = optional(number)
        requests = optional(object({
          count         = number
          time_interval = string
        }))
        slow_requests = optional(object({
          count         = number
          time_interval = string
          time_taken    = string
          path          = optional(string)
        }))
        slow_requests_with_path = optional(list(object({
          count         = number
          time_interval = string
          time_taken    = string
          path          = optional(string)
        })), [])
        status_codes = optional(list(object({
          count         = number
          time_interval = string
          status        = number
          path          = optional(string)
          sub_status    = optional(number)
          win32_status  = optional(number)
        })), [])
        status_codes_range = optional(list(object({
          count         = number
          time_interval = string
          status_codes  = string
          path          = optional(string)
        })), [])
      }))
    }))
    auto_swap_slot_name                           = optional(string)
    container_registry_managed_identity_client_id = optional(string)
    container_registry_use_managed_identity       = optional(bool)
    default_documents                             = optional(list(string))
    detailed_error_logging_enabled                = optional(bool)
    document_root                                 = optional(string)
    dotnet_framework_version                      = optional(string)
    elastic_instance_minimum                      = optional(number)
    elastic_web_app_scale_limit                   = optional(number)
    experiments = optional(object({
      ramp_up_rules = optional(list(object({
        action_host_name             = optional(string)
        change_decision_callback_url = optional(string)
        change_interval_in_minutes   = optional(number)
        change_step                  = optional(number)
        max_reroute_percentage       = optional(number)
        min_reroute_percentage       = optional(number)
        name                         = optional(string)
        reroute_percentage           = optional(number)
      })), [])
    }))
    ftps_state = optional(string, "FtpsOnly")
    handler_mappings = optional(list(object({
      arguments        = optional(string)
      extension        = optional(string)
      script_processor = optional(string)
    })))
    health_check_path             = optional(string)
    http2_enabled                 = optional(bool, false)
    http20_proxy_flag             = optional(number)
    http_logging_enabled          = optional(bool)
    ip_restriction_default_action = optional(string, "Allow")
    java_container                = optional(string)
    java_container_version        = optional(string)
    java_version                  = optional(string)
    limits = optional(object({
      max_disk_size_in_mb = optional(number)
      max_memory_in_mb    = optional(number)
      max_percentage_cpu  = optional(number)
    }))
    linux_fx_version          = optional(string)
    load_balancing_mode       = optional(string, "LeastRequests")
    local_mysql_enabled       = optional(bool, false)
    logs_directory_size_limit = optional(number)
    managed_pipeline_mode     = optional(string, "Integrated")
    metadata = optional(list(object({
      name  = string
      value = string
    })))
    min_tls_cipher_suite                   = optional(string)
    minimum_tls_version                    = optional(string, "1.3")
    node_version                           = optional(string)
    php_version                            = optional(string)
    powershell_version                     = optional(string)
    pre_warmed_instance_count              = optional(number)
    python_version                         = optional(string)
    remote_debugging_enabled               = optional(bool, false)
    remote_debugging_version               = optional(string)
    request_tracing_enabled                = optional(bool)
    request_tracing_expiration_time        = optional(string)
    runtime_scale_monitoring_enabled       = optional(bool)
    scm_ip_restriction_default_action      = optional(string, "Allow")
    scm_minimum_tls_version                = optional(string, "1.2")
    scm_type                               = optional(string, "None")
    scm_use_main_ip_restriction            = optional(bool, false)
    tracing_options                        = optional(string)
    use_32_bit_worker                      = optional(bool, false)
    vnet_private_ports_count               = optional(number)
    vnet_route_all_enabled                 = optional(bool, false)
    website_time_zone                      = optional(string)
    websockets_enabled                     = optional(bool, false)
    windows_fx_version                     = optional(string)
    worker_count                           = optional(number)
    application_insights_connection_string = optional(string)
    application_insights_key               = optional(string)
    cors = optional(object({
      allowed_origins     = optional(list(string))
      support_credentials = optional(bool, false)
    }))
    ip_restriction = optional(list(object({
      action                    = optional(string, "Allow")
      ip_address                = optional(string)
      name                      = optional(string)
      priority                  = optional(number, 65000)
      service_tag               = optional(string)
      virtual_network_subnet_id = optional(string)
      headers = optional(object({
        x_azure_fdid      = optional(list(string))
        x_fd_health_probe = optional(list(string))
        x_forwarded_for   = optional(list(string))
        x_forwarded_host  = optional(list(string))
      }))
    })), [])
    scm_ip_restriction = optional(list(object({
      action                    = optional(string, "Allow")
      ip_address                = optional(string)
      name                      = optional(string)
      priority                  = optional(number, 65000)
      service_tag               = optional(string)
      virtual_network_subnet_id = optional(string)
      headers = optional(object({
        x_azure_fdid      = optional(list(string))
        x_fd_health_probe = optional(list(string))
        x_forwarded_for   = optional(list(string))
        x_forwarded_host  = optional(list(string))
      }))
    })), [])
    application_stack = optional(object({
      docker = optional(object({
        docker_image_name   = optional(string)
        docker_registry_url = optional(string)
        docker_image_tag    = optional(string, "latest")
      }))
      dotnet = optional(object({
        dotnet_version              = optional(string)
        current_stack               = optional(string)
        use_custom_runtime          = optional(bool, false)
        use_dotnet_isolated_runtime = optional(bool, false)
      }))
      java = optional(object({
        java_version           = optional(string)
        java_container         = optional(string)
        java_container_version = optional(string)
      }))
      node = optional(object({
        node_version = optional(string)
      }))
      php = optional(object({
        php_version = optional(string)
      }))
      python = optional(object({
        python_version = optional(string)
      }))
      powershell = optional(object({
        powershell_version = optional(string)
      }))
    }))
    virtual_application = optional(list(object({
      physical_path   = optional(string, "site\\wwwroot")
      preload_enabled = optional(bool, false)
      virtual_path    = optional(string, "/")
      virtual_directory = optional(list(object({
        physical_path = optional(string)
        virtual_path  = optional(string)
      })), [])
    })), [])
  })
  default     = {}
  description = <<DESCRIPTION
An object that configures the App Service's site configuration. These map to the ARM API `siteConfig` properties.

> [!NOTE]
> When `function_app_uses_fc1` is `true`, Flex Consumption (FC1) sites reject several `siteConfig` properties with ARM error `51021`, so the module omits them: `always_on`, `application_stack` (and the `linux_fx_version`, `windows_fx_version`, `dotnet_framework_version`, `php_version`, `python_version`, `node_version`, `java_version`, `java_container`, `java_container_version`, and `powershell_version` values it derives), `app_scale_limit`, `ftps_state`, `pre_warmed_instance_count`, `runtime_scale_monitoring_enabled`, and `use_32_bit_worker`. Set the runtime with `fc1_runtime_name` and `fc1_runtime_version`, and the scaling limits with `maximum_instance_count`, `instance_memory_in_mb`, and `always_ready` instead.

- `always_on` - (Optional) If this App is Always On enabled. Defaults to `true`.
- `api_definition_url` - (Optional) The URL of the API definition.
- `api_management_api_id` - (Optional) The ID of the API Management API.
- `app_command_line` - (Optional) The App command line to launch.
- `app_scale_limit` - (Optional) The number of workers this function app can scale out to.
- `auto_heal_enabled` - (Optional) Should Auto Heal be enabled? Maps to `autoHealEnabled` in the API.
- `auto_heal_rules` - (Optional) Configures the Auto Heal rules for the App Service. Maps to `autoHealRules` in the API.
  - `actions` - (Optional) The action to take when the trigger is activated.
    - `action_type` - (Required) The type of action. Possible values are `Recycle`, `LogEvent`, and `CustomAction`.
    - `custom_action` - (Optional) A custom action block.
      - `exe` - (Required) The executable to run.
      - `parameters` - (Optional) The parameters to pass to the executable.
    - `min_process_execution_time` - (Optional) The minimum process execution time. Defaults to `00:00:00`.
  - `triggers` - (Optional) The trigger conditions for auto heal.
    - `private_bytes_in_kb` - (Optional) The amount of private memory in KB that triggers the action.
    - `requests` - (Optional) The request count trigger.
      - `count` - (Required) The number of requests within the interval.
      - `time_interval` - (Required) The time interval.
    - `slow_requests` - (Optional) The slow request trigger.
      - `count` - (Required) The number of slow requests within the interval.
      - `time_interval` - (Required) The time interval.
      - `time_taken` - (Required) The threshold for time taken.
      - `path` - (Optional) The request path to match.
    - `slow_requests_with_path` - (Optional) A list of slow request triggers with path matching.
      - `count` - (Required) The number of slow requests within the interval.
      - `time_interval` - (Required) The time interval.
      - `time_taken` - (Required) The threshold for time taken.
      - `path` - (Optional) The request path to match.
    - `status_codes` - (Optional) A list of status code-based triggers.
      - `count` - (Required) The number of occurrences within the interval.
      - `time_interval` - (Required) The time interval.
      - `status` - (Required) The status code.
      - `path` - (Optional) The request path to match.
      - `sub_status` - (Optional) The sub-status code.
      - `win32_status` - (Optional) The Win32 status code.
    - `status_codes_range` - (Optional) A list of status code range-based triggers.
      - `count` - (Required) The number of occurrences within the interval.
      - `time_interval` - (Required) The time interval.
      - `status_codes` - (Required) The status code range (e.g. `500-599`).
      - `path` - (Optional) The request path to match.
- `auto_swap_slot_name` - (Optional) The name of the slot to auto swap with.
- `container_registry_managed_identity_client_id` - (Optional) The Client ID of the MSI for Azure Container Registry.
- `container_registry_use_managed_identity` - (Optional) Should connections for Azure Container Registry use MSI.
- `default_documents` - (Optional) Specifies a list of Default Documents.
- `detailed_error_logging_enabled` - (Optional) Should detailed error logging be enabled?
- `document_root` - (Optional) The document root path.
- `dotnet_framework_version` - (Optional) The .NET Framework version. Takes precedence over `application_stack.dotnet.dotnet_version`.
- `elastic_instance_minimum` - (Optional) The number of minimum instances for Elastic Premium plans.
- `elastic_web_app_scale_limit` - (Optional) The maximum number of workers for Elastic scale.
- `experiments` - (Optional) Traffic routing experiments configuration.
  - `ramp_up_rules` - (Optional) A list of ramp-up rules for traffic routing.
    - `action_host_name` - (Optional) The hostname of the slot to route traffic to.
    - `change_decision_callback_url` - (Optional) URL to a custom decision algorithm.
    - `change_interval_in_minutes` - (Optional) Interval in minutes at which to re-evaluate routing percentage.
    - `change_step` - (Optional) The percentage to change the routing by at each interval.
    - `max_reroute_percentage` - (Optional) The maximum percentage of traffic to reroute.
    - `min_reroute_percentage` - (Optional) The minimum percentage of traffic to reroute.
    - `name` - (Optional) The name of the ramp-up rule (typically the slot name).
    - `reroute_percentage` - (Optional) The current percentage of traffic to reroute.
- `ftps_state` - (Optional) State of FTP / FTPS service. Possible values: `AllAllowed`, `FtpsOnly`, `Disabled`. Defaults to `FtpsOnly`.
- `handler_mappings` - (Optional) A list of handler mappings (Windows IIS).
  - `arguments` - (Optional) The arguments to pass to the script processor.
  - `extension` - (Optional) The file extension to handle.
  - `script_processor` - (Optional) The path to the script processor executable.
- `health_check_path` - (Optional) The path to be checked for health.
- `http2_enabled` - (Optional) Enable HTTP2 protocol. Defaults to `false`.
- `http20_proxy_flag` - (Optional) HTTP/2 proxy flag. `0` = disabled, `1` = pass through HTTP/2, `2` = gRPC only.
- `http_logging_enabled` - (Optional) Should HTTP logging be enabled?
- `ip_restriction_default_action` - (Optional) Default action for IP restrictions. Defaults to `Allow`.
- `limits` - (Optional) Resource limits for the App Service.
  - `max_disk_size_in_mb` - (Optional) The maximum disk size in MB.
  - `max_memory_in_mb` - (Optional) The maximum memory in MB.
  - `max_percentage_cpu` - (Optional) The maximum CPU percentage.
- `java_container` - (Optional) The Java container type (e.g. `TOMCAT`, `JETTY`). Direct alternative to `application_stack.java.java_container`.
- `java_container_version` - (Optional) The Java container version. Direct alternative to `application_stack.java.java_container_version`.
- `java_version` - (Optional) The Java version. Direct alternative to `application_stack.java.java_version`.
- `linux_fx_version` - (Optional) The Linux App Framework and version for the App Service. Direct value takes precedence over `application_stack` derived value.
- `load_balancing_mode` - (Optional) The Site load balancing mode. Defaults to `LeastRequests`.
- `local_mysql_enabled` - (Optional) Should Local MySQL be enabled? Defaults to `false`.
- `logs_directory_size_limit` - (Optional) The HTTP log directory size limit in MB.
- `managed_pipeline_mode` - (Optional) Managed pipeline mode. Defaults to `Integrated`.
- `metadata` - (Optional) A list of name-value pairs for siteConfig metadata (e.g. `CURRENT_STACK`). Auto-computed from `application_stack` if not specified. User-supplied entries take precedence.
  - `name` - (Required) The metadata key.
  - `value` - (Required) The metadata value.
- `min_tls_cipher_suite` - (Optional) The minimum TLS cipher suite. E.g. `TLS_AES_256_GCM_SHA384`.
- `minimum_tls_version` - (Optional) The minimum TLS version. Defaults to `1.3`.
- `node_version` - (Optional) The Node.js version. Direct alternative to `application_stack.node.node_version`.
- `php_version` - (Optional) The PHP version. Direct alternative to `application_stack.php.php_version`.
- `powershell_version` - (Optional) The PowerShell version. Direct alternative to `application_stack.powershell.powershell_version`.
- `pre_warmed_instance_count` - (Optional) The number of pre-warmed instances.
- `python_version` - (Optional) The Python version. Direct alternative to `application_stack.python.python_version`.
- `remote_debugging_enabled` - (Optional) Should Remote Debugging be enabled. Defaults to `false`.
- `remote_debugging_version` - (Optional) The Remote Debugging Version.
- `request_tracing_enabled` - (Optional) Should request tracing be enabled?
- `request_tracing_expiration_time` - (Optional) The expiration time for request tracing.
- `runtime_scale_monitoring_enabled` - (Optional) Should runtime scale monitoring be enabled? Applies to Function Apps and Logic Apps.
- `scm_ip_restriction_default_action` - (Optional) Default action for SCM IP restrictions. Defaults to `Allow`.
- `scm_minimum_tls_version` - (Optional) SCM minimum TLS version. Defaults to `1.2`.
- `scm_type` - (Optional) The SCM type. Defaults to `None`.
- `scm_use_main_ip_restriction` - (Optional) Should SCM use the main IP restriction.
- `tracing_options` - (Optional) Azure tracing options.
- `use_32_bit_worker` - (Optional) Use a 32-bit worker process. Defaults to `false`.
- `vnet_private_ports_count` - (Optional) The number of private ports assigned to the app for VNet integration.
- `vnet_route_all_enabled` - (Optional) Route all outbound traffic through VNet. Defaults to `false`.
- `website_time_zone` - (Optional) The time zone for the website (e.g. `Eastern Standard Time`).
- `websockets_enabled` - (Optional) Enable Web Sockets. Defaults to `false`.
- `windows_fx_version` - (Optional) The Windows App Framework and version for the App Service. Direct value takes precedence over `application_stack` derived value.
- `worker_count` - (Optional) The number of Workers.
- `application_insights_connection_string` - (Optional) The connection string for Application Insights.
- `application_insights_key` - (Optional) The instrumentation key for Application Insights.
- `cors` - (Optional) CORS configuration.
  - `allowed_origins` - (Optional) A list of allowed origins.
  - `support_credentials` - (Optional) Should credentials be supported? Defaults to `false`.
- `ip_restriction` - (Optional) A list of IP restriction rules.
  - `action` - (Optional) The action. Defaults to `Allow`.
  - `ip_address` - (Optional) The CIDR notation IP address.
  - `name` - (Optional) The name of the rule.
  - `priority` - (Optional) The priority. Defaults to `65000`.
  - `service_tag` - (Optional) The service tag.
  - `virtual_network_subnet_id` - (Optional) The subnet resource ID.
  - `headers` - (Optional) Header-based restrictions.
    - `x_azure_fdid` - (Optional) A list of Azure Front Door IDs.
    - `x_fd_health_probe` - (Optional) A list of health probe values.
    - `x_forwarded_for` - (Optional) A list of forwarded-for addresses.
    - `x_forwarded_host` - (Optional) A list of forwarded hosts.
- `scm_ip_restriction` - (Optional) A list of SCM IP restriction rules.
  - `action` - (Optional) The action. Defaults to `Allow`.
  - `ip_address` - (Optional) The CIDR notation IP address.
  - `name` - (Optional) The name of the rule.
  - `priority` - (Optional) The priority. Defaults to `65000`.
  - `service_tag` - (Optional) The service tag.
  - `virtual_network_subnet_id` - (Optional) The subnet resource ID.
  - `headers` - (Optional) Header-based restrictions.
    - `x_azure_fdid` - (Optional) A list of Azure Front Door IDs.
    - `x_fd_health_probe` - (Optional) A list of health probe values.
    - `x_forwarded_for` - (Optional) A list of forwarded-for addresses.
    - `x_forwarded_host` - (Optional) A list of forwarded hosts.
- `application_stack` - (Optional) Application stack configuration.
  - `docker` - (Optional) Docker configuration.
    - `docker_image_name` - (Optional) The Docker image name.
    - `docker_registry_url` - (Optional) The Docker registry URL.
    - `docker_image_tag` - (Optional) The Docker image tag. Defaults to `latest`.
  - `dotnet` - (Optional) .NET configuration.
    - `dotnet_version` - (Optional) The .NET version.
    - `current_stack` - (Optional) The current stack.
    - `use_custom_runtime` - (Optional) Use a custom runtime? Defaults to `false`.
    - `use_dotnet_isolated_runtime` - (Optional) Use the isolated worker runtime for Linux Function Apps? When `true`, the derived `linux_fx_version` is `DOTNET-ISOLATED|<dotnet_version>` instead of `DOTNETCORE|<dotnet_version>`. Defaults to `false`; explicit `linux_fx_version` takes precedence.
  - `java` - (Optional) Java configuration.
    - `java_version` - (Optional) The Java version.
    - `java_container` - (Optional) The Java container.
    - `java_container_version` - (Optional) The Java container version.
  - `node` - (Optional) Node.js configuration.
    - `node_version` - (Optional) The Node.js version.
  - `php` - (Optional) PHP configuration.
    - `php_version` - (Optional) The PHP version.
  - `python` - (Optional) Python configuration.
    - `python_version` - (Optional) The Python version.
  - `powershell` - (Optional) PowerShell configuration.
    - `powershell_version` - (Optional) The PowerShell version.
- `virtual_application` - (Optional) A list of virtual application configurations.
  - `physical_path` - (Optional) The physical path. Defaults to `site\\wwwroot`.
  - `preload_enabled` - (Optional) Should preloading be enabled? Defaults to `false`.
  - `virtual_path` - (Optional) The virtual path. Defaults to `/`.
  - `virtual_directory` - (Optional) A list of virtual directories.
    - `physical_path` - (Optional) The physical path.
    - `virtual_path` - (Optional) The virtual path.
DESCRIPTION
  nullable    = false
}

variable "slot_sensitive_app_settings" {
  type        = map(map(string))
  default     = {}
  description = "A map of sensitive app settings to apply to the deployment slot(s). The key MUST be the same key as the slot key."
  nullable    = false
  sensitive   = true
}

variable "slots_storage_shares_to_mount_sensitive_values" {
  type        = map(string)
  default     = {}
  description = <<DESCRIPTION
A map of sensitive values (Storage Access Key) for the Storage Account SMB file shares to mount to the deployment slots.
The key is the supplied input to `var.deployment_slots.<slot_key>.storage_shares_to_mount`.
The value is the secret value (storage access key).
DESCRIPTION
  nullable    = false
  sensitive   = true
}

variable "ssh_enabled" {
  type        = bool
  default     = null
  description = "(Optional) Should SSH be enabled for the App Service?"
}

variable "sticky_settings" {
  type = map(object({
    app_setting_names       = optional(list(string))
    connection_string_names = optional(list(string))
  }))
  default     = {}
  description = <<DESCRIPTION
A map of sticky settings to assign to the App Service.

- `app_setting_names` - (Optional) A list of app setting names that should be sticky to the slot.
- `connection_string_names` - (Optional) A list of connection string names that should be sticky to the slot.
DESCRIPTION
  nullable    = false
}

variable "storage_account_access_key" {
  type        = string
  default     = null
  description = "The access key of the Storage Account for the Function App. Required when `kind` is `logicapp`, unless `storage_uses_managed_identity` is `true` and `storage_account_share_name` is not set."
  sensitive   = true

  validation {
    condition     = var.kind != "logicapp" || var.storage_account_access_key != null || (var.storage_uses_managed_identity && var.storage_account_share_name == null)
    error_message = "`storage_account_access_key` is required when `kind` is `logicapp`. The Logic App uses it for the `AzureWebJobsStorage` connection string, unless `storage_uses_managed_identity` is `true`, and for the content share connection string when `storage_account_share_name` is set."
  }
}

variable "storage_account_name" {
  type        = string
  default     = null
  description = "The name of the Storage Account for the Function App. Required when `kind` is `logicapp`, and when `storage_uses_managed_identity` is `true`."

  validation {
    condition     = var.kind != "logicapp" || var.storage_account_name != null
    error_message = "`storage_account_name` is required when `kind` is `logicapp`, because the Logic App runtime uses it for its host storage connection."
  }
  validation {
    condition     = var.storage_uses_managed_identity != true || var.storage_account_name != null
    error_message = "`storage_account_name` is required when `storage_uses_managed_identity` is `true`, because it is used to set the `AzureWebJobsStorage__accountName` app setting."
  }
}

variable "storage_account_required" {
  type        = bool
  default     = null
  description = "(Optional) Should a storage account be required for the Function App? When set, the storage account must be specified in the app settings."
}

variable "storage_account_share_name" {
  type        = string
  default     = null
  description = "The name of the storage account file share (Logic App)."
}

variable "storage_authentication_type" {
  type        = string
  default     = null
  description = <<DESCRIPTION
The authentication type Flex Consumption uses to read the deployment package from its blob container. Possible values are `StorageAccountConnectionString`, `SystemAssignedIdentity`, and `UserAssignedIdentity`. Required when `function_app_uses_fc1` is `true`, otherwise ignored.

This is the deployment connection, `functionAppConfig.deployment.storage.authentication`, not the Functions host's own `AzureWebJobsStorage` connection. The host connection is separate and is configured with `storage_uses_managed_identity`; setting this one does not configure it.
DESCRIPTION

  validation {
    condition     = var.function_app_uses_fc1 != true || var.storage_authentication_type != null
    error_message = "`storage_authentication_type` is required when `function_app_uses_fc1` is `true`. Possible values are `StorageAccountConnectionString`, `SystemAssignedIdentity` and `UserAssignedIdentity`."
  }
  validation {
    condition     = var.storage_authentication_type == null || contains(["storageaccountconnectionstring", "systemassignedidentity", "userassignedidentity"], lower(coalesce(var.storage_authentication_type, "systemassignedidentity")))
    error_message = "`storage_authentication_type` must be one of `StorageAccountConnectionString`, `SystemAssignedIdentity` or `UserAssignedIdentity`."
  }
}

variable "storage_container_endpoint" {
  type        = string
  default     = null
  description = "The backend storage container endpoint for Flex Consumption Function Apps. Required when `function_app_uses_fc1` is `true`, otherwise ignored."

  validation {
    condition     = var.function_app_uses_fc1 != true || var.storage_container_endpoint != null
    error_message = "`storage_container_endpoint` is required when `function_app_uses_fc1` is `true`. Set it to the blob container that holds the deployment package."
  }
}

variable "storage_container_type" {
  type        = string
  default     = "blobContainer"
  description = "The storage container type used by Flex Consumption Function Apps. The only supported value today is `blobContainer`, which is the default. Ignored unless `function_app_uses_fc1` is `true`."
  nullable    = false

  validation {
    condition     = lower(var.storage_container_type) == "blobcontainer"
    error_message = "`storage_container_type` must be `blobContainer`, which is the only container type Flex Consumption currently supports."
  }
}

variable "storage_shares_to_mount" {
  type = map(object({
    access_key   = string
    account_name = string
    mount_path   = string
    name         = string
    share_name   = string
    type         = optional(string, "AzureFiles")
  }))
  default     = {}
  description = <<DESCRIPTION
A map of Storage Account file shares to mount to the App Service.

- `access_key` - (Required) The access key for the Storage Account.
- `account_name` - (Required) The name of the Storage Account.
- `mount_path` - (Required) The path to mount the share at within the App Service.
- `name` - (Required) The name of the storage mount.
- `share_name` - (Required) The name of the file share.
- `type` - (Optional) The type of storage. Defaults to `AzureFiles`.
DESCRIPTION
  nullable    = false
}

variable "storage_user_assigned_identity_client_id" {
  type        = string
  default     = null
  description = <<DESCRIPTION
(Optional) The client ID of the User Assigned Managed Identity the Functions host authenticates as when reaching the default storage account. Sets the `AzureWebJobsStorage__clientId` app setting.

Set this alongside `storage_uses_managed_identity`. Leave it `null` to use the app's system-assigned identity, for which the setting does not apply.

This is a *client* ID, not a resource ID. `storage_user_assigned_identity_id` holds the resource ID Flex Consumption uses for `storage_authentication_type`; the two are not interchangeable.

Logic Apps do not use this value. They select the identity by resource ID through `storage_user_assigned_identity_id`.

The module verifies that at least one user-assigned identity is attached when this value is set, but it cannot compare the client ID with the attached ARM resource IDs. Ensure this client ID belongs to one of those identities.
DESCRIPTION

  validation {
    condition     = var.storage_user_assigned_identity_client_id == null || var.storage_uses_managed_identity
    error_message = "`storage_user_assigned_identity_client_id` requires `storage_uses_managed_identity` to be `true`, because it only has meaning as part of an identity-based `AzureWebJobsStorage` connection."
  }
  # An empty string is not "unset": it satisfies every `!= null` check above and
  # then reaches Azure as `AzureWebJobsStorage__clientId = ""`, a selector that
  # names no identity. #346 was the same shape — an empty `resource_group_name`
  # passed validation and built a malformed ID — and `trimspace` was the fix
  # there too. Callers who mean "use the system-assigned identity" pass `null`.
  validation {
    condition     = var.storage_user_assigned_identity_client_id == null || trimspace(var.storage_user_assigned_identity_client_id) != ""
    error_message = "`storage_user_assigned_identity_client_id` must be a client ID or `null`, not an empty string. An empty value is emitted as `AzureWebJobsStorage__clientId = \"\"`, which selects no identity and leaves the Functions host unable to authenticate to storage."
  }
  validation {
    condition     = var.storage_user_assigned_identity_client_id == null || (var.storage_user_assigned_identity_client_id == trimspace(var.storage_user_assigned_identity_client_id) && can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.storage_user_assigned_identity_client_id)))
    error_message = "`storage_user_assigned_identity_client_id` must be a valid client ID UUID or `null`."
  }
}

variable "storage_user_assigned_identity_id" {
  type        = string
  default     = null
  description = <<DESCRIPTION
The ID of the User Assigned Managed Identity for storage. Required when `function_app_uses_fc1` is `true` and `storage_authentication_type` is `UserAssignedIdentity`.

When `kind` is `logicapp` and `storage_uses_managed_identity` is `true`, this selects the identity for the `AzureWebJobsStorage__managedIdentityResourceId` app setting. It must be one of `managed_identities.user_assigned_resource_ids`. Leave it `null` to use the only attached user-assigned identity.
DESCRIPTION

  validation {
    condition     = var.function_app_uses_fc1 != true || lower(coalesce(var.storage_authentication_type, "systemassignedidentity")) != "userassignedidentity" || var.storage_user_assigned_identity_id != null
    error_message = "`storage_user_assigned_identity_id` is required when `function_app_uses_fc1` is `true` and `storage_authentication_type` is `UserAssignedIdentity`. Set it to the resource ID of the identity that can read the deployment container."
  }
}

variable "storage_uses_managed_identity" {
  type        = bool
  default     = false
  description = <<DESCRIPTION
Should the Function App's or Logic App's `AzureWebJobsStorage` connection use a Managed Identity instead of a connection string? Defaults to `false`.

When `true`, the module emits the identity-based connection settings `AzureWebJobsStorage__accountName` and `AzureWebJobsStorage__credential`, plus `AzureWebJobsStorage__clientId` when `storage_user_assigned_identity_client_id` is set, and omits `AzureWebJobsStorage` entirely. Requires `storage_account_name`, and an identity to authenticate as: either `managed_identities.system_assigned`, a user-assigned identity selected with `storage_user_assigned_identity_client_id`, or `AzureWebJobsStorage__clientId` supplied through `app_settings`.

Omitting `AzureWebJobsStorage` does not delete it from an app that already has one. The module merges its settings over what Azure holds, so an existing app keeps its stale value and stays on the connection-string path. Delete the setting out of band before switching an existing app to identity-based auth. See #382.

Flex Consumption apps may need this *and* `storage_authentication_type`, because they are two different storage connections. This one configures `AzureWebJobsStorage`, the host's own connection for function keys, timer-trigger singletons and trigger metadata, which every plan requires and without which the app cannot start. `storage_authentication_type` configures `functionAppConfig.deployment.storage.authentication`, which is only how the platform reads the deployment package out of its blob container. Configuring the deployment connection does not configure the host connection.

The identity needs `Storage Blob Data Owner` on the host storage account, and `Storage Table Data Contributor` as well if you want the host to be able to write diagnostic events.

When `kind` is `logicapp`, the module follows the Standard Logic App procedure and uses a user-assigned identity. It omits `AzureWebJobsStorage` and emits:

- `AzureWebJobsStorage__managedIdentityResourceId` - the identity from `storage_user_assigned_identity_id`, or the only identity in `managed_identities.user_assigned_resource_ids`.
- `AzureWebJobsStorage__blobServiceUri`, `AzureWebJobsStorage__queueServiceUri` and `AzureWebJobsStorage__tableServiceUri` - derived from `storage_account_name` for the Azure public cloud. Set them in `app_settings` for other clouds or custom endpoints.
- `AzureWebJobsStorage__credential` - `managedIdentity`.

A value you set in `app_settings` for one of these keys replaces the module value. `storage_account_access_key` is then required only when `storage_account_share_name` is set, because the content share still uses a connection string. On the Workflow Service Plan you cannot disable shared key access on the storage account, and you must set `site_config.runtime_scale_monitoring_enabled = true`. The identity needs `Storage Account Contributor`, `Storage Blob Data Owner`, `Storage Queue Data Contributor` and `Storage Table Data Contributor` on the storage account. The module does not create these role assignments. See [Set up managed identity access to your storage account](https://learn.microsoft.com/azure/logic-apps/create-single-tenant-workflows-azure-portal#set-up-managed-identity-access-to-your-storage-account).

The note above about existing apps applies to Logic Apps too. Delete `AzureWebJobsStorage` out of band before you switch an existing Logic App to identity-based host storage.
DESCRIPTION
  nullable    = false
}

variable "tags" {
  type        = map(string)
  default     = null
  description = "The map of tags to be applied to the resource."
}

variable "timeouts" {
  type = object({
    create = optional(string)
    delete = optional(string)
    read   = optional(string)
    update = optional(string)
  })
  default     = null
  description = <<-EOT
 - `create` - (Defaults to 30 minutes) Used when creating the App Service.
 - `delete` - (Defaults to 30 minutes) Used when deleting the App Service.
 - `read` - (Defaults to 5 minutes) Used when retrieving the App Service.
 - `update` - (Defaults to 30 minutes) Used when updating the App Service.
EOT
}

variable "use_extension_bundle" {
  type        = bool
  default     = true
  description = "Should the extension bundle be used? (Logic App) Defaults to `true`."
}

variable "virtual_network_backup_restore_enabled" {
  type        = bool
  default     = false
  description = "Should backup and restore operations over the linked virtual network be enabled? Maps to `outboundVnetRouting.backupRestoreTraffic`. Always `true` when `vnet_route_all_traffic` is `true`. Defaults to `false`."
}

variable "virtual_network_subnet_id" {
  type        = string
  default     = null
  description = "The ID of the subnet to deploy the App Service in for regional VNet integration."
}

variable "vnet_application_traffic_enabled" {
  type        = bool
  default     = false
  description = "Should application traffic be routed over virtual network? Maps to `outboundVnetRouting.applicationTraffic`. Always `true` when `vnet_route_all_traffic` is `true`. Defaults to `false`."
}

variable "vnet_content_share_enabled" {
  type        = bool
  default     = false
  description = "Should the traffic for the content share be routed over virtual network? Maps to `outboundVnetRouting.contentShareTraffic`. Always `true` when `vnet_route_all_traffic` is `true`. Defaults to `false`."
}

variable "vnet_image_pull_enabled" {
  type        = bool
  default     = false
  description = "Should the traffic for image pull be routed over virtual network? Maps to `outboundVnetRouting.imagePullTraffic`. Always `true` when `vnet_route_all_traffic` is `true`. Defaults to `false`."
}

variable "vnet_route_all_traffic" {
  type        = bool
  default     = false
  description = "Should all outbound traffic be routed over virtual network? Maps to `outboundVnetRouting.allTraffic`. When `true`, Azure also enables every per-traffic-type routing option, so the module sends `applicationTraffic`, `backupRestoreTraffic`, `contentShareTraffic` and `imagePullTraffic` as `true` regardless of their own inputs. Defaults to `false`."
}

variable "workload_profile_name" {
  type        = string
  default     = null
  description = "(Optional) The workload profile name for apps hosted in a Container Apps environment."
}

variable "zip_deploy_file" {
  type        = string
  default     = null
  description = "The path to the zip file to deploy to the App Service."
}

variable "zip_deploy_wait_duration" {
  type        = string
  default     = "60s"
  description = "The duration to wait after applying app settings and connection strings before triggering zip deploy. This allows the SCM site to pick up settings like `SCM_DO_BUILD_DURING_DEPLOYMENT` before the deploy starts."
}
