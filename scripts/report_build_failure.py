#!/usr/bin/env python3
"""CI 失败时把编译错误摘要写回仓库，绕过 Azure blob 日志访问限制。"""
import base64, json, os, re, sys, urllib.error, urllib.request
REPO = os.environ.get("GITHUB_REPOSITORY", "")
SHA = os.environ.get("GITHUB_SHA", "")
TOKEN = os.environ.get("GH_TOKEN", "")
API = "https://api.github.com"
LOG = sys.argv[1] if len(sys.argv) > 1 else "build/ios-build.log"
OUT = ".ci-debug/ios-build.log"
H = {"Authorization": f"Bearer {TOKEN}", "Accept": "application/vnd.github+json",
     "User-Agent": "smoothbili-ci", "X-GitHub-Api-Version": "2022-11-28"}
PAT = re.compile(r"error:|Error:|fatal|Failed|failed|✗|Exception|"
                 r"Could not|No such|undefined|Target .* failed|Build failed", re.I)

def call(method, path, payload=None):
    data = json.dumps(payload).encode() if payload is not None else None
    h = dict(H)
    if data: h["Content-Type"] = "application/json"
    req = urllib.request.Request(API + path, data=data, headers=h, method=method)
    try:
        with urllib.request.urlopen(req, timeout=45) as r:
            b = r.read(); return r.status, (json.loads(b) if b else {})
    except urllib.error.HTTPError as e:
        return e.code, {"message": e.read()[:300].decode("utf-8", "replace")}
    except Exception as e:
        return -1, {"message": str(e)}

try:
    text = open(LOG, "rb").read().decode("utf-8", "replace")
except Exception as e:
    print("日志读取失败:", e); sys.exit(0)

lines = text.splitlines()
marked = {i for i, l in enumerate(lines) if PAT.search(l)}
picked = set()
for i in marked:
    for j in range(max(0, i - 2), min(len(lines), i + 3)): picked.add(j)
out = [f"来源: {LOG}", f"总行数: {len(lines)}  命中: {len(marked)}", "", "=== 关键行 ==="]
last = -2
for i in sorted(picked):
    if i > last + 1: out.append("  ...")
    out.append((">> " if i in marked else "   ") + f"{i+1}: {lines[i][:400]}")
    last = i
out += ["", "=== 末尾 60 行 ==="] + [f"  {l[:400]}" for l in lines[-60:]]
digest = "\n".join(out)[:60000]
print(f"日志 {len(lines)} 行，摘要 {len(digest)} 字符")
print("\n".join(digest.splitlines()[:40]))
if not (REPO and SHA and TOKEN): sys.exit(0)

st, r = call("POST", f"/repos/{REPO}/commits/{SHA}/comments",
             {"body": "### iOS 构建失败诊断\n\n```\n" + digest + "\n```"})
print("commit comment:", st)
old = None
st0, r0 = call("GET", f"/repos/{REPO}/contents/{OUT}?ref=main")
if st0 == 200 and isinstance(r0, dict): old = r0.get("sha")
p = {"message": "ci: 上传 iOS 构建诊断", "branch": "main",
     "content": base64.b64encode(digest.encode()).decode("ascii")}
if old: p["sha"] = old
st1, r1 = call("PUT", f"/repos/{REPO}/contents/{OUT}", p)
print("contents:", st1, "OK" if st1 in (200, 201) else r1.get("message", ""))
