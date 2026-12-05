#!/bin/bash
# 山善 YPP-181HK の公式取扱説明書（画像の PDF で本文が読めなかった）を、Mac の Vision（OCR）で読む（t1601・読むだけ・LLM 不使用）。
# t1600 で YPP-182HK の説明書は読めたが、181 は文字が画像だった。仕様の行を 182 と比べるため。
# ## 費用（最上位ルール 2-B）: 1 回 $0・1 日 $0・1 か月 $0（1 回きり）
set -uo pipefail
RDIR="${OPS_REPORT_DIR:-/tmp}"
OUT="$RDIR/t1601-ypp181-manual-ocr.md"
mkdir -p "$RDIR"
{ echo "# YPP-181HK 取扱説明書の OCR（t1601）"; echo; echo "生成: $(date '+%Y-%m-%dT%H:%M:%S%z')"; echo; } > "$OUT"
W="$(mktemp -d)"
curl -s -m 60 -A "Mozilla/5.0" -o "$W/m181.pdf" "https://book.yamazen.co.jp/downloads/W7N1991PYPP-181HK/?mode=view"
echo "- PDF $(wc -c < "$W/m181.pdf") bytes" >> "$OUT"
cat > "$W/ocr.swift" <<'SWEOF'
import PDFKit
import Vision
import AppKit
let doc = PDFDocument(url: URL(fileURLWithPath: CommandLine.arguments[1]))!
for i in 0..<doc.pageCount {
    let page = doc.page(at: i)!
    let b = page.bounds(for: .mediaBox)
    let s: CGFloat = 3.0
    let img = page.thumbnail(of: CGSize(width: b.width * s, height: b.height * s), for: .mediaBox)
    guard let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { print("## page \(i+1): 画像化できず"); continue }
    let req = VNRecognizeTextRequest()
    req.recognitionLanguages = ["ja-JP", "en-US"]
    req.recognitionLevel = .accurate
    try? VNImageRequestHandler(cgImage: cg, options: [:]).perform([req])
    print("## page \(i+1)")
    for o in req.results ?? [] {
        if let t = o.topCandidates(1).first?.string { print("- " + t) }
    }
}
SWEOF
swift "$W/ocr.swift" "$W/m181.pdf" >> "$OUT" 2>&1
rm -rf "$W"
cat "$OUT"
