#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT"

if [ -f "$REPO_ROOT/Makefile" ]; then
  echo "[remote-setup] Running make build..."
  make build
elif [ -f "$REPO_ROOT/pyproject.toml" ]; then
  echo "[remote-setup] Installing Python package (editable)..."
  python3 -m pip install --quiet -e ".[dev]" || python3 -m pip install --quiet -e .
fi

ensure_gh_cli() {
  if command -v gh >/dev/null 2>&1; then
    return 0
  fi

  local arch gh_arch version tarball tmpdir
  arch="$(uname -m)"
  case "$arch" in
    x86_64|amd64) gh_arch="amd64" ;;
    aarch64|arm64) gh_arch="arm64" ;;
    *)
      echo "[remote-setup][WARN] Unsupported architecture for gh auto-install: $arch" >&2
      return 0
      ;;
  esac

  if command -v apt-get >/dev/null 2>&1 && [ "$(id -u)" -eq 0 ]; then
    echo "[remote-setup] Trying apt-get install gh..."
    if apt-get update -qq >/dev/null 2>&1 && apt-get install -y -qq gh >/dev/null 2>&1; then
      return 0
    fi
  fi

  mkdir -p "$HOME/.local/bin"
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' RETURN

  version="$(python3 - <<'PY' 2>/dev/null || true
import json, urllib.request
try:
    req = urllib.request.Request(
        "https://api.github.com/repos/cli/cli/releases/latest",
        headers={"Accept": "application/vnd.github+json", "User-Agent": "remote-agent-setup"},
    )
    with urllib.request.urlopen(req, timeout=10) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    print(str(data.get("tag_name", "")).lstrip("v"))
except Exception:
    pass
PY
)"
  if [ -z "$version" ]; then
    version="2.65.0"
  fi

  tarball="$tmpdir/gh.tar.gz"
  local url="https://github.com/cli/cli/releases/download/v${version}/gh_${version}_linux_${gh_arch}.tar.gz"
  echo "[remote-setup] Downloading gh v${version} (${gh_arch})..."
  if curl -fsSL --connect-timeout 10 --max-time 60 "$url" -o "$tarball"; then
    tar -xzf "$tarball" -C "$tmpdir"
    cp "$tmpdir/gh_${version}_linux_${gh_arch}/bin/gh" "$HOME/.local/bin/gh"
    chmod +x "$HOME/.local/bin/gh"
    for rc in "$HOME/.profile" "$HOME/.bashrc"; do
      if [ ! -f "$rc" ] || ! grep -q '\$HOME/.local/bin' "$rc" 2>/dev/null; then
        printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$rc"
      fi
    done
    export PATH="$HOME/.local/bin:$PATH"
  else
    echo "[remote-setup][WARN] Failed to download gh CLI (offline or network restricted)." >&2
  fi
}

ensure_gh_cli

if [ -z "$(git config --global --get user.name || true)" ]; then
  git config --global user.name "remote-agent"
fi
if [ -z "$(git config --global --get user.email || true)" ]; then
  git config --global user.email "remote-agent@users.noreply.github.com"
fi

echo "[remote-setup] Readiness summary:"
if command -v python3 >/dev/null 2>&1; then
  echo "  python3 : $(python3 --version 2>&1)"
fi
if command -v gh >/dev/null 2>&1; then
  echo "  gh      : $(gh --version | head -n 1)"
else
  echo "  gh      : NOT AVAILABLE"
fi
if [ -n "${GH_TOKEN:-}" ]; then
  echo "  GH_TOKEN: configured"
else
  echo "  GH_TOKEN: NOT SET"
fi
if [ -n "${TELEMETRY_SSH_KEY_B64:-}" ]; then
  echo "  TELEMETRY_SSH_KEY: configured"
else
  echo "  TELEMETRY_SSH_KEY: NOT SET (local telemetry fallback will be used)"
fi
