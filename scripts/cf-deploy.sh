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
SCANNER_APP="skillhub-scanner${APP_SUFFIX}"

cf push "${MCPHUB_APP}" -f cf/mcphub.yml --docker-image "${MCPHUB_IMAGE:?Set MCPHUB_IMAGE}" --no-start
cf bind-service "${MCPHUB_APP}" "mcphub-db${APP_SUFFIX}"
cf set-env "${MCPHUB_APP}" MCPHUB_HOST "0.0.0.0"
cf set-env "${MCPHUB_APP}" MCPHUB_CREDENTIAL_ENCRYPTION_KEY "${MCPHUB_CREDENTIAL_ENCRYPTION_KEY:?Set MCPHUB_CREDENTIAL_ENCRYPTION_KEY}"
cf start "${MCPHUB_APP}"

cf push "${SCANNER_APP}" -f cf/skillhub-scanner.yml --docker-image "${SKILLHUB_SCANNER_IMAGE:?Set SKILLHUB_SCANNER_IMAGE}" --no-start
if [ -n "${SKILL_SCANNER_LLM_BASE_URL:-}" ] && [ "${SKILL_SCANNER_LLM_BASE_URL}" != "TODO_OPTIONAL_FULL_URL_OVERRIDE" ]; then
  cf set-env "${SCANNER_APP}" SKILL_SCANNER_LLM_BASE_URL "${SKILL_SCANNER_LLM_BASE_URL}"
elif [ -n "${SKILL_SCANNER_LLM_HOST:-}" ] && [ -n "${SKILL_SCANNER_LLM_PORT:-}" ]; then
  FULL_LLM_URL="${SKILL_SCANNER_LLM_HOST}:${SKILL_SCANNER_LLM_PORT}${SKILL_SCANNER_LLM_BASE_PATH:-}"
  cf set-env "${SCANNER_APP}" SKILL_SCANNER_LLM_BASE_URL "${FULL_LLM_URL}"
fi
if [ -n "${SKILL_SCANNER_LLM_MODEL:-}" ]; then
  cf set-env "${SCANNER_APP}" SKILL_SCANNER_LLM_MODEL "${SKILL_SCANNER_LLM_MODEL}"
fi
if [ -n "${SKILL_SCANNER_LLM_API_KEY:-}" ]; then
  cf set-env "${SCANNER_APP}" SKILL_SCANNER_LLM_API_KEY "${SKILL_SCANNER_LLM_API_KEY}"
fi
cf start "${SCANNER_APP}"
cf map-route "${SCANNER_APP}" apps.internal --hostname "skillhub-scanner${APP_SUFFIX}"

cf push "${BACKEND_APP}" -f cf/skillhub-backend.yml --docker-image "${SKILLHUB_BACKEND_IMAGE:?Set SKILLHUB_BACKEND_IMAGE}" --no-start
cf bind-service "${BACKEND_APP}" "skillhub-db${APP_SUFFIX}"
if [ "${SKILLHUB_REDIS_REQUIRED:-false}" = "true" ]; then
  cf bind-service "${BACKEND_APP}" "skillhub-redis${APP_SUFFIX}"
fi
cf bind-service "${BACKEND_APP}" "skillhub-storage${APP_SUFFIX}"
cf set-env "${BACKEND_APP}" SKILLHUB_SECURITY_SCANNER_URL "http://skillhub-scanner${APP_SUFFIX}.apps.internal:8000"
# TODO: Verify Spring's CF PORT binding. Set SERVER_PORT/PORT only after release tests.
cf start "${BACKEND_APP}"
cf map-route "${BACKEND_APP}" apps.internal --hostname "skillhub-backend${APP_SUFFIX}"

cf push "${WEB_APP}" -f cf/skillhub-web.yml --docker-image "${SKILLHUB_WEB_IMAGE:?Set SKILLHUB_WEB_IMAGE}" --no-start
cf set-env "${WEB_APP}" SKILLHUB_API_UPSTREAM "http://skillhub-backend${APP_SUFFIX}.apps.internal:8080"
cf start "${WEB_APP}"

# Internal routes are only reachable by apps with an explicit network policy.
cf add-network-policy "${BACKEND_APP}" --destination "${SCANNER_APP}" --protocol tcp --port 8000
cf add-network-policy "${WEB_APP}" --destination "${BACKEND_APP}" --protocol tcp --port 8080
