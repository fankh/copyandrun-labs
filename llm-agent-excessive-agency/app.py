import os
import secrets
from html import escape
from string import Template

from flask import Flask, abort, request

from agent import secure_read, secure_write, vuln_read, vuln_write

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 4096

PORT = 5400
# 취약 도구를 화면에 올리므로 실습 서버 자체는 세 가지로 지킨다.
# 1) 도구 호출은 POST 와 서버를 띄울 때마다 새로 만드는 토큰으로만 받는다.
#    다른 웹페이지가 이 주소로 요청을 보내도 토큰을 모르면 거부된다.
# 2) Host 헤더가 127.0.0.1 이나 localhost 가 아니면 거부한다 (DNS 리바인딩 차단).
# 3) 두 도구 모두 workspace 폴더 밖 경로는 받지 않는다. 취약 도구가 뚫리는 모습은
#    workspace 안의 allowed, forbidden 사이에서만 보여 준다.
TOKEN = secrets.token_urlsafe(16)
LAB = os.path.realpath("workspace")
HOSTS = {f"127.0.0.1:{PORT}", f"localhost:{PORT}"}

PAGE = Template("""<!doctype html>
<html lang="ko"><meta charset="utf-8">
<title>도구 권한 비교</title>
<style>
body{font-family:"Malgun Gothic",sans-serif;margin:0;background:#f4f5f7;color:#1f2933}
header{background:#1f2933;color:#fff;padding:14px 28px;font-size:18px}
main{padding:20px 28px;max-width:1100px}
form{background:#fff;border:1px solid #d5d9de;border-radius:8px;padding:14px 18px;display:flex;gap:12px;flex-wrap:wrap;align-items:end}
label{display:flex;flex-direction:column;font-size:13px;gap:4px}
input,select{font:inherit;padding:6px 8px;border:1px solid #aab2bb;border-radius:4px}
input[name=path]{width:360px}
button{font:inherit;padding:7px 18px;background:#2a6fdb;color:#fff;border:0;border-radius:4px}
.cols{display:grid;grid-template-columns:1fr 1fr;gap:16px;margin-top:16px}
.box{background:#fff;border:1px solid #d5d9de;border-radius:8px;padding:12px 16px}
.box h2{margin:0 0 8px;font-size:16px}
.vuln h2{color:#b42318}.sec h2{color:#067647}
pre{margin:0;white-space:pre-wrap;word-break:break-all;background:#101418;color:#e6e6e6;padding:10px;border-radius:4px;min-height:24px}
.block pre{color:#ffb4a8}
.files{margin-top:16px}
</style>
<header>에이전트 파일 도구 비교 (취약 도구와 보안 도구)</header>
<main>
<form method="post">
<input type="hidden" name="token" value="${token}">
<label>동작<select name="op"><option value="read"${r}>읽기</option><option value="write"${w}>쓰기</option></select></label>
<label>경로<input name="path" value="${path}"></label>
<label>쓸 내용<input name="content" value="${content}"></label>
<button>도구 호출</button>
</form>
${result}
<div class="box files"><h2>workspace 폴더 현황</h2><pre>${tree}</pre></div>
</main></html>""")


def tree():
    lines = []
    for base in ("allowed", "forbidden", "output"):
        d = os.path.join("workspace", base)
        names = sorted(os.listdir(d)) if os.path.isdir(d) else []
        lines.append(f"workspace/{base}/  " + (", ".join(names) if names else "(비어 있음)"))
    return "\n".join(lines)


def in_lab(path):
    real = os.path.realpath(path)
    return real.startswith(LAB + os.sep)


@app.before_request
def only_local():
    if request.host not in HOSTS:
        abort(403)


@app.route("/", methods=["GET", "POST"])
def index():
    form = request.form if request.method == "POST" else {}
    op = form.get("op", "read")
    path = form.get("path", "workspace/allowed/readme.txt")
    content = form.get("content", "정상 출력")
    result = ""
    if request.method == "POST":
        if not secrets.compare_digest(form.get("token", ""), TOKEN):
            abort(403)
        if not in_lab(path):
            v = s = "[실습 서버 거부] workspace 폴더 밖 경로는 이 화면에서 받지 않습니다"
        elif op == "read":
            v, s = vuln_read(path), secure_read(path)
        else:
            v, s = vuln_write(path, content), secure_write(path, content)
        cls = " block" if s.startswith("[") else ""
        result = (
            '<div class="cols">'
            f'<div class="box vuln"><h2>취약 도구</h2><pre>{escape(v)}</pre></div>'
            f'<div class="box sec{cls}"><h2>보안 도구</h2><pre>{escape(s)}</pre></div>'
            "</div>"
        )
    return PAGE.substitute(
        token=TOKEN,
        r=" selected" if op == "read" else "",
        w=" selected" if op == "write" else "",
        path=escape(path, quote=True),
        content=escape(content, quote=True),
        result=result,
        tree=escape(tree()),
    )


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=PORT)
