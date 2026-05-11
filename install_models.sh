#!/bin/bash
set -euo pipefail

WORKSPACE_DIR="${WORKSPACE_DIR:-/workspace}"
MANIFEST_FILE="${FEDDA_MODEL_MANIFEST:-/opt/fedda/models.txt}"
FORCE_MODEL_SYNC="${FORCE_MODEL_SYNC:-0}"
SKIP_MODEL_SYNC="${SKIP_MODEL_SYNC:-0}"
CURL_RETRIES="${FEDDA_MODEL_RETRIES:-5}"

if [ "${SKIP_MODEL_SYNC}" = "1" ]; then
  echo "[fedda] model sync skipped"
  exit 0
fi

if [ ! -f "${MANIFEST_FILE}" ]; then
  echo "[fedda] no model manifest found"
  exit 0
fi

download_one() {
  local url="$1"
  local relative_dir="$2"
  local filename_override="${3:-}"
  local filename
  local target_dir
  local target_path
  local part_path

  if [ -n "${filename_override}" ]; then
    filename="${filename_override}"
  else
    filename="$(basename "${url%%\?*}")"
  fi

  target_dir="${WORKSPACE_DIR}/${relative_dir}"
  target_path="${target_dir}/${filename}"
  part_path="${target_path}.part"

  mkdir -p "${target_dir}"

  if [ "${FORCE_MODEL_SYNC}" != "1" ] && [ -s "${target_path}" ]; then
    echo "[fedda] model present: ${relative_dir}/${filename}"
    return 0
  fi

  echo "[fedda] downloading ${relative_dir}/${filename}"
  curl \
    --fail \
    --location \
    --retry "${CURL_RETRIES}" \
    --retry-all-errors \
    --continue-at - \
    --output "${part_path}" \
    "${url}"

  mv -f "${part_path}" "${target_path}"
}

while IFS='|' read -r url relative_dir filename_override; do
  [[ -z "${url}" ]] && continue
  [[ "${url}" =~ ^# ]] && continue
  download_one "${url}" "${relative_dir}" "${filename_override:-}"
done < "${MANIFEST_FILE}"

