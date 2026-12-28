mock_provider "aws" {}

variables {
  project     = "demo"
  environment = "dev"
  name_prefix = "acme-demo"
  vpc_id      = "vpc-0123456789abcdef0"
}

run "no_ingress_by_default" {
  command = plan

  assert {
    condition     = aws_security_group.this.name == "acme-demo-dev-app"
    error_message = "security group name must follow <name_prefix>-<environment>-<sg_suffix>."
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.this) == 0
    error_message = "no ingress rule should exist unless ingress_rules lists one."
  }

  assert {
    condition     = length(aws_vpc_security_group_egress_rule.this) == 1 && aws_vpc_security_group_egress_rule.this["allow-all-ipv4"].ip_protocol == "-1"
    error_message = "the default egress rule must be the explicit allow-all-ipv4 rule."
  }
}

run "keyed_ingress_and_restricted_egress" {
  command = plan

  variables {
    sg_suffix = "web"
    ingress_rules = {
      https-private = {
        description = "HTTPS from private networks"
        ip_protocol = "tcp"
        from_port   = 443
        to_port     = 443
        cidr_ipv4   = "10.0.0.0/8"
      }
    }
    egress_rules = {
      app-to-db = {
        description                  = "PostgreSQL to the database group"
        ip_protocol                  = "tcp"
        from_port                    = 5432
        to_port                      = 5432
        referenced_security_group_id = "sg-0123456789abcdef0"
      }
    }
  }

  assert {
    condition     = aws_security_group.this.name == "acme-demo-dev-web"
    error_message = "sg_suffix must be appended to the security group name."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.this["https-private"].from_port == 443
    error_message = "the https-private rule must listen on port 443."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.this["https-private"].cidr_ipv4 == "10.0.0.0/8"
    error_message = "the https-private rule must target 10.0.0.0/8."
  }

  assert {
    condition     = aws_vpc_security_group_egress_rule.this["app-to-db"].referenced_security_group_id == "sg-0123456789abcdef0"
    error_message = "the egress rule must reference the target security group."
  }
}

run "rejects_rule_with_two_targets" {
  command = plan

  variables {
    ingress_rules = {
      ambiguous = {
        ip_protocol = "tcp"
        from_port   = 443
        to_port     = 443
        cidr_ipv4   = "10.0.0.0/8"
        cidr_ipv6   = "2001:db8::/32"
      }
    }
  }

  expect_failures = [var.ingress_rules]
}

run "rejects_ports_with_all_protocol" {
  command = plan

  variables {
    ingress_rules = {
      wrong-ports = {
        ip_protocol = "-1"
        from_port   = 0
        to_port     = 0
        cidr_ipv4   = "10.0.0.0/8"
      }
    }
  }

  expect_failures = [var.ingress_rules]
}

run "rejects_invalid_vpc_id" {
  command = plan

  variables {
    vpc_id = "not-a-vpc"
  }

  expect_failures = [var.vpc_id]
}
