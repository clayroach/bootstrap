#!/usr/bin/env bash
#
# Bootstrap script for new machines
# Gets you to Claude-assisted setup as fast as possible
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/clayroach/dotfiles/main/bootstrap.sh | bash
#
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_step() { echo -e "${CYAN}[STEP]${NC} $1"; }

echo ""
echo "=========================================="
echo "  Dotfiles Bootstrap"
echo "=========================================="
echo ""

# Detect OS
detect_os() {
    if [[ -f /etc/arch-release ]]; then
        echo "arch"
    elif [[ -f /etc/lsb-release ]] && grep -q "Ubuntu" /etc/lsb-release; then
        echo "ubuntu"
    elif [[ "$(uname)" == "Darwin" ]]; then
        echo "macos"
    else
        echo "unknown"
    fi
}

OS=$(detect_os)
log_info "Detected OS: $OS"

# =============================================================================
# Step 1: Install minimal dependencies (git, gh, curl)
# =============================================================================

log_step "1/4 Installing minimal dependencies..."

case $OS in
    arch)
        # Arch with omarchy should have these, but just in case
        sudo pacman -S --needed --noconfirm git github-cli curl
        ;;
    ubuntu)
        sudo apt update
        sudo apt install -y git curl

        # Install gh if not present
        if ! command -v gh &> /dev/null; then
            curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
            sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
            echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
            sudo apt update
            sudo apt install -y gh
        fi
        ;;
    macos)
        # Install Homebrew if not present
        if ! command -v brew &> /dev/null; then
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
            eval "$(/opt/homebrew/bin/brew shellenv)"
        fi
        brew install git gh curl
        ;;
    *)
        log_warn "Unknown OS. Please install git, gh, and curl manually."
        exit 1
        ;;
esac

log_info "Dependencies installed"

# =============================================================================
# Step 2: Authenticate with GitHub
# =============================================================================

log_step "2/4 Authenticating with GitHub..."

if gh auth status &>/dev/null; then
    log_info "Already authenticated with GitHub"
else
    log_warn "Please authenticate with GitHub:"
    gh auth login
fi

# =============================================================================
# Step 3: Clone dotfiles
# =============================================================================

log_step "3/4 Cloning dotfiles..."

DOTFILES_DIR="$HOME/.dotfiles"

if [[ -d "$DOTFILES_DIR" ]]; then
    log_info "Dotfiles already exist at $DOTFILES_DIR"
    cd "$DOTFILES_DIR"
    git pull
else
    gh repo clone clayroach/dotfiles "$DOTFILES_DIR"
    log_info "Cloned dotfiles to $DOTFILES_DIR"
fi

# =============================================================================
# Step 4: Install Claude Code
# =============================================================================

log_step "4/4 Installing Claude Code..."

if command -v claude &> /dev/null; then
    log_info "Claude Code already installed"
else
    case $OS in
        arch)
            # Install via npm (should be available on omarchy)
            if command -v npm &> /dev/null; then
                sudo npm install -g @anthropic-ai/claude-code
            else
                log_warn "npm not found. Install Claude Code manually after running setup.sh"
            fi
            ;;
        ubuntu)
            # Try npm, fall back to manual instructions
            if command -v npm &> /dev/null; then
                sudo npm install -g @anthropic-ai/claude-code
            else
                log_warn "npm not found. Claude Code will be installed during full setup."
            fi
            ;;
        macos)
            npm install -g @anthropic-ai/claude-code
            ;;
    esac
fi

# =============================================================================
# Done - Show next steps
# =============================================================================

echo ""
echo "=========================================="
echo "  Bootstrap Complete!"
echo "=========================================="
echo ""
echo "Dotfiles location: $DOTFILES_DIR"
echo ""
echo -e "${CYAN}Next steps:${NC}"
echo ""
echo "1. Start Claude Code with dotfiles context:"
echo ""
echo -e "   ${GREEN}cd ~/.dotfiles && claude${NC}"
echo ""
echo "2. Tell Claude:"
echo ""
echo -e "   ${YELLOW}\"Set up this $OS machine using the dotfiles. Run the appropriate\"${NC}"
echo -e "   ${YELLOW}\"setup script and install script for my platform.\"${NC}"
echo ""
echo "Claude will read CLAUDE.md and handle the rest!"
echo ""

# Create a quick-start alias for this session
echo ""
echo "Or run this now:"
echo ""
echo -e "   ${GREEN}cd ~/.dotfiles && claude \"Set up this machine using the dotfiles\"${NC}"
echo ""
