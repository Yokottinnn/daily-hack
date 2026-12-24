# 収益化作戦室の毎日のルーティン（毎日 8:47 JST・クラウドの Claude）

> **2026-10-17 に週 1（月曜）から毎日に変えた**（利用者「変わらないのであれば毎日更新にして」）。Console 課金は $0 のまま。

> ルーティン: **`trig_01WMknScGeKRavSVE8Nckaun`**。**このルーティンは、作ったセッション（daily-hack-blog2 の会話 `session_01RqPaqffepEWsiAkvhJEvmW`）に毎日戻ってくる。**
> そのセッションはリポジトリへの書き込み権限を持っているので、push・PR・マージまで通る。
>
> **毎回新しいセッションを作る方式は使えない（2026-10-12 に 3 回試して全部失敗）。**
> - `create_trigger` で作った定期実行には、リポジトリを付ける欄が無い。起動したセッションは読めるが書けず、`git push` が 403
> - claude.ai の Routines 画面で付けても、設定に保存されなかった（更新時刻が変わらなかった）
> - `persistent_session_id` で別のセッションを指定しても、手動の発火では新しいセッションが作られた
> 旧ルーティン `trig_018nTbjuzSEXtnzfrJoyh9Je` は停止済み。
> **このセッションが消えたら**、新しいセッション（リポジトリ付き）から `create_trigger` を引数なし（自分に戻る形）で作り直す

> 作戦室: **https://claude.ai/artifact/9KWGybrAHF7LtbQdVpw9YN**（ソース `scripts/strategy-board/board.html`）
> 利用者の指示（2026-10-12）: 「今回の断面だけではなく定期的にアップデートして、その結果を踏まえてこのサイト自体の
> コンテンツが変更されていく仕組みを」「その場しのぎのタスクとして行わず、中長期的にこのウェブサイトを用いて
> ブログの成長戦略を考えていく前提で」

## 全体の流れ（毎日）

| いつ | どこで | 何をする | 出力 |
| --- | --- | --- | --- |
| 毎日 | GitHub Actions | Cloudflare の訪問を積む | `ops/pv-archive` の `data/<YYYY-MM>.json` |
| 毎日 6:12 | Mac `com.dailyhack.asp-sync` | 4 社に自動ログインし提携状況を読む | `ops/heartbeat` の `reports/asp-sync/status.json` |
| 毎日 6:40 | Mac `com.dailyhack.board-weekly`（`scripts/strategy-board/mac-weekly.sh`） | GSC 直近 28 日／前の 28 日／90 日、A8 の提携一覧 | `ops/heartbeat` の `reports/board/` |
| 毎日 6:40（同じジョブの 2e・2f） | 同上 | 3 店ボタンの価格（楽天・Yahoo! の API）／**ASP の成果（クリック・発生・確定と報酬額）** | 価格は `ops/heartbeat` の `reports/board/shop-prices.json`。**成果は数字入りなので非公開リポジトリ `Yokottinnn/daily-hack-affiliate` のブランチ `data/asp-results`**（affiliate が作戦室の db `results/latest` に載せる・2026-10-25） |
| 毎日 8:47 | クラウドのルーティン（このファイルの手順） | スナップショット（記事ごとの成果リンクの一覧 `affInventory` を含む） → サイトの db → コメント返信 → 本文の書き換え → 更新履歴 | サイトと PR |

**費用**: Mac 側は LLM 不使用で **$0／回・$0／日・$0／月**。クラウドのルーティンは
サブスクリプション枠のセッションで、**Console 課金は $0**（API キーを使わない）。

## ルーティンの手順（この順で、全部やる）

1. **最新にする**: `git fetch origin main && git checkout -B <作業ブランチ> origin/main`
   （作業ブランチに未マージのコミットが無いことを先に `git log origin/main..HEAD` で確かめる）
