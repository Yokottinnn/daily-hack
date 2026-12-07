# アフィリエイトの台帳（ASP ごとの提携状況・使えるリンク）

> 記事にアフィリエイトリンクを貼る前にここを見る。**ログインが切れても、ここにある ID・リンクは使える。**
> 取り方の仕組みは [`asp-sync.md`](./asp-sync.md)。画面調べは `scripts/asp/asp-probe.mjs`（`ASP_PROBE=…`）。
> **公開リポジトリ。** 自分の報酬額・会社名・契約 ID・口座は書かない。

## 楽天アフィリエイト

- 2026-10-11 から **Keychain だけで自動ログインできる**（t252）
- 商品リンクの形（t259 で画面のコードから読んだ実物）:
  `https://hb.afl.rakuten.co.jp/ichiba/<4 区切りの ID>/?pc=<商品 URL を encode>&link_type=…&ut=…`
- **4 区切りの ID は店ごとに変わる。** 同じ店（edyshop）の 3 商品は同じ値、別の店（kyoto3303）は別の値だった（t259/t268）。
  **別の店の商品へ ID を使い回さない。** 店が変わったら「商品リンク作成」の画面から取る（`ASP_PROBE=rakutenitem RAKUTEN_KW=…`）
- 楽天市場の商品以外（楽天トラベル・ふるさと納税・特集ページ）へのリンクには、自分のアフィリエイト ID が要る。
  楽天ウェブサービスで**アプリを 1 つ登録すると**「アプリ一覧」（`/app/list`。API 説明の `affiliateId`「Check here」のリンク先）に出る**2026-10-14 に登録済み**（アプリ名 `dailyhack`・有効期限 2027-10-14）。**自分のアフィリエイト ID は `587f2635.77bb335f.587f2636.e34c8733`**（t294 で読んだ公開値）。applicationId は Mac の Keychain（`dailyhack-rakuten-ws` / `applicationId`）にだけある。登録で踏んだ落とし穴：アプリ名に記号（ハイフン）は使えない／許可サイト欄は `https://` を付けずドメインだけを 1 行ずつ。
  **アプリ登録はアカウントの操作なので、利用者の OK を取ってから**

### 記事で使っている楽天のリンク

| 記事 | 商品 | 取った日 |
| --- | --- | --- |
| point-service-complete-guide-2026 | Edy-楽天ポイントカード（edyshop・330 円） | 2026-10-11（t268） |

## A8.net（未提携・記事に合う候補）

2026-10-11 に詳細画面（`/program/detail-not-partnered?programId=…`）から読んだ（t260）。
**提携の申請はアカウントの操作なので、利用者の OK を取ってから。**

**2026-10-11 に 5 件 申請済み・審査中**（利用者の OK を受けて t271）: 三井住友カード（NL）／TOKYU CARD／三井ショッピングパークカード《セゾン》／dカード GOLD U／WOWOW セゾンカード（004）。
審査は数週間かかることがある。**通ったら週次の asp-sync の「参加中プログラム」に出る。出たら広告リンクを取ってポイント記事に入れる。**

| programId | 名前 | 成果報酬（広告側） | 自己アフィリ | ポイントサイト掲載 |
| --- | --- | --- | --- | --- |
| s00000023355003 | 三井住友カード（NL） | 新規カード発行 4,800 円 | **OK** | NG |
| s00000023297001 | TOKYU CARD | 新規カード発行 4,135 円 | NG | NG |
| s00000015597014 | 三井ショッピングパークカード《セゾン》 | 初回カード発行 3,500 円 | NG | NG |
| s00000024441001 | プロミス Visa カード | 新規カード発行 3,000 円 | NG | NG |
| s00000013470008 | dカード GOLD U | 初回カード発行 2,860 円 | NG | NG |
| s00000026575004 | WOWOW セゾンカード（ほか 008/010/013 も同系） | 初回カード発行 2,632 円 | NG | NG |
| s00000017066001 | ECナビ | 新規会員登録 210 円 | NG | NG |
| s00000025908001 | ポイントインカム | 新規会員登録 100 円 | NG | OK |

- 「自己アフィリ」「ポイントサイト掲載」は検索結果の札（画像の alt: 本人OK/NG・ポイントOK/NG）
- 各プログラムに「広告主が提携審査のためにメディアを確認する場合があります」とある＝**審査あり**

