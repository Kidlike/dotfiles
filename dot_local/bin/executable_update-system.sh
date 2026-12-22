#!/bin/bash
#
# Script that updates everything; interactive mode. May prompt for reboot.
#
# Usage: update-system.sh        update packages
#        update-system.sh --fw   update firmware (only)
#

set -eo pipefail

step() { printf '\n\e[1;34m==> %s\e[0m\n' "$*"; }

# Make sure the nvidia kmod exists for a potentially just installed kernel, before reboot.
ensure_nvidia_kmod() {
	rpm -q akmod-nvidia &>/dev/null || return 0
	local kver
	kver=$(rpm -q kernel-core --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' | sort -V | tail -1)
	modinfo -k "$kver" nvidia &>/dev/null && return 0
	step "Waiting for nvidia kmod of new kernel..."
	until sudo akmods --kernels "$kver" && modinfo -k "$kver" nvidia &>/dev/null; do
		echo "nvidia kmod for $kver not available yet; retrying in 30s (Ctrl-C to abort)"
		sleep 5
	done
}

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
	ensure_nvidia_kmod
	step "Press Enter to reboot, then run ${0##*/} again."; read -r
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
ollama_latest=$(curl -fsSL https://api.github.com/repos/ollama/ollama/releases/latest | jq -r '.tag_name | ltrimstr("v")')
if [[ $(ollama --version 2>&1) != *"$ollama_latest" ]]; then
	curl -fsSL https://ollama.com/install.sh | sh
else
  echo "ollama is already up to date"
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
