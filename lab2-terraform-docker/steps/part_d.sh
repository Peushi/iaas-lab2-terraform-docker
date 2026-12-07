#!/usr/bin/env bash
# Part d: evidence, destroy -> apply, data question
. "$(dirname "$0")/common.sh"
sec "Part d - Docker evidence (evidence.sh)"
run 'bash evidence.sh notes'
pause
sec "Part d - insert a note, destroy, apply, plan"
run 'curl -s -X POST -H "Content-Type: application/json" -d "{\"text\":\"note before destroy\"}" localhost:8080/notes'
run 'curl -s localhost:8080/notes'
run 'terraform destroy -input=false -no-color -auto-approve | tail -n 1'
run 'terraform apply -input=false -no-color -auto-approve | tail -n 1'
sleep 8
run 'curl -s localhost:8080/notes'
run 'terraform plan -input=false -no-color | tail -n 2'
pause
