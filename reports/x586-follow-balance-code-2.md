# follow-balance.js の続き（2026-12-05 21:06 JST・読むだけ・$0）

## notFollowSet を使っている行
```
271:  let notFollowSet = new Set();
275:      notFollowSet.add(String(h).replace(/^@/, "").toLowerCase());
277:  } catch (e) { notFollowSet = new Set(); }
278:  if (notFollowSet.size) log("覚えている未フォロー: " + notFollowSet.size + " 件（今回は見ない）");
280:  { let n = 0; try { const j = JSON.parse(fs.readFileSync(require("path").join(process.env.HOME, ".openclaw/workspace/data/follow-balance-empty.json"), "utf8")); const lim = Date.now() - 7 * 86400000; for (const [k, 
404:  const knownNot = (h) => notFollowSet.has(String(h).toLowerCase());
562:          notFollowSet.add(String(h).toLowerCase());
564:            fs.writeFileSync(NOTFOLLOW, JSON.stringify([...notFollowSet].sort(), null, 2));
```

## scrapeList の定義（先頭から 70 行）
```
127: async function scrapeList(page, url, want) {
128:   const seen = new Set();
129:   await page.goto(url, { waitUntil: "domcontentloaded", timeout: 40000 });
130:   await page.waitForTimeout(4000);
131:   let stable = 0, last = 0;
132:   // **持ち時間を超えたら、そこまでで返す。** want は実数より大きく置いてあるので
133:   // 終了条件は実質「6 回 変化なし」だけだった。それだけだと時間が読めない
134:   const deadline = Date.now() + LIST_BUDGET_S * 1000;
135:   while (seen.size < want && stable < 6) {
136:     if (Date.now() > deadline) { log("  ⏱ " + LIST_BUDGET_S + " 秒 を超えたので打ち切る（" + seen.size + " 件）"); break; }
137:     const got = await page.evaluate(() => {
138:       // **2026-09-28: `primaryColumn` に限る変更で 0 件 になったので戻した。**
139:       // 診断は正しかった（ヘッダーの実数 239 に対し、この走査は 271〜275 を返す）。
140:       // **だが直し方が間違っていた。** セレクタの当たり方を実物で確かめてから直す。
141:       //
142:       // **混ざっても害は出ないようにしてある** —— 押す直前に
143:       // 「`-follow` しか無い＝フォローしていない」を見て押さない門が在る。
144:       const all = Array.from(document.querySelectorAll("[data-testid=UserCell] a[href^=\"/\"]"));
145:       const out = [];
146:       for (const el of all) {
147:         const m = (el.getAttribute("href") || "").match(/^\/([^/?#]+)$/);
148:         if (m && !["home", "explore", "notifications", "messages", "i"].includes(m[1])) out.push(m[1]);
149:       }
150:       // --- 診断: 次に直すための材料を出す（1 回だけ） ---
151:       if (!window.__fbDiag) {
152:         window.__fbDiag = true;
153:         const pc = document.querySelector('[data-testid="primaryColumn"]');
154:         const cells = Array.from(document.querySelectorAll("[data-testid=UserCell]"));
155:         const inPc = pc ? cells.filter((c) => pc.contains(c)).length : -1;
156:         const labels = Array.from(document.querySelectorAll("[aria-label]"))
157:           .map((e) => e.getAttribute("aria-label"))
158:           .filter((x) => x && x.length < 40).slice(0, 12);
159:         out.__diag = JSON.stringify({
160:           primaryColumn: !!pc,
161:           cells: cells.length,
162:           cells_in_primaryColumn: inPc,
163:           sample_aria_labels: labels,
164:         });
165:       }
166:       return out;
167:     });
168:     if (got.__diag) log("  [診断] " + got.__diag);
169:     got.forEach((h) => seen.add(h));
170:     if (seen.size === last) stable++; else stable = 0;
171:     last = seen.size;
172:     await page.mouse.wheel(0, 2600);
173:     await page.waitForTimeout(1200);
174:   }
175:   return seen;
176: }
177: 
178: async function readProfile(page, handle) {
179:   // **タイムアウトは短く。** 1 件で 30 秒 待つと 40 件で 20 分 になる
180:   await page.goto("https://x.com/" + handle, { waitUntil: "domcontentloaded", timeout: 12000 });
181:   await page.waitForTimeout(4700 + Math.floor(Math.random() * 1500));   // x219: 続けて開きすぎると X が空のページを返す（2.2 秒 → 4.7〜6.2 秒）
182:   return await page.evaluate(() => {
183:     const res = { followersText: null, lastPost: null, verified: false };
184:     const a = document.querySelector('a[href$="/verified_followers"]') ||
185:               document.querySelector('a[href$="/followers"]');
186:     if (a) res.followersText = (a.innerText || "").trim();
187:     const ts = Array.from(document.querySelectorAll("article time[datetime]"))
188:       .map((t) => t.getAttribute("datetime")).filter(Boolean);
189:     if (ts.length) {
190:       const ms = ts.map((x) => new Date(x).getTime()).filter((n) => isFinite(n) && n > 0);
191:       if (ms.length) res.lastPost = new Date(Math.max.apply(null, ms)).toISOString();
192:     }
193:     res.verified = !!document.querySelector('[data-testid="UserName"] svg[aria-label]');
194:     return res;
195:   });
196: }
197: 
```

