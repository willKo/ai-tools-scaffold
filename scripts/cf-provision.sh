#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:?Usage: cf-provision.sh <dev|prod|review>}"

CF_API="${CF_API:?Set CF_API}"
CF_ORG="${CF_ORG:?Set CF_ORG}"

case "${ENVIRONMENT}" in
  dev) CF_SPACE="${CF_DEV_SPACE:-dev}" ;;
  prod) CF_SPACE="${CF_PROD_SPACE:-prod}" ;;
  review) CF_SPACE="${CF_REVIEW_SPACE:-review}" ;;
  *) echo "Unknown environment: ${ENVIRONMENT}" >&2; exit 2 ;;
esac

cf api "${CF_API}"
cf auth "${CF_USERNAME:-}" "${CF_PASSWORD:-}"
cf target -o "${CF_ORG}" -s "${CF_SPACE}"

MCPHUB_DB_SERVICE="${MCPHUB_DB_SERVICE:-mcphub-db}"
MCPHUB_DB_OFFERING="${MCPHUB_DB_OFFERING:?Set MCPHUB_DB_OFFERING}"
MCPHUB_DB_PLAN="${MCPHUB_DB_PLAN:?Set MCPHUB_DB_PLAN}"
SKILLHUB_DB_SERVICE="${SKILLHUB_DB_SERVICE:-skillhub-db}"
SKILLHUB_DB_OFFERING="${SKILLHUB_DB_OFFERING:?Set SKILLHUB_DB_OFFERING}"
SKILLHUB_DB_PLAN="${SKILLHUB_DB_PLAN:?Set SKILLHUB_DB_PLAN}"
SKILLHUB_REDIS_SERVICE="${SKILLHUB_REDIS_SERVICE:-skillhub-redis}"
SKILLHUB_REDIS_OFFERING="${SKILLHUB_REDIS_OFFERING:?Set SKILLHUB_REDIS_OFFERING}"
SKILLHUB_REDIS_PLAN="${SKILLHUB_REDIS_PLAN:?Set SKILLHUB_REDIS_PLAN}"

# TODO: Replace placeholder offering names with values from `cf marketplace`.
if ! cf service "${MCPHUB_DB_SERVICE}" >/dev/null 2>&1; then
  cf create-service "${MCPHUB_DB_OFFERING}" "${MCPHUB_DB_PLAN}" "${MCPHUB_DB_SERVICE}"
fi
if ! cf service "${SKILLHUB_DB_SERVICE}" >/dev/null 2>&1; then
  cf create-service "${SKILLHUB_DB_OFFERING}" "${SKILLHUB_DB_PLAN}" "${SKILLHUB_DB_SERVICE}"
fi
if ! cf service "${SKILLHUB_REDIS_SERVICE}" >/dev/null 2>&1; then
  cf create-service "${SKILLHUB_REDIS_OFFERING}" "${SKILLHUB_REDIS_PLAN}" "${SKILLHUB_REDIS_SERVICE}"
fi

# TODO: Provision skillhub-storage only after Object Storage offering and plan are confirmed.
