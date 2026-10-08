#!/bin/bash
# ==============================================================
# Zonetic Installer — Linux / Termux (Android)
#
# Default: sparse checkout — downloads only src/zonc/*, scripts/*
# Complete: run with --full to get the entire source tree.
#
# Usage:
#   bash install.sh
#   bash install.sh --full
#   bash <(curl -sSL https://raw.githubusercontent.com/alve-dev/zonetic-compiler/refs/heads/main/install_scripts/install.sh)
#   bash <(curl -sSL https://raw.githubusercontent.com/alve-dev/zonetic-compiler/refs/heads/main/install_scripts/install.sh) --full
# ==============================================================

# ------------------------------------------------------------------
# Arguments
# ------------------------------------------------------------------
FULL=0
for arg in "$@"; do
    case "$arg" in
        -f|--full) FULL=1 ;;
        -h|--help)
            echo "Usage: bash install.sh [--full]"
            echo "  --full, -f   Download the entire source tree (for contributors)"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg"
            echo "Usage: bash install.sh [--full]"
            exit 1
            ;;
    esac
done

# ------------------------------------------------------------------
# Constants
# ------------------------------------------------------------------
ZONC_REPO="https://github.com/alve-dev/zonetic-lang-tree-walker-version.git"
ZONVM_REPO="https://github.com/alve-dev/zonetic-vm.git"

INSTALL_DIR="$HOME/.zonetic"
ZONC_DIR="$INSTALL_DIR/.zonc"
ZONVM_DIR="$INSTALL_DIR/.zonvm"
LAUNCHER="$ZONC_DIR/scripts/zon_launcher.sh"

# ------------------------------------------------------------------
# ANSI colors
# ------------------------------------------------------------------
GREEN="\033[32m"
RED="\033[31m"
YELLOW="\033[33m"
CYAN="\033[36m"
RESET="\033[0m"

# ------------------------------------------------------------------
# Zonny faces
#   NEUTRAL  [ o_o]   — working / info
#   SUCCESS  [ ^_^]   — step completed
#   DONE     [ ⌐■_■]b — everything finished
#   ERROR    [ x_x]   — fatal error
#   PROMPT   [ o_0]   — asking the user something
# ------------------------------------------------------------------
FACE_NEUTRAL="[ o_o]"
FACE_SUCCESS="${GREEN}[ ^_^]${RESET}"
FACE_DONE="${CYAN}[ ⌐■_■]b${RESET}"
FACE_ERROR="${RED}[ x_x]${RESET}"
FACE_PROMPT="${YELLOW}[ o_0]${RESET}"

# ------------------------------------------------------------------
# Output helpers
# ------------------------------------------------------------------
info()    { echo -e "$FACE_NEUTRAL $1"; }
success() { echo -e "$FACE_SUCCESS $1"; }
done_()   { echo -e "$FACE_DONE $1"; }
err()     { echo -e "$FACE_ERROR $1"; exit 1; }
separator() { echo ""; echo "------------------------------------------------"; echo ""; }

# ------------------------------------------------------------------
# Platform detection
# ------------------------------------------------------------------
detect_platform() {
    if [ -d "/data/data/com.termux/files/usr" ]; then
        PLATFORM="Termux"
        BIN_DIR="$PREFIX/bin"
        SUDO=""
        PKG_UPDATE="pkg update -y"
        PKG_INSTALL="pkg install -y"
        GXX_PKG="clang"          # Termux provides g++ through clang
    else
        PLATFORM="Linux"
        BIN_DIR="/usr/local/bin"
        SUDO="sudo"
        GXX_PKG="g++"

        if command -v apt &> /dev/null; then
            PKG_UPDATE="sudo apt update -y"
            PKG_INSTALL="sudo apt install -y"
        elif command -v dnf &> /dev/null; then
            PKG_UPDATE="true"
            PKG_INSTALL="sudo dnf install -y"
            GXX_PKG="gcc-c++"
        elif command -v pacman &> /dev/null; then
            PKG_UPDATE="sudo pacman -Sy"
            PKG_INSTALL="sudo pacman -S --noconfirm"
            GXX_PKG="gcc"
        else
            PKG_UPDATE="true"
            PKG_INSTALL=""
        fi
    fi
}

# ------------------------------------------------------------------
# Helper: read a y/n answer, retrying until valid input is given
# ------------------------------------------------------------------
ask_yn() {
    local prompt="$1"
    local answer=""

    read -p "$(echo -e "$FACE_PROMPT $prompt ") " answer </dev/tty
    answer=$(echo "$answer" | tr '[:upper:]' '[:lower:]')

    while [[ "$answer" != "y" && "$answer" != "n" ]]; do
        read -p "$(echo -e "$FACE_PROMPT Are you feeling okay? I need a (y/n), don't fail me now ") " answer </dev/tty
        answer=$(echo "$answer" | tr '[:upper:]' '[:lower:]')
    done

    echo "$answer"
}

