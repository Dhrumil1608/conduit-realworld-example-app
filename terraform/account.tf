# Retrieve the current AWS account ID for shared infrastructure naming.
data "aws_caller_identity" "current" {}