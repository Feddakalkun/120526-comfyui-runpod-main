#!/bin/bash
set -euo pipefail

COMFY_DIR="/opt/ComfyUI"
CUSTOM_NODES_DIR="${COMFY_DIR}/custom_nodes"
MANIFEST_FILE="/opt/fedda/custom_nodes.txt"

mkdir -p "${CUSTOM_NODES_DIR}"

clone_and_pin() {
  local repo_url="$1"
  local dir_name="$2"
  local commit_sha="${3:-}"

  if [ -d "${CUSTOM_NODES_DIR}/${dir_name}/.git" ]; then
    echo "[fedda] ${dir_name} already present"
    return 0
  fi

  echo "[fedda] cloning ${dir_name}"
  git clone --depth 1 "${repo_url}" "${CUSTOM_NODES_DIR}/${dir_name}"

  if [ -n "${commit_sha}" ]; then
    cd "${CUSTOM_NODES_DIR}/${dir_name}"
    git fetch --depth 1 origin "${commit_sha}" || git fetch origin "${commit_sha}"
    git checkout "${commit_sha}"
  fi
}

install_requirements_if_present() {
  local dir_name="$1"
  local req_file="${CUSTOM_NODES_DIR}/${dir_name}/requirements.txt"
  if [ -f "${req_file}" ]; then
    echo "[fedda] installing requirements for ${dir_name}"
    python3 -m pip install -r "${req_file}" || true
  fi
}

if [ ! -f "${MANIFEST_FILE}" ]; then
  echo "[fedda] no custom_nodes manifest found"
  exit 0
fi

while IFS='|' read -r repo_url dir_name commit_sha; do
  [[ -z "${repo_url}" ]] && continue
  [[ "${repo_url}" =~ ^# ]] && continue
  clone_and_pin "${repo_url}" "${dir_name}" "${commit_sha:-}"
  install_requirements_if_present "${dir_name}"
done < "${MANIFEST_FILE}"
