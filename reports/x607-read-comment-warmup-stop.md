# 返信が止まっている理由（2026-12-06 15:17 JST・読むだけ・$0）

## comment-warmup
### launchd
```
Library/LaunchAgents/ai.openclaw.comment-warmup.plist
	state = not running
	runs = 3
	last exit code = 0
		state = active
Array { Dict { Hour = 8 Minute = 0 } Dict { Hour = 10 Minute = 0 } Dict { Hour = 12 Minute = 0 } Dict { Hour = 16 Minute = 0 } Dict { Hour = 19 Minute = 0 } Dict { Hour = 22 Minute = 0 } } 
Dict {
    MIN_LIKES = 2
    MAX_AGE_HOURS = 18
    MAX_PICKS_PER_FIRE = 5
    REPLY_FOLLOW_DAILY_CAP = 30
}
```
### ログの末尾（日付つきの行・最後の 14 行）
```
-- .openclaw/workspace/logs/comment-warmup.log（最終更新 12-06 12:35）
[2026-12-06T12:35:30] picked 5 / max 5 (from 29 candidates)
[2026-12-06T12:35:30] recent template ids (newest first): unknown,unknown,unknown,unknown,unknown
[2026-12-06T12:35:30] today's reply-connected follows: 1 / 30
[2026-12-06T12:35:30] --- processing #1/5 for @<伏せ> ---
[2026-12-06T12:35:31] gen failed (#1): {"ok":false,"error":"生成に失敗: 400: {\"type\":\"error\",\"error\":{\"type\":\"invalid_request_error\",\"message\":\"Your credit balance is too low to access the Anthropic API. Please g
[2026-12-06T12:35:31] --- processing #2/5 for @<伏せ> ---
[2026-12-06T12:35:31] gen failed (#2): {"ok":false,"error":"生成に失敗: 400: {\"type\":\"error\",\"error\":{\"type\":\"invalid_request_error\",\"message\":\"Your credit balance is too low to access the Anthropic API. Please g
[2026-12-06T12:35:32] --- processing #3/5 for @<伏せ> ---
[2026-12-06T12:35:32] gen failed (#3): {"ok":false,"error":"生成に失敗: 400: {\"type\":\"error\",\"error\":{\"type\":\"invalid_request_error\",\"message\":\"Your credit balance is too low to access the Anthropic API. Please g
[2026-12-06T12:35:32] --- processing #4/5 for @<伏せ> ---
[2026-12-06T12:35:33] gen failed (#4): {"ok":false,"error":"生成に失敗: 400: {\"type\":\"error\",\"error\":{\"type\":\"invalid_request_error\",\"message\":\"Your credit balance is too low to access the Anthropic API. Please g
[2026-12-06T12:35:33] --- processing #5/5 for @<伏せ> ---
[2026-12-06T12:35:33] gen failed (#5): {"ok":false,"error":"生成に失敗: 400: {\"type\":\"error\",\"error\":{\"type\":\"invalid_request_error\",\"message\":\"Your credit balance is too low to access the Anthropic API. Please g
[2026-12-06T12:35:33] === orchestrator done: 5 drafts, 1 reply-connected follows today ===
-- .openclaw/workspace/logs/comment-warmup-err.log（最終更新 12-06 12:29）
```

## comment-orchestrator
### launchd
```
plist が無い／無効
```
### ログの末尾（日付つきの行・最後の 14 行）
```
-- .openclaw/workspace/logs/comment-orchestrator.log（最終更新 12-06 12:35）
[2026-12-06T12:35:30] picked 5 / max 5 (from 29 candidates)
[2026-12-06T12:35:30] recent template ids (newest first): unknown,unknown,unknown,unknown,unknown
[2026-12-06T12:35:30] today's reply-connected follows: 1 / 30
[2026-12-06T12:35:30] --- processing #1/5 for @<伏せ> ---
[2026-12-06T12:35:31] gen failed (#1): {"ok":false,"error":"生成に失敗: 400: {\"type\":\"error\",\"error\":{\"type\":\"invalid_request_error\",\"message\":\"Your credit balance is too low to access the Anthropic API. Please g
[2026-12-06T12:35:31] --- processing #2/5 for @<伏せ> ---
[2026-12-06T12:35:31] gen failed (#2): {"ok":false,"error":"生成に失敗: 400: {\"type\":\"error\",\"error\":{\"type\":\"invalid_request_error\",\"message\":\"Your credit balance is too low to access the Anthropic API. Please g
[2026-12-06T12:35:32] --- processing #3/5 for @<伏せ> ---
[2026-12-06T12:35:32] gen failed (#3): {"ok":false,"error":"生成に失敗: 400: {\"type\":\"error\",\"error\":{\"type\":\"invalid_request_error\",\"message\":\"Your credit balance is too low to access the Anthropic API. Please g
[2026-12-06T12:35:32] --- processing #4/5 for @<伏せ> ---
[2026-12-06T12:35:33] gen failed (#4): {"ok":false,"error":"生成に失敗: 400: {\"type\":\"error\",\"error\":{\"type\":\"invalid_request_error\",\"message\":\"Your credit balance is too low to access the Anthropic API. Please g
[2026-12-06T12:35:33] --- processing #5/5 for @<伏せ> ---
[2026-12-06T12:35:33] gen failed (#5): {"ok":false,"error":"生成に失敗: 400: {\"type\":\"error\",\"error\":{\"type\":\"invalid_request_error\",\"message\":\"Your credit balance is too low to access the Anthropic API. Please g
[2026-12-06T12:35:33] === orchestrator done: 5 drafts, 1 reply-connected follows today ===
```

## incoming-reply-watcher
### launchd
```
Library/LaunchAgents/ai.openclaw.incoming-reply-watcher.plist
	state = not running
	runs = 11
	last exit code = 0
		state = active
Print: Entry, ":StartCalendarInterval", Does Not Exist 
Dict {
}
```
### ログの末尾（日付つきの行・最後の 14 行）
```
-- .openclaw/workspace/logs/incoming-reply-watcher.log（最終更新 12-06 15:15）
[2026-12-06T05:13:59.956Z] today's auto-replies: 0 / 20
[2026-12-06T05:14:19.356Z] no new replies
[2026-12-06T05:29:20.300Z] scanning 5 recent posts
[2026-12-06T05:29:20.310Z] today's auto-replies: 0 / 20
[2026-12-06T05:29:41.319Z] no new replies
[2026-12-06T05:44:41.618Z] scanning 5 recent posts
[2026-12-06T05:44:41.620Z] today's auto-replies: 0 / 20
[2026-12-06T05:45:00.200Z] no new replies
[2026-12-06T06:00:00.402Z] scanning 5 recent posts
[2026-12-06T06:00:00.405Z] today's auto-replies: 0 / 20
[2026-12-06T06:00:18.506Z] no new replies
[2026-12-06T06:15:18.834Z] scanning 5 recent posts
[2026-12-06T06:15:18.837Z] today's auto-replies: 0 / 20
[2026-12-06T06:15:36.786Z] no new replies
```

## 返信の台帳（x-action-ledger の reply・日ごと）と、最後の返信
```
台帳の reply: なし
```

## 返信を止める条件（comment-warmup.js の関所・止める・skip の行）
```
```
