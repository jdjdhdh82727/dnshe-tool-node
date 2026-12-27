#!/usr/bin/env bash
set -euo pipefail

VERSION="${DNSHE_VERSION:-v1.0.0}"
BASE_URL="https://github.com/jdjdhdh82727/dnshe-tool-node/releases/download/${VERSION}"

detect_asset() {
  local os arch
  os="$(uname -s)"
  arch="$(uname -m)"

  case "$os" in
    Linux)
      case "$arch" in
        aarch64|arm64) echo "dnshe-tool-linux-arm64" ;;
        x86_64|amd64)  echo "dnshe-tool-linux-x86_64" ;;
        *) echo "Unsupported Linux architecture: $arch" >&2; exit 1 ;;
      esac
      ;;
    Darwin)
      case "$arch" in
        arm64|aarch64) echo "dnshe-tool-macos-arm64" ;;
        x86_64|amd64)  echo "dnshe-tool-macos-x86_64" ;;
        *) echo "Unsupported macOS architecture: $arch" >&2; exit 1 ;;
      esac
      ;;
    *)
      echo "Unsupported OS for install.sh: $os (use install.ps1 on Windows)" >&2
      exit 1
      ;;
  esac
}

download_file() {
  local url="$1"
  local dest="$2"

  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" -o "$dest"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$dest" "$url"
  else
    echo "Error: neither curl nor wget is installed." >&2
    exit 1
  fi
}

install_binary() {
  local src="$1"
  local bin_name="dnshe-tool"

  # Termux environment detection
  if [ -n "${TERMUX_VERSION:-}" ] || [[ "${PREFIX:-}" == *"com.termux"* ]]; then
    local termux_bin="${PREFIX:-/data/data/com.termux/files/usr}/bin"
    mkdir -p "$termux_bin"
    mv "$src" "$termux_bin/$bin_name"
    chmod +x "$termux_bin/$bin_name"
    echo "Installed successfully to $termux_bin/$bin_name (Termux)"
    return 0
  fi

  # Standard Unix install with sudo fallback to user bin
  local sys_dir="/usr/local/bin"
  if [ -w "$sys_dir" ]; then
    mv "$src" "$sys_dir/$bin_name"
    chmod +x "$sys_dir/$bin_name"
    echo "Installed successfully to $sys_dir/$bin_name"
  elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
    sudo mv "$src" "$sys_dir/$bin_name"
    sudo chmod +x "$sys_dir/$bin_name"
    echo "Installed successfully to $sys_dir/$bin_name"
  elif command -v sudo >/dev/null 2>&1 && sudo mv "$src" "$sys_dir/$bin_name" && sudo chmod +x "$sys_dir/$bin_name"; then
    echo "Installed successfully to $sys_dir/$bin_name"
  else
    local fallback_dir="$HOME/.local/bin"
    mkdir -p "$fallback_dir"
    mv "$src" "$fallback_dir/$bin_name"
    chmod +x "$fallback_dir/$bin_name"
    echo "Installed successfully to $fallback_dir/$bin_name (ensure $fallback_dir is in your PATH)"
  fi
}

ASSET="$(detect_asset)"
URL="${BASE_URL}/${ASSET}"
TMP_FILE="$(mktemp)"
trap 'rm -f "$TMP_FILE"' EXIT

echo "Downloading ${ASSET} from ${URL}..."
download_file "$URL" "$TMP_FILE"
chmod +x "$TMP_FILE"
install_binary "$TMP_FILE"
dnshe-tool --version || true
