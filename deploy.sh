#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="${APP_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)/project-scalecentric}"

cd "$SCRIPT_DIR"

REGION="$(terraform output -raw aws_region)"
REPOSITORY="$(terraform output -raw ecr_repository_url)"
CLUSTER="$(terraform output -raw ecs_cluster_name)"
SERVICE="$(terraform output -raw ecs_service_name)"
TASK_FAMILY="$(terraform output -raw ecs_task_family)"

if [[ -z "$REGION" || -z "$REPOSITORY" || -z "$CLUSTER" || -z "$SERVICE" || -z "$TASK_FAMILY" ]]; then
  echo "Terraform outputs are missing. Run terraform apply first." >&2
  exit 1
fi

if [[ ! -d "$APP_DIR" ]]; then
  echo "Application directory not found: $APP_DIR" >&2
  exit 1
fi

SHA="$(git -C "$APP_DIR" rev-parse --short=12 HEAD)"
TAG="deploy-${SHA}-$(date -u +%Y%m%d%H%M%S)"
IMAGE="$REPOSITORY:$TAG"

echo "Logging in to ECR..."
aws ecr get-login-password --region "$REGION" | docker login \
  --username AWS --password-stdin "$(echo "$REPOSITORY" | cut -d/ -f1)"

echo "Building $IMAGE..."
docker build --platform linux/amd64 -t "$IMAGE" -t "$REPOSITORY:latest" "$APP_DIR"

echo "Pushing $TAG..."
docker push "$IMAGE"
docker push "$REPOSITORY:latest"

TASK_DEFINITION="$(mktemp)"
NEW_TASK_DEFINITION="$(mktemp)"
trap 'rm -f "$TASK_DEFINITION" "$NEW_TASK_DEFINITION"' EXIT

aws ecs describe-task-definition \
  --region "$REGION" \
  --task-definition "$TASK_FAMILY" \
  --query taskDefinition \
  --output json >"$TASK_DEFINITION"

python3 - "$TASK_DEFINITION" "$NEW_TASK_DEFINITION" "$IMAGE" "$TASK_FAMILY" <<'PY'
import json
import sys

source, destination, image, family = sys.argv[1:]
with open(source, encoding="utf-8") as handle:
    task = json.load(handle)

for key in (
    "taskDefinitionArn",
    "revision",
    "status",
    "requiresAttributes",
    "compatibilities",
    "registeredAt",
    "registeredBy",
    "deregisteredAt",
):
    task.pop(key, None)

updated = False
for container in task["containerDefinitions"]:
    if container["name"] == family:
        container["image"] = image
        updated = True
        break

if not updated:
    raise SystemExit(f"Container named {family!r} was not found in the task definition.")

with open(destination, "w", encoding="utf-8") as handle:
    json.dump(task, handle)
PY

echo "Registering task definition..."
NEW_TASK_ARN="$(
  aws ecs register-task-definition \
    --region "$REGION" \
    --cli-input-json "file://$NEW_TASK_DEFINITION" \
    --query taskDefinition.taskDefinitionArn \
    --output text
)"

echo "Deploying $NEW_TASK_ARN..."
aws ecs update-service \
  --region "$REGION" \
  --cluster "$CLUSTER" \
  --service "$SERVICE" \
  --task-definition "$NEW_TASK_ARN" \
  --force-new-deployment

echo "Waiting for ECS deployment..."
aws ecs wait services-stable \
  --region "$REGION" \
  --cluster "$CLUSTER" \
  --services "$SERVICE"

echo "Deployment complete: $TAG"
