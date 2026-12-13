# 話題の欄で候補が出るか（2026-12-13 19:47:48 JST）
```
#ポイ活 {"n":15,"within12h":7,"likes5":12,"both":5,"maxLikes":6882}
#節約 {"n":11,"within12h":7,"likes5":6,"both":3,"maxLikes":5816}
#ポイント {"n":12,"within12h":5,"likes5":4,"both":0,"maxLikes":2214}
#楽天 {"n":13,"within12h":8,"likes5":5,"both":0,"maxLikes":645}
TOTAL_BOTH=8
```

## trend-detect.js の書き換え
```
書き換え案を作った
書き換えた（f=live → f=top）。元は /Users/ny/.openclaw/workspace/scripts/trend-detect.js.bak-x700
156:  const url = `https://x.com/search?q=${encodeURIComponent("#" + hashtag)}&f=top`;
```
