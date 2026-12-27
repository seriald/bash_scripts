#!/usr/bin/env zsh
set -u

echo "Removing OpenClaw and Ollama..."

# 1. Stop and uninstall OpenClaw via its CLI if present
if command -v openclaw >/dev/null 2>&1; then
  openclaw gateway stop 2>/dev/null || true
  openclaw uninstall --all --yes --non-interactive 2>/dev/null || true
fi

# 2. Remove OpenClaw package manager installs and local state
for pm in "npm uninstall -g" "pnpm remove -g" "bun remove -g"; do
  ${=pm} openclaw 2>/dev/null || true
done
pkill -f "openclaw|moltbot|clawdbot" 2>/dev/null || true
rm -rf ~/.openclaw ~/.openclaw-* ~/.clawdbot ~/.moltbot ~/.molthub

# 3. Stop and remove Ollama + OS-specific leftovers
pkill -f ollama 2>/dev/null || true
if [[ "$OSTYPE" == darwin* ]]; then
  launchctl bootout "gui/$UID/ai.openclaw.gateway" 2>/dev/null || true
  rm -f ~/Library/LaunchAgents/ai.openclaw.*.plist ~/Library/LaunchAgents/bot.molt.*.plist
  sudo rm -rf /Applications/OpenClaw.app /Applications/Ollama.app /usr/local/bin/ollama
  rm -rf ~/.ollama ~/Library/Application\ Support/Ollama ~/Library/Caches/ollama ~/Library/Caches/com.electron.ollama ~/Library/Saved\ Application\ State/com.electron.ollama.savedState ~/Library/WebKit/com.electron.ollama
else
  systemctl --user disable --now openclaw-gateway.service 2>/dev/null || true
  rm -f ~/.config/systemd/user/openclaw-gateway*.service
  systemctl --user daemon-reload 2>/dev/null || true
  sudo systemctl disable --now ollama 2>/dev/null || true
  sudo rm -f /etc/systemd/system/ollama.service /usr/local/bin/ollama
  sudo rm -rf /usr/local/lib/ollama /usr/share/ollama ~/.ollama
  sudo userdel ollama 2>/dev/null || true
  sudo groupdel ollama 2>/dev/null || true
fi

echo "Cleanup finished. Check ~/.zshrc for any leftover PATH lines."

