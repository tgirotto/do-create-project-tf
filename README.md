# Digital Ocean Project Creation with OpenTofu

Creates a Digital Ocean project using OpenTofu and outputs the state file to stdout.

## Usage

The module expects a JSON array with the project configuration as input:

```json
[{
  "api_token": "your-digital-ocean-api-token",
  "name": "My Project",
  "description": "Project description",
  "purpose": "Web Application",
  "environment": "Production"
}]
```

### Required Parameters

- `api_token`: Digital Ocean API token (required)
- `name`: Name of the project (required)
- `purpose`: Purpose of the project, e.g., "Web Application", "API", "Database" (required)
- `environment`: Environment, e.g., "Development", "Staging", "Production" (required)

### Optional Parameters

- `description`: Description of the project (optional)

## Output

The module outputs the OpenTofu state file as JSON to stdout. The state file contains all the information about the created project resource.

Example output:
```json
{
  "version": 4,
  "terraform_version": "1.8.2",
  "serial": 1,
  "lineage": "...",
  "outputs": {},
  "resources": [
    {
      "mode": "managed",
      "type": "digitalocean_project",
      "name": "project",
      "provider": "provider[\"registry.opentofu.org/digitalocean/digitalocean\"]",
      "instances": [
        {
          "schema_version": 0,
          "attributes": {
            "id": "...",
            "name": "My Project",
            ...
          }
        }
      ]
    }
  ]
}
```

## Build

```bash
# Build the Docker image
docker build -t do-create-project-tf .

# Save and package
docker save -o do-create-project-tf.tar do-create-project-tf
zip -9 artifact.zip do-create-project-tf.tar
rm do-create-project-tf.tar
```

## Test

```bash
# Test with JSON input
echo '[{
  "api_token": "your-token",
  "name": "Test Project",
  "description": "A test project",
  "purpose": "Web Application",
  "environment": "Development"
}]' | docker run -i do-create-project-tf
```

## Features

- ✅ Uses OpenTofu (open-source Terraform fork)
- ✅ Creates Digital Ocean projects via infrastructure as code
- ✅ Outputs complete state file to stdout
- ✅ Logs progress messages to stderr
- ✅ Supports all Digital Ocean project parameters
- ✅ Idempotent operations (can be run multiple times safely)
