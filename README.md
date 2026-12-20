## Quickstart

```shell
sudo dnf copr enable scottames/ghostty
sudo dnf copr enable atim/starship
sudo dnf install eza ghostty starship chezmoi fzf xclip bat zoxide git ripgrep fd awscli kubernetes1.35-client glow jq yq just pdfgrep gh tldr meld tailscale parallel uv xsel htop btop hyperfine
curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh
chezmoi init --apply Kidlike
bin install github.com/carapace-sh/carapace-bin
bin install https://github.com/kubie-org/kubie
```
## Intended workflow
- full screen drop-down terminal (ghostty), with a shortcut
   - not registering as a window (not available for alt-tab)
   - available to all virtual desktops
   - no decorations from window manager nor ghostty
- ghostty runs tmux
   - via tmux-restore.sh, which auto-detects to start a new session or attach to an existing one
- tmux for windows, panes, and quickly clearing the scrollback
   - tmux sessions via tmux-tea, very easy - it just remembers your projects
   - 2kabhishek/tmux2 for statusbar
- bash
   - atuin for shell history sync, and ctrl+r (has some more features than fzf)
   - starship for PS1

### Other notes
- the whole thing should be very fast (no slow configs/plugins allowed)
- tmux plugins must be available through TPM
- font: JetBrainsMono (nerdfonts)
- non-free codecs guide: https://rpmfusion.org/Howto/Multimedia
- ollama/nvidia setup:
   - sudo dnf install xorg-x11-drv-nvidia-cuda nvtop
   - curl -fsSL https://ollama.com/install.sh | sh
- proton-pass: `curl -fsSL https://proton.me/download/pass-cli/install.sh | bash`
- mise: `curl https://mise.run | sh`

## TODOs
- use chezmoi to run installation scripts: https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/
- install script for https://github.com/tsenart/vegeta

