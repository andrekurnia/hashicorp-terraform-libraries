locals {
  name     = "${var.name_prefix}-${var.environment}-${var.alert_suffix}"
  template = "${local.name}-template"
  labels   = merge({ project = var.project, environment = var.environment, managed_by = "terraform" }, var.labels)
}

resource "grafana_contact_point" "this" {
  name = local.name

  email {
    addresses = var.email_addresses
  }
}

resource "grafana_message_template" "this" {
  name     = local.template
  template = "{{ define \"${local.template}\" }}[{{ .Status }}] {{ .CommonLabels.alertname }}: {{ .CommonAnnotations.summary }}{{ end }}"
}

resource "grafana_rule_group" "this" {
  name             = local.name
  folder_uid       = var.folder_uid
  interval_seconds = var.interval_seconds

  rule {
    name           = local.name
    condition      = "B"
    for            = var.for_duration
    no_data_state  = "NoData"
    exec_err_state = "Error"

    annotations = {
      summary     = "Grafana alert rule ${local.name} is firing"
      description = "Query ${var.query_expression} exceeded ${var.threshold_value} on data source ${var.datasource_uid}."
    }
    labels = local.labels

    data {
      ref_id         = "A"
      datasource_uid = var.datasource_uid

      relative_time_range {
        from = 600
        to   = 0
      }

      model = jsonencode({
        datasource    = { type = "prometheus", uid = var.datasource_uid }
        editorMode    = "code"
        expr          = var.query_expression
        instant       = true
        intervalMs    = 1000
        maxDataPoints = 43200
        range         = false
        refId         = "A"
      })
    }

    data {
      ref_id         = "B"
      datasource_uid = "__expr__"

      relative_time_range {
        from = 0
        to   = 0
      }

      model = jsonencode({
        conditions = [{
          evaluator = { params = [var.threshold_value], type = "gt" }
          operator  = { type = "and" }
          query     = { params = [] }
          reducer   = { type = "last" }
          type      = "query"
        }]
        datasource = { type = "__expr__", uid = "__expr__" }
        expression = "A"
        refId      = "B"
        type       = "threshold"
      })
    }
  }
}
