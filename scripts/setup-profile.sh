#!/usr/bin/env bash
# Install what the profile needs. Everything here is generic and its output is safe to be public.
set -euo pipefail
HYPERFRAMES_VERSION="${HYPERFRAMES_VERSION:-0.8.192}"
apt_updated=0
apt_update_once() {
  if [[ "$apt_updated" -eq 0 ]]; then
    sudo apt-get update -qq >/dev/null
    apt_updated=1
  fi
}
apt_install() {
  apt_update_once
  sudo apt-get install -y -qq --no-install-recommends "$@" >/dev/null
}
has_candidate() {
  LC_ALL=C apt-cache policy "$1" 2>/dev/null | awk '/^[[:space:]]*Candidate:/ { ok = ($2 != "(none)" && $2 != "") } END { exit !ok }'
}

case "$PROFILE" in
  hyperframes)
    apt_update_once
    required=(ffmpeg fonts-liberation fonts-noto-core fonts-noto-color-emoji)
    # Optional Chrome shared libraries whose t64 names differ across Ubuntu releases.
    candidates=(
      libnss3 libatk-bridge2.0-0t64 libatk1.0-0t64 libgbm1 libasound2t64 libxkbcommon0 libxdamage1
      libxrandr2 libcups2t64 libpango-1.0-0 libcairo2 libxcomposite1 libxfixes3 libnspr4 libdrm2
      libatspi2.0-0t64 libxshmfence1 libx11-xcb1
    )
    available=()
    for p in "${candidates[@]}"; do
      if has_candidate "$p"; then
        available+=("$p")
      else
        echo "skipped package $p"
      fi
    done
    apt_install "${required[@]}" "${available[@]}"
    # Version is pinned via HYPERFRAMES_VERSION in .github/workflows/job.yml.
    (cd "$RUNNER_TEMP" && npx --yes "hyperframes@${HYPERFRAMES_VERSION}" browser ensure)
    ;;
  ffmpeg)
    apt_install ffmpeg fonts-liberation fonts-noto-core
    ;;
  python)
    apt_install python3 python3-pip python3-venv ffmpeg
    ;;
  node)
    ;;
  *)
    echo "::error::unknown profile"; exit 1 ;;
esac
echo "profile $PROFILE ready"