2. **スナップショットを作る**: 先に db の `snapshot/hist` と `results/latest` を `ArtifactData get … out_dir=/tmp/db` で書き出し、
   `node scripts/strategy-board/build-snapshot.mjs --out /tmp/snap.json --hist /tmp/db/snapshot/hist.json --results /tmp/db/results/latest.json`
   - `--hist` を付けると、今日の数字を 1 行足した `/tmp/snap.hist.json` もできる（全体像の「前週・前月との差」に使う・2026-11-19）。**付け忘れると前週との差が「記録なし」のまま止まる**
   - snapshot の `home` に、全体像の「これからの 14 日」（公開予定の記事・記事のフロントマターの `event`・X の予約 `reports/board/x-schedule.json`）と「知っておくこと」（マージ待ちの PR・止まっているデータ・`manual.json` の `deadlines`・依頼表の未対応の数）が入る。PR は `gh api` で読む（読めなければ null で、作戦室は「データ待ち」）
   - snapshot の `home.blocked` に、全体像の先頭の「止まっているもの」が入る（2026-11-23 決定ログ）。3 店ボタンの価格（`reports/board/shop-prices.json` の skipped・errors・1 日以上古い）、`mac-weekly-status.json` の false、asp-sync の `status.json`（loggedIn=false・needsHuman・1 日以上古い）、`--results` の results/latest の note（ログイン・認証の失敗）と古さから作る。**`--results` を付け忘れると ASP の成果の行が見えない**。各行の「利用者にしてほしいこと」「いまの対応」は `ops/data/board/manual.json` の `blocked[<key>]`（`fix`・`status`・`since`・`until`）に、分かったセッションが書く。**分からないものは書かない**（作戦室は「まだ分かっていない」と出す）。**新しく止まっているものが出たら、その日のうちにダイアログで利用者に伝える**（同じものを毎日聞き直さない）
   - **比較記事の観察（2026-12-05）**: snapshot の `compare`（`scripts/strategy-board/compare-watch.mjs`・AI 不使用）を、作戦室の「現状の数字」→ブログ →「成果報酬つき比較記事の観察」で読む。**毎朝、「公開が止まっている」の帯（比較記事の最後の公開から 7 日以上）と「14 日たっても検索表示 0」の一覧を見て、更新履歴に 1 行書く**（空いた日数・0 の本数・リライト候補の本数）。`docs/rewrite-log.md` の表に記事を足したら、見る日以降に前後の差が出る。compare は snapshot/latest に入る（足りなくなったら `snapshot/compare` に分け、この手順の書く文書の一覧も直す）
   - 末尾の行に `gsc=… pv=… a8=… findings=…` が出る。**`gsc=false` や `a8=0` なら、その事実を更新履歴に書く**（隠さない）
   - **`sources` の日付を必ず見る。** 所見に `stale`（古いデータ）が出ていたら、**その日は「数字を更新した」と報告しない。**
     先に Mac の `com.dailyhack.board-weekly`（6:40）が動いたかを `ops/heartbeat` の `reports/board/mac-weekly-status.json` で確かめ、
     止まっていれば `ops/tasks` で原因を読んで直す（t321 の形）。報告には「どの数字が何日前のままか」を書く
   - 2026-10-19、Search Console・A8・X の数字が 10/12 のまま 1 週間止まっていたのに「数字を入れ替えた」と報告し、
     利用者に「マジで雑な仕事するなよ」と指摘された。**古い数字を入れ替えても、更新したことにはならない**
2-A. **楽天ウェブサービスの再確認を毎日 1 回出す**（2026-12-24 利用者がダイアログで選んだ。503 が 12/11 から続いている）: `ops/tasks/t1894-rakuten-ws-open-1220.sh` の写し（読むだけ・$0・1 回 $0・1 日 $0・1 か月 $0）を番号と日付を替えて 1 本出し、次の日の定例で `reports/<番号>-rakuten-ws-open-<日付>.md` の先頭を読む。開いていたら Application ID と Access Key の登録手順を、画面ごとの直接リンクつきで利用者に出す。開くまで続け、開いたらこの行を消す
2-B. **「編集部おすすめ」の数を書き直す**（2026-11-07 利用者「たくさん PV を集めている記事を編集部おすすめに」）:
   `node scripts/gen-popular-posts.mjs /tmp/snap.json` → `src/data/popular-posts.json` が変わったら commit して PR（手順 10）。
   各カテゴリーの「編集部おすすめ」と 404 のおすすめは、この数（直近 28 日の読者）の多い順に出る（`src/lib/popular.ts`）
