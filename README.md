# Neon PostgreSQL Database Module

This Terraform module creates a Neon project and, optionally, one branch, endpoint,
role, and database for each entry in `databases`.

For every database definition, the module creates:

- a branch whose name is the `environment` value;
- a compute endpoint for the branch;
- a role whose name is the `environment` value; and
- a PostgreSQL database whose name is the `name` value.

The Neon project itself is always created.

## Requirements

| Name | Version |
| --- | --- |
| Terraform | >= 1.14.0 |
| Neon provider | >= 0.19.0-beta.4 |

Create a Neon API key and expose it to Terraform:

```bash
export NEON_API_KEY="<your-neon-api-key>"
```

The provider authenticates from `NEON_API_KEY`; the API key is not stored in
Terraform configuration.

## Usage

The module can be called from a Terraform root module using its HTTPS Git
source:

```hcl
module "neon_database" {
  source = "git::https://github.com/h0livier/iac-neon-database.git"

  project_name = "payments"
  org_id       = "org_example"
  region_id    = "aws-eu-central-1"

  databases = [
    {
      environment = "development"
      name        = "payments_dev"
    },
    {
      environment = "production"
      name        = "payments"
    }
  ]
}
```

Initialize and apply the configuration:

```bash
terraform init
terraform plan
terraform apply
```

To create only the Neon project, omit `databases` or keep its default empty
list:

```hcl
module "neon_project" {
  source = "git::https://github.com/h0livier/iac-neon-database.git?ref=main"

  project_name = "platform"
  org_id       = "org_example"
}
```

## Inputs

| Name | Type | Description | Required | Default |
| --- | --- | --- | :---: | --- |
| `project_name` | `string` | Name of the Neon project. | yes | n/a |
| `org_id` | `string` | Neon organization ID. | yes | n/a |
| `region_id` | `string` | AWS region for the Neon project. | no | `"aws-eu-central-1"` |
| `databases` | `list(object({ environment = string, name = string }))` | Database definitions. `environment` names the branch and role; `name` names the database. | no | `[]` |

Each item in `databases` must contain both keys:

```hcl
{
  environment = "staging"
  name        = "app_staging"
}
```

Database names must be unique within the list because they are used as Terraform
`for_each` keys.

## Resources

The module manages the following Neon resources:

- `neon_project.app`
- `neon_branch.branch`
- `neon_endpoint.endpoint`
- `neon_role.role`
- `neon_database.database`

The branch, endpoint, role, and database resources are created once per entry
in `databases`.

## Endpoint configuration

Each generated endpoint uses the following autoscaling values:

| Setting | Value |
| --- | --- |
| Minimum compute units | 0.25 |
| Maximum compute units | 0.50 |