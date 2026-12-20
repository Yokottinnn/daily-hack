# ALT の入口の作り（2026-12-21 00:54:22 JST・投稿しない）

## post-via-playwright.js の ALT の箇所（110〜165 行）
```
        process.exit(1);
      }
      console.error(`[post-via-playwright] attached ${attachedCount}/${want} image(s)`);
      await page.waitForTimeout(1500);
      imageAttached = true;

      // 2026-10-11 x264: 画像の説明（ALT）。ALT_TEXTS_FILE（JSON 配列）があれば、i 枚目に alts[i] を入れる（空ならその画像は飛ばす）。
      // CC BY / CC BY-SA の撮影者名を ALT に書く運用（CLAUDE.md 最上位ルール 8）。**入れられなければ投稿しない**（throw → 投稿ボタンを押さない）。
      // 画面の作りは x263 で実物を読んだ: 添付ごとの [data-testid="altTextWrapper"] → 編集画面の textarea → [data-testid="endEditingButton"]
      if (process.env.ALT_TEXTS_FILE) {
        step = "alt-text";
        const alts = JSON.parse(fs.readFileSync(process.env.ALT_TEXTS_FILE, "utf8"));
        for (let i = 0; i < alts.length; i++) {
          if (!alts[i]) continue;
          // x654: 新しい投稿画面。添付ごとの「<ファイル名>を編集」→ 編集画面（最後のダイアログ）の「詳細」→「保存」
          const fname = String(imagePaths[i] || "").split("/").pop();
          let opened = false;
          const eb = page.locator('[role="dialog"] button[aria-label="' + fname + 'を編集"]').first();
          if (await eb.count()) { await eb.click(); opened = true; }
          else { const wr = page.locator('[role="dialog"] button[aria-label="説明を追加"]').first(); if (await wr.count() && i === 0) { await wr.click(); opened = true; } }
          if (!opened) throw new Error("ALT の入口が見つからない（" + (i + 1) + " 枚目・" + fname + "）");
          await page.waitForTimeout(2500);
          const ed = page.locator('[role="dialog"]').last();
          /* x655: 編集画面は先頭がトリミング。代替（画像の説明を編集）のタブを先に押す */ await ed.locator('button[aria-label="画像の説明を編集"]').first().click().catch(() => {}); await 
          let box = ed.locator("textarea").first();
          if (!(await box.count())) {
            await ed.locator('button[aria-label="画像の説明を編集"]').first().click().catch(() => {});
            await page.waitForTimeout(1500);
            box = ed.locator("textarea").first();
          }
          if (!(await box.count())) throw new Error("ALT の入力欄が見つからない（" + (i + 1) + " 枚目）");
          await box.fill(alts[i]);
          await page.waitForTimeout(500);
          const got = await box.inputValue();
          if (got.replace(/\s/g, "") !== String(alts[i]).replace(/\s/g, "")) throw new Error("ALT が入りきらない（" + (i + 1) + " 枚目） got_len=" + got.length + " want_len=" + alts[i].length);
          const save = ed.locator('button:has-text("保存")').first();
          if (!(await save.count())) throw new Error("ALT の保存ボタンが無い");
          await save.click();
          await page.waitForTimeout(1800);
          console.error("[post-via-playwright] alt set for image " + (i + 1) + " (" + got.length + " chars)");
        }
      }
    }

    // 2026-05-15 v3: arm GraphQL response listener BEFORE submit
    step = "arm-response-listener";
    const responsePromise = page.waitForResponse(
      (resp) => /\/(CreateTweet|CreateNoteTweet|create_tweet)/i.test(resp.url()) && resp.request().method() === "POST",
      { timeout: 30000 }
    ).catch(() => null);

    // 2026-08-07: 送信は Meta+Enter だが、X 側が投稿を受け付けない状態
    // (文字数超過・画像処理中など) だとボタンが aria-disabled のままで、キーを押しても
    // 何も起きない。従来はそれを検知せず後段の fallback が別ツイートの ID を拾って
    // 成功扱いにしていた。押す前に必ず投稿可能かを確認する。
    // x570: 画像の処理中はボタンが押せない。押せるようになるまで最大 30 秒待つ（2026-12-03 新豊洲で止まった）
```

## 画像を 1 枚添付した直後の要素（ポストは押さない）
```
{"tag":"div","testid":"tweetTextarea_0","aria":"ポスト本文","text":""}
{"tag":"div","testid":"attachments","aria":null,"text":"編集\nタグ付けする\n件の説明を追加"}
{"tag":"button","testid":null,"aria":"メディアを編集","text":"編集"}
{"tag":"button","testid":null,"aria":"メディアを削除","text":""}
{"tag":"a","testid":"altTextWrapper","aria":"件の説明を追加","text":"件の説明を追加"}
{"tag":"span","testid":"altTextLabel","aria":null,"text":"件の説明を追加"}
{"tag":"button","testid":"gifSearchButton","aria":"GIF画像を追加","text":""}
{"tag":"button","testid":"grokImgGen","aria":"画像を生成","text":""}
{"tag":"button","testid":null,"aria":"画像や動画を追加","text":""}
{"tag":"div","testid":"tweetPhoto","aria":"画像","text":""}
{"tag":"div","testid":"testCondensedMedia","aria":null,"text":""}
{"tag":"li","testid":"UserCell","aria":null,"text":"オセッカイ＠駄女神 副編集長-Muse\n@OsekkaiDi"}
{"tag":"a","testid":null,"aria":null,"text":"オセッカイ＠駄女神 副編集長-Muse"}
```
