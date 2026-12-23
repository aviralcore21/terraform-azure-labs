# ==============================================================================
# LOCAL VALUES (Computed once, reused everywhere to stay DRY)
# ==============================================================================

locals {
  # 1. Normalized region slug & reusable naming prefix
  region_slug = replace(lower(var.location), " ", "")
  name_prefix = lower("${var.project_name}-${var.environment}-${local.region_slug}")

  # 2. Sanitized Azure Storage Account name (lowercase alphanumeric only, max 24 chars)
  sanitized_project    = replace(lower(var.project_name), "-", "")
  storage_account_name = substr("st${local.sanitized_project}${var.environment}${local.region_slug}01", 0, 24)

  # 3. Environment-specific settings lookup (eliminates repetitive ternary conditions)
  env_settings = {
    dev = {
      storage_replication = "LRS"
      cost_center         = "Engineering-Sandbox"
    }
    staging = {
      storage_replication = "ZRS"
      cost_center         = "Engineering-QA"
    }
    prod = {
      storage_replication = "GRS"
      cost_center         = "Production-Ops"
    }
  }

  active_env = local.env_settings[var.environment]

  # 4. Centralized governance tags (defined once, applied to every taggable resource)
  common_tags = merge(
    {
      Day         = "24"
      Project     = var.project_name
      Environment = var.environment
      CostCenter  = local.active_env.cost_center
      ManagedBy   = "Terraform"
    },
    var.extra_tags
  )

  # 5. Derived subnet CIDR map using cidrsubnet()
  subnet_cidrs = {
    web  = cidrsubnet(var.vnet_cidr, 8, 1)
    app  = cidrsubnet(var.vnet_cidr, 8, 2)
    data = cidrsubnet(var.vnet_cidr, 8, 3)
  }
}
