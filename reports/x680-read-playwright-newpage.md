# playwright-core と旧 testid の使われ方（2026-12-12 21:57:19 JST・読むだけ）

## ① playwright-core の場所と版
```
/Users/ny/.openclaw/workspace/node_modules/playwright-core    "version": "1.55.1",
/Users/ny/openclaw/node_modules/playwright-core    "version": "1.60.0",
```

## ② BrowserContext の newPage
```
--- /Users/ny/.openclaw/workspace/node_modules/playwright-core
251:  async newPage() {
254:    return import_page.Page.from((await this._channel.newPage()).page);
298:  async addInitScript(script, arg) {
300:    await this._channel.addInitScript({ source });
```

## ③ スクリプトが require する playwright（件数）
```
   1 require("playwright")
 125 require("playwright-core")
   1 require('playwright-core')
```

## ④ 旧 testid の使用回数（全スクリプト合計・上位 40）
```
  20 data-testid="tweetText
  18 data-testid$="-unfollow
  14 data-testid="tweetButton
  14 data-testid="tweet
  14 data-testid="like
  13 data-testid^="tweetTextarea_
  13 data-testid="UserName
  13 data-testid$="-follow
  12 data-testid="unlike
  11 data-testid="userFollowIndicator
  11 data-testid="socialContext
  11 data-testid="UserCell
  11 data-testid="User-Name
  10 data-testid="tweetButtonInline
  10 data-testid="retweet
   9 data-testid="confirmationSheetConfirm
   7 data-testid="unretweet
   7 data-testid="reply
   6 data-testid="primaryColumn
   5 data-testid="fileInput
   5 data-testid="caret
   5 data-testid="attachments
   5 data-testid="app-text-transition-container
   5 data-testid="SideNav_NewTweet_Button
   3 data-testid^="UserAvatar-Container-
   3 data-testid="tweetTextarea_0
   3 data-testid="removeMedia
   3 data-testid="icon-verified
   3 data-testid="emptyState
   3 data-testid="dm-composer-textarea
   3 data-testid="UserAvatar-Container-
   3 data-testid="AppTabBar_Home_Link
   2 data-testid^="message-
   2 data-testid="card
   2 data-testid="UserDescription
   1 data-testid^="tweetTextarea
   1 data-testid^="message-text-
   1 data-testid^="dm-conversation-item-
   1 data-testid^="card
   1 data-testid="sheetDialog
```

## ⑤ UserCell・tweet を使うスクリプト（フォロー・解除・返信・読み取り）
```
follow-balance.js 22
badge-followback.js 16
mutual-prune.js 12
competitor-follower-follow.js 12
revenge-unfollow.js 9
post-comment.js 8
follow-via-playwright.js 8
unfollow-via-playwright.js 7
unfollow-handle.js 5
unfollow-cleanup.js 5
post-quote-tweet.js 5
fetch-following.js 4
x-ref-fetch.js 3
trend-detect.js 3
qt-probe.js 3
qt-probe-v2.js 3
incoming-reply-watcher.js 3
incoming-reply-responder.js 3
grok-trending-daily.js 3
scrape-tweet-replies-2063979763619021022.js 2
post-via-playwright.js 2
post-publish-watchdog.js 2
post-pinned-tweet.js 2
follower-snapshot.js 2
fetch-ffbuncho.js 2
fetch-4-tweets.js 2
delete-tweet.js 2
x-search-discover.js 1
tmp-verify-x-post.js 1
test-post-sweeper.js 1
```
