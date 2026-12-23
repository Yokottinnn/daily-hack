#!/usr/bin/env python3
"""記事 tokyo-redevelopment-structure-2027 の「延べ面積」横棒グラフ（SVG）。値は各公式・報道の表記（記事の表と同じ）。"""
R = [  # 名前, 延べ面積(㎡), 色(open/build/plan), 注
 ('麻布台ヒルズ（2023年）', 861700, 'open'),
 ('高輪ゲートウェイシティ（2026年）', 845000, 'open'),
 ('神宮外苑（令和19年度＝2037年度）※全棟の合計', 560800, 'build'),
 ('TOKYO TORCH Torch Tower（2028年）', 544000, 'build'),
 ('八重洲二丁目中地区（2029年）', 389290, 'build'),
 ('日本橋一丁目中地区（2026年竣工）', 385500, 'build'),
 ('新宿駅西口地区（2029年度）', 281700, 'build'),
 ('虎ノ門ヒルズ ステーションタワー（2023年）', 236640, 'open'),
 ('渋谷アッパー・ウエスト（Bunkamura含む）', 117000, 'build'),
]
C = {'open': '#1b9e77', 'build': '#e07b00', 'plan': '#7570b3'}
W, L, M = 640, 8, 860000
h = 34 + len(R) * 52
o = [f'<svg class="rd-chart" viewBox="0 0 {W} {h}" xmlns="http://www.w3.org/2000/svg" role="img" aria-labelledby="rdc-t" style="width:100%;height:auto;display:block"><title id="rdc-t">都心の再開発の延べ面積の比較</title>']
for i, (n, v, st) in enumerate(R):
    y = 14 + i * 52
    bw = (W - 2 * L - 150) * v / M
    o.append(f'<text x="{L}" y="{y+16}" font-size="19" font-weight="700" fill="currentColor">{n}</text>')
    o.append(f'<rect x="{L}" y="{y+24}" width="{bw:.0f}" height="18" rx="3" fill="{C[st]}"/>')
    o.append(f'<text x="{L+bw+8:.0f}" y="{y+39}" font-size="19" fill="currentColor">{v/10000:.1f}万㎡</text>')
o.append('</svg>')
print(''.join(o))
