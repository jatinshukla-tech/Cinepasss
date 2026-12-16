# ==========================================
# AWS PROVIDER CONFIGURATION
# CinePass Project
# ==========================================

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project   = "CinePass"
      ManagedBy = "Terraform"
      Team      = "jatinteam"
    }
  }
}