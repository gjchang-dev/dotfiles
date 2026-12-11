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
| `fzf/` | fzf 的按鍵綁定（`Ctrl+t`、`Ctrl+r`、`Option+c`） | Mac、容器 |
| `CHEATSHEET.md` | **快捷鍵速查，忘了先看這個** | 人 |

容器要裝的工具不在這裡，在 `~/embedded-practice/.devcontainer/devcontainer.json`。

## 換新 Mac 時

```sh
git clone https://github.com/gjchang-dev/dotfiles ~/git/dotfiles
brew bundle --file=~/git/dotfiles/Brewfile
bash ~/git/dotfiles/install.sh
```

再到 VS Code：`Cmd + Shift + P` → `Dev Containers: Install devcontainer CLI`（在 `/usr/local/bin` 建 symlink，`practice-rebuild` 要用；開新 shell 或 `rehash` 後 `devcontainer --version` 確認）。

容器不用手動做：`~/git/dotfiles` 會掛進容器的 `/home/vscode/dotfiles`，Rebuild 時自動跑 `install.sh`。

## 改設定之後

- shell：`sb` 重新載入
- tmux：`Prefix r`
- Ghostty：`Cmd + Shift + ,`
- 新增 Mac 工具：加進 `Brewfile`，再 `brew bundle --file=~/git/dotfiles/Brewfile`
- 確認 commit 用的是 noreply 信箱（公開 repo）再 push

詳細過程見 Obsidian：`3_Resource/工具SOP/Mac_Docker_SOP/Mac tmux 進容器工作流 SOP`
