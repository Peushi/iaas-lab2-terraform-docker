#!/usr/bin/env bash
# Part a: project, providers and variables
. "$(dirname "$0")/common.sh"
sec "Part a - versions of the tools"
run 'terraform version'
run 'docker version --format "Docker Engine {{.Server.Version}}"'
run 'cat versions.tf'
pause
sec "Part a - init, fmt, validate"
run 'cp -n terraform.tfvars.example terraform.tfvars; cat terraform.tfvars'
run 'terraform init -input=false -no-color | grep -vE "^$"'
run 'terraform fmt -recursive'
run 'terraform validate -no-color'
pause
sec "Part a - forbidden value: -var proxy_port=80 (must fail)"
run 'terraform plan -input=false -no-color -var proxy_port=80'
pause
