mock_provider "kubernetes" {}

variables {
  project     = "demo"
  environment = "dev"
  name_prefix = "acme-demo"
  namespace   = "acme-demo-dev-app"
}

run "defaults_deny_ingress_only" {
  command = plan

  assert {
    condition     = kubernetes_network_policy_v1.deny_ingress[0].metadata[0].name == "acme-demo-dev-deny-ingress"
    error_message = "the default-deny ingress policy must be created by default."
  }

  assert {
    condition     = contains(kubernetes_network_policy_v1.deny_ingress[0].spec[0].policy_types, "Ingress")
    error_message = "the deny policy must select the Ingress policy type."
  }

  assert {
    condition     = length(kubernetes_network_policy_v1.deny_egress) == 0
    error_message = "egress must stay open unless default_deny_egress is true."
  }

  assert {
    condition     = length(kubernetes_network_policy_v1.allow_dns_egress) == 0 && length(kubernetes_network_policy_v1.allow_ingress) == 0
    error_message = "no allow policies should be created without egress denial or allow_ingress_rules."
  }
}

run "zero_trust_egress_with_dns_and_allow_rule" {
  command = plan

  variables {
    default_deny_egress = true
    allow_ingress_rules = {
      web = {
        ports           = [{ protocol = "TCP", port = "8080" }]
        from_namespaces = ["ingress-nginx"]
      }
    }
  }

  assert {
    condition     = kubernetes_network_policy_v1.deny_egress[0].metadata[0].name == "acme-demo-dev-deny-egress"
    error_message = "the default-deny egress policy must be created when default_deny_egress is true."
  }

  assert {
    condition     = kubernetes_network_policy_v1.allow_dns_egress[0].metadata[0].name == "acme-demo-dev-allow-dns-egress"
    error_message = "the DNS egress policy must be created when egress is denied and allow_dns_egress is true."
  }

  assert {
    condition     = kubernetes_network_policy_v1.allow_ingress["web"].metadata[0].name == "acme-demo-dev-allow-web"
    error_message = "allow policies must be named <name_prefix>-<environment>-allow-<key>."
  }

  assert {
    condition     = one([for port in kubernetes_network_policy_v1.allow_ingress["web"].spec[0].ingress[0].ports : port.port if port.protocol == "TCP"]) == "8080"
    error_message = "the web allow policy must admit TCP port 8080."
  }

  assert {
    condition     = one([for src in kubernetes_network_policy_v1.allow_ingress["web"].spec[0].ingress[0].from : src.namespace_selector[0].match_labels["kubernetes.io/metadata.name"]]) == "ingress-nginx"
    error_message = "the web allow policy must select the ingress-nginx namespace by name label."
  }
}

run "rejects_rule_without_source" {
  command = plan

  variables {
    allow_ingress_rules = {
      nowhere = {
        ports = [{ protocol = "TCP", port = "8080" }]
      }
    }
  }

  expect_failures = [var.allow_ingress_rules]
}

run "rejects_invalid_protocol" {
  command = plan

  variables {
    allow_ingress_rules = {
      bad = {
        ports           = [{ protocol = "ICMP", port = "8080" }]
        from_namespaces = ["ingress-nginx"]
      }
    }
  }

  expect_failures = [var.allow_ingress_rules]
}

run "rejects_invalid_namespace" {
  command = plan

  variables {
    namespace = "Not_A_Namespace"
  }

  expect_failures = [var.namespace]
}
