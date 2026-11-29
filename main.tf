resource "neon_project" "app" {
  name      = var.project_name
  org_id    = var.org_id
  region_id = var.region_id
}

resource "neon_branch" "branch" {
  for_each   = { for db in var.databases : db.name => db }
  project_id = neon_project.app.id
  parent_id  = neon_project.app.branch.id
  name       = each.value.environment
}

resource "neon_endpoint" "endpoint" {
  for_each                 = { for db in var.databases : db.name => db }
  project_id               = neon_project.app.id
  branch_id                = neon_branch.branch[each.key].id
  autoscaling_limit_min_cu = 0.25
  autoscaling_limit_max_cu = 0.5
}

resource "neon_role" "role" {
  for_each   = { for db in var.databases : db.name => db }
  project_id = neon_project.app.id
  branch_id  = neon_branch.branch[each.key].id
  name       = "${each.value.environment}"

  depends_on = [neon_endpoint.endpoint]
}

resource "neon_database" "database" {
  for_each   = { for db in var.databases : db.name => db }
  project_id = neon_project.app.id
  branch_id  = neon_branch.branch[each.key].id
  name       = each.value.name
  owner_name = neon_role.role[each.key].name
}