## バリューコマース

- 広告一覧は `/ad/adList`。提携状態の絞り込みは `ad_search_condition_form[appStatus]`（N 未提携 / P 提携待ち / **A 提携済み** / T 見送り / Q 終了）
- 一覧の「即時提携」は**提携方式の札**であって、提携済みの印ではない（t261 で取り違えかけた）
- **提携済みは 3 件**（t264・2026-10-11）: Liigo（2161122）／**Yahoo!ショッピング 自動提携機能用（2136156）**／ニーズツアー（2175237）
- Yahoo!ショッピングは **MyLink** でリンクを作る（広告詳細にコードの欄は無く、MyLink のボタンから。t267）
- **3 店ボタン（`docs/shop-comparison.md`）の Yahoo! は素の shopping.yahoo.co.jp リンク**で、isPR の記事の LinkSwitch が成果リンクに変える

## もしもアフィリエイト

- **Amazon は もしも経由で取る**（2026-10-25 利用者の判断）。提携が通ったら `src/data/shop/config.json` に a_id 等を写す（`docs/shop-comparison.md`）

- 提携中は 2 件（記事に合うものは無し・t244）


## 楽天アフィリエイトのリンクを入れた記事（法人 ID に張り替えるときの一覧）

2026-10-16 に個人名義の ID（`587f2635…`）で入れた。形は `https://hb.afl.rakuten.co.jp/hgc/<ID>/?pc=<URL>&m=<URL>`（t297 で飛び先と `scid=af_pc_etc` を確認）。**法人審査が通ったら、ここの記事を全部 張り替える。**

