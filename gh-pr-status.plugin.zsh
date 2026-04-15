# gh-pr-status.plugin.zsh
# Async Zsh plugin: git branch + GitHub PR status, theme-agnostic.
# https://github.com/JackJuly/zsh-gh-pr-status
#
# MIT License. Originally extracted from a Dracula theme fork
# (Zeno Rocha, https://github.com/dracula/dracula-theme).

(( ${+GHPR_LOADED} )) && return
typeset -g GHPR_LOADED=1

autoload -Uz add-zsh-hook
setopt PROMPT_SUBST

# ---- async.zsh dependency ----
# Priority: 1) bundled lib/async.zsh  2) already loaded (e.g. via OMZ)
if [[ -f ${0:A:h}/lib/async.zsh ]]; then
    source ${0:A:h}/lib/async.zsh
elif (( ! ${+functions[async_init]} )); then
    print -u2 "[gh-pr-status] missing mafredri/zsh-async. See README for install."
    return 1
fi
async_init

# ---- user-facing config (override in .zshrc BEFORE sourcing plugin) ----
: ${GHPR_GIT_ENABLED:=1}      # show git branch segment
: ${GHPR_PR_ENABLED:=1}       # show PR segment (needs gh CLI)
: ${GHPR_HYPERLINK:=1}        # wrap PR #N in OSC 8 hyperlink

# git segment tokens (branch icon U+EA68 needs a Nerd Font)
: ${GHPR_GIT_PREFIX:=$'%F{cyan}%B\uea68 ('} # nf-cod_source-control
: ${GHPR_GIT_SUFFIX:="%f%b"}
: ${GHPR_GIT_CLEAN:=" %F{green}✔ "}
: ${GHPR_GIT_DIRTY:=" %F{red}✗ "}

# PR segment tokens (icons need a Nerd Font)
: ${GHPR_PR_SEP:="%F{cyan}- "}
# Nerd Font codepoints (Codicons). Install MesloLGS NF or any Nerd Font
# to render these; override with plain text if you don't want a Nerd Font.
: ${GHPR_ICON_OPEN:=$'\uebbc'}      # nf-cod_git_pull_request-create
: ${GHPR_ICON_DRAFT:=$'\uebdb'}     # nf-cod_git-pull-request-draft
: ${GHPR_ICON_MERGED:=$'\ueafe'}    # nf-cod_git-merge
: ${GHPR_ICON_CLOSED:=$'\uebda'}    # nf-cod_git-pull-request-closed
: ${GHPR_ICON_APPROVED:=$'\uea64'}  # nf-cod_git_pull-request
: ${GHPR_COLOR_OPEN:="%F{yellow}"}
: ${GHPR_COLOR_DRAFT:="%F{white}"}
: ${GHPR_COLOR_MERGED:="%F{blue}"}
: ${GHPR_COLOR_CLOSED:="%F{red}"}
: ${GHPR_COLOR_APPROVED:="%F{green}"}

# ---- exported prompt variables (embed in PROMPT/RPROMPT) ----
typeset -g GHPR_GIT_STATUS=""
typeset -g GHPR_PR_STATUS=""

# ---- detect git --no-optional-locks support (git >= 2.14) ----
_ghpr_detect_nolock() {
    local v
    v=$(git version 2>/dev/null | cut -d' ' -f3)
    case "$v" in
        [0-1].*|2.[0-9].*|2.1[0-3].*) echo 0 ;;
        *) echo 1 ;;
    esac
}
: ${GHPR_NOLOCK:=$(_ghpr_detect_nolock)}

