#!/usr/bin/env bash
# Part b: networks, volume, images, containers
. "$(dirname "$0")/common.sh"
sec "Part b - plan"
run 'terraform plan -input=false -no-color -out tfplan | grep -E "^  # |^Plan:"'
pause
sec "Part b - apply"
run 'terraform apply -input=false -no-color tfplan | grep -E "Creation complete|Apply complete|Error"'
run 'terraform output'
pause
sec "Part b - containers and HTTP tests from the VM"
run 'docker ps --filter label=project=notes --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"'
sleep 5
run 'curl -s localhost:8080/healthz'
run 'curl -s localhost:8080/'
run 'curl -s -X POST -H "Content-Type: application/json" -d "{\"text\":\"first note from Lab 2\"}" localhost:8080/notes'
run 'curl -s localhost:8080/notes'
pause
sec "Part b - apply again (idempotence)"
run 'terraform apply -input=false -no-color -auto-approve | tail -n 4'
pause
