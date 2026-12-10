# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
	. /etc/bashrc
fi

# Start tmux so continuum can restore all sessions and sessionizer works
#if [ -z "$TMUX" ]; then
#  exec tmux new-session -s main
#fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]
then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
	for rc in ~/.bashrc.d/*; do
		if [ -f "$rc" ]; then
			. "$rc"
		fi
	done
fi

alias vim='nvim'
alias ls='eza --icons=auto'
alias ll='eza -la --icons=auto'
alias lt='eza --tree --icons=auto'

#if [ "`id -u`" -eq 0 ]; then
#    PS1="\[\033[m\]|\[\033[1;35m\]\t\[\033[m\]|\[\e[1;31m\]\u\[\e[1;36m\]\[\033[m\]@\[\e[1;36m\]\h\[\033[m\]:\[\e[0m\]\[\e[1;32m\][\w]> \[\e[0m\]"
#else
#    PS1="\[\033[m\]|\[\033[1;35m\]\t\[\033[m\]|\[\e[1m\]\u\[\e[1;36m\]\[\033[m\]@\[\e[1;36m\]\h\[\033[m\]:\[\e[0m\]\[\e[1;32m\][\w]> \[\e[0m\]"
#fi

## Colors?  Used for the prompt.
#Regular text color
BLACK='\[\e[0;30m\]'
#Bold text color
BBLACK='\[\e[1;30m\]'
#background color
BGBLACK='\[\e[40m\]'
RED='\[\e[0;31m\]'
BRED='\[\e[1;31m\]'
BGRED='\[\e[41m\]'
GREEN='\[\e[0;32m\]'
BGREEN='\[\e[1;32m\]'
BGGREEN='\[\e[1;32m\]'
YELLOW='\[\e[0;33m\]'
BYELLOW='\[\e[1;33m\]'
BGYELLOW='\[\e[1;33m\]'
BLUE='\[\e[0;34m\]'
BBLUE='\[\e[1;34m\]'
BGBLUE='\[\e[1;34m\]'
MAGENTA='\[\e[0;35m\]'
BMAGENTA='\[\e[1;35m\]'
BGMAGENTA='\[\e[1;35m\]'
CYAN='\[\e[0;36m\]'
BCYAN='\[\e[1;36m\]'
BGCYAN='\[\e[1;36m\]'
WHITE='\[\e[0;37m\]'
BWHITE='\[\e[1;37m\]'
BGWHITE='\[\e[1;37m\]'

PROMPT_COMMAND=smile_prompt

#function smile_prompt
#{
#if [ "$?" -eq "0" ]
#then
#smiley
#SC="${GREEN}:)"
#else
#frowney
#SC="${RED}:("
#fi
#if [ $UID -eq 0 ]
#then
#root user color
#UC="${RED}"
#else
#normal user color
#UC="${BWHITE}"
#fi
#hostname color
#HC="${BGCYAN}"
#regular color
#RC="${BWHITE}"
#default color
#DF='\[\e[0m\]'
#PS1="[${UC}\u${RC}@${HC}\h ${RC}\W${DF}] ${SC}${DF} "
#}

function smile_prompt
{
    if [ "$?" -eq "0" ]; then
        SC="${GREEN}:)"
    else
        SC="${RED}:("
    fi

    if [ $UID -eq 0 ]; then
        UC="${RED}"
    else
        UC="${BWHITE}"
    fi

    HC="${BGCYAN}"
    RC="${BWHITE}"
    DF='\[\e[0m\]'

    # Add venv name if active
    if [[ -n "$VIRTUAL_ENV" ]]; then
        VENV_PROMPT="(`basename \"$VIRTUAL_ENV\"`)"
    else
        VENV_PROMPT=""
    fi

    PS1="${VENV_PROMPT}[${UC}\u${RC}@${HC}\h ${RC}\W${DF}] ${SC}${DF} "
}

export PLATFORMIO_PYTHON="/usr/bin/python3.13"

bind '"\C-f":"tmux-sessionizer\n"'

eval "$(dircolors ~/.dircolors)"
#export LS_COLORS=$(cat ~/DIR_COLORS)
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH=$PATH:$HOME/.local/bin
unset rc
export GIT_DISCOVERY_ACROSS_FILESYSTEM=1

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# NeoMutt: #rrggbb colors need a "direct color" terminfo (tmux-256color only declares 256)
neomutt() {
    if [ -n "$TMUX" ]; then TERM=tmux-direct command neomutt "$@"
    else TERM=xterm-direct command neomutt "$@"; fi
}

# ---------------------------------------------------------------------------
# History (big, shared between terminals/tmux panes, no duplicates)
# ---------------------------------------------------------------------------
HISTSIZE=100000
HISTFILESIZE=200000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T  '
shopt -s histappend
# smile_prompt must stay first: it reads $? of the last command
PROMPT_COMMAND="smile_prompt; history -a"

# ---------------------------------------------------------------------------
# fzf: Ctrl-R fuzzy history, Ctrl-T insert file path, Alt-C cd into folder
# ---------------------------------------------------------------------------
command -v fzf >/dev/null && eval "$(fzf --bash)"

# ---------------------------------------------------------------------------
# zoxide: `cd` learns your folders. `cd mirror` jumps to the best match when
# there is no ./mirror; `cdi` picks interactively. Plain `cd path` is unchanged.
# Must come after PROMPT_COMMAND is set (it adds its own hook).
# ---------------------------------------------------------------------------
command -v zoxide >/dev/null && eval "$(zoxide init bash --cmd cd)"

# ---------------------------------------------------------------------------
# tmux-twin <session> [window]: second, independent view of a session
# (same windows, but its own current window) — e.g. two monitors showing
# different windows of HA-Mirrors. The twin disappears when you detach it.
# ---------------------------------------------------------------------------
tmux-twin() {
    local s="${1:-$(tmux display -p '#S' 2>/dev/null)}"
    if [ -z "$s" ]; then echo "usage: tmux-twin <session> [window]"; return 1; fi
    local twin="${s}-twin"
    if ! tmux has-session -t "=$twin" 2>/dev/null; then
        tmux new-session -d -t "=$s" -s "$twin" || return 1
        tmux set -t "=$twin" destroy-unattached on
    fi
    [ -n "$2" ] && tmux select-window -t "=$twin:$2"
    if [ -n "$TMUX" ]; then tmux switch-client -t "=$twin"; else tmux attach -t "=$twin"; fi
}
_tmux_twin_complete() { COMPREPLY=($(compgen -W "$(tmux ls -F '#S' 2>/dev/null)" -- "${COMP_WORDS[1]}")); }
complete -F _tmux_twin_complete tmux-twin
