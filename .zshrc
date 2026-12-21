# Powerlevel10k instant prompt. Keep this near the top of ~/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Detect the distribution.
if [[ -r /etc/os-release ]]; then
    source /etc/os-release
    _zsh_os_ids=" ${(L)ID} ${(L)ID_LIKE} "
else
    _zsh_os_ids=""
fi

case "$_zsh_os_ids" in
    *" debian "*|*" ubuntu "*) _zsh_os_family="debian" ;;
    *" arch "*)                _zsh_os_family="arch" ;;
    *)                         _zsh_os_family="other" ;;
esac

fpath=(~/.local/share/zsh/site-functions $fpath)

autoload -Uz compinit
compinit

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="powerlevel10k/powerlevel10k"

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

DISABLE_AUTO_TITLE="true"

precmd() { print -Pn "\e]0;%~\a" }
preexec() { print -Pn "\e]0;%~: $1\a" }

COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

export HISTORY_IGNORE="(\\&|[bf]g|cls|clear|history|exit|q|pwd|* --help)"

plugins=(aliases colorize command-not-found emoji eza fzf git history history-substring-search man sudo zsh-autosuggestions zsh-syntax-highlighting)

if [[ "$_zsh_os_family" == debian ]]; then
    plugins+=(debian)
fi

fpath=("$HOME/.local/share/zsh/site-functions" $fpath)

source "$ZSH/oh-my-zsh.sh"

if [[ -n $SSH_CONNECTION ]]; then
    export EDITOR='vim'
    export MANPAGER="/bin/sh -c \"col -b | vim -c 'set ft=man ts=8 nomod nolist nonu noma' -\""
    export MANROFFOPT="-c"
else
    export EDITOR='nvim'
    # export PAGER='nvim'
    export MANPAGER='nvim +Man!'
fi

# If you come from bash you might have to change your $PATH.
for _zsh_dir in \
    "$HOME/scripts" \
    "$HOME/.npm-global/bin" \
    "/opt/nvim-linux-x86_64/bin" \
    "$HOME/.local/kitty.app/bin" \
    "$HOME/.fzf/bin" \
    "$HOME/.local/bin/scripts"
do
    [[ -d "$_zsh_dir" ]] && path=("$_zsh_dir" $path)
done

# CUDA
if [[ -d /usr/local/cuda/lib64 ]]; then
    export LD_LIBRARY_PATH="/usr/local/cuda/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi

[[ -f "$HOME/.fzf.zsh" ]] && source "$HOME/.fzf.zsh"

if (( $+commands[batcat] )) && (( ! $+commands[bat] )); then
    alias bat="batcat"
fi

alias vi="nvim"
alias cls="echo -ne '\\033c'"

VENV_PATH="$HOME/Dev/global_venv/bin/activate"
if [[ -f "$VENV_PATH" ]]; then
    source "$VENV_PATH"
fi

# Custom LayoutBridge
DBUS_SERVICE="org.nazar0360.LayoutBridge"
DBUS_PATH="/org/nazar0360/LayoutBridge"
DBUS_INTERFACE="org.nazar0360.LayoutBridge"
if [[ "$_zsh_os_family" == debian ]] && busctl --user status "$DBUS_SERVICE" &>/dev/null; then
    alias layout-switch="gdbus call --session --dest $DBUS_SERVICE --object-path $DBUS_PATH --method $DBUS_INTERFACE.Switch"
    alias layout-switch-index="gdbus call --session --dest $DBUS_SERVICE --object-path $DBUS_PATH --method $DBUS_INTERFACE.SwitchIndex"
    alias layout-next="gdbus call --session --dest $DBUS_SERVICE --object-path $DBUS_PATH --method $DBUS_INTERFACE.SwitchNext"
    alias layout-prev="gdbus call --session --dest $DBUS_SERVICE --object-path $DBUS_PATH --method $DBUS_INTERFACE.SwitchPrev"
    alias layout-dump-array="gdbus call --session --dest $DBUS_SERVICE --object-path $DBUS_PATH --method $DBUS_INTERFACE.DumpArray"
    alias layout-dump-string="gdbus call --session --dest $DBUS_SERVICE --object-path $DBUS_PATH --method $DBUS_INTERFACE.DumpString"
    alias layout-dump-json="gdbus call --session --dest $DBUS_SERVICE --object-path $DBUS_PATH --method $DBUS_INTERFACE.DumpJSON"
    alias layout-get-count="gdbus call --session --dest $DBUS_SERVICE --object-path $DBUS_PATH --method $DBUS_INTERFACE.GetCount"
    alias layout-get-current="gdbus call --session --dest $DBUS_SERVICE --object-path $DBUS_PATH --method $DBUS_INTERFACE.GetCurrent"
    alias layout-get-current-index="gdbus call --session --dest $DBUS_SERVICE --object-path $DBUS_PATH --method $DBUS_INTERFACE.GetCurrentIndex"
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

unset _zsh_os_ids _zsh_os_family _zsh_dir
