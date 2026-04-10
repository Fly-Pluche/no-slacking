#!/bin/bash
# =============================================================================
# install-skill.sh — install or link no-slacking into user skill directories
# =============================================================================

set -euo pipefail

TARGET="all"
MODE="symlink"
FORCE=0
SKILL_NAME="no-slacking"
SKILL_DIR_NAME="no-slacking"
SOURCE_DIR=$(cd "$(dirname "$0")/.." && pwd)

usage() {
    cat <<'EOF'
install-skill.sh — install or link no-slacking into user skill directories

Usage:
  bash install-skill.sh [OPTIONS]

Options:
  --target TARGET  codex|claude|all (default: all)
  --mode MODE      symlink|copy (default: symlink)
  --force          Replace an existing installation
  -h, --help       Show this help message
EOF
}

install_one() {
    local base_dir="$1"
    local destination="$base_dir/$SKILL_DIR_NAME"

    mkdir -p "$base_dir"

    if [ -e "$destination" ] || [ -L "$destination" ]; then
        if [ "$FORCE" -ne 1 ]; then
            echo "Destination already exists: $destination" >&2
            echo "Re-run with --force to replace it." >&2
            return 1
        fi
        rm -rf "$destination"
    fi

    case "$MODE" in
        symlink)
            ln -s "$SOURCE_DIR" "$destination"
            ;;
        copy)
            cp -R "$SOURCE_DIR" "$destination"
            ;;
        *)
            echo "Unsupported mode: $MODE" >&2
            return 1
            ;;
    esac

    echo "Installed $SKILL_NAME to $destination"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --target)
            TARGET="$2"
            shift 2
            ;;
        --mode)
            MODE="$2"
            shift 2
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
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

case "$TARGET" in
    codex)
        install_one "$HOME/.codex/skills"
        ;;
    claude)
        install_one "$HOME/.claude/skills"
        ;;
    all)
        install_one "$HOME/.codex/skills"
        install_one "$HOME/.claude/skills"
        ;;
    *)
        echo "Unsupported target: $TARGET" >&2
        exit 1
        ;;
esac
