# 百貨店の素材を読む（2026-12-07 01:16 JST・読むだけ・$0）

## 1. 日本百貨店協会のトップ（リンクのうち 会員・店舗・統計・百貨店 に関わるもの）
```
  HTTP 200 21380 bytes  https://www.depart.or.jp/
```

## 2. 会員・店舗の一覧ページを探す（候補の URL を順に当てる）
```
  HTTP 200 38869 bytes  https://www.depart.or.jp/member/
  HTTP 404 0 bytes  https://www.depart.or.jp/members
  HTTP 404 0 bytes  https://www.depart.or.jp/store
  HTTP 404 0 bytes  https://www.depart.or.jp/store_list
  HTTP 404 0 bytes  https://www.depart.or.jp/about
  HTTP 404 0 bytes  https://www.depart.or.jp/common_statistics
```

## 3. 経済産業省 商業動態統計の用語（百貨店の定義）
```
  HTTP 200 43572 bytes  https://www.meti.go.jp/statistics/tyo/syoudou/gaiyo.html
��動態統計調査を四半期調査から毎月調査に改正。 ○昭和35年(1960年)3月 　百貨店法が施行（昭和31年[1956年]）されたことに伴い、百貨店販売統計の集計を日本標準産業分類により、百貨店法該当分と非該当分に分割して集計。 ○�
�ートル以上のセルフ店）の調査を開始し、「大型小売店販売統計」として百貨店販売統計とは別途、集計し公表。 ○昭和53年(1978年)7月 　調査結果の早期公表、精度向上をめざし、以下の大幅改善を実施。 百貨店販売統計調査を�
�業動態統計調査と統合。 大型小売店（百貨店、セルフ店、非セルフ店）の商品別（10品目）販売額の公表を開始。 一般商店の商品別販売額調査を廃止。 大規模卸売店の商品別販売額を公表。 卸
いた業種別販売額の推計に変更。 丙調査票（大型小売店用）を丙調査票（百貨店・スーパー用）とし、調査項目の期末商品手持額について商品販売額と同様（食堂・喫茶を除く）の品目に細分化。 丁調査票（コンビニエンススト�
ホームセンター）の期末商品手持額を廃止。 ○令和6年(2024年)1月 丙調査（百貨店およびスーパー）の東京特別区及び政令指定都市別の集計を廃止。 調査の根拠法令 　統計法 調査の対象 【地域】全国 【単位】 　事業所（コンビ�
e_2026_youryou.pdf">記入要領 (PDF/1,995KB) 　従業者50人以上の小売事業所のうち、百貨店（注1）及びスーパー（注2）に該当する事業所に対して使用。 丁1調査票 (PDF/557KB)　 <a href="gaiyo/pdf/chosahyo_te1_2026_youryou.pdf">記入要領 (PDF/1,471KB) 　コン�
  HTTP 403 5045 bytes  https://www.meti.go.jp/statistics/tyo/syoudou/result-2/pdf/h2spec_keizai.pdf
```

## 4. 日本地図の GeoJSON の候補とライセンス
```
  HTTP 200 13050092 bytes  https://raw.githubusercontent.com/dataofjapan/land/master/japan.geojson
{
    "type": "FeatureCollection",
    "features": [
        {
            "type": "Feature",
            "properties": {
                "nam": "Kyoto Fu",
                "nam_ja": "京都府",
    
  HTTP 200 4670 bytes  https://raw.githubusercontent.com/dataofjapan/land/master/README.md
地球地図日本( http://www.gsi.go.jp/kankyochiri/gm_jpn.html )に掲載されているShapefileを変換し、ジオメトリー以外のデータとして、都道府県名（日本語と英語表記）とID(prefectures.csvで使用しているもの)を付加したファイルで、都道府県ごとに境がある日本地図。前者がGeoJSON、後者がTopoJSONで内容自体は一緒でファイル形式のみ異なります。ファイルサイズはjapan.topojsonの方が圧倒的に軽いので環境が許せばそちらを優先的に利用ください。使用ライセンスは配布元に準じ、非営利目的の場合は「出典元(地球地図日本)の明記」を、営利目的の場合は「出典元(地球地図日本)の明記」と「著作権者(地球地図日本)への利用報告」をお願いいたします。
地球地図日本( http://www.gsi.go.jp/kankyochiri/gm_jpn.html )に掲載されているShapefileを変換し、ジオメトリー以外のデータとして、市区町村名（日本語と英語表記）とエリア分別（都区部、多摩、島嶼部。日本語と英語表記）ID(全国地方公共団体コード)を付加したファイルで、市区町村ごとに境がある東京地図。英語表記はGazetteer of Japan 2007に準じています( http://www.gsi.go.jp/ENGLISH/pape_e300284.html )。前者がGeoJSON、後者がTopoJSONで内容自体は一緒でファイル形式のみ異なります。ファイルサイズはtokyo.topojsonの方が圧倒的に軽いので環境が許せばそちらを優先的に利用ください。使用ライセンスは配布元に準じ、非営利目的の場合は「出典元(地球地図日本)の明記」を、営利目的の場合は「出典元(地球地図日本)の明記」と「著作権者(地球地図日本)への利用報告」をお願いいたします。
地球地図日本( http://www.gsi.go.jp/kankyochiri/gm_jpn.html )に掲載されているShapefileを変換し、ジオメトリー以外のデータとして、市区町村名（日本語と英語表記）とID(全国地方公共団体コード)を付加したファイルで、市区町村ごとに境がある福島県の地図。英語表記はGazetteer of Japan 2007に準じています( http://www.gsi.go.jp/ENGLISH/pape_e300284.html )。前者がGeoJSON、後者がTopoJSONで内容自体は一緒でファイル形式のみ異なります。ファイルサイズはfukushima.topojsonの方が圧倒的に軽いので環境が許せばそちらを優先的に利用ください。使用ライセンスは配布元に準じ、非営利目的の場合は「出典元(地球地図日本)の明記」を、営利目的の場合は「出典元(地球地図日本)の明記」と「著作権者(地球地図日本)への利用報告」をお願いいたします。
使用ライセンスは配布元に準じ、Public Domainとします。
  HTTP 404 14 bytes  https://raw.githubusercontent.com/dataofjapan/land/master/LICENSE
404: Not Found```

## 5. 住所から位置を出す口（国土地理院の住所検索・鍵なし）の動作確認（1 件）
```
[{"geometry":{"coordinates":[139.704651,35.691074],"type":"Point"},"type":"Feature","properties":{"addressCode":"","title":"東京都新宿区新宿三丁目１４番１号"}}]
```
japan.geojson を dept-map/ に置いた（13050092 bytes）
