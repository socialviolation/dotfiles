### ZSH HOME
export ZSH=$HOME/.zsh

### ---- history config -------------------------------------
export HISTFILE=$ZSH/.zsh_history
export HISTSIZE=10000
export SAVEHIST=10000
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS

export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:/snap/bin:/opt/bin:$PATH
typeset -U path PATH
[[ -r ~/.powerlevel10k/powerlevel10k.zsh-theme ]] && source ~/.powerlevel10k/powerlevel10k.zsh-theme
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

for plugin in fast-syntax-highlighting zsh-autosuggestions; do
  [[ -r $ZSH/plugins/$plugin/$plugin.plugin.zsh ]] && source $ZSH/plugins/$plugin/$plugin.plugin.zsh
done
unset plugin
fpath=($ZSH/plugins/zsh-completions/src $fpath)
autoload -Uz compinit
fresh_dump=(~/.zcompdump(N.mh-24))
if (( $#fresh_dump )); then
  compinit -C
else
  compinit && touch ~/.zcompdump
fi
unset fresh_dump

(( $+commands[mise] )) && eval "$(mise activate zsh)" && eval "$(mise hook-env -s zsh)" && rehash
export _ZO_EXCLUDE_DIRS='**/.*:**/.*/**'
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# Silence direnv during initialization to prevent P10k instant prompt issues
typeset -g POWERLEVEL9K_INSTANT_PROMPT=off
export DIRENV_LOG_FORMAT=
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"
unset DIRENV_LOG_FORMAT
(( $+commands[fzf] )) && source <(fzf --zsh 2>/dev/null)
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
export FZF_CTRL_T_OPTS="
  --preview 'bat -n --color=always {}'
  --bind 'ctrl-/:change-preview-window(down|hidden|)'"
(( $+commands[pbcopy] )) && clip=pbcopy || clip=wl-copy
export FZF_CTRL_R_OPTS="
  --preview 'echo {}' --preview-window up:3:hidden:wrap
  --bind 'ctrl-/:toggle-preview'
  --bind 'ctrl-y:execute-silent(echo -n {2..} | $clip)+abort'
  --color header:italic
  --header 'Press CTRL-Y to copy command into clipboard'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {}'"
export FZF_COMPLETION_OPTS='--border --info=inline'

function _gcp() {
    if [ -z "$1" ]; then
        echo "Error: Commit message is required"
        return 1
    fi
    git add . && git commit -m "$1" && git push
}

(( $+commands[eza] )) && alias ls="eza"
alias :q="exit"
alias da="direnv allow"
alias lg="lazygit"
alias mr='mise run'
alias en='nvim $(pwd)'
alias ez="nvim ${HOME}/.zshrc"
alias k="kubectl"
alias dc="docker compose"
alias src="source ~/.zshrc"
alias gs="git status"
alias gcp='_gcp'
alias gcpc="gcp checkpoint"
alias sc='sesh connect $(sesh list | fzf)'
alias cc="claude --dangerously-skip-permissions"
alias agy="agy --dangerously-skip-permissions"
function ts() {
    local accounts account
    accounts=$(tailscale switch --list 2>/dev/null \
        | tail -n +2 \
        | awk '{gsub(/\*$/, "", $3); print $3 "  (" $2 ")"}')
    if [[ -n "$1" ]]; then
        account=$(echo "$accounts" | fzf --filter="$1" | head -1 | awk '{print $1}')
    else
        account=$(echo "$accounts" \
            | fzf --prompt="Tailscale account > " --height=~10 \
            | awk '{print $1}')
    fi
    [[ -z "$account" ]] && return 1
    tailscale switch "$account"
}
(( $+commands[kubectl] )) && source <(kubectl completion zsh)

# Load user-specific config if it exists
[[ -f ~/.zshrc.user ]] && source ~/.zshrc.user

[[ -f "$HOME/.local/share/vastai/env.sh" ]] && source "$HOME/.local/share/vastai/env.sh"

path=($HOME/.opencode/bin(N) $HOME/.local/bin $path)

if [[ -n $SSH_TTY && -z $WAYLAND_DISPLAY && -S /run/user/$UID/wayland-1 ]]; then
  export WAYLAND_DISPLAY=wayland-1
fi
