#!/bin/bash
# Mac 側の死活を GitHub に押し出す heartbeat
#
#   bash scripts/ops-heartbeat.sh
#
# 30分ごとに launchd から実行する想定。稼働中ジョブの一覧と時刻を
# ops/heartbeat ブランチに push するだけ。
#
# なぜ「押す」側なのか:
#   監視を Mac 側に置くと、Mac が死んだとき監視も一緒に死ぬ。実際 2026-08-10 に
#   Chrome の自動更新で全ジョブが停止したが、異常を検知する pipeline-heartbeat も
#   同じ Mac で止まっており、5日間 誰も気づかなかった。
#   そこで「来なくなったこと」を GitHub Actions 側で検知する形にする。
#   Mac が丸ごと落ちても、押されなくなること自体が異常の証拠になる。
#
# 作業ツリーは触らない。専用の worktree を使うため、Mac 上で進行中の作業と衝突しない。

set -uo pipefail

MAIN_REPO="${DAILY_HACK_REPO:-/Users/ny/projects/anta-baka-x/blog}"
WT="${OPS_HEARTBEAT_WORKTREE:-$HOME/.openclaw/ops-heartbeat-wt}"
BRANCH="${OPS_HEARTBEAT_BRANCH:-ops/heartbeat}"

die() { echo "ops-heartbeat: $1" >&2; exit 1; }

[ -d "$MAIN_REPO/.git" ] || die "リポジトリが見つからない: $MAIN_REPO"

# --- 自分自身を最新にしてから走る -------------------------------------------
#
# main にマージしても、このスクリプトは Mac 上の古いままだった。
# 2026-08-16 に実測: #171 をマージした 18 分後の heartbeat に、新しい項目が
# 一切載っていなかった。**誰かが手で pull しない限り反映されない構造**だった。
#
# このジョブは 30 分ごとに確実に走る唯一のものなので、ここで自分を更新する。
#
# **作業ツリーには触らない。** `git pull` すると Mac 上で進行中の作業と衝突しうる。
# origin/main から中身だけ取り出して、それを実行し直す。

if [ -z "${OPS_HEARTBEAT_SELF_UPDATED:-}" ]; then
  latest="${TMPDIR:-/tmp}/ops-heartbeat-latest.sh"
  git -C "$MAIN_REPO" fetch -q origin main 2>/dev/null || true
  if git -C "$MAIN_REPO" show origin/main:scripts/ops-heartbeat.sh > "$latest" 2>/dev/null \
     && [ -s "$latest" ] && ! cmp -s "$latest" "$0"; then
    echo "ops-heartbeat: 新しい版に入れ替えて実行し直す" >&2
    # 環境変数で 1 回だけに制限する。取り違えても無限ループにならない
    OPS_HEARTBEAT_SELF_UPDATED=1 exec /bin/bash "$latest" "$@"
  fi
fi

# --- 切れた remote-control を繋ぎ直す（フラグがあるときだけ） ---------------
#
# 2026-08-17、Mac 側の `/remote-control` 接続が切れ、クラウドからの依頼が
# `SESSION_STATUS_PENDING` のまま届かなくなった。利用者は外出中で PC を開けない。
#
# Mac 本体と launchd は生きている（heartbeat が届き続けている）ため、
# **この 30 分ごとのジョブが、クラウドから Mac を動かせる唯一の経路**になる。
#
# 危険な操作なので、**リポジトリにフラグファイルがあるときだけ**動く。
# 不要になったら `ops/reconnect-request` を消せば止まる。

# フラグは **作業ツリーではなく `origin/main` を見る。**
# Mac の作業ツリーは誰かが pull しない限り古いままで、置いたファイルが見えない。
# 自己更新の直前で `git fetch origin main` を済ませてあるので、これで最新が引ける。
TMUX_SESSION="${OPS_RECONNECT_TMUX:-dhblog2}"
reconnect_status="無効（フラグ無し）"

if git -C "$MAIN_REPO" cat-file -e origin/main:ops/reconnect-request 2>/dev/null; then
  # launchd は PATH が最小限。絶対パスで拾えるようにしておく
  TMUX_BIN="$(command -v tmux 2>/dev/null || true)"
  [ -n "$TMUX_BIN" ] || TMUX_BIN=/opt/homebrew/bin/tmux
  CLAUDE_BIN="$(command -v claude 2>/dev/null || true)"
  [ -n "$CLAUDE_BIN" ] || CLAUDE_BIN=/opt/homebrew/bin/claude

  if [ ! -x "$TMUX_BIN" ] || [ ! -x "$CLAUDE_BIN" ]; then
    reconnect_status="tmux か claude が見つからない"
  elif "$TMUX_BIN" has-session -t "$TMUX_SESSION" 2>/dev/null; then
    reconnect_status="既に起動している"
  else
    # 直近の会話を選ぶ。**新しい会話を作らない。** 文脈が失われるため
    # **ディレクトリ名を決め打ちしない。** 2026-08-19 に
    # `-Users-ny--projects-anta-baka-x-blog` と書いて外した（ダッシュが 1 つ多い）。
    # Claude Code は `/` も `.` も `-` に置き換えるため、ドットを含むパスだけが
    # 二重ダッシュになる。`/Users/ny/.openclaw/workspace` → `-Users-ny--openclaw-workspace`、
    # `/Users/ny/projects/anta-baka-x/blog` → `-Users-ny-projects-anta-baka-x-blog`。
    #
    # 規則を推測して書くより、**実在するディレクトリから探す**ほうが確実。
    SID=""
    for d in "$HOME"/.claude/projects/*anta-baka-x-blog; do
      [ -d "$d" ] || continue
      SID="$(ls -t "$d"/*.jsonl 2>/dev/null | head -1 | sed 's#.*/##; s#\.jsonl$##')"
      [ -n "$SID" ] && break
    done
    if [ -z "$SID" ]; then
      reconnect_status="復旧する会話が見つからない"
    elif "$TMUX_BIN" new -d -s "$TMUX_SESSION" \
           "cd '$MAIN_REPO' && '$CLAUDE_BIN' --resume $SID" 2>/dev/null; then
      sleep 25
      "$TMUX_BIN" send-keys -t "$TMUX_SESSION" "/remote-control" Enter 2>/dev/null || true
      reconnect_status="起動して /remote-control を送った"
    else
      reconnect_status="tmux の起動に失敗した"
    fi
  fi
fi

# --- worktree を用意する（初回のみ） -------------------------------------

git -C "$MAIN_REPO" fetch -q origin "$BRANCH" 2>/dev/null || true

if [ ! -e "$WT/.git" ]; then
  mkdir -p "$(dirname "$WT")"
  if git -C "$MAIN_REPO" show-ref --verify --quiet "refs/remotes/origin/$BRANCH"; then
    git -C "$MAIN_REPO" worktree add -f "$WT" -B "$BRANCH" "origin/$BRANCH" >/dev/null \
      || die "worktree の作成に失敗した"
  else
    # ブランチが無い初回。履歴を持たない orphan として作る。
    git -C "$MAIN_REPO" worktree add -f --detach "$WT" >/dev/null || die "worktree の作成に失敗した"
    git -C "$WT" checkout -q --orphan "$BRANCH" || die "orphan ブランチの作成に失敗した"
    git -C "$WT" rm -rqf . >/dev/null 2>&1 || true
  fi
