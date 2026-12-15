#!/bin/bash
# x730（2026-12-15・$0）: コメント返信（comment-warmup・他人の投稿への返信）を再開する。意味の通らない返信の出どころは incoming-reply-watcher で、comment-warmup は無関係だった（x729）。利用者がダイアログで「コメント返信を再開する」を選んだ。x725 で .disabled にした plist を戻して bootstrap し、print で載ったことを確かめる。incoming-reply-watcher は止めたまま（触らない）。
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"; OUT="$RDIR/x730-resume-comment-warmup.md"; LA="$HOME/Library/LaunchAgents"; U="$(id -u)"; L="ai.openclaw.comment-warmup"; P="$LA/$L.plist"
{ echo "# コメント返信の再開（$(date '+%F %T') JST）"; echo '```'
if [ -f "$P.disabled" ] && [ ! -f "$P" ]; then mv "$P.disabled" "$P"; echo "plist を戻した"; elif [ -f "$P" ]; then echo "plist はもう戻っている"; else echo "plist が無い。止める"; echo '```'; exit 0; fi
BS="$(launchctl bootstrap "gui/$U" "$P" 2>&1)"; echo "bootstrap rc=$? $(printf '%s' "$BS" | head -1)"
if launchctl print "gui/$U/$L" >/dev/null 2>&1; then echo "→ **載っている**"; launchctl print "gui/$U/$L" 2>/dev/null | grep -E "^\s+(state|runs|path) " | head -4; else echo "→ **載っていない**"; fi
echo "incoming-reply-watcher（止めたまま）: $( [ -f "$LA/ai.openclaw.incoming-reply-watcher.plist.disabled" ] && echo plist は .disabled || echo 状態を確認 )"
echo '```'; } > "$OUT" 2>&1
head -c 300 "$OUT"; exit 0