# ---- git status worker ----
_ghpr_git_job() {
    (( ! GHPR_GIT_ENABLED )) && return
    cd "$1" || return

    local ref branch lockflag
    (( GHPR_NOLOCK )) && lockflag="--no-optional-locks"

    ref=$(=git $lockflag symbolic-ref --quiet HEAD 2>/dev/null)
    case $? in
        0)   ;;
        128) return ;;
        *)   ref=$(=git $lockflag rev-parse --short HEAD 2>/dev/null) || return ;;
    esac
    branch=${ref#refs/heads/}
    [[ -z $branch ]] && return

    echo -n "${GHPR_GIT_PREFIX}${branch})"

    local git_status
    git_status="$(LC_ALL=en_US.utf8 =git $lockflag status 2>&1)"
    if [[ "$git_status" =~ 'new file:|deleted:|modified:|renamed:|Untracked files:' ]]; then
        echo -n "$GHPR_GIT_DIRTY"
    else
        echo -n "$GHPR_GIT_CLEAN"
    fi
    echo -n "$GHPR_GIT_SUFFIX"
}

# ---- PR status worker ----
_ghpr_pr_job() {
    (( ! GHPR_PR_ENABLED )) && return
    cd "$1" || return

    command -v gh &>/dev/null || return

    local data
    data=$(command gh pr view \
        --json number,state,isDraft,reviewDecision,url \
        --jq '[.number, .state, .isDraft, .reviewDecision, .url] | @tsv' 2>/dev/null)
    [[ -z "$data" ]] && return

    local number state draft review url color icon
    number=$(echo "$data" | cut -f1)
    state=$(echo "$data"  | cut -f2)
    draft=$(echo "$data"  | cut -f3)
    review=$(echo "$data" | cut -f4)
    url=$(echo "$data"    | cut -f5)

    case "$state" in
        MERGED) icon=$GHPR_ICON_MERGED; color=$GHPR_COLOR_MERGED ;;
        CLOSED) icon=$GHPR_ICON_CLOSED; color=$GHPR_COLOR_CLOSED ;;
        *)
            if [[ "$draft" = "true" ]]; then
                icon=$GHPR_ICON_DRAFT; color=$GHPR_COLOR_DRAFT
            else
                icon=$GHPR_ICON_OPEN;  color=$GHPR_COLOR_OPEN
            fi
            ;;
    esac
    [[ "$review" = "APPROVED" ]] && { icon=$GHPR_ICON_APPROVED; color=$GHPR_COLOR_APPROVED }

    local num_text="#${number}"
    if (( GHPR_HYPERLINK )); then
        num_text="%{\e]8;;${url}\a%}#${number}%{\e]8;;\a%}"
    fi

    echo -n "${GHPR_PR_SEP}${color}${icon} ${num_text}%f "
}

# ---- async plumbing ----
_ghpr_git_cb() { GHPR_GIT_STATUS="$3"; zle && zle reset-prompt; async_stop_worker _ghpr_git_worker }
_ghpr_pr_cb()  { GHPR_PR_STATUS="$3";  zle && zle reset-prompt; async_stop_worker _ghpr_pr_worker }

_ghpr_precmd() {
    # invalidate PR cache on HEAD change (pure file read, no git fork)
    local git_dir head_ref
    git_dir=$(git -C "$PWD" rev-parse --git-dir 2>/dev/null)
    if [[ -n "$git_dir" ]]; then
        head_ref=$(<"$git_dir/HEAD" 2>/dev/null)
        if [[ "$head_ref" != "$_GHPR_LAST_HEAD" ]]; then
            GHPR_PR_STATUS=""
            _GHPR_LAST_HEAD="$head_ref"
        fi
    fi

    if (( GHPR_GIT_ENABLED )); then
        async_start_worker _ghpr_git_worker -n
        async_register_callback _ghpr_git_worker _ghpr_git_cb
        async_job _ghpr_git_worker _ghpr_git_job "$PWD"
    fi

    if (( GHPR_PR_ENABLED )); then
        async_start_worker _ghpr_pr_worker -n
        async_register_callback _ghpr_pr_worker _ghpr_pr_cb
        async_job _ghpr_pr_worker _ghpr_pr_job "$PWD"
    fi
}

add-zsh-hook precmd _ghpr_precmd
