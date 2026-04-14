# gh-pr-status.zsh-theme
# Minimal demo theme showcasing the gh-pr-status plugin.
# Usage: drop this file into $ZSH_CUSTOM/themes/ and set:
#   ZSH_THEME="gh-pr-status"
# (also ensure gh-pr-status.plugin.zsh is sourced)

[[ -f ${0:A:h}/gh-pr-status.plugin.zsh ]] && source ${0:A:h}/gh-pr-status.plugin.zsh

setopt PROMPT_SUBST

# Nerd Font glyphs (install a Nerd Font like MesloLGS NF to render these):
#   \u279c  ➜     success/fail arrow (also works without a Nerd Font; standard Unicode)
#   \uf4d4        folder icon before the directory name (Nerd Font only)
#   \u276f  ❯     second-line prompt character (standard Unicode)
PROMPT=$'%(?.%F{green}.%F{red})%B\u279c %f%b'
PROMPT+=$'%F{blue}%B\uf4d4  %c %f%b'
PROMPT+='$GHPR_GIT_STATUS$GHPR_PR_STATUS'
PROMPT+=$'\n'
PROMPT+=$'%(?.%F{green}.%F{red})%B\u276f %f%b'