else
  git -C "$WT" fetch -q origin "$BRANCH" 2>/dev/null || true
  # **2026-11-18 affiliate（blog3 の依頼・t704・t705）**: launchd の別ジョブ（asp-sync・毎朝 6:12）は
  # この worktree の reports/asp-sync/ に直接書く。下の reset --hard が、commit される前にその変更を
  # origin の版へ書き戻していたため、status.json が 11/14 のまま 4 日止まった。
  # reset の前に、外のジョブが書く場所で「変わった・増えた」ファイルだけを退避し、reset の後に戻す。
  _keep="$(mktemp -d "${TMPDIR:-/tmp}/hb-keep.XXXXXX")"
  for _d in reports/asp-sync; do
    git -C "$WT" status --porcelain -- "$_d" 2>/dev/null | sed -n 's/^.. //p' | while IFS= read -r _f; do
      [ -f "$WT/$_f" ] || continue
      mkdir -p "$_keep/$(dirname "$_f")" && cp -p "$WT/$_f" "$_keep/$_f"
    done
  done
  git -C "$WT" reset -q --hard "origin/$BRANCH" 2>/dev/null || true
  if [ -n "$(ls -A "$_keep" 2>/dev/null)" ]; then
    cp -Rp "$_keep/." "$WT/" 2>/dev/null && echo "ops-heartbeat: 外のジョブの出力を残した（$(cd "$_keep" && find . -type f | wc -l | tr -d ' ') 件）" >&2
  fi
  rm -rf "$_keep"
fi

# --- コミットされたタスクを Mac 上で実行する --------------------------------
#
# **これがクラウドから Mac へ仕事を渡す正式な経路。**
#
# それまでは Mac の Claude セッションに依頼していたが、その経路は
#   1. remote-control の接続  2. OAuth の認証  3. 会話 ID の一致
# の 3 つすべてに依存し、どれか 1 つ壊ると全部止まる。2026-08-16〜19 に
# 3 つとも壊れ、**依頼が 3 日間 1 件も届かなかった。**
#
# このジョブは launchd から 30 分ごとに走り、接続にも認証にも依存しない。
#
# **実行そのものは `scripts/ops-run-tasks.sh` に移した。**
# 2026-08-30、承認済みの X 投稿が 30 分間隔に阻まれて 2 時間 20 分 出せなかった。
# 死活監視の間隔（30 分で妥当）と、命令が届くまでの時間（30 分では話にならない）は
# **別の要求**なので、実行を切り出して 1 分間隔のポーラーからも叩けるようにした。
# 経緯は `docs/x-post-latency-postmortem.md`。
#
# ここから呼ぶときは **push しない**（最後にこのスクリプトがまとめて push するため）。
# 二重実行は `ops-run-tasks.sh` 側のロックが防ぐ。
#
# 実行済みの印は heartbeat ブランチ側に残す（push されるので二重実行しない）。
# **出力は 300 字で切る。** 公開リポジトリに載るため、タスク側で秘密を出さないこと。

# --- タスクを走らせる前に、クローンを main の最新にする ----------------------
#
# **2026-09-18、`t088` が「ops/data/walk-poikatsu-apps.json が無い」で空振りした。**
# 同じ PR で足したファイルを、タスクがリポジトリから読もうとしたため。
# ランナー自身は `git show origin/main:` で取り出しているので常に最新だが、
# **作業ツリーは誰も更新していなかった。** t067（weekly-blog-report.py が無い）も
# 2026-08-30 からの 186 コミット遅れも、根はこれ。
#
# **安全側に倒す。** main にいて、追跡ファイルに変更が無いときだけ早送りする。
# 未追跡ファイルには触らない（`git clean` は打たない）。
if [ -d "$MAIN_REPO/.git" ]; then
  _br="$(git -C "$MAIN_REPO" rev-parse --abbrev-ref HEAD 2>/dev/null)"
  _dirty="$(git -C "$MAIN_REPO" status --porcelain --untracked-files=no 2>/dev/null | head -1)"
  if [ "$_br" = "main" ] && [ -z "$_dirty" ]; then
    git -C "$MAIN_REPO" fetch -q origin main 2>/dev/null || true
    git -C "$MAIN_REPO" merge --ff-only origin/main >/dev/null 2>&1 || true
  else
    # **黙って諦めない。** heartbeat に出るので、離れていれば気づける
    echo "ops-heartbeat: クローンを早送りしない（branch=$_br dirty=${_dirty:+yes})" >&2
  fi
fi

mkdir -p "$WT/done" "$WT/reports"
runner="${TMPDIR:-/tmp}/ops-run-tasks-latest.sh"
if git -C "$MAIN_REPO" show origin/main:scripts/ops-run-tasks.sh > "$runner" 2>/dev/null && [ -s "$runner" ]; then
  /bin/bash "$runner" >&2
else
  echo "ops-heartbeat: ops-run-tasks.sh を取り出せない。タスクは走らせない" >&2
fi

# `ops-run-tasks.sh` は走ったときに `last-tasks.json` を書く。
#
# **読んだら空にする。** ポーラーが走らせた分もここに残るので、空にしないと
# 次の周回でも同じ結果を載せてしまい、「2 回走った」ように見える。
# 実体（`reports/` と `done/`）は残るので、消えて困るものは無い。
tasks_json="$(cat "$WT/last-tasks.json" 2>/dev/null)"
[ -n "$tasks_json" ] || tasks_json="[]"
printf '[]\n' > "$WT/last-tasks.json" 2>/dev/null || true

# **いま走っているタスク。** `ops-run-tasks.sh` が走り始めた時点で書く。
#
# `done/` の印も `reports/` もタスクが終わってから出るので、
# 長いタスクの最中は「止まっている」と「進んでいる」が外から区別できない。
# 2026-09-13 に heartbeat が 49 分 止まったとき、まさにこれで判別できなかった。
#
# **残っていれば「実行中、または落ちた」。** 終われば消える。
running_json="$(cat "$WT/running.json" 2>/dev/null)"
[ -n "$running_json" ] || running_json="null"

# --- 現在の稼働状況を集める ----------------------------------------------

now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
host="$(hostname)"
# --- 落ちたジョブを載せ直す --------------------------------------------------
#
# **2026-09-09 に `ai.openclaw.*` が 48 本 一斉に外れ、11 日間 誰も気づかなかった。**
# 犯人は `tab-guard.js` の `haltAutomation`。9/12・9/20 にも同じことが起きている。
#
# 番人 `x-loop-guardian` は用意してあったが効かなかった。理由は 2 つ。
#
#   1. **見ている対象が X の 8 ループだけ**だった
#   2. **番人自身が `ai.openclaw.*`** なので、tab-guard に一緒に外された
#
# **`com.dailyhack.ops-heartbeat` は 3 回 とも生き残っている**（tab-guard は
# `ai.openclaw.*` しか外さない）。だから外されない側に載せ直しを持たせる。
#
# **対象は `ops/data/autoload-jobs.txt` の明示リストだけ。**
# 勝手に全部 戻すと、LLM を呼ぶジョブまで復活して**黙って費用が増える**
# （最上位ルール 2-B）。意図的に止めたいものは plist を `.disabled` にリネームする。
autoload_target=0
autoload_tried=0
autoload_loaded=0
autoload_labels=""
_LA="$HOME/Library/LaunchAgents"
_uid="$(id -u)"
_alist="${TMPDIR:-/tmp}/ops-autoload-jobs.txt"
if ! git -C "$MAIN_REPO" show origin/main:ops/data/autoload-jobs.txt > "$_alist" 2>/dev/null \
   || [ ! -s "$_alist" ]; then
  cp "$MAIN_REPO/ops/data/autoload-jobs.txt" "$_alist" 2>/dev/null || : > "$_alist"
