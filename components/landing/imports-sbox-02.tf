# One-off: adopt sbox zone 02 resources that were created by an apply that was killed
# (agent lost) before Terraform could record them in state. Remove once applied.
locals {
  sbox_02_sub  = "/subscriptions/df72bb30-d6fb-47bd-82ee-5eb87473ddb3"
  sbox_02_main = "${local.sbox_02_sub}/resourceGroups/ingest02-main-sbox/providers"
  sbox_02_adf  = "${local.sbox_02_main}/Microsoft.DataFactory/factories/ingest02-runtimes-dataFactory001-sbox/managedVirtualNetworks/default/managedPrivateEndpoints"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].azurerm_bastion_host.this[0]
  id       = "${local.sbox_02_sub}/resourceGroups/ingest02-network-sbox/providers/Microsoft.Network/bastionHosts/ingest02-bastion"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].module.shared_integration_databricks[0].azurerm_databricks_workspace.this
  id       = "${local.sbox_02_main}/Microsoft.Databricks/workspaces/ingest02-integration-databricks001-sbox"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].module.runtimes_datafactory[0].azurerm_data_factory_managed_private_endpoint.dependants["purview-eventhub"]
  id       = "${local.sbox_02_adf}/ingest02-runtimes-dataFactory001-purview-eventhub-sbox"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].module.runtimes_datafactory[0].azurerm_data_factory_managed_private_endpoint.dependants["purview-storage-blob"]
  id       = "${local.sbox_02_adf}/ingest02-runtimes-dataFactory001-purview-storage-blob-sbox"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].module.runtimes_datafactory[0].azurerm_data_factory_managed_private_endpoint.dependants["purview-storage-queue"]
  id       = "${local.sbox_02_adf}/ingest02-runtimes-dataFactory001-purview-storage-queue-sbox"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].module.storage_pe["raw-dfs"].azurerm_private_endpoint.this
  id       = "${local.sbox_02_main}/Microsoft.Network/privateEndpoints/ingest02-raw-dfs-pe-sbox"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].module.storage_pe["landing-blob"].azurerm_private_endpoint.this
  id       = "${local.sbox_02_main}/Microsoft.Network/privateEndpoints/ingest02-landing-blob-pe-sbox"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].module.storage_pe["landing-dfs"].azurerm_private_endpoint.this
  id       = "${local.sbox_02_main}/Microsoft.Network/privateEndpoints/ingest02-landing-dfs-pe-sbox"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].module.storage_pe["workspace-blob"].azurerm_private_endpoint.this
  id       = "${local.sbox_02_main}/Microsoft.Network/privateEndpoints/ingest02-workspace-blob-pe-sbox"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].module.storage_pe["workspace-dfs"].azurerm_private_endpoint.this
  id       = "${local.sbox_02_main}/Microsoft.Network/privateEndpoints/ingest02-workspace-dfs-pe-sbox"
}

import {
  for_each = var.env == "sbox" ? toset(["go"]) : toset([])
  to       = module.data_landing_zone["02"].module.storage_pe["curated-blob"].azurerm_private_endpoint.this
  id       = "${local.sbox_02_main}/Microsoft.Network/privateEndpoints/ingest02-curated-blob-pe-sbox"
}