## cuts に足している行の前後
```
--- 455
441: 
442:   const cuts = [];
443:   const kept = { ホワイトリスト: 0, "反応をくれた人": 0, 猶予: 0 };
444:   const noteKeep = (why) => {
445:     if (/ホワイトリスト/.test(why)) kept["ホワイトリスト"]++;
446:     else if (/反応/.test(why)) kept["反応をくれた人"]++;
447:     else kept["猶予"]++;
448:   };
449: 
450:   // ① 片思い。プロフィールを開かずに決められるので速い
451:   for (const h of oneWay) {
452:     if (cuts.length >= quota * 2) break;
453:     const why = protectedWhy(h, true);   // ← 片思いの段
454:     if (why) { noteKeep(why); continue; }
455:     cuts.push({ h, why: x227Why(h), rank: 1 });   // x227: 理由を「外された」「予定日を過ぎた」と分ける
456:   }
457:   log("① 片思いから " + cuts.length + " 件");
458: 
--- 479
465:     const x408Ver = new Set(); try { const b = JSON.parse(fs.readFileSync(require("path").join(process.env.HOME, ".openclaw/workspace/data/badge-followback-state.json"), "utf8")); for (const x of (b.processed || [])) x408Ver.
466:     var x408Skip = 0;
467:     for (const h of mutual) {
468:       if (cuts.length >= quota * 2 || reads >= MAX_READS) break;
469:       if (Date.now() > dl2) { timeUp = true; break; }
470:       const why = protectedWhy(h, false);  // ← 相互の段。反応は守る
471:       if (why) { noteKeep(why); continue; }
472:       if (x408Ver.has(String(h).toLowerCase())) { x408Skip++; continue; }   // x408
473:       let p;
474:       try { p = await readProfile(page, h); reads++; }
475:       catch (e) { continue; }
476:       if (p.verified) continue;
477:       const fc = parseCount(p.followersText);
478:       const idle = p.lastPost ? Math.floor((now - new Date(p.lastPost).getTime()) / 86400000) : null;
479:       if (idle !== null && idle >= INACTIVE_DAYS) { cuts.push({ h, why: "休眠 " + idle + " 日", rank: 2 }); continue; }
480:       if (fc !== null && fc >= BIG) { cuts.push({ h, why: "大きいアカウント " + fc + " フォロワー", rank: 3 }); continue; }
481:       // x408（2026-11-03 利用者「未認証の相互は、アンフォローしても影響なさそうなやつは厳選してアンフォローしていいよ」）:
482:       // 未認証（いまプロフィールで確かめた）・反応の記録なし（protectedWhy で守っていない）・フォローして 7 日以上 の相互
--- 480
466:     var x408Skip = 0;
467:     for (const h of mutual) {
468:       if (cuts.length >= quota * 2 || reads >= MAX_READS) break;
469:       if (Date.now() > dl2) { timeUp = true; break; }
470:       const why = protectedWhy(h, false);  // ← 相互の段。反応は守る
471:       if (why) { noteKeep(why); continue; }
472:       if (x408Ver.has(String(h).toLowerCase())) { x408Skip++; continue; }   // x408
473:       let p;
474:       try { p = await readProfile(page, h); reads++; }
475:       catch (e) { continue; }
476:       if (p.verified) continue;
477:       const fc = parseCount(p.followersText);
478:       const idle = p.lastPost ? Math.floor((now - new Date(p.lastPost).getTime()) / 86400000) : null;
479:       if (idle !== null && idle >= INACTIVE_DAYS) { cuts.push({ h, why: "休眠 " + idle + " 日", rank: 2 }); continue; }
480:       if (fc !== null && fc >= BIG) { cuts.push({ h, why: "大きいアカウント " + fc + " フォロワー", rank: 3 }); continue; }
481:       // x408（2026-11-03 利用者「未認証の相互は、アンフォローしても影響なさそうなやつは厳選してアンフォローしていいよ」）:
482:       // 未認証（いまプロフィールで確かめた）・反応の記録なし（protectedWhy で守っていない）・フォローして 7 日以上 の相互
483:       { const fv = followedMap.get(h) || followedMap.get(String(h).toLowerCase()); const ft = fv && fv.at ? new Date(fv.at).getTime() : null;
--- 484
470:       const why = protectedWhy(h, false);  // ← 相互の段。反応は守る
471:       if (why) { noteKeep(why); continue; }
472:       if (x408Ver.has(String(h).toLowerCase())) { x408Skip++; continue; }   // x408
473:       let p;
474:       try { p = await readProfile(page, h); reads++; }
475:       catch (e) { continue; }
476:       if (p.verified) continue;
477:       const fc = parseCount(p.followersText);
478:       const idle = p.lastPost ? Math.floor((now - new Date(p.lastPost).getTime()) / 86400000) : null;
479:       if (idle !== null && idle >= INACTIVE_DAYS) { cuts.push({ h, why: "休眠 " + idle + " 日", rank: 2 }); continue; }
480:       if (fc !== null && fc >= BIG) { cuts.push({ h, why: "大きいアカウント " + fc + " フォロワー", rank: 3 }); continue; }
481:       // x408（2026-11-03 利用者「未認証の相互は、アンフォローしても影響なさそうなやつは厳選してアンフォローしていいよ」）:
482:       // 未認証（いまプロフィールで確かめた）・反応の記録なし（protectedWhy で守っていない）・フォローして 7 日以上 の相互
483:       { const fv = followedMap.get(h) || followedMap.get(String(h).toLowerCase()); const ft = fv && fv.at ? new Date(fv.at).getTime() : null;
484:         if (ft === null || (now - ft) >= 7 * 86400000) { cuts.push({ h, why: "未認証・反応なしの相互" + (ft === null ? "（フォロー日不明）" : "（フォローして " + Math.floor((now - ft) / 86400000) + 
485:     }
486:   }
487:   if (typeof x408Skip !== "undefined") log("認証済みと記録で分かっていて開かなかった相互: " + x408Skip + " 件（x408）");
```

