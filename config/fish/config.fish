# Fish config, linked to ~/.config/fish/config.fish.
# Docs: https://fishshell.com/docs/current/

# Only for interactive shells, not scripts.
if status is-interactive
    # No "Welcome to fish" message.
    set -g fish_greeting

  
    abbr -a nrs 'sudo nixos-rebuild switch --flake ~/nixos-dotfiles#nixos'
    abbr -a nfu 'nix flake update --flake ~/nixos-dotfiles'
    abbr -a ngc 'sudo nix-collect-garbage --delete-older-than 14d'

    abbr -a gs 'git status'
    abbr -a ga 'git add'
    abbr -a gc 'git commit'
    abbr -a gp 'git push'
    abbr -a gl 'git log --oneline --graph'

    # Aliases stay as typed.
    alias btw 'echo i use nixos, btw'
    alias dots 'cd ~/nixos-dotfiles'
end


