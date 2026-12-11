set -gx GOPATH $HOME/.local/share/go
set -gx GOBIN $GOPATH/bin
set -gx CARGO_HOME $HOME/.local/share/cargo
set -gx RUSTUP_HOME $HOME/.local/share/rustup
set -gx GHCUP_INSTALL_BASE_PREFIX $HOME/.local/share
set -gx OPAMROOT $HOME/.local/share/opam
set -gx npm_config_cache $HOME/.local/share/npm
set -gx NIX_PATH $HOME/.local/nix
set -gx LEDGER_FILE $HOME/org/finance/2026.journal
set -gx RIPGREP_CONFIG_PATH $HOME/.config/rgrc

fish_add_path -g $GOBIN
fish_add_path -g $CARGO_HOME/bin
fish_add_path -g $HOME/bin
fish_add_path -g $HOME/.local/bin
fish_add_path -g $HOME/.local/share/.ghcup/bin
fish_add_path -g $HOME/.local/share/mise/shims
fish_add_path -P node_modules/.bin

if type -q nvim
  set -gx EDITOR nvim
  set -gx VISUAL nvim
  set -gx MANPAGER "nvim +Man!"

  alias vim nvim
  alias e vim
  alias ee "nvim -S"
end

alias chmox "chmod +x"
alias cp "cp -r"
alias df "df -h"
alias du "du -h"
alias free "free -h"
alias mkdir "mkdir -p"
alias rm "rm -i"

if status is-interactive
  zoxide init fish | source
  direnv hook fish | source

  alias ":q" exit
  alias ... "cd ../.."
  alias .3 "cd ../../.."

  if type -q hledger; alias f hledger; end
  if type -q jj; abbr --add j jj; end
  if type -q tmux; and not set -q TMUX; alias t "tmux attach 2>/dev/null || tmux"; end
  if type -q eza
    alias ls "eza -l"
    alias la "ls -a"
    alias ll ls
  end
  if type -q go
    alias got "go test"
  end

  if test "$TERM" = "xterm-kitty"
    alias ssh "kitty +kitten ssh"
    alias icat "kitty +kitten icat"
  end
end
