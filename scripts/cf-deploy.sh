#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:?Usage: cf-deploy.sh <dev|prod|review>}"
APP_SUFFIX="${2:-}"

case "${ENVIRONMENT}" in
  dev) CF_SPACE="${CF_DEV_SPACE:-dev}" ;;
  prod) CF_SPACE="${CF_PROD_SPACE:-prod}" ;;
  review) CF_SPACE="${CF_REVIEW_SPACE:-review}" ;;
  *) echo "Unknown environment: ${ENVIRONMENT}" >&2; exit 2 ;;
esac

cf api "${CF_API:?Set CF_API}"
cf auth "${CF_USERNAME:-}" "${CF_PASSWORD:-}"
cf target -o "${CF_ORG:?Set CF_ORG}" -s "${CF_SPACE}"

MCPHUB_APP="mcphub${APP_SUFFIX}"
BACKEND_APP="skillhub-backend${APP_SUFFIX}"
WEB_APP="skillhub-web${APP_SUFFIX}"

cf push "${MCPHUB_APP}" -f cf/mcphub.yml --docker-image "${MCPHUB_IMAGE:?Set MCPHUB_IMAGE}" --no-start
cf bind-service "${MCPHUB_APP}" "mcphub-db"
cf set-env "${MCPHUB_APP}" MCPHUB_CREDENTIAL_ENCRYPTION_KEY "${MCPHUB_CREDENTIAL_ENCRYPTION_KEY:?Set MCPHUB_CREDENTIAL_ENCRYPTION_KEY}"
cf start "${MCPHUB_APP}"

cf push "${BACKEND_APP}" -f cf/skillhub-backend.yml --docker-image "${SKILLHUB_BACKEND_IMAGE:?Set SKILLHUB_BACKEND_IMAGE}" --no-start
cf bind-service "${BACKEND_APP}" "skillhub-db"
cf bind-service "${BACKEND_APP}" "skillhub-redis"
cf bind-service "${BACKEND_APP}" "skillhub-storage"
cf start "${BACKEND_APP}"

cf push "${WEB_APP}" -f cf/skillhub-web.yml --docker-image "${SKILLHUB_WEB_IMAGE:?Set SKILLHUB_WEB_IMAGE}"

# TODO: Deploy scanner as a separate app and configure backend-to-scanner connectivity.