# ------------------------------------------------------------------
# Helper: ensure a tool is installed, offering to install it if missing
#   $1 = command to look for, $2 = package name to install
# ------------------------------------------------------------------
require_tool() {
    local cmd="$1"
    local pkg="$2"

    if command -v "$cmd" &> /dev/null; then
        success "$cmd is ready."
        return 0
    fi

    info "'$cmd' not found."
    local answer
    answer=$(ask_yn "'$cmd' is missing. Install it now? (y/n)")

    if [[ "$answer" != "y" ]]; then
        err "'$cmd' is required. Aborting setup."
    fi

    if [ -z "$PKG_INSTALL" ]; then
        err "No supported package manager found. Install '$cmd' manually and run this script again."
    fi

    info "Installing '$cmd'..."
    $PKG_UPDATE > /dev/null 2>&1
    $PKG_INSTALL "$pkg" > /dev/null 2>&1

    if ! command -v "$cmd" &> /dev/null; then
        err "Failed to install '$cmd'. Install it manually and run this script again."
    fi
    success "$cmd installed."
}

# ------------------------------------------------------------------
# Handle existing installation directory
# ------------------------------------------------------------------
check_install_dir() {
    if [ ! -d "$INSTALL_DIR" ]; then
        return 0
    fi

    local file_count
    file_count=$(ls -A "$INSTALL_DIR" 2>/dev/null | wc -l)

    if [ "$file_count" -gt 0 ]; then
        info "$INSTALL_DIR is not empty ($file_count files found)."
        local answer
        answer=$(ask_yn "Overwrite its contents? (y/n)")

        if [[ "$answer" == "y" ]]; then
            info "Cleaning directory..."
            # find also removes hidden entries (.zonc, .zonvm), which a plain /* would skip
            find "${INSTALL_DIR:?}" -mindepth 1 -delete
        else
            done_ "Installation cancelled."
            exit 0
        fi
    fi
}

# ------------------------------------------------------------------
# Repository syncing
# ------------------------------------------------------------------
init_remote() {
    local dir="$1"
    local url="$2"

    git -C "$dir" init -q || err "git init failed in $dir"

    if git -C "$dir" remote | grep -qx "origin"; then
        git -C "$dir" remote set-url origin "$url"
    else
        git -C "$dir" remote add origin "$url"
    fi
}

sync_compiler_sparse() {
    info "Syncing compiler with GitHub (sparse checkout)..."
    init_remote "$ZONC_DIR" "$ZONC_REPO"
    git -C "$ZONC_DIR" config core.sparseCheckout true

    mkdir -p "$ZONC_DIR/.git/info"
    {
        echo "src/zonc/*"
        echo "scripts/*"
        echo ".gitignore"
    } > "$ZONC_DIR/.git/info/sparse-checkout"

    if ! git -C "$ZONC_DIR" pull origin main --rebase -q; then
        err "Failed to sync compiler repository."
    fi
    success "Compiler downloaded."
}

sync_compiler_full() {
    info "Cloning full compiler..."
    # git clone needs the target to be absent or empty
    rm -rf "$ZONC_DIR"
    if ! git clone "$ZONC_REPO" "$ZONC_DIR" -q; then
        err "Failed to clone compiler repository."
    fi
    success "Compiler downloaded."
}

sync_vm() {
    info "Syncing VM with GitHub..."
    init_remote "$ZONVM_DIR" "$ZONVM_REPO"

    if ! git -C "$ZONVM_DIR" pull origin main -q; then
        err "Failed to sync VM repository."
    fi
    success "VM downloaded."
}

# ------------------------------------------------------------------
# Link the launcher as the global `zon` command
# ------------------------------------------------------------------
link_launcher() {
    if [ ! -f "$LAUNCHER" ]; then
        err "Launcher not found at $LAUNCHER -- The compiler clone may have failed."
    fi

    chmod +x "$LAUNCHER"
    info "Linking 'zon' command to $BIN_DIR..."

    if ! $SUDO ln -sf "$LAUNCHER" "$BIN_DIR/zon" 2>/dev/null; then
        err "Could not create symlink at $BIN_DIR/zon\n-- Try running with sudo, or add $LAUNCHER to your PATH manually."
    fi

    success "'zon' command linked."
}

# ------------------------------------------------------------------
# Main
# ------------------------------------------------------------------
main() {
    detect_platform

    separator
    if [ "$FULL" -eq 1 ]; then
        echo -e "${CYAN}Zonetic Installer v2.0 — $PLATFORM (full)${RESET}"
    else
        echo -e "${CYAN}Zonetic Installer v2.0 — $PLATFORM${RESET}"
    fi
    separator

    info "Checking dependencies..."
    require_tool "git"     "git"
    require_tool "python3" "python3"
    require_tool "g++"     "$GXX_PKG"

    check_install_dir

    mkdir -p "$INSTALL_DIR" "$ZONVM_DIR"

    if [ "$FULL" -eq 1 ]; then
        sync_compiler_full
    else
        mkdir -p "$ZONC_DIR"
        sync_compiler_sparse
    fi

    sync_vm
    link_launcher

    separator
    done_ "Zonetic v2 installed successfully!"
    done_ "Try running: zon vw --vers"
    done_ "If it doesn't work, open a new terminal to apply PATH changes."
    separator
}

main