[English](README.md) | 中文

# zsh-gh-pr-status

> 在 Zsh 提示符中异步显示 **git 分支状态** 与 **GitHub PR 状态**，主题无关，可作为 oh-my-zsh 插件使用。

PR 段会根据 PR 状态自动着色（开启 / 草稿 / 已合并 / 已关闭 / 已批准），并通过 OSC 8 转义把 `#123` 渲染为**可点击**的超链接，直接跳到 GitHub PR 页面。

<p align="center">
  <img src="assets/preview.png" alt="zsh-gh-pr-status 预览 —— 五行提示符展示 open / draft / merged / closed / approved 五种 PR 状态，并带可点击的 PR 链接" width="600">
</p>

五行分别演示不同的 PR 状态 —— **开启（open）**、**草稿（draft，配合脏工作区）**、**已合并（merged）**、**已关闭（closed）**、**已批准（approved）**。PR 编号是 OSC 8 超链接，终端支持的话可以直接点开跳到 GitHub。

## 特性

- **异步**：`git status` 与 `gh pr view` 都在后台 worker 中执行，不阻塞提示符
- **主题无关**：暴露 `$GHPR_GIT_STATUS` / `$GHPR_PR_STATUS` 两个变量，可以嵌入到任何主题（OMZ、pure、自定义主题）
- **可点击 PR 编号**：支持 OSC 8 超链接（iTerm2、WezTerm、Kitty、Ghostty、Alacritty 等现代终端）
- **智能缓存**：通过读取 `.git/HEAD` 判断分支切换，避免每次提示符都调用 `gh`
- **自带 demo 主题**：`gh-pr-status.zsh-theme` 可直接作为 OMZ 主题使用

## 依赖

