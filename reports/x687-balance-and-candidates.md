# 解除の再実行と候補探しの原因（2026-12-12 23:57:58 JST）

## comment-orchestrator.sh の流れ（候補を取る行）
```
15:CONFIG=/Users/ny/.openclaw/openclaw.json
16:eval "$(/usr/local/bin/node -e "
24:CAN=$(/usr/local/bin/node $SCRIPTS/comment-state.js can-comment 2>&1)
25:CAN_OK=$(echo "$CAN" | /usr/local/bin/node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{try{console.log(JSON.parse(d).ok)}catch{console.log('false')}})")
37:DETECT_OUT=$(/usr/local/bin/node scripts/trend-detect.js 2>>"$LOG")
38:CANDIDATES=$(echo "$DETECT_OUT" | /usr/local/bin/node -e "
42:  try{const o=JSON.parse(line);console.log(JSON.stringify(o.candidates||[]));}
46:CANDIDATES=$(echo "$CANDIDATES" | /usr/local/bin/node scripts/ng-filter-candidates.cjs 2>>"$LOG")
47:N=$(echo "$CANDIDATES" | /usr/local/bin/node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{console.log(JSON.parse(d).length)})")
49:  log "no candidates"
53:PICKS_FILE=/tmp/orch-picks.$$.json
54:echo "$CANDIDATES" | /usr/local/bin/node -e "
63:  try { TS = (JSON.parse(fs.readFileSync('/Users/ny/.openclaw/workspace/data/reply-relevance-rules.json', 'utf8')).target_skip) || {}; } catch (e) { TS = {}; }
77:    const q = JSON.parse(fs.readFileSync('/Users/ny/.openclaw/workspace/data/post_queue.json', 'utf8')).queue || [];
88:      const can = JSON.parse(cs.execSync('/usr/local/bin/node /Users/ny/.openclaw/workspace/scripts/comment-state.js can-comment ' + item.author).toString());
95:  try { fs.writeFileSync('/tmp/orch-adskip.json', JSON.stringify({ at: new Date().toISOString(), ad_skipped: adSkipped, considered: items.length, picked: picked.length })); } catch (e) {}
99:N_PICKED=$(/usr/local/bin/node -e "console.log(require('$PICKS_FILE').length)")
100:log "picked $N_PICKED / max $MAX_PICKS (from $N candidates)"
102:  log "all candidates in cooldown"
108:RECENT_IDS=$(/usr/local/bin/node -e "
109:const j = JSON.parse(require('fs').readFileSync('$WS/data/post_queue.json', 'utf8'));
117:REPLY_FOLLOW_COUNT=$(/usr/local/bin/node -e "
119:const p = '$WS/data/reply-followers.json';
131:  PICK=$(/usr/local/bin/node -e "console.log(JSON.stringify(require('$PICKS_FILE')[$i]))")
132:  AUTHOR=$(echo "$PICK" | /usr/local/bin/node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{console.log(JSON.parse(d).author)})")
133:  TARGET_URL=$(echo "$PICK" | /usr/local/bin/node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{console.log(JSON.parse(d).tweet_url)})")
137:  GEN_INPUT=$(/usr/local/bin/node -e "console.log(JSON.stringify({trend: $PICK, kind: 'comment'}))")
138:  GEN_OUT=$(echo "$GEN_INPUT" | /usr/local/bin/node scripts/asuka-reply.cjs 2>>"$LOG")
140:  GEN_OUT=$(printf %s "$GEN_OUT" | /usr/local/bin/node scripts/tone-gate.cjs 2>>"$LOG")
141:  GEN_OK=$(echo "$GEN_OUT" | /usr/local/bin/node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{try{console.log(JSON.parse(d).ok)}catch{console.log('false')}})")
146:  TEXT=$(echo "$GEN_OUT" | /usr/local/bin/node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{console.log(JSON.parse(d).text)})")
147:  TEMPLATE_ID=$(echo "$GEN_OUT" | /usr/local/bin/node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{try{console.log(JSON.parse(d).template_id||'unknown')}catch{console.log('unknown')}})")
153:  ENQUEUE_PAYLOAD=$(/usr/local/bin/node -e "console.log(JSON.stringify({id:'$ID', kind:'comment', text:$(echo "$TEXT" | /usr/local/bin/node -e "let d='';process.stdin.on('data',c=>d+=c);process.stdin.on('end',()=>{process.stdout.write(J
154:  ENQ_RES=$(echo "$ENQUEUE_PAYLOAD" | /usr/local/bin/node scripts/queue-manager.js enqueue 2>&1)
156:  /usr/local/bin/node $SCRIPTS/auto-reply.js "$ID"
160:    # Skip if already in reply-followers.json (cooldown過去にfollow済み)
161:    ALREADY=$(/usr/local/bin/node -e "
163:    const p = '$WS/data/reply-followers.json';
169:      log "  follow @$AUTHOR: skipped (already in reply-followers.json)"
171:      FOLLOW_OUT=$(/usr/local/bin/node $SCRIPTS/follow-handle.js "$AUTHOR" 2>&1 | tail -1)
```

## follow-balance（再実行後）
```
[x-jitter] 2026-12-12T15:15:05 821 秒 待ってから始める（最大 1500）
[x-jitter] 2026-12-12T20:15:05 1216 秒 待ってから始める（最大 1500）
[x-jitter] 2026-12-12T22:12:16 106 秒 待ってから始める（最大 1500）
[x-jitter] 2026-12-12T23:57:58 155 秒 待ってから始める（最大 1500）
[2026-12-12T15:00:33.354Z] === follow-balance start (dry=false min=2 max=6 grace=3d inactive=30d big=99999999) ===
[2026-12-12T15:00:33.354Z] === follow-balance start (dry=false min=2 max=6 grace=3d inactive=30d big=99999999) ===
[2026-12-12T15:00:49.283Z] /home が空。開き直す
[2026-12-12T15:00:49.283Z] /home が空。開き直す
[2026-12-12T15:01:04.876Z] 自分のハンドルが画面から読めない → heng_ji31590 を使う（x395）
[2026-12-12T15:01:04.876Z] 自分のハンドルが画面から読めない → heng_ji31590 を使う（x395）
```
