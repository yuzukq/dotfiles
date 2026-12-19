function hkr --description 'Review changes in hunk: since origin/main by default, or a range picked with fzf'
  argparse 'r/range' 't/tui' 's/session' 'h/help' -- $argv; or return 1

  if set -q _flag_help
    echo "usage: hkr [-r|--range] [-t|--tui] [-s|--session] [-- <pathspec...>]"
    echo "  (なし)  リモートの main 先頭から、未コミット分を含む現在までの差分（ライブ更新）"
    echo "  -r      起点コミット → 終点を fzf で選ぶ（起点自身の変更も含む。終点の「作業ツリー」は未コミット分込み）"
    echo "  -t      ブラウザではなく TUI で開く"
    echo "  -s      新しく開かず、開いている hunk セッションの中身を差し替える"
    return 0
  end

  if not git rev-parse --git-dir >/dev/null 2>&1
    echo "Not a git repository" >&2
    return 1
  end

  set -l range
  set -l label

  if not set -q _flag_range
    # リモートのデフォルトブランチ（origin/HEAD → origin/main → origin/master → main）
    set -l main_ref (git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)
    if test -z "$main_ref"
      for candidate in origin/main origin/master main master
        if git rev-parse --verify --quiet "$candidate^{commit}" >/dev/null
          set main_ref $candidate
          break
        end
      end
    end
    if test -z "$main_ref"
      echo "main に当たるブランチが見つかりません。hkr -r で範囲を選んでください" >&2
      return 1
    end

    # main が先に進んでいても他人の変更が逆向きに混ざらないよう、分岐点を起点にする
    set -l base (git merge-base HEAD $main_ref 2>/dev/null)
    or set base (git rev-parse $main_ref)
    set range $base
    set label "$main_ref ("(string sub -l 7 $base)") .. 作業ツリー"
  else
    set -l log_format '%C(yellow)%h%C(reset) %C(green)%ad%C(reset) %s %C(auto)%d%C(reset) %C(blue)<%an>%C(reset)'

    # 1. 起点
    set -l start (
      git log --color=always --date=format:'%m/%d %H:%M' --format=$log_format -n 500 \
      | fzf --ansi --no-sort --with-shell 'sh -c' \
            --prompt '起点> ' \
            --header '起点コミットを選ぶ（このコミットの変更から含める）' \
            --preview 'git show --stat --color=always {1}' \
            --preview-window 'right:55%:wrap' \
      | awk '{print $1}'
    )
    test -z "$start"; and return 0

    # 起点コミット自身の変更を含めるため、比較の基準はその親にする
    set -l base (git rev-parse --verify --quiet "$start^")
    or set base (git hash-object -t tree /dev/null) # ルートコミットなら空ツリー

    # 2. 終点（起点〜HEAD の範囲だけを候補にする）
    set -l worktree_label '●  作業ツリー（未コミット含む・ライブ更新）'
    set -l end (
      begin
        echo $worktree_label
        git log --color=always --date=format:'%m/%d %H:%M' --format=$log_format "$base..HEAD" 2>/dev/null
        or git log --color=always --date=format:'%m/%d %H:%M' --format=$log_format HEAD
      end \
      | fzf --ansi --no-sort --with-shell 'sh -c' \
            --prompt '終点> ' \
            --header "終点を選ぶ（起点: $start）" \
            --preview "if [ {1} = ● ]; then git diff --stat --color=always $base; else git diff --stat --color=always $base {1}; fi" \
            --preview-window 'right:55%:wrap' \
      | awk '{print $1}'
    )
    test -z "$end"; and return 0

    set range $base
    set label "$start^ .. 作業ツリー"
    if test "$end" != '●'
      set range $base $end
      set label "$start^ .. $end"
    end
  end

  # パス指定があるときだけ `-- <pathspec>` を付ける
  set -l args $range
  if test (count $argv) -gt 0
    set -a args (string join \n -- '--' $argv)
  end

  echo "hunk: $label $argv"

  if set -q _flag_session
    hunk session reload --repo . -- diff $args
  else if set -q _flag_tui
    hunk diff $args
  else
    hunk diff --web $args
  end
end
