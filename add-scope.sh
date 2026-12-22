#!/bin/bash
# Quick script to add scope to a task
# Usage: ./add-scope.sh <task_id> <domain>
# Example: ./add-scope.sh 10 example.com

TASK_ID=$1
DOMAIN=$2

if [ -z "$TASK_ID" ] || [ -z "$DOMAIN" ]; then
  echo "Usage: ./add-scope.sh <task_id> <domain>"
  echo "Example: ./add-scope.sh 10 example.com"
  exit 1
fi

echo "Adding scope for $DOMAIN to task $TASK_ID..."

docker exec artex-postgres-1 psql -U artex -d artex -c "
INSERT INTO task_scope (task_id, kind, domain, source, approved_by_operator)
VALUES
  ($TASK_ID, 'root_domain', '$DOMAIN', 'manual', true),
  ($TASK_ID, 'subdomain', '*.$DOMAIN', 'manual', true)
ON CONFLICT DO NOTHING;
"

echo "Done! Scope added:"
echo "  - $DOMAIN"
echo "  - *.$DOMAIN"
echo ""
echo "Restart ARTEX if needed: docker compose restart artex"
