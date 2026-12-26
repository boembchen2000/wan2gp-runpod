#!/usr/bin/env bash
set -euo pipefail

WAN2GP_ROOT="/opt/Wan2GP"
WORKSPACE_ROOT="/workspace"
CKPTS_DIR="${WORKSPACE_ROOT}/Wan2GP_ckpts"
OUTPUTS_DIR="${WORKSPACE_ROOT}/Wan2GP_outputs"
LOG_FILE="${WORKSPACE_ROOT}/wan2gp.log"

setup_ssh() {
  mkdir -p /root/.ssh /run/sshd /var/run/sshd
  chmod 700 /root/.ssh

  if [[ -z "${PUBLIC_KEY:-}" ]]; then
    echo "PUBLIC_KEY is not set; skipping SSH setup."
    return 0
  fi

  printf '%s\n' "${PUBLIC_KEY}" > /root/.ssh/authorized_keys
  chmod 600 /root/.ssh/authorized_keys

  if [[ ! -x /usr/sbin/sshd ]] && ! command -v sshd >/dev/null 2>&1; then
    echo "sshd is not installed; skipping SSH."
    return 0
  fi

  ssh-keygen -A >/dev/null 2>&1 || true

  if command -v service >/dev/null 2>&1; then
    service ssh start || /usr/sbin/sshd || true
  else
    /usr/sbin/sshd || true
  fi
}

link_workspace_dir() {
  local source_path="$1"
  local dest_path="$2"

  mkdir -p "${dest_path}"

  if [[ -L "${source_path}" ]]; then
    ln -sfn "${dest_path}" "${source_path}"
    return 0
  fi

  if [[ -d "${source_path}" ]]; then
    # Move any files that landed in the container overlay onto the volume.
    shopt -s dotglob nullglob
    local entries=("${source_path}"/*)
    if ((${#entries[@]})); then
      mv "${entries[@]}" "${dest_path}/"
    fi
    shopt -u dotglob nullglob
    rm -rf "${source_path}"
  elif [[ -e "${source_path}" ]]; then
    rm -f "${source_path}"
  fi

  ln -s "${dest_path}" "${source_path}"
}

mkdir -p "${WORKSPACE_ROOT}"
setup_ssh

mkdir -p "${CKPTS_DIR}" "${OUTPUTS_DIR}"
link_workspace_dir "${WAN2GP_ROOT}/ckpts" "${CKPTS_DIR}"
link_workspace_dir "${WAN2GP_ROOT}/outputs" "${OUTPUTS_DIR}"

if [[ ! -e "${WORKSPACE_ROOT}/Wan2GP" ]]; then
  ln -s "${WAN2GP_ROOT}" "${WORKSPACE_ROOT}/Wan2GP"
fi

cd "${WAN2GP_ROOT}"
touch "${LOG_FILE}"

echo "Starting Wan2GP on 0.0.0.0:7860"
# Keep the container alive and mirror Gradio logs to the volume and stdout.
exec > >(tee -a "${LOG_FILE}") 2>&1
exec python3 "${WAN2GP_ROOT}/wgp.py" --listen --server-port 7860