fi
# **末尾に改行が無い最後の 1 行を落とさない**（最上位ルール 14）
while IFS= read -r _lbl || [ -n "$_lbl" ]; do
  case "$_lbl" in ''|'#'*) continue ;; esac
  _lbl="$(printf '%s' "$_lbl" | tr -d ' \t\r')"
  [ -n "$_lbl" ] || continue
  autoload_target=$((autoload_target + 1))
  # **完全一致で見る。** `grep -F` だと `chrome-cdp` が `chrome-cdp-heal` に当たる
  launchctl list 2>/dev/null | awk -v l="$_lbl" '$3==l {f=1} END {exit !f}' && continue
  _p="$_LA/$_lbl.plist"
  # `.disabled` にリネームされていれば、ここで対象外になる（意図的な停止）
  [ -f "$_p" ] || continue
  autoload_tried=$((autoload_tried + 1))
  # **`load` ではなく `bootstrap`。** `load -w` は載せずに rc=0 を返す
  launchctl bootstrap "gui/$_uid" "$_p" >/dev/null 2>&1 || true
  # **rc は証拠にならない**（最上位ルール 13）。`launchctl list` で確かめる
  if launchctl list 2>/dev/null | awk -v l="$_lbl" '$3==l {f=1} END {exit !f}'; then
    autoload_loaded=$((autoload_loaded + 1))
    autoload_labels="$autoload_labels${autoload_labels:+ }$_lbl"
    echo "ops-heartbeat: 載せ直した $_lbl" >&2
  else
    echo "ops-heartbeat: **載せ直せなかった** $_lbl" >&2
  fi
done < "$_alist"
rm -f "$_alist" 2>/dev/null || true

jobs="$(launchctl list 2>/dev/null | awk '{print $3}' | grep -E '^(ai\.openclaw|com\.dailyhack)\.' | sort)"
count="$(printf '%s' "$jobs" | grep -c . || true)"

# --- 何がジョブを勝手に戻しているのかを可視化する ---------------------------
#
# 「停止したはずのジョブが動いている」が繰り返し起きている。
# 2026-08-15 には、OpenClaw が bootout したと報告した comment-warmup が
# その後もずっと launchctl list に載り続けていた。
#
# 「落ちてたら戻す」系のジョブが犯人である疑いが強い（com.dailyhack.rc-keeper など）。
# クラウドからは Mac の plist を読めないため、ここで実行内容を押し出す。
#
# **環境変数の値は絶対に出さない。** API キーが入っている可能性があるため、
# 出すのは実行されるコマンドのパスだけにする。

reloaders=""
first_rl=1
for label in $jobs; do
  case "$label" in
    # tab-guard は 2026-08-10 に全ジョブを bootout した実績があるため必ず含める
    *keeper*|*guard*|*watchdog*|*ensure*|*supervis*) ;;
    *) continue ;;
  esac
  plist="$HOME/Library/LaunchAgents/${label}.plist"
  [ -f "$plist" ] || continue
  prog="$(plutil -p "$plist" 2>/dev/null \
    | awk '/"ProgramArguments"/,/\)/' \
    | grep -oE '"[^"]+"' | tr -d '"' | grep -v '^ProgramArguments$' \
    | tr '\n' ' ' | sed 's/ *$//' | cut -c1-300)"
  # **`-o -` を必ず付ける。** macOS の `plutil -extract KEY fmt FILE` は
  # 出力先を指定しないと **抽出結果でファイルそのものを上書きする。**
  # 2026-08-22、これを付けずに全 plist を走査したため、
  # `~/Library/LaunchAgents/ai.openclaw.*.plist` が
  # EnvironmentVariables の中身だけに潰れた（unloaded_count=56）。
  # この行も 30 分ごとに keeper / guard / watchdog 系を壊し続けていた。
  interval="$(plutil -extract StartInterval raw -o - "$plist" 2>/dev/null || echo "")"
  [ $first_rl -eq 1 ] && first_rl=0 || reloaders="$reloaders,"
  reloaders="$reloaders
      {\"label\": \"$label\", \"interval\": \"${interval}\", \"program\": \"${prog//\"/}\"}"
done

# --- plist はあるのに載っていないジョブを、全部あぶり出す -------------------
#
# **2026-08-22 の事故の根本原因はここにあった。**
#
# competitor-follower-follow（能動フォロー）は 7/07 に壊れて launchctl から
# 消えたが、**46 日間 誰も気づかなかった。** badge-followback も 13 日間。
# その間フォロワーは 12 日で +1 しか動いていない。
#
# なぜ気づけなかったか。監視は `launchctl list` の出力を見ていた。
# **消えたジョブはそこに出てこない。** 見えないものは検知できない。
#
# 対策として EXPECTED_JOBS に名前を足したが、**それだけでは足りない。**
# 手で保守するリストは、次に新しいジョブが増えたとき また同じ穴が開く。
# 「足し忘れたジョブ」は「消えても気づかれないジョブ」になる。
#
# そこで **名前を列挙せずに検知する。**
# `~/Library/LaunchAgents/` に plist があるのに `launchctl list` に無いものを
# 全部並べる。無効化したいものは plist を .disabled / .bak にリネームする
# 運用なので、**「.plist のまま載っていない」は原則すべて異常。**
#
# これなら私が名前を知らないジョブが壊れても捕まる。

unloaded=""
first_ul=1
# --- クローンが main から離れていないか ------------------------------------
#
# **2026-09-14 に、クローンが作業ブランチ `ops/t006-sauna-thread-v3` のまま
# 2 週間 放置されていたのが見つかった。** 186 コミット 遅れていて、
# `scripts/weekly-blog-report.py` が存在せず、リポジトリのファイルに依存する
# ops タスクが 2 週間ぶん全部 空振りしていた（t067 / t082 / t083）。
#
# **誰も見ていなかったから 2 週間 気づかなかった。** 毎回 heartbeat に載せる。
clone_branch="$(git -C "$MAIN_REPO" rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")"
clone_behind="null"
clone_dirty=0
if [ -d "$MAIN_REPO/.git" ]; then
  git -C "$MAIN_REPO" fetch -q origin main 2>/dev/null || true
  n="$(git -C "$MAIN_REPO" rev-list --count HEAD..origin/main 2>/dev/null || echo "")"
  [ -n "$n" ] && clone_behind="$n"
  # **`grep -c` は 0 件でも「0」を出したうえで終了コード 1 を返す。**
  # `|| echo 0` を付けると **"0\n0" の 2 行**になり、`"dirty": 0\n0` という
  # **壊れた JSON** ができる。2026-09-18〜20 の 2 日間、監視の `jq` が全部 落ちていた。
  clone_dirty="$(git -C "$MAIN_REPO" status --porcelain 2>/dev/null | grep -vc '^??' | head -1)"
  case "$clone_dirty" in ''|*[!0-9]*) clone_dirty=0 ;; esac
fi

