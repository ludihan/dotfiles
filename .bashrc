# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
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
unset rc

alias d='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
alias docker-nuke='docker stop $(docker ps -aq) 2>/dev/null; docker system prune -a --volumes -f'
alias server='ssh 192.168.2.174'

export EDITOR="nvim"
export VISUAL="nvim"

export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/go/bin:$PATH"
export PATH="$HOME/.npm-global/bin:$PATH"
export PATH="$HOME/.local/share/odin:$PATH"
export PATH="$HOME/.mix/escripts:$PATH"

export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin
export PATH=$PATH:$ANDROID_HOME/build-tools/37.0.0
export ANDROID_NDK_HOME=$ANDROID_HOME/ndk/30.0.16248370
export PATH=$PATH:$ANDROID_NDK_HOME

vc() {
    if [ -f .venv/bin/activate ]; then
        echo "Error: Virtual environment already found in the current directory."
    elif [ -f venv/bin/activate ]; then
        echo "Error: Virtual environment already found in the current directory."
    else
        python3 -m venv .venv
    fi
}

va() {
    if [ -f .venv/bin/activate ]; then
        source .venv/bin/activate
    elif [ -f venv/bin/activate ]; then
        source venv/bin/activate
    else
        echo "Error: No virtual environment found in the current directory."
    fi
}

# alias vd=deactivate

alias activate-idf="source '/home/ludihan/.espressif/tools/activate_idf_v6.1.sh'"

# bun
export BUN_INSTALL="$HOME/.local/share/reflex/bun"
export PATH="$BUN_INSTALL/bin:$PATH"


# Added by Antigravity CLI installer
export PATH="/home/ludihan/.local/bin:$PATH"

# opencode
export PATH=/home/ludihan/.opencode/bin:$PATH
