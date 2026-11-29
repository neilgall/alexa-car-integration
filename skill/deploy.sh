#!/usr/bin/env bash
# Deploys the skill manifest and interaction model. The Lambda itself is
# deployed by Terraform (infra/), so only the `skill-metadata` target is used.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"

if [ ! -f ask-resources.json ]; then
  echo "skill/ask-resources.json missing. Run: python3 skill/export.py <skill-id>" >&2
  exit 1
fi

ask deploy --target skill-metadata
