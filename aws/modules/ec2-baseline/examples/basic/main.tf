data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

module "ec2_baseline" {
  source = "../.."

  project       = var.project
  environment   = var.environment
  name_prefix   = var.name_prefix
  ami_id        = data.aws_ssm_parameter.al2023.value
  instance_type = "t3.micro"
  subnet_id     = data.aws_subnets.default.ids[0]
  vpc_id        = data.aws_vpc.default.id
}
