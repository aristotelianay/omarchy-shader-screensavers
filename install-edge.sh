#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/aristotelianay/omarchy-shader-screensavers.git"
SCENES=(aether prism eclipse topograph monolith)
MARKER=".omarchy-shader-pack"

DEST="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/screensavers"
FORCE=0

usage() {
  cat <<'EOF'
Usage: install-edge.sh [--dest <dir>] [--force]

Installs the five standalone Omarchy edge shader screensavers
(aether, prism, eclipse, topograph, monolith) for individual selection.

Options:
  --dest <dir>  Target screensavers directory (default: ${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/screensavers)
  --force       Overwrite existing unrelated folders at the destination
  -h, --help    Show this help message
EOF
}

while (($# > 0)); do
  case "$1" in
    --dest)
      if (($# < 2)) || [[ -z "$2" ]]; then
        printf 'Error: --dest requires a directory path\n' >&2
        exit 2
      fi
      DEST="$2"
      shift 2
      ;;
    --dest=*)
      DEST="${1#--dest=}"
      if [[ -z "$DEST" ]]; then
        printf 'Error: --dest requires a directory path\n' >&2
        exit 2
      fi
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Error: unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

SCRIPT_SOURCE="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
if [[ -n "$SCRIPT_SOURCE" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_SOURCE")" && pwd)"
fi

STAGING_DIR=""
cleanup() {
  if [[ -n "$STAGING_DIR" && -d "$STAGING_DIR" ]]; then
    rm -rf "$STAGING_DIR"
  fi
}
trap cleanup EXIT

if [[ -n "$SCRIPT_DIR" && -f "${SCRIPT_DIR}/screensavers/aether/Screensaver.qml" ]]; then
  SOURCE_ROOT="$SCRIPT_DIR"
else
  if ! command -v git >/dev/null 2>&1; then
    printf 'Error: git is required for remote installation\n' >&2
    exit 1
  fi
  STAGING_DIR="$(mktemp -d)"
  git clone --depth 1 --quiet "$REPO_URL" "$STAGING_DIR"
  SOURCE_ROOT="$STAGING_DIR"
fi

for scene in "${SCENES[@]}"; do
  if [[ ! -d "${SOURCE_ROOT}/screensavers/${scene}" ]]; then
    printf 'Error: missing scene directory: %s/screensavers/%s\n' "$SOURCE_ROOT" "$scene" >&2
    exit 1
  fi
  target="${DEST}/${scene}"
  if [[ -e "$target" && ! ( -d "$target" && -f "${target}/${MARKER}" ) && $FORCE -ne 1 ]]; then
    printf 'Error: refusing to overwrite unrelated existing path: %s (re-run with --force to replace)\n' "$target" >&2
    exit 1
  fi
done

mkdir -p "$DEST"

for scene in "${SCENES[@]}"; do
  target="${DEST}/${scene}"
  if [[ -e "$target" ]]; then
    rm -rf "$target"
  fi
  cp -R "${SOURCE_ROOT}/screensavers/${scene}" "$target"
  printf 'omarchy-shader-screensavers\n' > "${target}/${MARKER}"
done

printf 'Installed %d screensavers into %s:\n' "${#SCENES[@]}" "$DEST"
printf '  %s\n' "${SCENES[@]}"
printf '\nSelect a scene with:\n'
printf '  omarchy screensaver set aether\n'
printf '(or: prism, eclipse, topograph, monolith)\n'
