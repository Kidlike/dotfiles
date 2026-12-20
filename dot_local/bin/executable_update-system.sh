#!/bin/bash
#
# Script that updates everything; interactive mode. May prompt for reboot.
#
# Usage: update-system.sh        update packages
#        update-system.sh --fw   update firmware (only)
#

set -eo pipefail

step() { printf '\n\e[1;34m==> %s\e[0m\n' "$*"; }

case ${1-} in
--fw)
	step firmware
	sudo fwupdmgr refresh --force
	sudo fwupdmgr update # offers to reboot by itself
	exit
	;;
"") ;;
*)
	echo "usage: ${0##*/} [--fw]" >&2
	exit 1
	;;
esac

step dnf
sudo dnf upgrade --refresh
if ! dnf needs-restarting; then
	read -rp "Press Enter to reboot, then run ${0##*/} again."
	sudo systemctl reboot
	exit
fi

step flatpak
flatpak update
flatpak uninstall --unused

step npm
# Global npm packages
sudo npm update -g

step ollama
# Using manual installer because dnf package is ~20 versions behind.
ollama_latest=$(curl -fsSL https://api.github.com/repos/ollama/ollama/releases/latest | grep -oP '"tag_name":\s*"v\K[^"]+')
if [[ $(ollama --version 2>&1) != *"$ollama_latest"* ]]; then
	curl -fsSL https://ollama.com/install.sh | sh
fi

step mise
mise --cd ~ upgrade # for global tools

step uv
uv tool upgrade --all
uv python upgrade

step sdkman
(
	set +e # sdkman is a pile of shell functions that are not errexit-safe
	# shellcheck source=/dev/null
	source ~/.sdkman/bin/sdkman-init.sh
	sdk selfupdate
	sdk update
	sdk upgrade
)

step bun
bun upgrade

step atuin
atuin-update

step bin
bin update

step pass-cli
pass-cli update

step gh extensions
gh extension upgrade --all

step tmux plugins
~/.tmux/plugins/tpm/bin/update_plugins all

step tldr
tldr --update