| 記事 | 包んだリンク数 | 備考 |
| --- | --- | --- |
| `furusato-portal-comparison-2026` | 3 |  |
| `furusato-tax-2026-reform-guide` | 1 |  |
| `futon-dryer-comparison-2026` | 3 店ボタン（`src/data/shop/futon-dryer.json`） | 3 店ボタン（2026-11-22） |
| `countertop-dishwasher-comparison-2026` | 3 店ボタン（`src/data/shop/countertop-dishwasher.json`） | 3 店ボタン（2026-11-22） |
| `hikinzoku-tire-chain-2026` | 3 店ボタン（`src/data/shop/hikinzoku-tire-chain.json`）＋ 本文の出典リンク 1 | 3 店ボタン（2026-12-07）。出典の公式楽天ストアの QE10 を包んだ |
| `furusato-tax-beginner-guide-2026` | 1 |  |
| `furusato-tax-food-picks-2026` | 16 | 2026-11-08 返礼品の item.rakuten.co.jp 15 本を包んだ |
| `rakuten-blackfriday-vs-supersale-dec-2026` | 9 | 2026-11-20 ブラックフライデー会場・スーパーSALE・タイガー JPL-H10NK・Anker Solix C1000 Gen 2 |
| `furusato-december-rakuten-2026` | 17 | 2026-11-20 楽天ふるさと納税の特集・FAQ・返礼品 6 件 |
| `bonbon-drop-seal-dokode-2026` | 1 | 2026-11-08 サンスター文具 楽天市場店（公式サイトが案内している店）。3 店ボタンは無し |
| `point-service-complete-guide-2026` | 0 | ID 差し替え |
| `summer-cospa-travel-2026` | 16 |  |
| `summer-travel-timesale-2026` | 5 |  |
| `rechargeable-kairo-comparison-2026` | 3 店ボタン（`src/data/shop/rechargeable-kairo.json`） | 楽天のリンクは `src/data/shop/config.json` の `rakuten.affiliateId` 1 か所で替わる（記事の Markdown には書いていない） |
| `mobile-battery-comparison-2026` | 3 店ボタン（`src/data/shop/mobile-battery.json`） | 同上 |
| `heated-vest-comparison-2026` | 3 店ボタン（`src/data/shop/heated-vest.json`） | 同上 |
| `coffee-maker-comparison-2026` | 3 店ボタン（`src/data/shop/coffee-maker.json`） | 同上 |
| `zojirushi-steam-humidifier-2026` | 3 店ボタン（`src/data/shop/zojirushi-steam-humidifier.json`） | 同上（2026-11-20） |
| `senmenjo-heater-boteki-2026` | 3 店ボタン（`src/data/shop/senmenjo-heater.json`） | 同上（2026-11-20） |
| `oil-heater-denkidai-2026` | 3 店ボタン（`src/data/shop/oil-heater.json`） | 2026-12-05 追加。オイルヒーター 5 台 |
| `ashimoto-panel-heater-2026` | 3 店ボタン（`src/data/shop/panel-heater.json`） | 2026-12-05 追加。足元ヒーター 6 機種 |
| `humidifying-air-purifier-comparison-2026` | 3 店ボタン（`src/data/shop/humidifying-air-purifier.json`） | 同上（2026-11-22） |
| `osechi-2027-reizou-reitou` | 楽天・Yahoo! のボタン（`src/data/shop/osechi-2027.json`）＋本文 1 | 楽天・Yahoo! だけ（2026-11-21） |
| `kani-tsuhan-kaitougo-tanka-2026` | 楽天・Yahoo! のボタン（`src/data/shop/kani-kaitougo.json`）＋本文 1 | 楽天・Yahoo! だけ（2026-11-21） |
| `usb-kiru-moufu-mobile-battery-2026` | 3 店ボタン（`src/data/shop/usb-blanket.json`・`mobile-battery.json`） | 同上（2026-11-20） |
| `heparin-ruiji-lotion-price-2026` | 3 店ボタン（`src/data/shop/heparin-lotion.json`） | 同上（2026-11-20）。市販の第2類医薬品だけ |
| `smartwatch-comparison-2026` | 3 店ボタン（`src/data/shop/smartwatch.json`） | 同上（2026-11-22） |
| `premium-hair-dryer-comparison-2026` | 3 店ボタン（`src/data/shop/premium-hair-dryer.json`） | 同上（2026-11-22） |
| `robot-cleaner-comparison-2026` | 3 店ボタン（`src/data/shop/robot-cleaner.json`） | 2026-11-22 追加 |
| `cordless-stick-cleaner-comparison-2026` | 3 店ボタン（`src/data/shop/cordless-stick-cleaner.json`） | 2026-11-22 追加 |
| `massager-comparison-2026` | 3 店ボタン（`src/data/shop/neck-foot-massager.json`） | 2026-11-22 追加 |
| `electric-pressure-cooker-comparison-2026` | 3 店ボタン（`src/data/shop/denki-atsuryokunabe.json`） | 同上（2026-11-22）。電気圧力鍋・自動調理鍋 8 台 |
| `oven-range-comparison-2026` | 3 店ボタン（`src/data/shop/oven-range.json`） | 2026-11-22 追加。オーブンレンジ 7 台 |
| `hair-iron-comparison-2026` | 3 店ボタン（`src/data/shop/hair-iron.json`） | 2026-11-22 追加。ヘアアイロン 8 機種 |
| `gaming-monitor-comparison-2026` | 3 店ボタン（`src/data/shop/gaming-monitor.json`） | 2026-11-22 追加。ゲーミングモニター 7 機種 |
| `oven-toaster-comparison-2026` | 3 店ボタン（`src/data/shop/oven-toaster.json`） | 2026-11-22 追加。オーブントースター 8 機種 |
| `hot-plate-comparison-2026` | 3 店ボタン（`src/data/shop/hot-plate.json`） | 2026-11-22 追加。ホットプレート 7 機種 |
| `rice-cooker-comparison-2026` | 3 店ボタン（`src/data/shop/suihanki.json`） | 同上（2026-11-22）。炊飯器 5.5合 8 台 |
| `facial-device-comparison-2026` | 3 店ボタン（`src/data/shop/facial-device.json`） | 2026-11-22 追加。美顔器 6 機種（Amazon は全部 ASIN） |
| `body-composition-scale-comparison-2026` | 3 店ボタン（`src/data/shop/body-scale.json`） | 2026-11-23 追加。体組成計 8 機種（タニタ・オムロン・Withings・エレコム・Xiaomi） |
| `electric-kettle-comparison-2026` | 3 店ボタン（`src/data/shop/electric-kettle.json`） | 2026-11-22 追加。電気ケトル 8 機種 |
| `electric-shaver-comparison-2026` | 3 店ボタン（`src/data/shop/electric-shaver.json`・`shaver-blade.json`） | 2026-11-22 追加。メンズ電動シェーバー 8 機種と替刃 6 種 |
| `garment-steamer-comparison-2026` | 3 店ボタン（`src/data/shop/garment-steamer.json`） | 2026-11-23 追加。衣類スチーマー 7 機種（パナソニック・ティファール・日立・アイリスオーヤマ） |
| `hand-blender-comparison-2026` | 3 店ボタン（`src/data/shop/hand-blender.json`） | 2026-11-23 追加。ハンドブレンダー 8 機種（ブラウン・バーミックス・ティファール・パナソニック・クイジナート・山善） |
| `air-fryer-comparison-2026` | 3 店ボタン（`src/data/shop/air-fryer.json`） | 2026-11-24 追加。ノンフライヤー 7 機種（COSORI 3・ブラウン・Ninja・アイリスオーヤマ・山善） |
| `dehumidifier-comparison-2026` | 3 店ボタン（`src/data/shop/dehumidifier.json`） | 2026-11-23 追加。衣類乾燥除湿機 6 機種（パナソニック・シャープ・三菱電機・コロナ。Amazon は 4 機種が ASIN） |
| `dashcam-comparison-2026` | 3 店ボタン（`src/data/shop/dashcam.json`） | 2026-11-23 追加。ドライブレコーダー 7 機種（コムテック・ケンウッド・ユピテル・パイオニア・セルスター・アルパイン。Amazon は 4 機種が ASIN） |
| `tablet-comparison-2026` | 3 店ボタン（`src/data/shop/tablet.json`） | 2026-11-23 追加。タブレット 7 機種（iPad A16・iPad Air M4・iPad mini A20 Pro・Galaxy Tab A11+・Xiaomi Pad 8・REDMI Pad 2 9.7・Fire HD 10。Amazon は 7 機種すべて ASIN） |
| `portable-power-station-comparison-2026` | 3 店ボタン（`src/data/shop/portable-power-station.json`） | 2026-11-23 追加。ポータブル電源 6 機種（持ち運べる 250〜800Wh：Jackery 300D・240 New・500 New、Anker Solix C300 DC・C800 Plus、EcoFlow RIVER 2 Pro） |
| `ereader-comparison-2026` | 3 店ボタン（`src/data/shop/ereader.json`） | 2026-11-23 追加。電子書籍リーダー 8 機種（Kindle 2026 年モデル 4・楽天Kobo 3・BOOX Go7。Amazon は 8 機種すべて ASIN。楽天は商品ページ） |
| `electric-blanket-comparison-2026` | 3 店ボタン（`src/data/shop/electric-blanket.json`） | 2026-11-23 追加。電気毛布（掛け敷き兼用）8 機種（広電・山善 2・パナソニック 2・コイズミ 2・アイリスオーヤマ。Amazon は 6 機種が ASIN） |
| `drum-washer-dryer-comparison-2026` | 3 店ボタン（`src/data/shop/drum-washer-dryer.json`） | 2026-11-23 追加。ドラム式洗濯乾燥機 8 機種（パナソニック・日立・東芝・シャープ・アクア。Amazon は 2 機種が ASIN） |

