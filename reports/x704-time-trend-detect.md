# trend-detect の所要時間（2026-12-13 21:53:12 JST・読むだけ）

## comment-orchestrator.sh 26〜52 行
```
if [ "$CAN_OK" != "true" ]; then
  log "global limit: $CAN"
  exit 0
fi

$SCRIPTS/ensure-chrome.sh || { log "Chrome failed"; exit 1; }

cd $WS
# 2026-08-07: 以前は 2>&1 で stderr を混ぜたまま JSON.parse していたため、trend-detect が
# 進捗行やエラー行 (例: "hashtag 還元 failed: timeout 12000ms") を出すと SyntaxError で
# ジョブごと落ちていた。stderr はログに流し、stdout から JSON 行だけを拾う。
DETECT_OUT=$(/usr/local/bin/node scripts/trend-detect.js 2>>"$LOG")
CANDIDATES=$(echo "$DETECT_OUT" | /usr/local/bin/node -e "
let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{
  const line=d.split('\n').reverse().find(l=>l.trim().startsWith('{'));
  if(!line){console.log('[]');return;}
  try{const o=JSON.parse(line);console.log(JSON.stringify(o.candidates||[]));}
  catch(e){console.log('[]');}
})")
# 2026-08-27: 売春系などへの返信を弾く。判定できないときは素通しする（ジョブを落とさない）
CANDIDATES=$(echo "$CANDIDATES" | /usr/local/bin/node scripts/ng-filter-candidates.cjs 2>>"$LOG")
N=$(echo "$CANDIDATES" | /usr/local/bin/node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{console.log(JSON.parse(d).length)})")
if [ "$N" = "0" ]; then
  log "no candidates"
  exit 0
fi

```

## trend-detect.js の定数と HASHTAGS・COMPETITORS の数
```
10: *   - PER_ITEM_TIMEOUT_MS (default 12s) — hashtag/account 個別 scrape の hard cap
20:const MIN_LIKES = parseInt(process.env.MIN_LIKES || "5", 10);
25:const PER_ITEM_TIMEOUT_MS = parseInt(process.env.PER_ITEM_TIMEOUT_MS || "12000", 10);
42:const EARLY_EXIT_COUNT = parseInt(process.env.EARLY_EXIT_COUNT || "20", 10);
179:    if (all.length >= EARLY_EXIT_COUNT) { console.error(`early exit: hashtag loop, all=${all.length}`); break; }
181:      const items = await withTimeout(scrapeHashtag(page, tag), PER_ITEM_TIMEOUT_MS, `hashtag:${tag}`);
HASHTAGS 16 個 / COMPETITORS 5 件
```

## 実行（最大 280 秒）
```
終わった
経過 181 秒
--- 標準エラー（末尾 20 行）
候補 0 件
```
