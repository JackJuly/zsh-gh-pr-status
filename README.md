English | [中文](README_zh.md)

# zsh-gh-pr-status

> Asynchronously display **git branch status** and **GitHub PR status** in your Zsh prompt. Theme-agnostic; usable as an oh-my-zsh plugin.

The PR segment auto-colors by state (open / draft / merged / closed / approved) and wraps `#123` in an **OSC 8 hyperlink** so you can click straight through to the PR on GitHub.

<p align="center">
  <img src="assets/preview.png" alt="zsh-gh-pr-status preview — five prompts showing open / draft / merged / closed / approved PR states with clickable PR numbers" width="600">
</p>

Each row shows a different PR state — **open**, **draft** (with a dirty working tree), **merged**, **closed**, **approved** — with the PR number rendered as a clickable OSC 8 hyperlink that opens the PR on GitHub.

## Features

- **Async** — `git status` and `gh pr view` run in background workers; the prompt never blocks
- **Theme-agnostic** — exposes `$GHPR_GIT_STATUS` and `$GHPR_PR_STATUS`, embed them in any theme (oh-my-zsh, pure, custom)
- **Clickable PR number** — uses OSC 8 hyperlinks, supported by iTerm2, WezTerm, Kitty, Ghostty, Alacritty, and most modern terminals
- **Smart cache** — detects branch changes by reading `.git/HEAD` directly, avoiding a `gh` call on every prompt
- **Demo theme included** — `gh-pr-status.zsh-theme` works as a drop-in OMZ theme

## Requirements

- `zsh` >= 5.0
- [`mafredri/zsh-async`](https://github.com/mafredri/zsh-async) (async workers)
- [`gh`](https://cli.github.com/) CLI (optional, required only for the PR segment) with `gh auth login` completed
- A terminal that supports OSC 8 (optional — without it the PR number still shows, just not clickable)
- A font with the required glyphs — [MesloLGS NF](#fonts) is recommended, or override the icons with plain text

## Fonts

The default status icons — open (<img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-16.svg" height="14">), draft (<img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-draft-16.svg" height="14">), merged (<img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-merge-16.svg" height="14">), closed (<img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-closed-16.svg" height="14">) — are Nerd Font glyphs, so you need a font that includes them. The recommended font is **MesloLGS NF** — the same font shipped with [powerlevel10k](https://github.com/romkatv/powerlevel10k). Any [Nerd Font](https://www.nerdfonts.com/) works, but MesloLGS NF renders these glyphs most cleanly.

### Manual font installation

Download these four TTF files:

- [MesloLGS NF Regular.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf)
- [MesloLGS NF Bold.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf)
- [MesloLGS NF Italic.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf)
- [MesloLGS NF Bold Italic.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf)

Double-click each file and click **Install**. Then set your terminal's font to `MesloLGS NF`:

- **iTerm2** — *Settings → Profiles → Text → Font*
- **Terminal.app** — *Settings → Profiles → Text → Font*
- **WezTerm / Kitty / Alacritty** — set `font_family "MesloLGS NF"` (or equivalent) in the config file
- **VS Code terminal** — set `"terminal.integrated.fontFamily": "MesloLGS NF"` in `settings.json`

Restart the terminal after changing the font.

> Don't want to install a font? Override the icon variables with plain text — see [Configuration](#configuration).

## Installation

### oh-my-zsh

```sh
git clone https://github.com/JackJuly/zsh-gh-pr-status \
    ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/gh-pr-status

# zsh-async is required (note: directory must be named "async", not "zsh-async",
# because oh-my-zsh matches plugin directory name to <name>.plugin.zsh):
git clone https://github.com/mafredri/zsh-async \
    ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/async
```

Then in `~/.zshrc`:

```sh
plugins=(... async gh-pr-status)
# Optional: use the bundled demo theme
ZSH_THEME="gh-pr-status"
```

> **Alternative:** [`mafredri/zsh-async`](https://github.com/mafredri/zsh-async) is also bundled in this plugin's `lib/async.zsh`. If you prefer not to install it separately, just skip the second `git clone` above and remove `async` from the `plugins` list — the plugin will auto-detect and load the bundled copy.

### Manual / other frameworks (zinit, antidote, ...)

```sh
# zinit
zinit light JackJuly/zsh-gh-pr-status
```

## Integrating with your own theme

This plugin does not force-set `PROMPT`; it only exports two variables. Drop them anywhere in your existing prompt:

```sh
# ~/.zshrc or your .zsh-theme file
setopt PROMPT_SUBST
PROMPT='%F{blue}%c%f$GHPR_GIT_STATUS$GHPR_PR_STATUS ❯ '
```

## Configuration

All variables must be set **before** the plugin is sourced (i.e. early in `.zshrc`).

| Variable | Default | Description |
|---|---|---|
| `GHPR_GIT_ENABLED` | `1` | Enable the git segment |
| `GHPR_PR_ENABLED` | `1` | Enable the PR segment |
| `GHPR_HYPERLINK` | `1` | Wrap PR number in an OSC 8 hyperlink |
| `GHPR_GIT_PREFIX` | `"%F{cyan}%B ("` | Prefix for the git segment |
| `GHPR_GIT_SUFFIX` | `"%f%b"` | Suffix for the git segment |
| `GHPR_GIT_CLEAN` | `" %F{green}✔ "` | Marker for a clean working tree |
| `GHPR_GIT_DIRTY` | `" %F{red}✗ "` | Marker for a dirty working tree |
| `GHPR_ICON_OPEN` | <img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-16.svg" height="14"> Nerd Font glyph | Icon for open PRs |
| `GHPR_ICON_DRAFT` | <img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-draft-16.svg" height="14"> Nerd Font glyph | Icon for draft PRs |
| `GHPR_ICON_MERGED` | <img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-merge-16.svg" height="14"> Nerd Font glyph | Icon for merged PRs |
| `GHPR_ICON_CLOSED` | <img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-closed-16.svg" height="14"> Nerd Font glyph | Icon for closed PRs |
| `GHPR_ICON_APPROVED` | <img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-16.svg" height="14"> Nerd Font glyph | Icon for approved PRs |
| `GHPR_COLOR_*` | see source | Zsh color escapes for each state |

Example — disable the PR segment and use plain-text icons:

```sh
GHPR_PR_ENABLED=0
GHPR_ICON_OPEN="PR"
GHPR_ICON_MERGED="MERGED"
```

## FAQ

**The PR segment isn't showing.**
- Run `gh auth status` to verify you're logged in
- `gh pr view` needs to find a PR for the current branch (forks / remote branches included)
- No PR segment appears outside a git repo, or on a branch that hasn't been pushed — this is expected

**My terminal doesn't support clickable links.**
- Set `GHPR_HYPERLINK=0` — `#123` will render as plain text
- Or switch to a terminal that supports OSC 8

**The prompt refresh feels delayed.**
- Expected: the first paint shows the prompt without git/PR info, then the worker finishes and triggers `reset-prompt`