#!/usr/bin/env bash

set -euo pipefail

badminton_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# Activate the shared Isaac Lab environment without changing which branch is
# installed as an editable Python package.
source "${badminton_root}/env.sh"

# Both the training and test branches provide a package named
# `badmintonlab_game`.  Put this branch first for this process only so the
# `BadmintonLab-Game-Play` task is registered from the test branch.
export PYTHONPATH="${badminton_root}/source/badmintonlab_game${PYTHONPATH:+:${PYTHONPATH}}"

# This machine exposes the same NVIDIA GPU through two Vulkan ICD files.  Use
# the EGL ICD by default for headless Isaac Sim to avoid duplicate GPU
# detection.  Set BADMINTON_VULKAN_ICD to override it on another machine.
badminton_vulkan_icd="${BADMINTON_VULKAN_ICD:-/etc/vulkan/icd.d/my_nvidia_icd.json}"
if [[ -f "${badminton_vulkan_icd}" ]]; then
    export VK_DRIVER_FILES="${badminton_vulkan_icd}"
    export VK_ICD_FILENAMES="${badminton_vulkan_icd}"
else
    echo "[WARN] Vulkan ICD file not found: ${badminton_vulkan_icd}" >&2
    echo "[WARN] Continuing with the system Vulkan configuration." >&2
fi

player0_checkpoint="${PLAYER0_CHECKPOINT:-${badminton_root}/policy.pt}"
player1_checkpoint="${PLAYER1_CHECKPOINT:-${badminton_root}/policy.pt}"
num_envs="${NUM_ENVS:-1}"
num_rallies="${NUM_RALLIES:-10}"

for checkpoint in "${player0_checkpoint}" "${player1_checkpoint}"; do
    if [[ ! -f "${checkpoint}" ]]; then
        echo "[ERROR] Checkpoint not found: ${checkpoint}" >&2
        exit 1
    fi
done

echo "[INFO] Test branch: ${badminton_root}"
echo "[INFO] Player 0: ${player0_checkpoint}"
echo "[INFO] Player 1: ${player1_checkpoint}"
echo "[INFO] Courts: ${num_envs}; rallies: ${num_rallies}"

exec python "${badminton_root}/scripts/rsl_rl/play.py" \
    --player0_checkpoint "${player0_checkpoint}" \
    --player1_checkpoint "${player1_checkpoint}" \
    --num_envs "${num_envs}" \
    --num_rallies "${num_rallies}" \
    "$@"
