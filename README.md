# dotfiles

> 👤 給人看

**一句話：不管在哪台機器、哪個容器，打開來都是我習慣的樣子。**

vim、tmux、Ghostty、zsh / bash、git 的設定，加上 Mac 要裝的工具清單，全部放在這裡用 git 管。

## 裡面有什麼

| 檔案 | 管什麼 | 誰用 |
|---|---|---|
| `Brewfile` | Mac 要裝的工具（tmux、fzf、glow、Ghostty…） | Mac |
| `install.sh` | 把下面的設定接到家目錄（symlink 或加一行 source），重複跑也安全 | Mac、容器 |
| `zshrc` / `bashrc` | Mac 的 zsh / 容器的 bash | 各自 |
| `shell/common.sh` | 兩邊共用的 alias 和函式（`gs`、`fcd`、`gco`…） | Mac、容器 |
| `vimrc`、`tmux.conf`、`inputrc`、`gitconfig` | vim、tmux、bash 行編輯、git | Mac、容器 |
| `ghostty/config` | 終端機 Ghostty | Mac |
| `vscode/settings.json` | VS Code 使用者設定（symlink） | Mac |
| `fzf/` | fzf 的按鍵綁定（`Ctrl+t`、`Ctrl+r`、`Option+c`） | Mac、容器 |
| `CHEATSHEET.md` | **快捷鍵速查，忘了先看這個** | 人 |

容器要裝的工具不在這裡，在 `~/git/embedded-practice/.devcontainer/Dockerfile`（apt）和 `devcontainer.json`。

## 換新 Mac 時

連同練習環境一起還原，照順序做：

1. `xcode-select --install`（git、編譯工具）
2. 裝 Homebrew（<https://brew.sh> 那行指令）。⚠️ 裝完照它最後印的 **Next steps** 把 `eval "$(/opt/homebrew/bin/brew shellenv)"` 加進 `~/.zprofile`，不然 Apple Silicon 的 Mac 找不到 `brew`；開新分頁 `which brew` 確認
3. clone 這個 repo，裝工具、接設定：

```sh
git clone https://github.com/gjchang-dev/dotfiles ~/git/dotfiles   # 路徑寫死，devcontainer.json 從這裡掛
brew bundle --file=~/git/dotfiles/Brewfile                         # 含 Ghostty、OrbStack、VS Code
bash ~/git/dotfiles/install.sh
```

4. `open -a OrbStack`，用途選 **Docker**；`docker run --rm hello-world` 確認
5. `gh auth login`；push 前確認 `git config user.email` 是 noreply 地址（公開 repo）
6. 確認：`which code devcontainer` 都有路徑（Brewfile 的 VS Code cask 會順便裝 `code`、`devcontainer` 是 brew formula）。`install.sh` 已經順便做好：Dev Containers 擴充套件、VS Code 使用者設定（`vscode/settings.json`）、容器要掛的 `~/.claude-devcontainer/embedded-practice` 資料夾
7. clone 練習環境和作品：

```sh
git clone https://github.com/gjchang-dev/embedded-practice ~/git/embedded-practice
git clone https://github.com/gjchang-dev/embedded-c-practice ~/git/embedded-practice/projects/c
git clone https://github.com/gjchang-dev/embedded-cpp-practice ~/git/embedded-practice/projects/cpp
```

8. `devcontainer up --workspace-folder ~/git/embedded-practice`（或 VS Code 打開資料夾 → Reopen in Container），再打 `practice`
9. 容器裡 `gh auth login` 一次，再 `gh auth setup-git`（gh 登入存在 Docker volume，新電腦是空的）

容器的設定不用手動做：`~/git/dotfiles` 會掛進容器的 `~/git/dotfiles`（`/home/vscode/git/dotfiles`，兩邊路徑一樣），建容器時自動跑 `install.sh`；容器的工具寫在 `embedded-practice/.devcontainer/Dockerfile`。

## 改設定之後

- shell：`sb` 重新載入
- tmux：`Prefix r`
- Ghostty：`Cmd + Shift + ,`
- 新增 Mac 工具：加進 `Brewfile`，再 `brew bundle --file=~/git/dotfiles/Brewfile`
- 確認 commit 用的是 noreply 信箱（公開 repo）再 push

詳細過程見 Obsidian：`3_Resource/工具SOP/Mac_Docker_SOP/Mac tmux 進容器工作流 SOP`
