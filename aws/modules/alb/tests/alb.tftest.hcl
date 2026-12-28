mock_provider "aws" {}

variables {
  project            = "demo"
  environment        = "dev"
  name_prefix        = "acme-demo"
  vpc_id             = "vpc-0123456789abcdef0"
  subnet_ids         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_group_ids = ["sg-0123456789abcdef0"]
}

run "internal_http_only_by_default" {
  command = plan

  assert {
    condition     = aws_lb.this.internal == true
    error_message = "the load balancer must be internal by default."
  }

  assert {
    condition     = aws_lb.this.name == "acme-demo-dev-lb"
    error_message = "load balancer name must follow <name_prefix>-<environment>-<alb_suffix>."
  }

  assert {
    condition     = aws_lb_target_group.this.name == "acme-demo-dev-lb-tg"
    error_message = "target group name must be the load balancer name plus -tg."
  }

  assert {
    condition     = length(aws_lb_listener.https) == 0
    error_message = "no HTTPS listener should exist without a certificate."
  }

  assert {
    condition     = aws_lb_listener.http.default_action[0].type == "forward"
    error_message = "the HTTP listener must forward when no certificate is set."
  }

  assert {
    condition     = aws_lb.this.enable_deletion_protection == true && aws_lb.this.drop_invalid_header_fields == true
    error_message = "deletion protection and header validation must be on by default."
  }
}

run "https_listener_redirects_http" {
  command = plan

  variables {
    internal        = false
    certificate_arn = "arn:aws:acm:us-east-1:000000000000:certificate/00000000-0000-0000-0000-000000000000"
  }

  assert {
    condition     = aws_lb.this.internal == false
    error_message = "internal = false must make the load balancer internet-facing."
  }

  assert {
    condition     = length(aws_lb_listener.https) == 1 && aws_lb_listener.https[0].port == 443
    error_message = "a certificate must create the HTTPS listener on port 443."
  }

  assert {
    condition     = aws_lb_listener.http.default_action[0].type == "redirect"
    error_message = "HTTP must redirect once HTTPS is enabled."
  }

  assert {
    condition     = aws_lb_listener.http.default_action[0].redirect[0].status_code == "HTTP_301"
    error_message = "the HTTP listener must use a permanent 301 redirect."
  }
}

run "rejects_single_subnet" {
  command = plan

  variables {
    subnet_ids = ["subnet-0123456789abcdef0"]
  }

  expect_failures = [var.subnet_ids]
}

run "rejects_missing_security_group" {
  command = plan

  variables {
    security_group_ids = []
  }

  expect_failures = [var.security_group_ids]
}

run "rejects_listener_on_443" {
  command = plan

  variables {
    listener_port = 443
  }

  expect_failures = [var.listener_port]
}

run "rejects_invalid_certificate_arn" {
  command = plan

  variables {
    certificate_arn = "not-an-arn"
  }

  expect_failures = [var.certificate_arn]
}
