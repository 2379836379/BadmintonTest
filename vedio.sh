#!/usr/bin/env bash

set -euo pipefail

badminton_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# Activate Isaac Lab without changing the editable installation used by the
# training branch.
source "${badminton_root}/env.sh"

# Force this process to import badmintonlab_game from the test branch.
export PYTHONPATH="${badminton_root}/source/badmintonlab_game${PYTHONPATH:+:${PYTHONPATH}}"

# Select one NVIDIA Vulkan ICD for headless rendering.  This avoids duplicate
# GPU detection on the current machine.  Override it when needed with
# BADMINTON_VULKAN_ICD=/path/to/nvidia_icd.json.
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
num_rallies="${NUM_RALLIES:-10}"
video_length="${VIDEO_LENGTH:-1000}"
video_output="${VIDEO_OUTPUT:-${badminton_root}/outputs/videos/policy_test.mp4}"

for checkpoint in "${player0_checkpoint}" "${player1_checkpoint}"; do
    if [[ ! -f "${checkpoint}" ]]; then
        echo "[ERROR] Checkpoint not found: ${checkpoint}" >&2
        exit 1
    fi
done

echo "[INFO] Test branch: ${badminton_root}"
echo "[INFO] Player 0: ${player0_checkpoint}"
echo "[INFO] Player 1: ${player1_checkpoint}"
echo "[INFO] Rallies: ${num_rallies}; maximum video frames: ${video_length}"
echo "[INFO] Video output: ${video_output}"

exec python "${badminton_root}/scripts/rsl_rl/render.py" \
    --player0_checkpoint "${player0_checkpoint}" \
    --player1_checkpoint "${player1_checkpoint}" \
    --num_rallies "${num_rallies}" \
    --video_length "${video_length}" \
    --output "${video_output}" \
    "$@"
