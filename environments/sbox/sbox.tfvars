default_route_next_hop_ip = "10.11.72.36"
hub_vnet_name             = "hmcts-hub-nonprodi"
hub_resource_group_name   = "hmcts-hub-nonprodi"
hub_subscription_id       = "fb084706-583f-4c9a-bdab-949aac66ba5c"
mgmt_address_space        = ["10.247.2.0/24"]

mgmt_additional_kv_access_policies = {
  "71523201-c046-4371-bdd0-a1e1abcd05c5" = {
    secret_permissions = ["Get", "List"]
  }
}

#Event Hub settings
eventhub_ns_sku = "Premium"
services = {
  "evh-apl-ack-dev-uks-dlrm-01" = {
    partition_count   = 1
    message_retention = "1"
  }
  "evh-apl-dl-dev-uks-dlrm-01" = {
    partition_count   = 1
    message_retention = "1"
  }
  "evh-apl-pub-dev-uks-dlrm-01" = {
    partition_count   = 18
    message_retention = "1"
  }
  "evh-bl-ack-dev-uks-dlrm-01" = {
    partition_count   = 10
    message_retention = "1"
  }
  "evh-bl-dl-dev-uks-dlrm-01" = {
    partition_count   = 8
    message_retention = "1"
  }
  "evh-bl-pub-dev-uks-dlrm-01" = {
    partition_count   = 10
    message_retention = "1"
  }
  "evh-joh-dl-dev-uks-dlrm-01" = {
    partition_count   = 1
    message_retention = "1"
  }
  "evh-joh-pub-dev-uks-dlrm-01" = {
    partition_count   = 18
    message_retention = "1"
  }
  "evh-td-dl-dev-uks-dlrm-01" = {
    partition_count   = 1
    message_retention = "1"
  }
  "evh-td-pub-dev-uks-dlrm-01" = {
    partition_count   = 18
    message_retention = "1"
  }
}
eventhub_capacity    = 2
auto_inflate_enabled = false

eventhub_auth_rules = {
  "evh-apl-dl-dev-uks-dlrm-01"  = { name = "manager", listen = true, send = true, manage = true }
  "evh-bl-ack-dev-uks-dlrm-01"  = { name = "ariabailsack", listen = true, send = true, manage = true }
  "evh-bl-dl-dev-uks-dlrm-01"   = { name = "evh-bl-dl-dev-uks-dlrm-01", listen = true, send = true, manage = true }
  "evh-bl-pub-dev-uks-dlrm-01"  = { name = "aria-bails", listen = true, send = true, manage = true }
  "evh-joh-dl-dev-uks-dlrm-01"  = { name = "JOH-deadletterque", listen = true, send = false, manage = false }
  "evh-joh-pub-dev-uks-dlrm-01" = { name = "ADLSAccountKey", listen = true, send = true, manage = true }
  "evh-td-dl-dev-uks-dlrm-01"   = { name = "test-dl", listen = true, send = true, manage = true }
  "evh-td-pub-dev-uks-dlrm-01"  = { name = "test-nsa", listen = true, send = true, manage = true }
}

eventhub_consumer_groups = {
  "evh-apl-pub-dev-uks-dlrm-01" = { name = "preview_data_consumer_group" }
  "evh-joh-pub-dev-uks-dlrm-01" = { name = "preview_data_consumer_group" }
  "evh-td-pub-dev-uks-dlrm-01"  = { name = "preview_data_consumer_group" }
  "evh-apl-dl-dev-uks-dlrm-01"  = { name = "test" }
  "evh-td-dl-dev-uks-dlrm-01"   = { name = "test" }
}