3. **サイトの db に書く**（`ArtifactData` の `batch`・1 回の承認）:
   - `snapshot/latest`（`set`。既存なので **先に `get` して `if_version`**）
   - `snapshot/arts`（`<名前>.arts.json`・記事の一覧の前半）と `snapshot/arts2`（`<名前>.arts2.json`・後半 `articlesB`。2026-12-16 に分けた: arts が上限の 99% になったため。arts2 は初回だけ `if_version` なし）と `snapshot/aff`（`<名前>.aff.json`・成果リンクの一覧）（どちらも `set`）。**2026-11-07 に分けた**: snapshot/latest が 214KB（日本語を \u で数えると 283KB）になり、作戦室の画面に届かなくなった（「データ：読み込み中」のまま）。**latest・a8・arts・aff・affitem の 5 つをそろえて書く**（batch で 1 回に）。2026-11-17 に `snapshot/affitem`（`<名前>.affitem.json`・案件ごとの集計 affByItem）を aff から分けた（aff が上限の 9 割を超えたため）。**2026-11-23 に aff と affitem をそれぞれ前半・後半に分けた**（`snapshot/aff2`＝`<名前>.aff2.json` の affInventoryB、`snapshot/affitem2`＝`<名前>.affitem2.json` の affByItemB。比較記事が 20 本以上増え、aff が日本語を \u で数えて 295KB と上限を超えたため）。**2026-12-09 に pq（記事×検索語）を `snapshot/pq`（`<名前>.pq.json`）に分けた。いまは latest・a8・arts・aff・aff2・affitem・affitem2・pq の 8 つ**をそろえて書く（1 回の batch は 1MB までなので 2 回に分ける）。作戦室は前半と後半をつないで描く
   - `snapshot/a8`（`set`・`--out` の隣にできる `<名前>.a8.json`。A8 の提携中の一覧）。**2026-11-03 に分けた**:
     A8 の提携が 313 件になり、1 文書の上限（256KB）を超えて書けなくなったため。作戦室は 2 つを読んで合わせて描く。
     `build-snapshot.mjs` は、どちらかが上限の 9 割を超えると「警告」を出す。出たら同じように分ける
   - `snapshots/<YYYY-MM-DD>`（`set`・新規）
   - `snapshot/hist`（`set`・`<名前>.hist.json`。先に読んだ版の `if_version`）。日ごとの数字だけ（1 日 300 バイトほど・400 日で古いものを落とす）。成果は ASP ごとのクリックと発生の件数だけで、報酬額は積まない
4. **コメントを読む**: `ArtifactData list collection=feedback`。`reply` が空のものが未対応
   - `scope`: `site`（全体）／`block`（記載ごと。`cid` と `quote` で場所が分かる）
   - **指摘どおりに直せるものは直し**、何をしたかを `reply` に書く（`update` ＋ `if_version`）
   - 方針を変えるもの・アカウント操作（提携申請・登録）は直さず、`reply` で選択肢を示し、
     `board.html` の `DECISIONS` に項目を足す（最上位ルール 18・20：勝手に決めない）
5. **タスクの確認待ち**: 「タスク」ページは 2026-12-05 に削除された（利用者の指示）。`todos` の db は消さずに残すが、新しいタスクは足さない。`status: "claimed"` が残っていれば、実物で確かめて `verified` にするだけ（今日は 0 件）
6. **決定を読む**: `ArtifactData list collection=decisions`。`checked: true` で、まだ実行していないものを実行する
   （アカウント操作は `ops/tasks` で。チェックが付いたものだけ）
6b. **記事の構想を足す**: `ops/heartbeat` の `reports/board/trend/<日付>.json`（毎日 7:10・t296）を 1 週間分読み、提携中の案件と組み合わせられるワードがあれば `ideas` に足す（`status: idea`）。利用者がチェックした（`picked`）ものは blog3 に依頼表で渡し `requested` に。**芸能・事件など案件と結びつかないワードは足さない**。**`ops/data/board/ideas-dropped.json` にある構想（利用者が「書かなくて良い」と外したもの）は足し直さない**（2026-10-25 に 4 件外した）
6-B. **A8 の審査が通った案件を記事に入れる**（2026-10-17 に利用者が「審査が通ったものから記事に入れる」を選んだ）:
   `ops/data/board/a8-pending.json` の `programId` を、スナップショットの A8 提携中（`a8.rows`）と突き合わせる。
   提携中になったものがあれば、`ASP_PROBE=a8links A8_IDS=<id>` の `ops/tasks`（t311・t312 の形）でリンクコードを読み、
   `slug` の記事の主題に合う位置に一文＋バナー（またはテキスト）で入れる（PR #1063 の形・`isPR: true`）。
   入れたら `a8-pending.json` から消し、作戦室の `linkplan` を `done` にし、更新履歴に書く。**否認されたものも消して理由を書く**
6-C. **イオンモールの公式サイトが戻ったかを見る**（2026-10-25 に利用者が「公式サイトの復旧を待つ」を選んだ）:
   `curl -sS -m 20 https://www.aeonmall.com/ | head -c 200` が「メンテナンス中」でなくなったら、`ops/tasks/t330-aeonmall-sources.sh` の形で
   モール一覧（全施設の総賃貸面積・専門店数）と IR 資料を Mac に取らせるタスクを出し、構想 `aeon-mall-ranking` の記事に着手する。
   戻っていなければ更新履歴に 1 行「まだメンテナンス中」と書く。売上は公開されている分だけ（繊研の全順位は有料）。
   10/24・10/25 はメンテナンス中（イオンが 10/21 に不正アクセスを公表している）。EDINET の有報（S100Y4US）は国内 26 モールの帳簿価額しか無い
