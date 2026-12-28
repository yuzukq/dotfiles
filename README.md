# Development-Environment-Configuration
```bash
  ████████   ████████     ██████   ██████  ███  █████                   
 ███▒▒▒▒███ ███▒▒▒▒███   ▒▒██████ ██████  ▒▒▒  ▒▒███                    
▒▒▒    ▒███▒███   ▒███    ▒███▒█████▒███  ████  ▒███ █████ █████ ████   
   ██████▒ ▒▒█████████    ▒███▒▒███ ▒███ ▒▒███  ▒███▒▒███ ▒▒███ ▒███    
  ▒▒▒▒▒▒███ ▒▒▒▒▒▒▒███    ▒███ ▒▒▒  ▒███  ▒███  ▒██████▒   ▒███ ▒███    
 ███   ▒███ ███   ▒███    ▒███      ▒███  ▒███  ▒███▒▒███  ▒███ ▒███    
▒▒████████ ▒▒████████     █████     █████ █████ ████ █████ ▒▒████████   
 ▒▒▒▒▒▒▒▒   ▒▒▒▒▒▒▒▒     ▒▒▒▒▒     ▒▒▒▒▒ ▒▒▒▒▒ ▒▒▒▒ ▒▒▒▒▒   ▒▒▒▒▒▒▒▒                                                                                                       
```
---

## Mac セットアップ手順

### 1. Homebrew
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
```

### 2. chezmoi
```bash
brew install chezmoi
```

### 3. dotfiles を clone
```bash
git clone https://github.com/yuzukq/dotfiles ~/dotfiles
```

### 4. chezmoi を初期化
```bash
chezmoi init --source ~/dotfiles
```

プロファイルを選択する．

| 質問 | 内容 |
|---|---|
| このマシンの用途 | `personal` / `work` |
| git の user.name / user.email | このマシンでの標準の名前とメールを設定する |
| 個人リポジトリで使うメール | `work` のときだけ。dotfiles へのコミットは自動でこのメールになる |

### 5. dotfiles を適用
```bash
chezmoi apply
```

- `.chezmoidata/packages.yaml` のパッケージが `brew bundle --no-upgrade` で入る（入っていないものだけ。アップデートはしない）
- パッケージ一覧を変えたときだけ、次の apply でインストール用のスクリプトがもう一度動く
- 初回だけ Node.js（fnm の LTS）、Claude Code（ネイティブ版）、デフォルトシェルの fish への変更を行う
- Docker（OrbStack / Docker Desktop）と npm のグローバルパッケージは管理しない。マシンごとに入れる

### マシン固有の設定（chezmoi 管理外）

| ファイル | 置くもの |
|---|---|
| `~/.config/fish/config.local.fish` | OrbStack・Docker・rustup などがインストール時に追記する行、会社のプロキシ |
| `~/.config/ghostty/config.local` | 背景画像のパス（`background-image = ...`） |
| `~/.gitconfig.local` | 署名鍵、社内ホストへの url 書き換え、個人リポジトリ用の `includeIf` など |

このリポジトリは公開しているため、会社のメールアドレスやホスト名はこれらのファイルか chezmoi の質問の答えにだけ書く。

### 6. Raycast の設定を復元
1. Raycast を起動
2. Settings → Import から `dotfiles/raycast/` 内の `.rayconfig` ファイルを選択
3. パスワードを入力（パスワードマネージャーで管理）

### 7. hunk のブラウザ画面の見た目
配色（miku-booth テーマ）は `~/.config/hunk/config.toml` として chezmoi で入る。フォントは hunk に設定がないため、ブラウザ側で上書きする。

1. Brave に拡張機能 **Stylus** を入れる
2. `hunk diff --web` などでレビュー画面を開き、Stylus のポップアップで `127.0.0.1` の部分を押してサイト単位のスタイルを新規作成
3. `dotfiles/stylus/hunk-web.css` の中身を貼り付けて保存
4. 同じ画面で Brave Shields をオフにする（指紋採取対策で、自分で入れたフォントの Maple Mono・Noto Sans JP がページから使えなくなるため。対象は `127.0.0.1` だけ）

### 8. システム設定

**Karabiner-Elements**
- アクセシビリティの許可を付与

**キーボード**
- ファンクションキー → 「F1、F2 などのキーを標準のファンクションキーとして使用」を ON
- キーボードショートカット → Spotlight → 「Spotlight 検索を表示」の Cmd+Space を**無効化**
- キーボードショートカット → 入力ソース → 「前の入力ソースを選択」に **Cmd+Space** を割り当て

**Raycast**
- Raycast のホットキーを **Hyper+Space** に設定
  （Karabiner により物理的な左 Cmd キーが Hyper Key に変換されるため、左 Cmd+Space で起動）
