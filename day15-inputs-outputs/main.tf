# ==============================================================================
# Day 15: Azure Resource Group with Structured Inputs & Outputs
# ==============================================================================

locals {
  # Cloud Adoption Framework (CAF) style naming: rg-<project>-<env>-<region>
  normalized_region   = replace(lower(var.location), " ", "")
  resource_group_name = "rg-${var.project_name}-${var.environment}-${local.normalized_region}"

  common_tags = merge(
    {
      Day         = "15"
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = var.managed_by
    },
    var.extra_tags
  )
}

resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = var.location
  tags     = local.common_tags
}
