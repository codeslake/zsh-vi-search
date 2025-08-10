# modified from https://github.com/soheilpro/zsh-vi-search

autoload -U read-from-minibuffer

function _index-of {
    setopt localoptions no_sh_word_split
    local STR=$1
    local STRLEN=${#STR}
    local SUBSTR=$2
    local SUBSTRLEN=${#SUBSTR}
    local START=${3:-0}
    local DIRECTION=${4:-1}

    [[ $STRLEN -ge 0 ]] || return 1
    [[ $SUBSTRLEN -ge 0 ]] || return 2
    [[ $START -ge 0 ]] || return 3
    [[ $START -lt $STRLEN ]] || return 4
    [[ $DIRECTION -eq 1 || $DIRECTION -eq -1 ]] || return 5

    local INDEX
    for (( INDEX = START; INDEX >= 0 && INDEX < STRLEN; INDEX += DIRECTION )); do
        if [[ "${STR:$INDEX:$SUBSTRLEN}" == "$SUBSTR" ]]; then
            echo $INDEX
            return 0
        fi
    done
    return 1
}

# Remember search term + direction (don’t export)
typeset -g VISEARCHSTR=""
typeset -g VISEARCHDIRECTION=1

function _vi-search-forward {
    setopt localoptions no_sh_word_split
    local MAINBUF="$BUFFER"
    local -i OLD_CURSOR=$CURSOR
    read-from-minibuffer
    local SEARCH="$REPLY"

    local -i INDEX
    INDEX=$(_index-of "$MAINBUF" "$SEARCH" $((OLD_CURSOR + 1)) 1) && CURSOR=$INDEX \
    || { INDEX=$(_index-of "$MAINBUF" "$SEARCH" 0 1) && CURSOR=$INDEX; } \
    || { zle -M "not found: $SEARCH"; zle beep; return 1; }

    VISEARCHSTR="$SEARCH"
    VISEARCHDIRECTION=1
}

function _vi-search-backward {
    setopt localoptions no_sh_word_split
    local MAINBUF="$BUFFER"
    local -i OLD_CURSOR=$CURSOR
    read-from-minibuffer
    local SEARCH="$REPLY"

    local -i INDEX
    INDEX=$(_index-of "$MAINBUF" "$SEARCH" $((OLD_CURSOR - 1)) -1) && CURSOR=$INDEX \
    || { INDEX=$(_index-of "$MAINBUF" "$SEARCH" $((${#MAINBUF} - 1)) -1) && CURSOR=$INDEX; } \
    || { zle -M "not found: $SEARCH"; zle beep; return 1; }

    VISEARCHSTR="$SEARCH"
    VISEARCHDIRECTION=-1
}

function _vi-search-forward-repeat {
    setopt localoptions no_sh_word_split
    local -i INDEX
    INDEX=$(_index-of "$BUFFER" "$VISEARCHSTR" $((CURSOR + 1)) 1) && CURSOR=$INDEX \
    || { INDEX=$(_index-of "$BUFFER" "$VISEARCHSTR" 0 1) && CURSOR=$INDEX; } \
    || { zle -M "not found: $VISEARCHSTR"; zle beep; return 1; }
}

function _vi-search-backward-repeat {
    setopt localoptions no_sh_word_split
    local -i INDEX
    INDEX=$(_index-of "$BUFFER" "$VISEARCHSTR" $((CURSOR - 1)) -1) && CURSOR=$INDEX \
    || { INDEX=$(_index-of "$BUFFER" "$VISEARCHSTR" $((${#BUFFER} - 1)) -1) && CURSOR=$INDEX; } \
    || { zle -M "not found: $VISEARCHSTR"; zle beep; return 1; }
}

function _vi-search-repeat {
    setopt localoptions no_sh_word_split
    if [[ $VISEARCHDIRECTION -eq 1 ]]; then
        _vi-search-forward-repeat
    else
        _vi-search-backward-repeat
    fi
}

function _vi-search-repeat-reverse {
    setopt localoptions no_sh_word_split
    if [[ $VISEARCHDIRECTION -eq 1 ]]; then
        _vi-search-backward-repeat
    else
        _vi-search-forward-repeat
    fi
}

zle -N vi-search-backward _vi-search-backward
zle -N vi-search-forward  _vi-search-forward
zle -N vi-search-repeat   _vi-search-repeat
zle -N vi-search-repeat-reverse _vi-search-repeat-reverse

bindkey -M vicmd '?' vi-search-backward
bindkey -M vicmd '/' vi-search-forward
bindkey -M vicmd 'n' vi-search-repeat
bindkey -M vicmd 'N' vi-search-repeat-reverse
