terraform {
  backend "s3" {
    bucket = "homelab-s3-tf-statefiles-ap-southeast-1"
    key    = "ecs-uptime-checker"
    region = "ap-southeast-1"
  }
}