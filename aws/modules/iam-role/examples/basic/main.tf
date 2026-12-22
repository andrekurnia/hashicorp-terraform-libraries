data "aws_iam_policy_document" "read_bucket" {
  statement {
    sid       = "ListOwnBuckets"
    effect    = "Allow"
    actions   = ["s3:ListAllMyBuckets"]
    resources = ["arn:aws:s3:::*"]
  }
}

module "iam_role" {
  source = "../.."

  project                    = var.project
  environment                = var.environment
  name_prefix                = var.name_prefix
  role_suffix                = "reader"
  trusted_service_principals = ["ec2.amazonaws.com"]
  create_instance_profile    = true

  inline_policies = {
    read-bucket = data.aws_iam_policy_document.read_bucket.json
  }
}
