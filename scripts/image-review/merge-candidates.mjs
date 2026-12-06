#!/usr/bin/env node
// 候補のバンドル（ops/data/x-candidates/<key>.json）を、レビューページの共有ファイルへまとめて入れる（2026-12-06）。
// posts.json / set-styles.json / set-status.json / page.html の SETS / build.mjs の FILES。
// 使い方: node scripts/image-review/merge-candidates.mjs [key ...]   （key を省くと未取り込みのバンドル全部）
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(HERE, "../..");
const DIR = path.join(ROOT, "ops/data/x-candidates");
const readJ = (p) => JSON.parse(fs.readFileSync(p, "utf8"));
const writeJ = (p, d) => fs.writeFileSync(p, JSON.stringify(d, null, 2) + "\n");
const weight = (s) => { let n = 0; for (const c of s.replace(/https?:\/\/\S+/g, "#".repeat(23))) n += c.codePointAt(0) < 0x80 ? 1 : 2; return n; };

const posts = readJ(path.join(HERE, "posts.json"));
const styles = readJ(path.join(HERE, "set-styles.json"));
const status = readJ(path.join(HERE, "set-status.json"));
const catalog = readJ(path.join(HERE, "styles.json"));
const styleIds = new Set((catalog.styles || []).map((s) => s.id));

const want = process.argv.slice(2);
const files = fs.readdirSync(DIR).filter((f) => f.endsWith(".json") && !f.startsWith("_"));
const today = new Date(Date.now() + 9 * 3600e3).toISOString().slice(0, 10);

let pageSrc = fs.readFileSync(path.join(HERE, "page.html"), "utf8");
let buildSrc = fs.readFileSync(path.join(HERE, "build.mjs"), "utf8");
const added = [];
const problems = [];

for (const f of files) {
  const b = readJ(path.join(DIR, f));
  if (want.length && !want.includes(b.key)) continue;
  if (!b.key || (typeof b.drop === "string" && b.drop)) { if (b.drop) console.log(`見送り ${b.key}: ${b.drop}`); continue; }
  if (posts[b.key]) { console.log(`もう在る ${b.key}`); continue; }
  const bad = [];
  if (!Array.isArray(b.texts) || !b.texts.length) bad.push("texts が無い");
  if (!styleIds.has(b.style)) bad.push(`型 ${b.style} が styles.json に無い`);
  if (!["news", "poikatsu", "blog", "social"].includes(b.purpose)) bad.push("purpose が不正");
  (b.texts || []).forEach((t, i) => {
    const w = weight(t);
    if (w > 25000) bad.push(`[${i + 1}] 重み ${w}`);
    if (w <= 275 && /👇\s*$/m.test(t) && false) bad.push("");
  });
  const imgDir = path.join(ROOT, "public/images", b.slug || "_", "x");
  for (const im of b.images || []) {
    const p = path.join(imgDir, im.file);
    if (!fs.existsSync(p) || fs.statSync(p).size < 30000) bad.push(`画像が無い・小さい: ${im.file}`);
  }
  if (!(b.images || []).length) bad.push("画像が 0 枚");
  if (bad.length) { problems.push(`${b.key}: ${bad.join(" ／ ")}`); continue; }

  posts[b.key] = b.texts;
  styles[b.key] = { style: b.style, why: b.styleWhy || "" };
  status[b.key] = {
    status: "draft", date: today, purpose: b.purpose, why: b.why, check: b.check || [],
    ...(b.eventDate ? { eventDate: b.eventDate } : {}),
    ...(b.concerns && b.concerns.length ? { concerns: b.concerns } : {}),
  };
  const imgs = b.images.map((im) => `        { file: ${JSON.stringify(im.file)}, name: ${JSON.stringify(im.name)}, cap: ${JSON.stringify(im.cap)} }`).join(",\n");
  const block = `    {\n      // **未投稿**（${today}・目的: ${b.purpose}）\n      key: ${JSON.stringify(b.key)}, title: ${JSON.stringify(b.title)}, slug: ${JSON.stringify(b.slug)},\n      attach: ${JSON.stringify(b.attach || `[1/${b.texts.length}]（${b.images.length}枚）`)},\n      images: [\n${imgs}\n      ]\n    },\n`;
  // SETS の閉じ（`  ];`）の直前に差し込む。直前の要素の末尾に , を付ける
  const m = pageSrc.match(/\n    \}\n(  \];)/);
  if (!m) { problems.push(`${b.key}: page.html の SETS の閉じが見つからない`); continue; }
  const at = pageSrc.indexOf(m[0]);
  pageSrc = pageSrc.slice(0, at) + "\n    },\n" + block.replace(/,\n$/, "\n") + "  ];" + pageSrc.slice(at + m[0].length);
  buildSrc = buildSrc.replace(/const FILES = \{\n/, `const FILES = {\n  ${JSON.stringify(b.slug)}: [${b.images.map((i) => JSON.stringify(i.file)).join(", ")}],\n`);
  added.push(b.key);
}

if (added.length) {
  writeJ(path.join(HERE, "posts.json"), posts);
  writeJ(path.join(HERE, "set-styles.json"), styles);
  writeJ(path.join(HERE, "set-status.json"), status);
  fs.writeFileSync(path.join(HERE, "page.html"), pageSrc);
  fs.writeFileSync(path.join(HERE, "build.mjs"), buildSrc);
}
console.log(`取り込んだ ${added.length} 本: ${added.join(", ")}`);
if (problems.length) { console.log("問題:\n- " + problems.join("\n- ")); process.exitCode = 1; }
