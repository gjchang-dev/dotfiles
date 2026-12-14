# 給人看：Mac zsh 的個人設定。install.sh 會在 ~/.zshrc 最後加一行 source 這個檔
# ~/.zshrc 本身不進 git（放每台機器自己的東西，例如 VS Code 的登入轉送）
# 這個檔會進 git，不放任何帳密、token

# 這個檔所在的 dotfiles 目錄（:A 解開 symlink、:h 取資料夾）
DOTFILES="${0:A:h}"

# ========== 1. bash、zsh 共用的 alias 與函式（ll、gt、vil、gup、gco…）==========
source "$DOTFILES/shell/common.sh"

# ========== 2. zsh 專用 ==========
alias sb='source ~/.zshrc'
alias vb='vim "$DOTFILES/zshrc"'
# zsh 的 history 50 是「從第 50 筆開始列」，要最近 50 筆得寫 -50
alias his='history -50'

# ========== 3. tmux（只開在 Mac 上）==========
alias tml='tmux ls'
# tma [session]：接回 tmux session；不給名稱就用 fzf 挑
# 已經在 tmux 裡面時改用 switch-client 切過去，避免 tmux 裡面再套一層 tmux
tma() {
    local s="$1"
    if [ -z "$s" ]; then
        s=$(tmux ls -F '#S' 2>/dev/null | fzf --prompt='tmux session > ') || return
    fi
    if [ -n "$TMUX" ]; then
        # 已經在這個 session 裡，switch-client 不會有任何反應，明講出來
        [ "$(tmux display -p '#S')" = "$s" ] && { echo "已經在 $s 裡了"; return; }
        tmux switch-client -t "$s"
    else
        tmux attach -t "$s"
    fi
}

# practice：一鍵進入 embedded-practice 開發環境
# 開 OrbStack → 啟動容器 → 建 / 接回 tmux 的 practice session，新 window / pane 自動 docker exec 進容器
# 每一步都先檢查狀態，什麼時候跑都安全
practice() {
  local name=embedded-practice
  local cmd="docker exec -it -u vscode -w /home/vscode/git/$name $name bash"

  # 1. OrbStack 沒在跑就打開，最多等 30 秒讓 docker 能回應
  if ! docker info >/dev/null 2>&1; then
    open -a OrbStack
    for i in {1..30}; do
      docker info >/dev/null 2>&1 && break
      sleep 1
    done
  fi

  # 2. 容器沒在跑就啟動；容器不存在就提醒用 VS Code 重建
  if [ "$(docker inspect -f '{{.State.Running}}' $name 2>/dev/null)" != "true" ]; then
    docker start $name >/dev/null || { echo "找不到容器 $name，請用 VS Code 開 ~/git/$name 再 Reopen in Container，或跑 practice-rebuild"; return 1; }
  fi

  # 3. 沒有 practice 這個 tmux session 就建一個，第一個 window 直接進容器
  if ! tmux has-session -t practice 2>/dev/null; then
    tmux new-session -d -s practice "$cmd"
  fi
  tmux set-option -t practice default-command "$cmd" >/dev/null

  # 4. 接進 session；已經在 tmux 裡就用切換的
  if [ -n "$TMUX" ]; then
    # 已經在 practice 裡（例如從 Prefix M / Prefix C 開的 Mac shell），切換不會有反應，明講出來
    [ "$(tmux display -p '#S')" = "practice" ] && { echo "已經在 practice 裡了：Prefix c 開新 window 進容器"; return; }
    tmux switch-client -t practice
  else
    tmux attach -t practice
  fi
}

# frdm：一鍵進入 FRDM-IMX8MPLUS 的 Yocto 建置容器（跟 practice 同一套流程，只是容器、session、起始目錄不同）
# 開 OrbStack → 啟動容器 → 建 / 接回 tmux 的 frdm session，新 window / pane 自動 docker exec 進容器
# 長時間 bitbake 在這裡跑：Ghostty、VS Code 關掉都不會中斷，再打 frdm 就接回來
frdm() {
  local name=frdm-imx8mplus session=frdm
  local cmd="docker exec -it -u vscode -w /home/vscode/yocto $name bash"

  # 1. OrbStack 沒在跑就打開，最多等 30 秒讓 docker 能回應
  if ! docker info >/dev/null 2>&1; then
    open -a OrbStack
    for i in {1..30}; do
      docker info >/dev/null 2>&1 && break
      sleep 1
    done
  fi

  # 2. 容器沒在跑就啟動；容器不存在就提醒用 VS Code 建
  if [ "$(docker inspect -f '{{.State.Running}}' $name 2>/dev/null)" != "true" ]; then
    docker start $name >/dev/null || { echo "找不到容器 $name，請用 VS Code 開 ~/git/embedded-practice → Reopen in Container → 選 frdm-imx8mplus"; return 1; }
  fi

  # 3. 沒有 frdm 這個 tmux session 就建一個，第一個 window 直接進容器
  if ! tmux has-session -t $session 2>/dev/null; then
    tmux new-session -d -s $session "$cmd"
  fi
  tmux set-option -t $session default-command "$cmd" >/dev/null

  # 4. 接進 session；已經在 tmux 裡就用切換的
  if [ -n "$TMUX" ]; then
    [ "$(tmux display -p '#S')" = "$session" ] && { echo "已經在 $session 裡了：Prefix c 開新 window 進容器"; return; }
    tmux switch-client -t $session
  else
    tmux attach -t $session
  fi
}

# pcode：從 Mac 打開一個「連著 embedded-practice 容器」的 VS Code 視窗（等於打開資料夾再 Reopen in Container）
# 網址格式：vscode-remote://dev-container+<Mac 資料夾路徑轉成 hex>/<容器裡的資料夾>
pcode() {
  local dir="$HOME/git/embedded-practice"
  local hex=$(printf %s "$dir" | xxd -p | tr -d '\n')
  code --folder-uri "vscode-remote://dev-container+${hex}/home/vscode/git/embedded-practice"
}

# practice-rebuild：刪掉 embedded-practice 容器、照 devcontainer.json 重建，再接回 practice
# 會砍掉容器裡手動裝的東西，所以要打完整容器名稱確認，防止誤按
# 需要 devcontainer CLI（VS Code：Dev Containers: Install devcontainer CLI）
practice-rebuild() {
  local name=embedded-practice ans
  command -v devcontainer >/dev/null || { echo "找不到 devcontainer CLI，先在 VS Code 跑 Dev Containers: Install devcontainer CLI"; return 1; }

  echo "⚠️  要重建容器 $name：容器裡手動裝的東西會消失，practice 的 pane 會全部斷線"
  echo "    （程式碼、dotfiles、bash 歷史、gh 登入會保留）"
  read "ans?確定的話請輸入容器名稱 $name： "
  [ "$ans" = "$name" ] || { echo "輸入不符，取消"; return 1; }

  devcontainer up --workspace-folder ~/git/$name --remove-existing-container || { echo "重建失敗，看上面的錯誤訊息"; return 1; }
  practice
}

# ========== 4. fzf ==========
source "$DOTFILES/fzf/fzf.zsh"
