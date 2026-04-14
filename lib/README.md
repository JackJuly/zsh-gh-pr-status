# lib/

放置 [`mafredri/zsh-async`](https://github.com/mafredri/zsh-async) 的 `async.zsh`：

```sh
curl -fsSL https://raw.githubusercontent.com/mafredri/zsh-async/main/async.zsh \
    -o lib/async.zsh
```

插件加载时会优先使用本目录下的 `async.zsh`；若不存在，会尝试使用环境中已加载的 `async_init`（例如通过 OMZ 插件方式安装的 zsh-async）。

**是否将 async.zsh 一起提交到仓库？**

- 一起提交（vendoring）：用户一条命令装完，体验更好。zsh-async 采用 MIT，需保留其版权头。
- 不提交，README 指引安装：仓库更干净，升级更方便。

建议在正式发布前二选一；当前骨架两种都能工作。
