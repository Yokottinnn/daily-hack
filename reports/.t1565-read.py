import sys,re,urllib.request,html
u=sys.argv[1]
req=urllib.request.Request(u,headers={"User-Agent":"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15","Accept-Language":"ja"})
try:
    r=urllib.request.urlopen(req,timeout=25)
    b=r.read(400000).decode("utf-8","ignore")
    t=re.search(r"(?is)<title[^>]*>(.*?)</title>",b)
    print("status:",r.status); print("final:",r.geturl())
    print("title:",re.sub(r"\s+"," ",html.unescape(t.group(1))).strip()[:150] if t else "(なし)")
except Exception as e:
    print("取得できず:",type(e).__name__,str(e)[:150])