## A8 のリンクを入れた湾岸ライフの記事（2026-10-25）

| 記事 | 案件 | 置き場所 |
| --- | --- | --- |
| `tokyo-christmas-market-shintoyosu-2026` | KKday（`4B43JB+BX9KPM+52F8+5YJRM`） | 料金の表の下・事前予約の説明（2 か所。トップへのリンクで「新豊洲」と検索してもらう） |
| `ariake-garden-winter-illuminations-2026` | トラベリスト（`4B3Y38+35PU3E+4XZI+BWVTE`）・イオンコンパス（`4B3Y38+36WPAY+5RZ8+5YJRM`） | SNS の節の前の「近くに泊まるなら」 |
| `mobility-cost-per-km-2026` | EARTHCAR（`4B3Y38+383KII+43U8+HVFKY`） | 状況別おすすめの直後（荷物が多い日・遠出） |
| `wangan-saving-spots-2026` | エネピ 電気（`4B3Y38+25ZTSQ+2W92+1NJK7M`） | まとめの「固定費削減と組み合わせれば」の直後 |
| `toray-ppo-tennis-ariake-2026` | トラベリスト（`4B3Y38+35PU3E+4XZI+BWVTE`）・イオンコンパス（`4B3Y38+36WPAY+5RZ8+5YJRM`） | チケットの値段の節の直後「準決勝と決勝を続けて見るなら」 |