## 候補を決める前に一覧をどう絞っているか（following をいじる行）
```
59:const NOTFOLLOW = path.join(WS, "data", "follow-balance-notfollowing.json");
226:  let following, followers;
237:    following = new Set(c.following || []);
239:    log("キャッシュから読んだ（" + ageH.toFixed(1) + " 時間 前）: フォロー中 " + following.size + " / フォロワー " + followers.size);
240:    if (following.size === 0) { log("**キャッシュが空。何もしない。**"); await page.close(); process.exit(0); }
243:    following = await scrapeList(page, "https://x.com/" + me + "/following", 800);
245:    log("フォロー中: " + following.size + " 件（" + Math.round((t1 - t0) / 1000) + " 秒）");
246:    if (following.size === 0) { log("**0 件しか読めない。ページが壊れている。何もしない。**"); await page.close(); process.exit(0); }
255:        following: [...following], followers: [...followers],
256:        secs: { following: Math.round((t1 - t0) / 1000), followers: Math.round((t2 - t1) / 1000) },
326:        following: toN(pick('a[href$="/following"]')),
334:  if (hdr && Number.isFinite(hdr.following) && Number.isFinite(hdr.followers) && hdr.followers > 0) {
349:    const over = hdr.following - ceilN;
350:    log("実数（ヘッダー）: フォロー中 " + hdr.following + " / フォロワー " + hdr.followers +
351:        " → 比率 " + (hdr.following / hdr.followers).toFixed(3) +
355:    if (hdr.following <= floorN) {
367:          " 件 まで戻す（あと " + (hdr.following - targetN) + " 件 / 今回 " + quota + " 件）**";
369:        ratioNote = "**目標 " + targetN + " 件 へ寄せる（あと " + (hdr.following - targetN) +
405:  const followingReal = [...following].filter((h) => !knownNot(h));
406:  if (following.size !== followingReal.length) {
407:    log("走査 " + following.size + " 件 から 未フォロー " +
408:        (following.size - followingReal.length) + " 件 を除いた → " + followingReal.length + " 件");
412:  const mutual = [...following].filter((h) => lowerFollowers.has(h.toLowerCase()));
```