unloaded_count=0
for plist in "$HOME/Library/LaunchAgents"/ai.openclaw.*.plist \
             "$HOME/Library/LaunchAgents"/com.dailyhack.*.plist; do
  [ -f "$plist" ] || continue
  label="$(basename "$plist" .plist)"
  # 無効化の意思表示（.disabled / .bak.*）は .plist で終わらないのでここに来ない
  printf '%s\n' "$jobs" | grep -qx "$label" && continue
  mtime="$(date -r "$plist" -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || echo "")"
  [ $first_ul -eq 1 ] && first_ul=0 || unloaded="$unloaded,"
  unloaded="$unloaded
      {\"label\": \"$label\", \"plist_mtime\": \"$mtime\"}"
  unloaded_count=$((unloaded_count + 1))
done

# --- 成果そのものが止まっていないか（ジョブの生死は代理指標にすぎない）-----
#
# ジョブが載っていても、CDP が落ちていれば 1 件も実行されない。
# 実際 7/07〜8/09 の competitor-follower-follow がその状態だった
# （ログは動くが `scrape failure: ECONNREFUSED` の連発）。
#
# **だから最後は結果で見る。** フォロワー数が増えているかどうか。
# これなら壊れ方を知らなくても、未知のジョブが死んでも、必ず捕まる。

follower_now="null"
follower_prev="null"
follower_prev_date=""
follower_days="null"
FSLOG="$HOME/.openclaw/workspace/logs/follower-snapshot.log"
if [ -f "$FSLOG" ]; then
  # **行数で遡らない。** スナップショットの実行間隔を知らないまま「直近 N 件」で
  # 比べると、間隔が短ければ数時間分を「成長が止まった」と誤報する。
  # 誤報を出す監視は無視されるようになり、結局また見落とす。
  #
  # 日付ごとに最後の値を 1 つ取り、**日付が違う 2 点**で比べる。
  # 日付が読めなければ null にして、watchdog 側の判定を丸ごと飛ばす
  # （判定不能を「増えていない」と混同しない）。
  pairs="$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}[^}]*"count_today":[0-9]+' "$FSLOG" 2>/dev/null \
    | sed -E 's/^([0-9]{4}-[0-9]{2}-[0-9]{2}).*"count_today":([0-9]+)$/\1 \2/' \
    | awk '{ last[$1] = $2 } END { for (d in last) print d, last[d] }' \
    | sort)"
  if [ -n "$pairs" ]; then
    follower_now="$(printf '%s\n' "$pairs" | tail -1 | awk '{print $2}')"
    now_date="$(printf '%s\n' "$pairs" | tail -1 | awk '{print $1}')"
    # 3 日以上前で、記録がある最も新しい日
    cutoff="$(date -u -v-3d +%Y-%m-%d 2>/dev/null || date -u -d '3 days ago' +%Y-%m-%d 2>/dev/null || echo "")"
    if [ -n "$cutoff" ]; then
      older="$(printf '%s\n' "$pairs" | awk -v c="$cutoff" '$1 <= c' | tail -1)"
      if [ -n "$older" ]; then
        follower_prev="$(printf '%s' "$older" | awk '{print $2}')"
        follower_prev_date="$(printf '%s' "$older" | awk '{print $1}')"
        follower_days=$(( ( $(date -u -j -f %Y-%m-%d "$now_date" +%s 2>/dev/null || date -u -d "$now_date" +%s) \
                          - $(date -u -j -f %Y-%m-%d "$follower_prev_date" +%s 2>/dev/null || date -u -d "$follower_prev_date" +%s) ) / 86400 ))
      fi
    fi
  fi
  [ -z "$follower_now" ] && follower_now="null"
  [ -z "$follower_prev" ] && follower_prev="null"
fi

# **`follower_now` は「最後に記録された日の値」であって「いまの値」ではない。**
# 記録が止まれば、**古い数字が「いま」として出続ける**（最上位ルール 11）。
#
# 2026-09-20 に、**9/8 の 227 を 12 日間「いま」として出していた。**
# しかも `now_date == prev_date` になるため `span_days` が 0 になり、
# watchdog 側の「増えていない」判定は `span >= 3` の条件で**丸ごと飛んでいた。**
# 止まっていること自体が、どこにも出ていなかった。
follower_stale="null"
follower_age_days="null"
if [ -n "${now_date:-}" ]; then
  _nd="$(date -u -j -f %Y-%m-%d "$now_date" +%s 2>/dev/null || date -u -d "$now_date" +%s 2>/dev/null || echo "")"
  if [ -n "$_nd" ]; then
    follower_age_days=$(( ( $(date -u +%s) - _nd ) / 86400 ))
    if [ "$follower_age_days" -ge 2 ]; then follower_stale="true"; else follower_stale="false"; fi
  fi
fi

# 目標設定（014 までで target=300 / deadline=2026-09-30 を入れてある）
follower_target="null"
follower_deadline=""
FCFG="$HOME/.openclaw/workspace/data/follower-target-config.json"
if [ -f "$FCFG" ]; then
  follower_target="$(grep -o '"target"[[:space:]]*:[[:space:]]*[0-9]*' "$FCFG" 2>/dev/null | grep -oE '[0-9]+' | head -1 || true)"
  [ -z "$follower_target" ] && follower_target="null"
  follower_deadline="$(grep -o '"deadline"[[:space:]]*:[[:space:]]*"[^"]*"' "$FCFG" 2>/dev/null | sed 's/.*"deadline"[[:space:]]*:[[:space:]]*"//; s/"$//' | head -1 || true)"
fi

# --- 本日の実活動を数える -------------------------------------------------
#
# ジョブが `launchctl list` に載っていることは、**リプが打てている証拠にならない。**
# 2026-08-15 に、載っているのに実際は動いていない（OAuth 失効で生成が失敗する）
# 状態が起きたが、クラウドからは区別できなかった。
#
# そこでログから「今日いくつ投稿したか」を数え、押し出す。
# ログの場所は docs/openclaw-recovery.md に記録がある実在のパス。
#
# **検出条件は実機のログ書式に合わせること。** 最初の実装は `tweet_id` という文字列と
# `2026-08-16` 形式の日付を条件にしていたが、実機の成功記録は次の形で、
# **どちらも含まれていなかった。** 投稿があっても 0 件と数えていた。
#
#   {"ok":true,"entry_id":"comment-20260816-...
#   [2026-08-16T19:03:05] today's reply-conn...
#
# 日付の表記が 2 通りある（`20260816` と `2026-08-16`）ため、両方を見る。

LOGS="${OPENCLAW_LOGS:-$HOME/.openclaw/workspace/logs}"
today="$(date -u +%Y-%m-%d)"
today_local="$(date +%Y-%m-%d)"
today_plain="$(date +%Y%m%d)"
today_plain_utc="$(date -u +%Y%m%d)"
posted_today=0
activity_sources=""
activity_detail="判定不能"

if [ -d "$LOGS" ]; then
  activity_detail="ログを走査した"
  first_src=1
  for f in "$LOGS"/*.log; do
    [ -e "$f" ] || continue
    # 成功記録は 2 通りの書き方をされている。grep -c は行単位で数えるため、
    # 両方に当たる行があっても二重には数えない。
    #   1. JSON 形式:  {"ok":true,"entry_id":"comment-20260816-...
    #   2. 行頭に日時: [2026-08-16T19:03:05] ... tweet_id ...
    n="$(grep -cE "(\"ok\":true.*(${today_plain}|${today_plain_utc}))|((${today}|${today_local}).*tweet_id)" \
      "$f" 2>/dev/null || true)"
    [ "${n:-0}" -eq 0 ] && continue
    posted_today=$((posted_today + n))
    [ $first_src -eq 1 ] && first_src=0 || activity_sources="$activity_sources,"
    activity_sources="$activity_sources
      {\"file\": \"$(basename "$f")\", \"count\": $n}"
  done
fi

# --- 認証の状態を見る -----------------------------------------------------
#
# 2026-08-15 に OAuth が失効し、Mac のセッションが 2 時間半 何も返さなくなった。
# クラウド側からは connected に見え、fire_trigger も成功するため判別できない。
# 症状は「返事が来ない」だけで、失効を知る手段が無かった。
#
# そこで 2 つの経路で見る。片方が取れなくても、もう片方が効く。
#   1. 直近の会話ログに認証エラーが出ていないか（launchd から必ず読める）
#   2. Keychain のトークン有効期限（読めれば失効「前」に警告できる）

auth_ok="null"        # true / false / null(判定不能)
auth_expires="null"
auth_detail="判定不能"

# 1) 直近3時間に更新された会話ログの末尾に認証エラーが出ていないか。
#    ファイル全体を見ると過去の失効が永久に残るため、末尾 200KB だけ見る。
auth_err=""
while IFS= read -r f; do
  [ -n "$f" ] || continue
  if tail -c 200000 "$f" 2>/dev/null \
       | grep -qE 'OAuth session expired|Not logged in'; then
    auth_err="$f"
    break
  fi
done <<EOF
$(find "$HOME/.claude/projects" -name '*.jsonl' -mmin -180 2>/dev/null)
EOF

if [ -n "$auth_err" ]; then
  auth_ok="false"
  auth_detail="直近の会話ログに認証エラーが出ている"
fi

# 2) トークンの有効期限を読む。
#
#    最初の実装は python3 で JSON を解いていたが、実機（手動実行・Keychain 読める状態）
#    でも判定不能のままだった。**解析側が動いていなかった。**
#    macOS の `/usr/bin/python3` は Command Line Tools を要求することがあり、
#    その場合は黙って失敗する。**外部インタプリタに依存しない形に変える。**
#
#    Keychain が読めないときのために、ファイル側も見る。
#    ただしファイルは古いことがある（再ログインしても更新されない）ため Keychain を優先する。
cred="$(security find-generic-password -s 'Claude Code-credentials' -w 2>/dev/null || true)"
if [ -z "$cred" ] && [ -f "$HOME/.claude/.credentials.json" ]; then
  cred="$(cat "$HOME/.claude/.credentials.json" 2>/dev/null || true)"
fi
if [ -n "$cred" ]; then
  # "expiresAt": 1760000000000 から数字だけを取り出す。grep だけで完結させる。
  exp_ms="$(printf '%s' "$cred" \
    | grep -o '"expiresAt"[[:space:]]*:[[:space:]]*[0-9]*' \
    | grep -oE '[0-9]+$' | head -1)"
  if [ -n "$exp_ms" ]; then
    auth_expires="\"$(date -u -r "$((exp_ms / 1000))" +%Y-%m-%dT%H:%M:%SZ)\""
    if [ "$auth_ok" = "null" ]; then
      if [ "$((exp_ms / 1000))" -le "$(date -u +%s)" ]; then
        auth_ok="false"
        auth_detail="トークンの有効期限を過ぎている"
      else
        auth_ok="true"
        auth_detail="有効期限内"
      fi
    fi
  fi
fi


# ─── X_HEALTH_BLOCK (2026-09-12) ────────────────────────────────────────
# **止まっていることを 30 分で見えるようにする。**
#
# 2026-09-08〜12、次の 2 つが「エラーを 1 行も出さずに」X の 3 ループを止めた。
#
#   * /tmp/x-login-in-progress が刺さり、ensure-chrome.sh が exit 0 で何もしない
#   * tab-guard が CDP 断を「ウィンドウ全消え」と誤判定し、ai.openclaw.* を全 unload
#
# **どちらも rc では検知できない。値として出すしかない。**
# いちばん大事なのは last_reply（キューの x_tweet_id ＝ 一次情報）。
x_health_json() {
  local ws="$HOME/.openclaw/workspace"

  # 手動ログイン用の鍵（消し忘れると 26 本のジョブが静かに空振りする）
  local lock=/tmp/x-login-in-progress
  local lp="false" lage=0
  if [ -f "$lock" ]; then
    lp="true"
    lage=$(( ( $(date '+%s') - $(stat -f '%m' "$lock" 2>/dev/null || echo 0) ) / 3600 ))
  fi

  # CDP の健全性（ポートの LISTEN では足りない）
  local cdp="false"
  if [ -f "$ws/scripts/cdp-health.js" ]; then
    ( cd "$ws/scripts" && /usr/local/bin/node cdp-health.js >/dev/null 2>&1 ) && cdp="true"
  fi

  # 3 ループに必要な 8 本が載っているか
  #
  # **`launchctl list` はジョブごとに呼び直さない。** 2026-09-13 に、同じスクリプトの中で
  # 「4/8 本」と全件ダンプの「8 本 全部 居る」が食い違った。ジョブごとに呼ぶと、
  # 1 回でも取りこぼした瞬間に「未ロード」と誤判定し、**実際には載っているのに
  # 4 日 間「載っていない」と報告し続けた。**
  #
  # スナップショットを 1 回だけ取り、**3 列目のラベル完全一致**で数える。
  # 空が返ったら数えずに前回値を出さない（`ai_total` が 0 のままなら異常として見える）。
  local expect="comment-warmup competitor-follower-follow hashtag-follow badge-followback reply-followback-check reply-followers-cleanup incoming-reply-watcher pipeline-heartbeat"
  local snap=""
  snap=$(launchctl list 2>/dev/null | awk '{print $3}')
  # 取れなければ 1 回だけ待って撮り直す
  if [ -z "$snap" ]; then sleep 2; snap=$(launchctl list 2>/dev/null | awk '{print $3}'); fi
  local loaded=0 missing="" j
  for j in $expect; do
    if printf '%s\n' "$snap" | grep -qxF "ai.openclaw.$j"; then
      loaded=$((loaded + 1))
    else
      missing="$missing\"$j\","
    fi
  done
  missing="${missing%,}"

  # **最後に返信が X に出た時刻。** 8 時間 出ていなければ stale。
  local last_reply="null" reply_age=-1 stale="false" r
  local q="$ws/data/post_queue.json"
  if [ -f "$q" ]; then
    r=$(/usr/local/bin/node -e '
const fs=require("fs");
try{
  const q=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));
  const rows=(q.queue||[]).filter(e=>e&&(e.kind==="comment"||e.kind==="reply")&&(e.x_tweet_id||e.tweet_id));
  const t=rows.map(e=>new Date(e.posted_at||e.created_at||0).getTime()).filter(n=>n>0);
  if(!t.length){ console.log("null -1"); process.exit(0); }
  const m=Math.max.apply(null,t);
  console.log(JSON.stringify(new Date(m).toISOString())+" "+Math.floor((Date.now()-m)/3600000));
}catch(e){ console.log("null -1"); }
' "$q" 2>/dev/null) || r="null -1"
    last_reply="${r%% *}"; reply_age="${r##* }"
    [ "${reply_age:-99}" -ge 8 ] 2>/dev/null && stale="true"
  fi

  # tab-guard が非常ブレーキを引いているか（ai.openclaw.* が 1 本だけ＝その署名）
  local ai_n
  # **`grep -c` は 0 件でも "0" を出力しつつ exit 1 を返す。**
  # `|| echo 0` を付けると "0\n0" になり JSON が壊れる（2026-09-12 に検証で捕まえた）。
  ai_n=$(printf '%s\n' "$snap" | grep -c '^ai\.openclaw\.' || true)
  ai_n=$(printf '%s' "${ai_n:-0}" | tr -dc '0-9')
  [ -z "$ai_n" ] && ai_n=0
  local halted="false"
  [ "${ai_n:-0}" -le 1 ] && halted="true"

  printf '  "login_lock": {"present": %s, "age_hours": %s},\n' "$lp" "$lage"
  printf '  "cdp": {"healthy": %s, "port": 18810},\n' "$cdp"
  printf '  "x_jobs": {"loaded": %s, "expected": 8, "ai_total": %s, "halted": %s, "missing": [%s]},\n' \
    "$loaded" "${ai_n:-0}" "$halted" "$missing"
  # ─── 予約した投稿が時刻を過ぎても出ていないか（2026-12-21・12/16〜12/19 の 4 本が 5 日間 出ず、誰も気づかなかった）───
  # 一次情報はキューの x_tweet_id。予約時刻から 20 分たっても投稿番号が無く、承認待ちのままの行を数える。
  local ov_json='{"count": 0, "ids": []}' ov_r
  if [ -f "$q" ]; then
    ov_r=$(/usr/local/bin/node -e '
const fs=require("fs");
try{
  const q=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));
  const lim=Date.now()-20*60000, from=Date.now()-14*86400000;
  const ids=(q.queue||[]).filter(e=>e&&/^x-(news|analogy|blog|poikatsu|social)-/.test(e.id||"")&&e.status==="awaiting_approval"&&!(e.x_tweet_id||e.tweet_id)&&e.scheduled_at&&new Date(e.scheduled_at).getTime()<lim&&new Date(e.scheduled_at).getTime()>from).map(e=>e.id);
  console.log(JSON.stringify({count:ids.length,ids:ids}));
}catch(e){ console.log("{\"count\": 0, \"ids\": []}"); }
' "$q" 2>/dev/null) && ov_json="$ov_r"
  fi
  printf '  "last_reply": {"at": %s, "age_hours": %s, "stale": %s},\n' \
    "$last_reply" "$reply_age" "$stale"
  printf '  "reserved_overdue": %s,\n' "$ov_json"

  # ─── 番人（daily-supervisor）の判定を そのまま載せる（2026-09-13） ───
  #
  # **番人は「今日 走ったか」を観測できる事実で判定し、走っていなければ走らせる。**
  # その結果がここに載ることで、**`ops/heartbeat` を見るだけで
  # 「今日 走らなかったジョブ」が分かる。**
  #
  # `launchctl list` に出ることは仕事をした証拠にならない（最上位ルール 13）。
  # `x_jobs.loaded` は「**載っているか**」、`supervisor.not_run` は「**走ったか**」で、別物。
  # 2026-09-13 に、8/8 本 載っているのに返信が 75 時間 出ていない状態を実際に見た。
  local sup="null" sup_f="$ws/data/job-stamps/status.json"
  if [ -f "$sup_f" ]; then
    sup=$(/usr/local/bin/node -e '
const fs=require("fs");
try{
  const d=JSON.parse(fs.readFileSync(process.argv[1],"utf8"));
  const jobs=Array.isArray(d.jobs)?d.jobs:[];
  console.log(JSON.stringify({
    at: d.generated_at||null,
    date_jst: d.date_jst||null,
    ran: jobs.filter(j=>j&&j.ran_today).length,
    total: jobs.length,
    not_run: String(d.not_run||"").split(/\s+/).filter(Boolean),
    fixed: String(d.fixed||"").split(/\s+/).filter(Boolean),
  }));
}catch(e){ console.log("null"); }
' "$sup_f" 2>/dev/null) || sup="null"
    [ -z "$sup" ] && sup="null"
  fi
  printf '  "supervisor": %s,\n' "$sup"

  # ─── 帯ごとのフォロー返し率（2026-09-13） ───
  #
  # **上限 50000 ・ 下限 100 は 2026-05-25 に決めたまま検証されていない。**
  # x69 の実測では、弾かれた理由の 1 位が `follower count out of range` で 94 件。
  # **いちばん多く弾いている条件なのに、それが正しいかを示すデータが無かった。**
  #
  # x64 / x67 で `followers_at_follow` を記録し始めた（2026-09-13 21:10 が 1 件目）。
  # **ここに帯ごとの返し率を出しておけば、溜まった時点で判断できる。**
  #
  # **`mature` は「フォローから 72 時間 以上 経った分」。**
  # 直後は返ってこないので、率は mature で見る。n が小さい帯の率は当てにならない。
  #
  # **API 課金は発生しない**（JSON を読んで数えるだけ）。
  # 1 回あたり $0 ／ 1 日あたり $0 ／ 1 か月あたり $0。
  local fb="null" fb_f="$ws/data/reply-followers.json"
  if [ -f "$fb_f" ]; then
    fb=$(/usr/local/bin/node -e '
const fs = require("fs");
try {
  const j = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
  const rows = Object.entries(j).map(([k, v]) => (v && typeof v === "object" ? v : {}));
  const EDGES = [[0,99],[100,299],[300,999],[1000,4999],[5000,49999],[50000,1e9]];
  const key = (n) => { for (const [a,b] of EDGES) if (n >= a && n <= b) return a + "-" + (b >= 1e9 ? "up" : b); return "?"; };
  const MATURE_MS = 72 * 3600 * 1000, now = Date.now();

  // 2026-09-18 x83: **`follows_back` だけを見ると全部 0% になる。**
  //
  // `follows_back` は x61 が 2026-09-13 に /followers を一括で読んで書いたきり。
  // 実運用で毎日 判定しているのは `reply-followback-check` で、
  // そちらが書くのは **`followback_status`**（ログは "yes (keep)" / "no, ..."）。
  //
  // 集計が新しいキーだけを見ていたため、9/14 以降の 76 件 が全部「返っていない」
  // 扱いになっていた。**ジョブではなく集計側のバグ。** 両方を見る。
  const isBack = (r) => r.follows_back === true
    || String(r.followback_status || "").toLowerCase() === "yes";

  // **値を推測しない。** 実際に入っている値の分布も出して、次に見る人が確かめられるようにする
  const statusValues = {};
  const bands = {};
  let withCount = 0;
  for (const r of rows) {
    const s = String(r.followback_status === undefined ? "(無し)" : r.followback_status);
    statusValues[s] = (statusValues[s] || 0) + 1;
  }
  for (const r of rows) {
    const f = r.followers_at_follow;
    if (typeof f !== "number") continue;
    withCount++;
    const k = key(f);
    const c = bands[k] || (bands[k] = { n: 0, back: 0, mature: 0, mature_back: 0 });
    c.n++;
    const back = isBack(r);
    if (back) c.back++;
    const t = Date.parse(r.followed_at || "");
    if (t && now - t >= MATURE_MS) { c.mature++; if (back) c.mature_back++; }
  }
  for (const k of Object.keys(bands)) {
    const c = bands[k];
    c.rate = c.mature ? Math.round((c.mature_back / c.mature) * 1000) / 10 : null;
  }
  console.log(JSON.stringify({
    with_count: withCount,
    total_rows: rows.length,
    bands,
    status_values: statusValues,
    note: withCount < 20 ? "件数が足りない。判断しない" : "mature の率で見る",
  }));
} catch (e) { console.log("null"); }
' "$fb_f" 2>/dev/null) || fb="null"
    [ -z "$fb" ] && fb="null"
  fi
  printf '  "followback_bands": %s,\n' "$fb"

  # ─── 返信が 8 時間 出ていなければ Slack に 1 回だけ鳴らす（2026-09-13） ───
  #
  # **2026-09-09 22:03 を最後に 75 時間 返信が出ず、誰も気づかなかった。**
  # heartbeat は 30 分ごとに出ていたが、`ops/heartbeat` ブランチは**誰も見ない。**
  # 見に行かないと分からない情報は、無いのと同じだった。
  #
  # **API 課金は発生しない**（Slack の chat.postMessage のみ。LLM を呼ばない）。
  # 1 回あたり $0 ／ 1 日あたり $0 ／ 1 か月あたり $0。
  #
  # **鳴らすのは 1 回だけ。** 30 分ごとに鳴ると、鳴っていること自体が無視される。
  # 返信が出たら（stale=false）印を消し、次に止まったときはまた鳴る。
  local alerted="/tmp/.x-reply-stale-alerted"
  if [ "$stale" = "true" ] && [ ! -f "$alerted" ]; then
    if [ -f "$HOME/openclaw/config/.env" ]; then
      # shellcheck disable=SC1091
      . "$HOME/openclaw/config/.env" 2>/dev/null || true
      if [ -n "${OPENCLAW_BOT_TOKEN:-}" ]; then
        curl -s -X POST https://slack.com/api/chat.postMessage \
          -H "Authorization: Bearer $OPENCLAW_BOT_TOKEN" \
          -H 'Content-type: application/json; charset=utf-8' \
          --data "$(printf '{"channel":"C0B4CJHH797","text":"%s"}' \
            ":rotating_light: *X の返信が ${reply_age} 時間 出ていない* — 最後: ${last_reply} ／ ループ ${loaded}/8 本 ／ CDP healthy=${cdp}")" \
          >/dev/null 2>&1 && touch "$alerted"
      fi
    fi
  elif [ "$stale" != "true" ]; then
    rm -f "$alerted" 2>/dev/null
  fi
  # 予約が出ていないときも、同じ顔ぶれでは 1 回だけ鳴らす（顔ぶれが変わったらまた鳴る）
  local ov_n ov_alerted="/tmp/.x-reserved-overdue-alerted"
  ov_n=$(printf '%s' "$ov_json" | sed -n 's/.*"count": *\([0-9][0-9]*\).*/\1/p' | head -1)
  if [ "${ov_n:-0}" != "0" ] && [ "$(cat "$ov_alerted" 2>/dev/null)" != "$ov_json" ]; then
    if [ -f "$HOME/openclaw/config/.env" ]; then
      # shellcheck disable=SC1091
      . "$HOME/openclaw/config/.env" 2>/dev/null || true
      if [ -n "${OPENCLAW_BOT_TOKEN:-}" ]; then
        curl -s -X POST https://slack.com/api/chat.postMessage \
          -H "Authorization: Bearer $OPENCLAW_BOT_TOKEN" \
          -H 'Content-type: application/json; charset=utf-8' \
          --data "$(printf '{"channel":"C0B4CJHH797","text":"%s"}' \
            ":rotating_light: *予約した投稿が時刻を過ぎても出ていない* — ${ov_json}")" \
          >/dev/null 2>&1 && printf '%s' "$ov_json" > "$ov_alerted"
      fi
    fi
  elif [ "${ov_n:-0}" = "0" ]; then
    rm -f "$ov_alerted" 2>/dev/null
  fi
}
# ─── /X_HEALTH_BLOCK ────────────────────────────────────────────────────

{
  echo "{"
  echo "  \"generated_at\": \"$now\","
  x_health_json
  echo "  \"host\": \"$host\","
  echo "  \"job_count\": $count,"
  echo "  \"jobs\": ["
  first=1
  for j in $jobs; do
    [ $first -eq 1 ] && first=0 || echo ","
    printf '    "%s"' "$j"
  done
  [ $first -eq 0 ] && echo ""
  echo "  ],"
  echo "  \"reconnect\": \"$reconnect_status\","
  printf '  "tasks": %s,\n' "$tasks_json"
  printf '  "running": %s,\n' "$running_json"
  echo "  \"auth\": {"
  echo "    \"ok\": $auth_ok,"
  echo "    \"expires_at\": $auth_expires,"
  echo "    \"detail\": \"$auth_detail\""
  echo "  },"
  echo "  \"activity\": {"
  echo "    \"date\": \"$today\","
  echo "    \"posted_today\": $posted_today,"
  echo "    \"detail\": \"$activity_detail\","
  if [ -n "$activity_sources" ]; then
    echo "    \"sources\": [$activity_sources"
    echo "    ]"
  else
    echo "    \"sources\": []"
  fi
  echo "  },"
  # plist はあるのに載っていないもの。名前を列挙せずに「消えた」を検知する要
  # **「対象 N 件 / 打った M 件 / 載った K 件」を必ず 3 つとも出す**（最上位ルール 14）。
  # 数が合わなければ、そこで気づける
  echo "  \"autoload\": {"
  echo "    \"target\": $autoload_target,"
  echo "    \"tried\": $autoload_tried,"
  echo "    \"loaded\": $autoload_loaded,"
  printf '    "labels": ['
  _first_al=1
  for _l in $autoload_labels; do
    [ $_first_al -eq 1 ] && _first_al=0 || printf ', '
    printf '"%s"' "$_l"
  done
  echo "]"
  echo "  },"
  echo "  \"unloaded_count\": $unloaded_count,"
  if [ -n "$unloaded" ]; then
    echo "  \"unloaded\": [$unloaded"
    echo "  ],"
  else
    echo "  \"unloaded\": [],"
  fi
  # **クローンが main から離れていないか。** 離れると、リポジトリのファイルに
  # 依存する ops タスクが黙って空振りする（2026-09-14 に 2 週間ぶん踏んだ）
  echo "  \"clone\": {"
  echo "    \"branch\": \"$clone_branch\","
  echo "    \"behind\": $clone_behind,"
  echo "    \"dirty\": $clone_dirty"
  echo "  },"
  # 成果そのもの。ジョブの生死は代理指標にすぎないので、最後はここで見る
  echo "  \"followers\": {"
  echo "    \"now\": $follower_now,"
  echo "    \"prev\": $follower_prev,"
  echo "    \"prev_date\": \"$follower_prev_date\","
  echo "    \"span_days\": $follower_days,"
  # **記録そのものが止まっていないか。** now は「最後に記録された日の値」
  echo "    \"record_age_days\": $follower_age_days,"
  echo "    \"record_stale\": $follower_stale,"
  echo "    \"target\": $follower_target,"
  echo "    \"deadline\": \"$follower_deadline\""
  echo "  },"
  if [ -n "$reloaders" ]; then
    echo "  \"reloaders\": [$reloaders"
    echo "  ]"
  else
    echo "  \"reloaders\": []"
  fi
  echo "}"
} > "$WT/heartbeat.json"

# --- **出した JSON が読めるかを、別の口で確かめる** -----------------------
#
# `heartbeat.json` は **`ops-watchdog.yml` が `jq` で 20 回 以上 読む。**
# 1 文字でも壊れると **20 回 すべてが落ち、警報が出なくなる。**
# それでいて heartbeat 自体は rc=0 で push され続けるため、
# **壊れていること自体が誰にも見えない**（最上位ルール 13）。
#
# 2026-09-18 に `grep -c` の `|| echo 0` で "0\n0" を書き、**2 日間 気づかなかった。**
# 書いた側で必ず検査する。壊れていたら実物を残し、**最低限 読める形に差し替える。**
if ! node -e 'JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"))' "$WT/heartbeat.json" 2>/dev/null; then
  _jerr="$(node -e 'try{JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"))}catch(e){process.stdout.write(String(e.message).slice(0,200))}' "$WT/heartbeat.json" 2>/dev/null)"
  echo "ops-heartbeat: **heartbeat.json が不正な JSON。** $_jerr" >&2
  cp "$WT/heartbeat.json" "$WT/heartbeat.broken.json" 2>/dev/null || true
  node -e '
    const fs = require("fs");
    fs.writeFileSync(process.argv[1], JSON.stringify({
      generated_at: process.argv[2],
      host: process.argv[3],
      job_count: Number(process.argv[4]) || 0,
      json_error: true,
      json_error_detail: process.argv[5] || "",
      note: "生成した JSON が壊れていた。実物は heartbeat.broken.json にある",
    }, null, 2) + "\n");
  ' "$WT/heartbeat.json" "$now" "$host" "$count" "$_jerr" 2>/dev/null || true
