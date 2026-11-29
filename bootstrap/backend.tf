terraform {
  backend "s3" {
    bucket       = "state-sup-primary-210842713800"
    key          = "bootstrap/terraform.tfstate"
    region       = "eu-central-1"
    use_lockfile = true
    encrypt      = true
  }
}