7. **本文を書き換える**（`scripts/strategy-board/board.html`）: 所見が計画とずれていれば戦略・12 週の予定を直す
   - 例：検索表示が 15% 以上落ちた → 予定の先頭に原因調べを入れる／ある型だけ伸びた → 後半をその型に寄せる
   - **データから言えることだけ書く**（最上位ルール 11）。数字は snapshot に任せ、本文に直書きしない
   - 記載の `data-cid` はページ側で本文の指紋から振っている。**文面を変えると、その記載に付いたコメントの位置札が外れる**。
     コメントの付いた記載を書き換えるときは、`reply` に「この記載は書き換えた」と残す
8. **更新履歴を書く**: `changelog/<YYYY-MM-DD>-weekly`（`kind`・`date`・`summary`・`items[]`）。
   数字の入れ替えだけの週も 1 行は残す（何も変わらなかったことも記録）
9. **publish し直す**（本文を変えたときだけ）: `board.html` を scratchpad の `strategy-board.html` に写し、
   `Artifact publish url=https://claude.ai/artifact/9KWGybrAHF7LtbQdVpw9YN`（初回 read が要る）
10. **commit → PR → CI → マージ**（`board.html`・`manual.json` などを変えたとき）。`npm run handoff` も
11. **利用者への報告は作戦室の URL と、変わった点 3 行まで**。詳細はサイトの更新履歴に。
    **報告には毎回、費用を 1 行入れる**（「費用: 1 回 $0・1 日 $0・1 か月 $0（Mac は AI 不使用。この作業はプランの利用枠の中）」）。
    2026-10-19 に費用を書かずに報告して「重大なルール違反」と指摘された（CLAUDE.md 2-B）。`enforce-cost.py` が書き忘れを止める

## db のコレクション

| コレクション | 中身 | 書く人 |
| --- | --- | --- |
| `snapshot/latest` | 最新の数字・表・所見（build-snapshot の出力そのまま） | ルーティン |
| `snapshots/<日付>` | 週ごとの履歴（推移の比較用） | ルーティン |
| `feedback/<自動 id>` | `scope`(site/block)・`page`・`cid`・`quote`・`body`・`createdAt`・`reply` | 利用者（`reply` は Claude） |
| `decisions/<id>` | `checked`・`title`・`updatedAt` | 利用者 |
| `todos/<id>` | `title`・`owner`・`status`(you/claimed/claude/verified)・`why`・`how`・`verify`・`note` | 利用者がチェック、Claude が確かめて完了 |
| `snapshot/hist` | 日ごとの小さな記録（X・ブログの数字、ASP のクリック・発生の件数）。全体像の前週・前月との差に使う（2026-11-19） | ルーティン |
| `changelog/<id>` | `date`・`kind`・`summary`・`items[]` | Claude |

## データから取れない事実

`ops/data/board/manual.json`（審査中の申請・ASP のメモ）。**審査が通った・登録したなど事実が変わったら更新する。**
公開リポジトリなので、自分の報酬額・会社名・氏名・口座・契約 ID は書かない。

## 所見の条件を足すとき

`build-snapshot.mjs` の所見は条件で出す（LLM 不使用）。

## 動作確認の記録

- 2026-10-12: このセッション（書き込み権限あり）で手順 1〜10 を通し、db の更新と push・PR・マージまで通った

## snapshot/latest が上限に近い（2026-12-08 提案 → 2026-12-09 実施済み: pq を snapshot/pq に分けた）

- 12/8 の実測: latest は 187,744 バイト、日本語を `\u` で数えると **254,283（上限 262,144 の 97%）**。12/7 は 237,332（91%）だった。1 日で 6 ポイント増えている。
- 大きい順: `pq`（記事×検索語）52,992・`xData` 33,593・`home` 18,189・`compare` 15,951。
- 提案（arts と同じ分け方）: `snapshot/pq`（`<名前>.pq.json`）に `pq` を出して、作戦室が `arts` と同じように読んで合わせる。latest は約 20% 減る。
- やること: `build-snapshot.mjs` の `splitDocs` に pq を足す → `board.html` の読み込みに pq を足す → この手順の「書く文書」を 8 つに直す。**board.html を変えるので、利用者の了解を取ってから作り替える**（今回は勝手に変えていない）。
- 次に latest が上限を超えると、作戦室が「データ：読み込み中」のまま止まる（11/7 の前例）。数日以内に実施したい。