else
  rm -f "$WT/heartbeat.broken.json" 2>/dev/null || true
fi

# --- **異常を Slack に出す（`ops-watchdog` の代わりの経路）** ---------------
#
# 2026-09-27、`ops-watchdog.yml` が直近 5 回 すべて failure だった。
# **壊れていたのではなく、異常を見つけて意図的に `exit 1` していた。**
#
#   PROBLEM: missing,auth,unloaded,nowebhook
#   SLACK_WEBHOOK_URL:            ← 空。未登録
#   → "SLACK_WEBHOOK_URL が未設定のため Slack へ通知できない（本文はサマリに出した）"
#
# **本文は GitHub の実行サマリにしか出ておらず、誰も見ていない。**
# 設計は「webhook が無いこと自体」も異常に含めているのに、
# **その通知も webhook 経由なので届かない。**
#
# ここは**ボットトークンで直接 投稿できている口**（下の `x_health_json` と同じ）。
# **利用者の操作を待たずに鳴らせる**ので、同じ判定をこちらでも持つ。
# `SLACK_WEBHOOK_URL` が登録されたら本来の経路が生きるが、二重に鳴っても
# 見逃すより良い。うるさければ `OPS_PROBLEM_ALERT=0` で止められる。
#
# **fail-open。** 読めなければ何もしない。heartbeat 自体は絶対に落とさない。
if [ "${OPS_PROBLEM_ALERT:-1}" != "0" ]; then
  _prob="$(node -e '
    const fs = require("fs");
    let d;
    try { d = JSON.parse(fs.readFileSync(process.argv[1], "utf8")); }
    catch (e) { process.exit(0); }                 // 読めなければ黙る
    const base = Number(process.env.UNLOADED_BASELINE || 58);
    const out = [];

    // **期待するジョブの一覧が 2 つ在り、食い違っていた**（2026-09-27 に判明）。
    //   heartbeat 側   pipeline-heartbeat / reply-followback-check / reply-followers-cleanup を見る
    //   watchdog 側    **gateway / node / follower-snapshot** を見る
    // heartbeat は「8/8 載っている」と言い、watchdog は「2 本 足りない」と言っていた。
    // **両方の和を見る。** 片方だけ見ると、もう片方の欠けを永久に見逃す。
    const loaded = new Set(d.jobs || []);
    const want = [
      // heartbeat 側
      "comment-warmup", "competitor-follower-follow", "hashtag-follow", "badge-followback",
      "reply-followback-check", "reply-followers-cleanup", "incoming-reply-watcher",
      "pipeline-heartbeat",
      // watchdog 側で足されているもの
      "follower-snapshot",
      // **`gateway` と `node` は外した**（2026-09-28）。
      // plist は 2026-05 から在るが、**ログが 1 本も無く一度も動いていない。**
      // LLM も呼ばない。一度も動いていないものを警報の対象にすると永久に鳴り続ける。
      // plist は消していないので、必要になれば戻せる。
    ];
    const miss = [];
    for (const j of want) if (!loaded.has("ai.openclaw." + j)) miss.push(j);
    if (miss.length) out.push("missing:" + miss.join(" "));
    if (d.auth && d.auth.ok === false) out.push("auth:" + String(d.auth.detail || ""));
    const un = Number(d.unloaded_count);
    if (Number.isFinite(un) && un > base) out.push("unloaded:" + un + "(基準 " + base + ")");
    if (d.cdp && d.cdp.healthy === false) out.push("cdp:繋がらない");
    if (d.json_error) out.push("json:heartbeat.json が壊れていた");
    process.stdout.write(out.join(" / "));
  ' "$WT/heartbeat.json" 2>/dev/null)"

  if [ -n "${_prob:-}" ]; then
    # **同じ内容を鳴らし続けない。** 中身が変われば鳴る。6 時間 で再通知
    _pkey="$(printf '%s' "$_prob" | cksum | awk '{print $1}')"
    _pflag="/tmp/.ops-problem-alerted-$_pkey"
    _pstale=0
    if [ -f "$_pflag" ]; then
      _page="$(node -e 'try{const s=require("fs").statSync(process.argv[1]);process.stdout.write(String(Math.floor((Date.now()-s.mtimeMs)/3600000)))}catch(e){process.stdout.write("99")}' "$_pflag" 2>/dev/null)"
      case "${_page:-99}" in ''|*[!0-9]*) _page=99 ;; esac
      [ "$_page" -ge 6 ] && _pstale=1
    else
      _pstale=1
    fi
    if [ "$_pstale" = "1" ]; then
      # 古い印を片付ける（内容が変わったときに溜まらないように）
      find /tmp -maxdepth 1 -name '.ops-problem-alerted-*' -mtime +1 -delete 2>/dev/null || true
      if [ -n "${OPENCLAW_BOT_TOKEN:-}" ]; then
        _ptext=":rotating_light: *ops-watchdog が見つけた異常*（webhook 未登録のため Mac から直接）
