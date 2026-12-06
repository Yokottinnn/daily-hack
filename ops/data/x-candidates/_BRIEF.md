# 投稿候補づくりの共通の指示（tweet2・2026-12-06）

利用者「来週以降に投稿するために投稿候補を作成して。最低でも10本」。あなたは担当の候補（下の「担当」）を、**文面＋画像まで**作って `ops/data/x-candidates/<key>.json`（バンドル）に出す。**共有ファイルは触らない**（posts.json・set-status.json・set-styles.json・page.html・build.mjs・CLAUDE.md は親が後でまとめて入れる）。投稿・予約・Slack・PR・コミットはしない。ファイルを作るだけ。

## 先に読む（この順で）
1. `.claude/skills/x-post-copy/SKILL.md`（文面・声・重み）と `.claude/skills/x-post-images/SKILL.md`（画像）。
2. 見本: `scripts/image-review/posts.json` の `news-tsukiji-december`・`news-daibakushow`（短文・1 本完結）・`blog-subway-ranking`（[1/2]＋[2/2]に記事URL）・`news-ariake-xmas-ws`（長文＋👇）。画像の見本は `ops/data/x-cards/x-news-tsukiji-december-2026.panels.json`・`ops/data/x-cards/jleague-attendance-ranking-2026.panels.json`。
3. 担当の記事 `src/content/posts/<slug>.md` を**全部**読み、`public/images/<slug>/photos/_manifest.json` と `logos/` を見る。**数字・固有名詞・日付は記事にあるものだけ。想像で足さない。** 記事が公式で確かめた事実だけを使う。読めない・足りないものは書かず、バンドルの `concerns` に書く。

## 文面の決まり（全部必須）
- 声: 一人称「アタシ」・二人称「あんた」・語尾「〜わよ／〜のよ／〜なさい」。命令は「〜ておきなさい」（「先に〜しなさい」は使わない）。
- **重みを数える**（全角2・半角1・URL 23）。**短文型は [1/2] を重み 275 以内**・👇の渡しは付けない。長文（説明型）は冒頭（👇まで）275 以内で、**最後の行を 👇 で終わる渡しの 1 行**にし、**言い方を毎回変える**（ほかの組・投稿済みと同じ言い方にしない。`scripts/image-review/posts.json` の全文を grep して重複を避ける）。余裕 5 以上。
- **相対日数（あと◯日）を書かない。日付で書く。** 2026 年・曜日を正しく（12/6 は日曜）。出す日は利用者が決める。**あなたは日付を決めない**が、**イベント・期限が 12/14〜12/25 前後の話は、その日付が「過ぎていない」ことを確認する**（出す日が来週以降になる）。期限が 12/13 以前のものは候補にしない（バンドルで `drop` と書いて理由を言う）。
- 目的別: `news`＝投稿だけで完結・記事URLは付けても [2/2]。`poikatsu`＝その日に使える・自分で計算できる。`blog`＝記事の中身を投稿に置いて [2/2] に URL（`https://daily-hack.fieldbeside.com/posts/<slug>/`）。`social`＝短文の問いかけ。**「詳しくは記事で」で終わらせない。**
- 入り方・型を散らす。直近の予約済みは `scripts/image-review/set-status.json` の status が scheduled のもの。**1 行目をそれらと同じ入り方にしない。** 1 行目に数字か期限か驚きを置く。
- **サービス・店・施設を紹介するときは、1 行目に正式名を書き、1 枚目にロゴ（無ければ公式の写真）と名前を大きく置く。**
- 損・借金の話に軽く触れない。「絶対」「必ず儲かる」「確定」は書かない。ハッシュタグは付けない。他人のアカウント名（@…）を書かない。

## 画像の決まり（全部必須・正方形 1080×1080）
- **文面だけの候補にしない。** 1〜3 枚（文面に合う分だけ。**同じ画像を 2 枚に使わない**）。素材は `public/images/<slug>/photos/` の公式・主催者の画像と `logos/`。無ければ**記事の数字を使ったカード**（ロゴ＋数字）にする。**素材が足りず取りに行く必要があるときは、作らずバンドルの `needsMacFetch` に何が要るかを書く**（クラウドから外部は読めない）。
- **出所は画像の中に書かない。** ライセンス表記が要る素材（CC BY / CC BY-SA）は撮影者名・ライセンスを各パネルの `alt` に書く。CC0・公式・ロゴは表記不要。素材が `_manifest.json` でどのライセンスかを必ず見る。**素材が公式のプレスの画像のときは、`alt` に「公式の案内画像」と書く。**
- **色つきの縦帯（左に太い線）を入れない。** 下線・薄い背景・枠は可。テーマは plum / berry / rose / ink（cream は使わない）。
- 見出しは「何が・いくつ」まで書いて、それだけで意味が通る日本語にする。ロゴは改変しない。人の顔の写真は避ける（公式のキービジュアルは可）。
- 作り方: `ops/data/x-cards/xc-<key>.panels.json` を書き、`CHROME=/opt/pw-browsers/chromium-1243/chrome-linux64/chrome node scripts/gen-x-panels.mjs ops/data/x-cards/xc-<key>.panels.json` で作る（出力は `public/images/xc-<key>/x/`）。**作った画像は `Read` で全部開いて自分の目で見る**（灰色・はみ出し・文字の重なりを直す）。画像の中の文字は小さくしすぎない。CSS の `url()` は `../photos/…` ではなく、見本と同じ相対の置き方に従う（見本のパネルをそのまま写す）。

## バンドル（`ops/data/x-candidates/<key>.json`）
```json
{
  "key": "news-xxx", "slug": "xc-news-xxx", "title": "一覧に出す題名（何の投稿か分かる 1 行）",
  "purpose": "news|poikatsu|blog|social", "style": "<styles.json の id>", "styleWhy": "なぜこの型か（1〜2 文）",
  "why": "なぜ候補か（利用者に見せる。事実の出どころ＝記事 slug も）", "check": ["見てほしい所", "..."],
  "eventDate": "YYYY-MM-DD か null", "texts": ["[1/2]", "[2/2]（あれば）"],
  "attach": "[1/2]（N枚）", "images": [{"file":"1-xxx.jpg","name":"1枚目","cap":"何の画像か"}],
  "concerns": ["不確かな点・足りなかった素材・ほかの組と重なりそうな点"], "needsMacFetch": []
}
```
`slug` は画像の置き場（`public/images/<slug>/x/`）と一致させる。`images[].file` は `public/images/<slug>/x/` に実在すること。

## 終わったら
最後の返答は短く: 作ったキー・題名・目的・型・画像の枚数・重み・`concerns`・捨てたもの（drop）と理由。長い説明は不要。
