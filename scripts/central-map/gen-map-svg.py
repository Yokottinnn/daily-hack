#!/usr/bin/env python3
"""都心の再開発マップの SVG（記事 tokyo-redevelopment-structure-2027 に直接埋め込む）。
陸の輪郭: src/data/central-basemap.json（国土地理院・淡色地図タイル z14）。
地点: 国土地理院の住所検索（msearch.gsi.go.jp）で引いた公式所在地の代表点。2026-12-23 取得。
使い方: python3 scripts/central-map/gen-map-svg.py > /tmp/map.svg
"""
import json, math, os
H = os.path.dirname(__file__)
B = json.load(open(os.path.join(H, '../../src/data/central-basemap.json')))
P = B['proj']
def xy(lon, lat):
    n = 2 ** P['z']
    tx = (lon + 180) / 360 * n
    ty = (1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * n
    return (tx - P['tx0']) * 256 * P['scale'], (ty - P['ty0']) * 256 * P['scale']
# 状態: open=開業済み, build=工事中・開業前, plan=計画・事業化前
C = {'open': '#1b9e77', 'build': '#e07b00', 'plan': '#7570b3'}
D = [  # no, 名前, lon, lat, 状態, ラベル位置(dx,dy,anchor)
 (1, '虎ノ門', 139.74733, 35.667068, 'open', (-20, 6, 'end')),
 (2, '麻布台', 139.740921, 35.661549, 'open', (-20, 16, 'end')),
 (3, '渋谷', 139.702316, 35.657951, 'build', (20, 8, 'start')),
 (4, '大手町 TORCH', 139.769455, 35.684868, 'build', (20, -6, 'start')),
 (5, '八重洲二丁目', 139.769089, 35.67934, 'build', (22, 4, 'start')),
 (6, '日本橋一丁目', 139.774231, 35.682968, 'build', (22, -4, 'start')),
 (7, '高輪', 139.739594, 35.635559, 'open', (20, 8, 'start')),
 (8, '神宮外苑', 139.716293, 35.677074, 'build', (-20, 6, 'end')),
 (9, '新宿西口', 139.699432, 35.68858, 'build', (20, 6, 'start')),
 (10, '築地', 139.768188, 35.6633, 'plan', (22, 10, 'start')),
 (11, '晴海', 139.773422, 35.651947, 'open', (22, 8, 'start')),
 (12, '内幸町', 139.758057, 35.671375, 'plan', (-20, 4, 'end')),
 (13, '浜松町', 139.756454, 35.655575, 'build', (-20, 8, 'end')),
 (14, '門前仲町', 139.792984, 35.672203, 'plan', (-20, 8, 'end')),
]
ST = [('東京', 139.767242, 35.681252), ('新宿', 139.700775, 35.691784), ('渋谷', 139.700882, 35.659092), ('品川', 139.737823, 35.629002), ('新橋', 139.757401, 35.666309), ('六本木', 139.729202, 35.660206)]
x0, y0 = xy(139.684, 35.700); x1, y1 = xy(139.806, 35.622)
w, h = x1 - x0, y1 - y0
o = []
o.append(f'<svg class="rd-map" viewBox="{x0:.0f} {y0:.0f} {w:.0f} {h:.0f}" xmlns="http://www.w3.org/2000/svg" role="img" aria-labelledby="rdm-t rdm-d" style="width:100%;height:auto;display:block;background:#cfe3ef;border-radius:8px">')
o.append('<title id="rdm-t">東京都心の再開発マップ</title><desc id="rdm-d">新宿・渋谷・虎ノ門・東京駅周辺・高輪・築地・晴海の再開発地区14か所を、開業済み・工事中・計画中の3色で示した地図</desc>')
o.append(f'<path d="{B["land"]}" fill="#f4f1ea" fill-rule="evenodd" stroke="#b9b3a3" stroke-width="1"/>')
for n, lon, lat in ST:
    x, y = xy(lon, lat)
    o.append(f'<rect x="{x-5:.0f}" y="{y-5:.0f}" width="10" height="10" fill="#555"/><text x="{x+9:.0f}" y="{y+4:.0f}" font-size="15" fill="#444" stroke="#f4f1ea" stroke-width="3" paint-order="stroke">{n}駅</text>')
for no, name, lon, lat, st, (dx, dy, an) in D:
    x, y = xy(lon, lat)
    o.append(f'<g><circle cx="{x:.0f}" cy="{y:.0f}" r="14" fill="{C[st]}" stroke="#fff" stroke-width="3"/><text x="{x:.0f}" y="{y+6:.0f}" font-size="17" font-weight="700" fill="#fff" text-anchor="middle">{no}</text>'
             f'<text x="{x+dx:.0f}" y="{y+dy:.0f}" font-size="19" font-weight="700" fill="#222" stroke="#f4f1ea" stroke-width="4" paint-order="stroke" text-anchor="{an}">{name}</text></g>')
lx, ly = x0 + 14, y1 - 92
o.append(f'<g font-size="16"><rect x="{lx-6:.0f}" y="{ly-8:.0f}" width="260" height="84" rx="6" fill="#fff" fill-opacity=".9"/>')
for i, (k, t) in enumerate([('open', '開業済み・入居済み'), ('build', '工事中・開業前'), ('plan', '計画中・事業化前')]):
    o.append(f'<circle cx="{lx+10:.0f}" cy="{ly+10+i*26:.0f}" r="8" fill="{C[k]}"/><text x="{lx+26:.0f}" y="{ly+16+i*26:.0f}" fill="#222">{t}</text>')
o.append('</g>')
o.append(f'<text x="{x1-8:.0f}" y="{y1-8:.0f}" font-size="12" fill="#555" text-anchor="end">陸の輪郭: 国土地理院（淡色地図） ／ 点は公式所在地の代表点</text>')
o.append('</svg>')
print(''.join(o))