• $(printf '%s' "$_prob" | sed 's| / |\n• |g')

_ホスト ${host} ／ 生成 ${now}_
_本来の経路を生かすには GitHub の Settings → Secrets and variables → Actions に \`SLACK_WEBHOOK_URL\` を登録する_"
        if node -e '
          const { execFileSync } = require("child_process");
          const body = JSON.stringify({ channel: "C0B4CJHH797", text: process.argv[2] });
          try {
            const r = execFileSync("/usr/bin/curl", ["-sS", "-X", "POST",
              "https://slack.com/api/chat.postMessage",
              "-H", "Content-Type: application/json; charset=utf-8",
              "-H", "Authorization: Bearer " + process.argv[3],
              "--data-binary", "@-"], { input: body, encoding: "utf8", timeout: 20000 });
            process.exit(JSON.parse(r).ok ? 0 : 1);
          } catch (e) { process.exit(1); }
        ' x "$_ptext" "$OPENCLAW_BOT_TOKEN" 2>/dev/null; then
          touch "$_pflag"
          echo "ops-heartbeat: 異常を Slack に出した（$_prob）" >&2
        else
          echo "ops-heartbeat: **異常を Slack に出せなかった**（$_prob）" >&2
        fi
      else
        echo "ops-heartbeat: OPENCLAW_BOT_TOKEN が無いので Slack に出せない（$_prob）" >&2
      fi
    fi
  else
    # 異常が無くなったら印を消す。次に出たときまた鳴る
    rm -f /tmp/.ops-problem-alerted-* 2>/dev/null || true
  fi
fi

# --- push する -----------------------------------------------------------

# `heartbeat.json` だけでなく、タスクが置いた報告（reports/）と
# 実行済みの印（done/）も一緒に載せる。
#
# **実行済みの印を push する理由**: これまで印はローカルにしか無く、worktree が
# 作り直されると同じタスクが再実行されていた。
# **報告を push する理由**: 2026-08-22 に、タスクは成功したのに `tasks` の記録が
# 履歴から消えていた（毎回 1 コミットに潰す設計のため）。実体でしか確認できず、
# 自己申告を照合できなかった。
# **ポーラーと同じ worktree を使う。** 相手が commit している最中に `add -A` すると
# ぶつかるので、`ops-run-tasks.sh` と同じロックを取ってから触る。
#
# **ただし、取れなくても押すのをやめてはいけない。**
# `.github/workflows/ops-watchdog.yml` の `STALE_MINUTES` は **90 分**。
# heartbeat は 30 分間隔なので、1 回飛ばすと 60 分、**2 回連続で飛ばすと閾値に触れて
# 「Mac が死んだ」と誤報する。** 押せないことは、それ自体が異常の合図として扱われる。
#
# 幸い **index の整合性は git 自身が `index.lock` で守る**（最悪 commit が 1 回失敗する
# だけで、壊れることはない）。だからロックは「行儀よく待つ」ためのものと割り切り、
# **待っても取れなければロック無しで進んで、失敗したら 1 回だけやり直す。**
hb_lock="$WT/.tasks.lock"
hb_got=0
for _ in $(seq 1 30); do          # 最大 60 秒 待つ
  if mkdir "$hb_lock" 2>/dev/null; then hb_got=1; date +%s > "$hb_lock/started_at"; break; fi
  sleep 2
done
if [ "$hb_got" = "1" ]; then
  trap 'rm -rf "$hb_lock"' EXIT INT TERM
else
  echo "ops-heartbeat: ロックが取れなかった。押すのを優先してロック無しで進む" >&2
fi

hb_commit() {
  git -C "$WT" add -A || return 1
  if git -C "$WT" diff --cached --quiet; then
    # 中身が同じでも「生きている」ことを示す必要があるため空コミットを打つ
    git -C "$WT" commit -q --allow-empty -m "ops: heartbeat $now ($count jobs)"
  else
    git -C "$WT" commit -q -m "ops: heartbeat $now ($count jobs)"
  fi
}

if ! hb_commit; then
  # 相手の commit とぶつかった可能性。少し待ってやり直す
  echo "ops-heartbeat: commit に失敗。10 秒待ってやり直す" >&2
  sleep 10
  if ! hb_commit; then
    # **取り残された index.lock だけ外す。** 生きている相手のロックは消さない
    gd="$(git -C "$WT" rev-parse --git-dir 2>/dev/null)"
    il="$gd/index.lock"
    if [ -n "$gd" ] && [ -f "$il" ]; then
      lock_age=$(( $(date +%s) - $(stat -f %m "$il" 2>/dev/null || stat -c %Y "$il" 2>/dev/null || date +%s) ))
      if [ "$lock_age" -gt 120 ] 2>/dev/null; then
        echo "ops-heartbeat: ${lock_age} 秒前の index.lock を外す" >&2
        rm -f "$il"
      fi
    fi
    hb_commit || die "commit に失敗した"
  fi
fi

# 履歴が無限に伸びないよう、毎回 1 コミットに潰して force push する
git -C "$WT" push -q --force origin "HEAD:$BRANCH" || die "push に失敗した"

echo "ops-heartbeat: pushed $now ($count jobs)"
