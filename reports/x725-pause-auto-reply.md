# 自動返信を止める（2026-12-15 02:14:16 JST）
```
ai.openclaw.comment-warmup: 外した（plist は .disabled）
ai.openclaw.incoming-reply-watcher: **まだ載っている**
ai.openclaw.quick-reply-watcher: plist が無い
```

戻すとき: mv "$LA/<ラベル>.plist.disabled" "$LA/<ラベル>.plist" して launchctl bootstrap gui/$(id -u) <plist>
