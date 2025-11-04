#!/bin/sh
set -euo pipefail

# Read entire JSON payload from stdin
INPUT="$(cat || true)"

# Extract parameters from stdin (supports both array format [{}] and object format {})
# Secrets from env first; otherwise from stdin
API_TOKEN="${do_api_token:-}"
if [ -z "${API_TOKEN}" ]; then
  # Try array format first, then object format
  API_TOKEN="$(printf '%s' "$INPUT" | jq -r '(if type == "array" then .[0].api_token // empty else .api_token // empty end)')"
fi

NAME="$(printf '%s' "$INPUT" | jq -r '(if type == "array" then .[0].name // empty else .name // empty end)')"
DESCRIPTION="$(printf '%s' "$INPUT" | jq -r '(if type == "array" then .[0].description // empty else .description // empty end)')"
PURPOSE="$(printf '%s' "$INPUT" | jq -r '(if type == "array" then .[0].purpose // empty else .purpose // empty end)')"
ENVIRONMENT="$(printf '%s' "$INPUT" | jq -r '(if type == "array" then .[0].environment // empty else .environment // empty end)')"

# Validate required parameters
[ -n "${API_TOKEN:-}" ] || { echo "Error: api_token missing" >&2; exit 1; }
[ -n "${NAME:-}" ] || { echo "Error: name missing" >&2; exit 1; }
[ -n "${PURPOSE:-}" ] || { echo "Error: purpose missing" >&2; exit 1; }
[ -n "${ENVIRONMENT:-}" ] || { echo "Error: environment missing" >&2; exit 1; }

# Set default description if not provided
if [ -z "${DESCRIPTION:-}" ] || [ "${DESCRIPTION}" = "null" ]; then
  DESCRIPTION=""
fi

echo "🚀 Creating Digital Ocean project: ${NAME}" >&2

# Create temporary directory for OpenTofu files
TEMP_DIR=$(mktemp -d)
cd "$TEMP_DIR"

# Create OpenTofu configuration file
cat > main.tf <<EOF
terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
}

provider "digitalocean" {
  token = var.do_token
}

variable "do_token" {
  description = "Digital Ocean API token"
  type        = string
  sensitive   = true
}

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "project_description" {
  description = "Description of the project"
  type        = string
  default     = ""
}

variable "project_purpose" {
  description = "Purpose of the project"
  type        = string
}

variable "project_environment" {
  description = "Environment of the project"
  type        = string
}

resource "digitalocean_project" "project" {
  name        = var.project_name
  description = var.project_description
  purpose     = var.project_purpose
  environment = var.project_environment
}
EOF

# Create terraform.tfvars file
cat > terraform.tfvars <<EOF
do_token = "${API_TOKEN}"
project_name = "${NAME}"
project_description = "${DESCRIPTION}"
project_purpose = "${PURPOSE}"
project_environment = "${ENVIRONMENT}"
EOF

# Initialize OpenTofu
echo "📦 Initializing OpenTofu..." >&2
tofu init -input=false >&2

# Apply the configuration
echo "⚙️  Applying OpenTofu configuration..." >&2
tofu apply -auto-approve -input=false >&2

# Output the state file to stdout
echo "📄 Outputting state file..." >&2
tofu state pull

# Cleanup
rm -rf "$TEMP_DIR"
