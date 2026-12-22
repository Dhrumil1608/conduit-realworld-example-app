# Preserve the existing state while grouping the implementation modules.

moved {
  from = module.networking
  to   = module.vpc.module.networking
}

moved {
  from = module.security_groups
  to   = module.vpc.module.security_groups
}

moved {
  from = module.vpc_endpoints
  to   = module.vpc.module.vpc_endpoints
}

moved {
  from = module.compute
  to   = module.ec2.module.compute
}

moved {
  from = module.iam
  to   = module.ec2.module.iam
}

moved {
  from = module.weekend_scheduler
  to   = module.ec2.module.weekend_scheduler
}

moved {
  from = module.database
  to   = module.rds.module.database
}

moved {
  from = module.configuration
  to   = module.rds.module.configuration
}

moved {
  from = module.ecr
  to   = module.cicd.module.ecr
}

moved {
  from = module.github_actions
  to   = module.cicd.module.github_actions
}

moved {
  from = module.legacy_pipeline
  to   = module.cicd.module.legacy_pipeline
}

moved {
  from = module.security
  to   = module.account_baseline.module.security
}

moved {
  from = module.cost_management
  to   = module.account_baseline.module.cost_management
}

moved {
  from = module.frontend
  to   = module.s3_cloudfront
}
