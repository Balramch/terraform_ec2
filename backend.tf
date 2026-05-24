terraform {
  backend "s3" {
    bucket         = "balram-terraform-state-2026"
    key            = "terraform/terraform.tfstate"
    region         = "eu-central-1"
    encrypt        = true
    use_lockfile   = true
  }
}
