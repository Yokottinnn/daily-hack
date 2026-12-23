#!/usr/bin/env python3
"""東京都心の再開発マップ用の陸の輪郭（2026-12-23）。
国土地理院の淡色地図タイル（z14）から水域を抜き、陸の輪郭を SVG path にする。
gen-basemap-wide.py（湾岸）と同じ作りで、範囲だけ都心全体（西139.66〜東139.82・南35.60〜北35.72）。
座標は「タイル画素 / 2」の viewBox 単位。経緯度→座標は src/data/central-basemap.json の proj を使う。
出力: src/data/central-basemap.json   要: Pillow, numpy, scipy, scikit-image
"""
import json, math, os, urllib.request
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from skimage import measure
HERE = os.path.dirname(__file__)
Z = 14
W, E, S, N = 139.655, 139.825, 35.595, 35.725
def tile(lon, lat):
    n = 2 ** Z
    x = (lon + 180) / 360 * n
    y = (1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * n
    return x, y
x0, y0 = tile(W, N); x1, y1 = tile(E, S)
X = range(int(x0), int(x1) + 1); Y = range(int(y0), int(y1) + 1)
CACHE = '/tmp/central-tiles-z14'
os.makedirs(CACHE, exist_ok=True)
def get(x, y):
    p = f'{CACHE}/{x}_{y}.png'
    if not os.path.exists(p):
        urllib.request.urlretrieve(f'https://cyberjapandata.gsi.go.jp/xyz/pale/{Z}/{x}/{y}.png', p)
    return p
im = Image.new('RGB', (len(X) * 256, len(Y) * 256))
for i, x in enumerate(X):
    for j, y in enumerate(Y):
        im.paste(Image.open(get(x, y)).convert('RGB'), (i * 256, j * 256))
a = np.array(im).astype(int)
water = (abs(a[..., 0] - 190) < 14) & (abs(a[..., 1] - 210) < 14) & (a[..., 2] > 240)
water = ndi.binary_opening(ndi.binary_closing(water, iterations=2), iterations=2)
land = ndi.binary_opening(~water, iterations=2)
lab, n = ndi.label(land)
SC = 0.5   # 画素→viewBox
shapes = []
for k in range(1, n + 1):
    m = lab == k
    if m.sum() < 400: continue
    m = np.pad(m, 1)
    for c in measure.find_contours(m.astype(float), 0.5):
        c = measure.approximate_polygon(c, tolerance=1.2)
        if len(c) < 4: continue
        pts = [((cx - 1) * SC, (cy - 1) * SC) for cy, cx in c]
        area = 0.5 * sum(pts[i][0] * pts[i - 1][1] - pts[i - 1][0] * pts[i][1] for i in range(len(pts)))
        if abs(area) < 120: continue
        shapes.append('M' + 'L'.join(f'{px:.0f},{py:.0f}' for px, py in pts) + 'Z')
out = {'source': '国土地理院（地理院タイル・淡色地図 z14）',
       'proj': {'z': Z, 'tx0': X[0], 'ty0': Y[0], 'scale': SC},
       'size': {'w': len(X) * 256 * SC, 'h': len(Y) * 256 * SC},
       'land': ' '.join(shapes), 'fillRule': 'evenodd'}
json.dump(out, open(os.path.join(HERE, '../../src/data/central-basemap.json'), 'w'), ensure_ascii=False)
print(len(shapes), out['size'], X, Y)