- `zsh` >= 5.0
- [`mafredri/zsh-async`](https://github.com/mafredri/zsh-async)（异步 worker）
- [`gh`](https://cli.github.com/) CLI（可选，仅 PR 段需要）并已完成 `gh auth login`
- 支持 OSC 8 的终端（可选，否则 PR 编号不可点击但依然显示）
- 需要一款带有相应字形的字体 —— 推荐 [MesloLGS NF](#字体)，或在配置中把图标替换为纯文本

## 字体

默认状态图标 —— 开启（<img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-16.svg" height="14">）、草稿（<img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-draft-16.svg" height="14">）、已合并（<img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-merge-16.svg" height="14">）、已关闭（<img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-closed-16.svg" height="14">）—— 都是 Nerd Font 字形，需要字体本身带有这些符号。推荐使用 **MesloLGS NF**，也就是 [powerlevel10k](https://github.com/romkatv/powerlevel10k) 所使用的同款字体。任意 [Nerd Font](https://www.nerdfonts.com/) 都能用，但 MesloLGS NF 对这几个字形的渲染最干净。

### 手动安装字体

下载下面这四个 TTF 文件：

- [MesloLGS NF Regular.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Regular.ttf)
- [MesloLGS NF Bold.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold.ttf)
- [MesloLGS NF Italic.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Italic.ttf)
- [MesloLGS NF Bold Italic.ttf](https://github.com/romkatv/powerlevel10k-media/raw/master/MesloLGS%20NF%20Bold%20Italic.ttf)

双击每个文件并点击 **安装**。然后把终端字体设置为 `MesloLGS NF`：

- **iTerm2** —— *Settings → Profiles → Text → Font*
- **Terminal.app** —— *设置 → 描述文件 → 文本 → 字体*
- **WezTerm / Kitty / Alacritty** —— 在配置文件中设置 `font_family "MesloLGS NF"`（或等价项）
- **VS Code 终端** —— 在 `settings.json` 中设置 `"terminal.integrated.fontFamily": "MesloLGS NF"`

修改字体后重启终端生效。

> 不想装字体？把图标变量改成纯文本即可 —— 见 [配置](#配置) 部分。

## 安装

### oh-my-zsh

```sh
git clone https://github.com/JackJuly/zsh-gh-pr-status \
    ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/gh-pr-status

# 需要先装 zsh-async（注意：目录必须叫 "async" 而非 "zsh-async"，
# 因为 oh-my-zsh 按目录名匹配 <name>.plugin.zsh 文件）：
git clone https://github.com/mafredri/zsh-async \
    ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/async
```

在 `~/.zshrc` 中：

```sh
plugins=(... async gh-pr-status)
# 可选：使用自带 demo 主题
ZSH_THEME="gh-pr-status"
```

> **另一种方式：** 本插件已在 `lib/async.zsh` 中内置了 [`mafredri/zsh-async`](https://github.com/mafredri/zsh-async)。如果你不想单独安装，跳过上面第二个 `git clone`，并从 `plugins` 列表中去掉 `async` 即可 —— 插件会自动检测并加载内置副本。

### 手动 / 其他框架（zinit、antidote 等）

```sh
# zinit
zinit light mafredri/zsh-async
zinit light JackJuly/zsh-gh-pr-status
```

## 与自己的主题集成

本插件不会强制设置 `PROMPT`，只导出两个变量。在你现有的主题里任意位置插入即可：

```sh
# ~/.zshrc 或你的 .zsh-theme 文件
setopt PROMPT_SUBST
PROMPT='%F{blue}%c%f$GHPR_GIT_STATUS$GHPR_PR_STATUS ❯ '
```

## 配置

所有变量都需在 **source 插件之前** 设置（或在 `.zshrc` 开头）。

| 变量 | 默认值 | 说明 |
|---|---|---|
| `GHPR_GIT_ENABLED` | `1` | 是否启用 git 段 |
| `GHPR_PR_ENABLED` | `1` | 是否启用 PR 段 |
| `GHPR_HYPERLINK` | `1` | PR 编号是否包成可点击超链接 |
| `GHPR_GIT_PREFIX` | `"%F{cyan}%B ("` | git 段前缀 |
| `GHPR_GIT_SUFFIX` | `"%f%b"` | git 段后缀 |
| `GHPR_GIT_CLEAN` | `" %F{green}✔ "` | 工作区干净时的标记 |
| `GHPR_GIT_DIRTY` | `" %F{red}✗ "` | 工作区有修改时的标记 |
| `GHPR_ICON_OPEN` | <img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-16.svg" height="14"> Nerd Font 字形 | 开启状态图标 |
| `GHPR_ICON_DRAFT` | <img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-draft-16.svg" height="14"> Nerd Font 字形 | 草稿图标 |
| `GHPR_ICON_MERGED` | <img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-merge-16.svg" height="14"> Nerd Font 字形 | 已合并图标 |
| `GHPR_ICON_CLOSED` | <img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-closed-16.svg" height="14"> Nerd Font 字形 | 已关闭图标 |
| `GHPR_ICON_APPROVED` | <img src="https://raw.githubusercontent.com/primer/octicons/main/icons/git-pull-request-16.svg" height="14"> Nerd Font 字形 | 已批准图标 |
| `GHPR_COLOR_*` | 见源码 | 对应状态的颜色（zsh 颜色转义） |

示例：禁用 PR 段、改用纯文本图标：

```sh
GHPR_PR_ENABLED=0
GHPR_ICON_OPEN="PR"
GHPR_ICON_MERGED="MERGED"
```

## 常见问题

**PR 段不显示？**
- `gh auth status` 确认已登录
- `gh pr view` 需要在当前分支能找到对应 PR（fork / 远程分支等）
- 非 git 仓库或未推送分支下不显示属正常行为

**终端不支持点击？**
- 设置 `GHPR_HYPERLINK=0`，`#123` 会退化为纯文本
- 或换一个支持 OSC 8 的终端

**提示符刷新延迟？**
- 这是异步加载的预期行为：首屏先显示无 git/PR 的版本，worker 完成后自动 `reset-prompt`