landing_zones = {
  "00" = {
    logic_app_site_config = {
      runtime_scale_monitoring_enabled = true
    }
    project                        = "DLRM Ingestion Engine"
    deploy_bastion                 = true
    deploy_sftp_storage            = true
    use_microsoft_ip_kit_structure = true
    eventhub_namespace_capacity    = 4
    role_based_access_control = [
      {
        name = "prasanna.krishnan@justice.gov.uk"
        type = "User"
      },
      {
        name = "prasanna.krishnan@hmcts.net"
        type = "User"
      },
      {
        name = "Isabella.O'Hara@HMCTS.NET"
        type = "User"
      },
      {
        name = "dominic.leary@justice.gov.uk"
        type = "User"
      },
      {
        name  = "qiang.zhou@hmcts.net"
        type  = "User"
        roles = ["Owner", "Storage Blob Data Owner"]
      },
      {
        name  = "DTS DLRM Data Ingestion Admin (env:sandbox)"
        type  = "Group"
        roles = ["Owner", "Storage Blob Data Owner"]
      },
      {
        name  = "DTS Bootstrap (sub:dts-cftptl-intsvc)"
        type  = "ServicePrincipal"
        roles = ["Contributor"]
      }
    ]

    gh_runners = {
      "dlrm-ingestionengine" = {
        deploy            = true
        token_vault_id    = "/subscriptions/df72bb30-d6fb-47bd-82ee-5eb87473ddb3/resourceGroups/ingest-mgmt-rg-sbox/providers/Microsoft.KeyVault/vaults/ingest-mgmt-kv-sbox"
        token_secret_name = "dlrm-ingestionengine-token"
      }
    }
    legacy_databases = {
      legacy-sql = {
        computer_name   = "ingest00-legacy"
        public_ip       = true
        source_image_id = "/subscriptions/e9674938-57cb-43ff-a440-1917658e468c/resourceGroups/data-ingest-images-rg/providers/Microsoft.Compute/galleries/dataingest_images/images/windows-2016-sql-server-2008-R2-developer/versions/0.0.1"
        os_disk_size_gb = 512
      }
      # doc-migration VM is managed by hmcts/dlrm-aria-doc-migration-iac
    }
    additional_subnets = {
      container-apps = {
        address_prefixes = ["10.247.4.224/27"]
        delegations = {
          containerapps = {
            service_name = "Microsoft.App/environments"
            actions      = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
          }
        }
      }
      functions = {
        address_prefixes = ["10.247.4.192/28"]
        delegations = {
          functions = {
            service_name = "Microsoft.Web/serverFarms"
            actions      = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
          }
        }
      }
    }
    additional_nsg_rules = {
      Allow-F5-VPN-Inbound = {
        priority                   = 220
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "10.99.72.0/21"
        destination_address_prefix = "*"
        description                = "Allow F5 VPN."
      }
      Allow-MoJ-RDP-Inbound = {
        priority                   = 250
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["3389", "1433", "1434"]
        source_address_prefixes    = ["194.33.192.0/24", "194.33.196.0/24", "194.33.248.0/24", "194.33.249.0/24", "128.77.75.64/26"]
        destination_address_prefix = "*"
        description                = "Allow RDP inbound from MoJ Ranges."
      }
    }
  }
  "01" = {
    logic_app_site_config = {
      runtime_scale_monitoring_enabled = true
    }
    project                 = "Document Migration"
    deploy_function_app     = true
    function_app_ftps_state = "Disabled"
    role_based_access_control = [
      # No Entra group exists yet for Document Migration; grant Prasanna directly for now.
      {
        name  = "prasanna.krishnan@justice.gov.uk"
        type  = "User"
        roles = ["Owner", "Storage Blob Data Owner"]
      },
      {
        name  = "prasanna.krishnan@hmcts.net"
        type  = "User"
        roles = ["Owner", "Storage Blob Data Owner"]
      },
      {
        name  = "DTS Bootstrap (sub:dts-cftptl-intsvc)"
        type  = "ServicePrincipal"
        roles = ["Contributor"]
      },
      {
        name  = "DTS ARIA Document Migration (env:sbox)"
        type  = "Group"
        roles = ["Reader"]
      }
    ]
    legacy_databases = {
      doc-migration = {
        type                       = "linux"
        computer_name              = null
        os_disk_size_gb            = 256
        size                       = "Standard_D4ds_v5"
        publisher_name             = "canonical"
        offer                      = "ubuntu-24_04-lts"
        sku                        = "server"
        version                    = "latest"
        deploy_AADSSHLoginForLinux = true
        vm_group_ids               = ["8a6b48b2-9d46-436c-a233-5f4eaf82a0c9", "e7ea2042-4ced-45dd-8ae3-e051c6551789"]
      }
    }
  }
  "02" = {
    logic_app_site_config = {
      runtime_scale_monitoring_enabled = true
    }
    project                        = "Application Register Migration from Legacy"
    deploy_bastion                 = true
    use_microsoft_ip_kit_structure = true
    deploy_databricks              = false
    deploy_data_factory            = false
    deploy_synapse                 = false
    deploy_eventhub                = false
    role_based_access_control = [
      {
        name  = "DTS DLRM Data Ingestion Admin (env:sandbox)"
        type  = "Group"
        roles = ["Owner", "Storage Blob Data Owner"]
      },
      {
        name  = "DTS DLRM Data Ingestion User (env:sandbox)"
        type  = "Group"
        roles = ["Reader"]
      }
    ]
    legacy_databases = {
      # Libra (6DG) database replica - same spec as ingest05-legacy02 with a 0.5TB data disk
      legacy-sql = {
        computer_name   = "ingest02-legacy"
        type            = "linux"
        publisher_name  = "oracle"
        offer           = "oracle-database"
        sku             = "oracle_db_12_2_0_1_ee"
        version         = "latest"
        os_disk_size_gb = 512
        data_disks = [
          {
            name                 = "ingest02-legacy-data-disk-01"
            disk_size_gb         = 512
            lun                  = 0
            caching              = "None"
            storage_account_type = "StandardSSD_LRS"
          }
        ]
        bootstrap_script = <<-EOF
          #!/bin/bash
          yum install -y cloud-utils-growpart
          growpart /dev/sda 2
          btrfs filesystem resize max /
        EOF
      }
    }

    additional_nsg_rules = {
      Allow-F5-VPN-Inbound = {
        priority                   = 220
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "10.99.72.0/21"
        destination_address_prefix = "*"
        description                = "Allow F5 VPN."
      }
      Allow-MoJ-RDP-Inbound = {
        priority                   = 250
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["3389", "1521"]
        source_address_prefixes    = ["194.33.192.0/24", "194.33.196.0/24", "194.33.248.0/24", "194.33.249.0/24", "128.77.75.64/26"]
        destination_address_prefix = "*"
        description                = "Allow RDP inbound from MoJ Ranges."
      }
    }
  }
  "03" = {
    logic_app_site_config = {
      runtime_scale_monitoring_enabled = true
    }
    project                        = "TEC Legacy Migration"
    deploy_bastion                 = true
    use_microsoft_ip_kit_structure = true
    deploy_databricks              = false
    deploy_data_factory            = false
    deploy_synapse                 = false
    deploy_eventhub                = false
    role_based_access_control = [
      {
        name  = "DTS TEC Data Migration Admin (env:sandbox)"
        type  = "Group"
        roles = ["Owner", "Storage Blob Data Owner"]
      },
      {
        name  = "DTS TEC Data Migration User (env:sandbox)"
        type  = "Group"
        roles = ["Reader"]
      }
    ]
    legacy_databases = {
      legacy-sql = {
        computer_name   = "ingest03-legacy"
        type            = "linux"
        publisher_name  = "oracle"
        offer           = "oracle-database"
        sku             = "oracle_db_12_2_0_1_ee"
        version         = "latest"
        os_disk_size_gb = 512
      }
    }

    additional_nsg_rules = {
      Allow-F5-VPN-Inbound = {
        priority                   = 220
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "10.99.72.0/21"
        destination_address_prefix = "*"
        description                = "Allow F5 VPN."
      }
      Allow-MoJ-RDP-Inbound = {
        priority                   = 250
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["3389", "1521"]
        source_address_prefixes    = ["194.33.192.0/24", "194.33.196.0/24", "194.33.248.0/24", "194.33.249.0/24", "128.77.75.64/26"]
        destination_address_prefix = "*"
        description                = "Allow RDP inbound from MoJ Ranges."
      }
    }
  }
  "05" = {
    logic_app_site_config = {
      runtime_scale_monitoring_enabled = true
      dotnet_framework_version         = "v6.0"
    }
    project                        = "Crime Legacy Migration"
    deploy_bastion                 = true
    use_microsoft_ip_kit_structure = true
    role_based_access_control = [
      {
        name  = "Michael.Hayes_justice.gov.uk#EXT#@HMCTS.NET"
        type  = "User"
        roles = ["Owner", "Storage Blob Data Owner"]
      },
      {
        name  = "DTS Crime Legacy Data Migration Admin (env:sandbox)"
        type  = "Group"
        roles = ["Owner", "Storage Blob Data Owner"]
      },
      {
        name  = "DTS Crime Legacy Data Migration User (env:sandbox)"
        type  = "Group"
        roles = ["Reader"]
      }
    ]
    legacy_databases = {
      legacy-sql = {
        computer_name   = "ingest05-legacy"
        type            = "linux"
        publisher_name  = "oracle"
        offer           = "oracle-database"
        sku             = "oracle_db_12_2_0_1_ee"
        version         = "latest"
        os_disk_size_gb = 512
      }
      # Libra migration box - same spec as ingest05-legacy-sql02-stg but with a 0.5TB data disk
      legacy-sql02 = {
        computer_name   = "ingest05-legacy02"
        type            = "linux"
        publisher_name  = "oracle"
        offer           = "oracle-database"
        sku             = "oracle_db_12_2_0_1_ee"
        version         = "latest"
        os_disk_size_gb = 512
        data_disks = [
          {
            name                 = "ingest05-legacy02-data-disk-01"
            disk_size_gb         = 512
            lun                  = 0
            caching              = "None"
            storage_account_type = "StandardSSD_LRS"
          }
        ]
        bootstrap_script = <<-EOF
          #!/bin/bash
          yum install -y cloud-utils-growpart
          growpart /dev/sda 2
          btrfs filesystem resize max /
        EOF
      }
    }

    gh_runners = {
      "dlrm-ingestionengine" = {
        deploy            = true
        token_vault_id    = "/subscriptions/df72bb30-d6fb-47bd-82ee-5eb87473ddb3/resourceGroups/ingest-mgmt-rg-sbox/providers/Microsoft.KeyVault/vaults/ingest-mgmt-kv-sbox"
        token_secret_name = "dlrm-ingestionengine-token"
      }
    }

    additional_nsg_rules = {
      Allow-F5-VPN-Inbound = {
        priority                   = 220
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "10.99.72.0/21"
        destination_address_prefix = "*"
        description                = "Allow F5 VPN."
      }
      Allow-CLDM-JBox-Inbound = {
        priority                   = 230
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "10.25.250.6/32"
        destination_address_prefix = "*"
        description                = "Allow Crime Legacy Data Migration JBox."
      }
      Allow-MoJ-RDP-Inbound = {
        priority                   = 250
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["3389", "1521"]
        source_address_prefixes    = ["194.33.192.0/24", "194.33.196.0/24", "194.33.248.0/24", "194.33.249.0/24", "128.77.75.64/26"]
        destination_address_prefix = "*"
        description                = "Allow RDP inbound from MoJ Ranges."
      }
    }
    additional_paas_databases = {
      crime-legacy = {
        sku_name   = "GP_Standard_D2s_v3"
        version    = "17"
        storage_mb = 32768
        type       = "postgresql"
      }
    }
    storage_account_ip_rules = {
      external = ["35.176.194.253"]
    }
  }
}
install_azure_monitor   = true
systemassigned_identity = true

arm_object_id = "fd6e5281-058b-490f-8c90-186c7f057502"

existing_purview_account = {
  identity = {
    principal_id = "060da9a8-9f0d-4313-b26b-335f5c1f12b8"
    tenant_id    = "531ff96d-0ae9-462a-8d2d-bec7c0b42082"
  }
  managed_event_hub_namespace_id = "/subscriptions/8cbc6f36-7c56-4963-9d36-739db5d00b27/resourceGroups/cft-purview-prod/providers/Microsoft.EventHub/namespaces/Atlas-3cd8cfd4-6675-4724-a3d2-5caa6538062d"
  managed_storage_account_id     = "/subscriptions/8cbc6f36-7c56-4963-9d36-739db5d00b27/resourceGroups/cft-purview-prod/providers/Microsoft.Storage/storageAccounts/scanuksouthyxcykev"
  resource_id                    = "/subscriptions/8cbc6f36-7c56-4963-9d36-739db5d00b27/resourceGroups/cft-purview-rg-prod/providers/Microsoft.Purview/accounts/cft-purview-prod"
}
