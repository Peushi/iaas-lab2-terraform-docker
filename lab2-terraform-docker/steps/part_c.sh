#!/usr/bin/env bash
# Part c: state, disclosure and drift
. "$(dirname "$0")/common.sh"
sec "Part c - state content"
run 'terraform state list'
run 'terraform state show -no-color docker_container.db | head -20'
pause
sec "Part c - password disclosure in the state"
run 'grep -c POSTGRES_PASSWORD terraform.tfstate'
run 'grep -o "$(terraform output -raw db_password)" terraform.tfstate | wc -l'
run 'git check-ignore -v terraform.tfstate'
pause
sec "Part c - backup of the state, then drift: docker rm -f notes-proxy"
run 'mkdir -p ~/tfstate-backup && cp terraform.tfstate ~/tfstate-backup/terraform.tfstate.copy && ls -l ~/tfstate-backup'
run 'docker rm -f notes-proxy'
run 'terraform plan -input=false -no-color | grep -E "^  # |^Plan:"'
run 'terraform apply -input=false -no-color -auto-approve | grep -E "Apply complete"'
pause
sec "Part c - drift 2: app disconnected from the frontend network by hand"
run 'docker network disconnect notes-frontend notes-app'
run 'terraform plan -input=false -no-color | grep -E "^  # |networks_advanced|^Plan:" | head -n 12'
run 'terraform apply -input=false -no-color -auto-approve | grep -E "Apply complete"'
run 'curl -s localhost:8080/healthz'
pause
sec "Part c - state deleted (copy kept), plan, then restore"
run 'cp terraform.tfstate ~/tfstate-backup/terraform.tfstate.before-delete'
run 'rm -f terraform.tfstate terraform.tfstate.backup'
run 'terraform plan -input=false -no-color | grep -E "^Plan:"'
run 'cp ~/tfstate-backup/terraform.tfstate.before-delete terraform.tfstate'
run 'terraform plan -input=false -no-color | tail -n 3'
pause
