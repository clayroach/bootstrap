# Bootstrap

Quick setup script for new machines. Gets you to Claude-assisted configuration as fast as possible.

## Usage

```bash
curl -fsSL https://raw.githubusercontent.com/clayroach/bootstrap/main/setup.sh | bash
```

## What it does

1. Installs minimal dependencies (git, gh, curl)
2. Authenticates with GitHub
3. Clones private dotfiles to `~/.dotfiles`
4. Installs Claude Code

## Then

```bash
cd ~/.dotfiles && claude "Set up this machine using the dotfiles"
```

Claude reads the setup instructions and handles the rest (packages, Docker, Ollama, TLS, etc.)

## Supported Platforms

- Arch Linux (omarchy)
- Ubuntu Desktop
- macOS
