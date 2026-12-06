#!/usr/bin/env python3
# travel/index.html → 앱 안 탭에 띄우는 사본(mini-apps/travel/index.html)을 만든다.
#
# 앱 안의 미니앱 화면은 바깥 네트워크(Apps Script)에 닿을 수 없으므로,
# 사본은 이 기기 저장 모드로 두고 위에 「함께 쓰는 버전은 브라우저에서」 안내 줄을 넣는다.
#
# 사용:  python3 travel/make-miniapp.py
#        그다음  mini-app update <travel 미니앱 id> --file mini-apps/travel/index.html --seen <marker>
import pathlib
import re

HERE = pathlib.Path(__file__).resolve().parent
SRC = HERE / 'index.html'
OUT = HERE.parent / 'mini-apps' / 'travel' / 'index.html'
LIVE = 'https://eomzzam-hub.github.io/travel/'
BANNER = '<a class="sharelive" href="%s">함께 쓰는 버전(구글 시트 공유)은 브라우저에서 여세요 →</a>\n' % LIVE

page = SRC.read_text(encoding='utf-8')
if '<body>' not in page:
    raise SystemExit('index.html 에 <body> 가 없습니다')
page = page.replace('<body>', '<body data-inapp="1">\n' + BANNER, 1)

# 앱 안 화면은 바깥 네트워크에 닿을 수 없으므로 서버 주소는 반드시 비운다.
page = re.sub(r"var API_URL = '[^']*';", "var API_URL = '';", page, count=1)

OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text(page, encoding='utf-8')
print('wrote', OUT)
