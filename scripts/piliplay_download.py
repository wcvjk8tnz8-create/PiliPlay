#!/usr/bin/env python3
"""PiliPlay 视频下载辅助脚本（桌面端批量用）。

边界，先说清楚：
  ✅ 使用**你自己的**登录 Cookie，调用 B 站公开播放接口
  ✅ 只下载该账号**实际有权观看**的清晰度（接口返回什么就下什么）
  ✅ 个人离线观看、备份自己投稿等合理用途
  ❌ 不伪造 / 不破解大会员身份，不篡改 vip 参数，不绕过鉴权或计费
  ❌ 不提供任何解锁会员专属画质的能力；会员内容请先自行开通

应用内本来就有下载（分P批量、断点、字幕弹幕一起存），这个脚本只是给
桌面端 / 命令行补一个批量入口，不替代应用内功能。

依赖：Python 3.8+、ffmpeg（合并分段时）、无第三方 Python 包。

用法：
  export PILIPLAY_SESSDATA='你的SESSDATA'
  python3 scripts/piliplay_download.py BV1xx411c7mD
  python3 scripts/piliplay_download.py https://www.bilibili.com/video/BV1xx411c7mD -q 64
  python3 scripts/piliplay_download.py BV1xx411c7mD --list-quality
  python3 scripts/piliplay_download.py BV1xx411c7mD -o ./out --cookie-file cookies.txt
"""
import argparse
import json
import os
import re
import subprocess
import sys
import urllib.parse
import urllib.request

UA = ("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
      "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36")
API_VIEW = "https://api.bilibili.com/x/web-interface/view"
API_PLAYURL = "https://api.bilibili.com/x/player/playurl"


def cookie_header(sessdata: str, extra: str = "") -> str:
    parts = []
    if sessdata:
        parts.append("SESSDATA=" + sessdata)
    if extra:
        parts.append(extra.strip("; "))
    return "; ".join(parts)


def get_json(url: str, cookie: str) -> dict:
    req = urllib.request.Request(url, headers={
        "User-Agent": UA,
        "Referer": "https://www.bilibili.com/",
        "Cookie": cookie,
        "Accept": "application/json",
    })
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read().decode("utf-8", "replace"))


def parse_bvid(text: str) -> str:
    m = re.search(r"(BV[0-9A-Za-z]{10})", text)
    if not m:
        raise SystemExit("没找到合法 BV 号：" + text)
    return m.group(1)


def fetch_pages(bvid: str, cookie: str):
    d = get_json(API_VIEW + "?" + urllib.parse.urlencode({"bvid": bvid}), cookie)
    if d.get("code") != 0:
        raise SystemExit("读取视频信息失败：%s %s" % (d.get("code"), d.get("message")))
    data = d["data"]
    title = re.sub(r'[\\/:*?"<>|]', "_", data["title"])
    pages = [
        {"cid": p["cid"], "page": p["page"], "part": p.get("part") or str(p["page"])}
        for p in data.get("pages", [])
    ] or [{"cid": data["cid"], "page": 1, "part": title}]
    return data["aid"], title, pages


def fetch_playurl(aid: int, cid: int, cookie: str, qn: int = 0) -> dict:
    # fnval=0 → durl（flv/mp4 单文件流），不请求 dash，避免额外复杂度。
    # qn=0 表示让接口按当前账号权限返回默认清晰度。
    params = {
        "avid": aid, "cid": cid, "qn": qn,
        "fnval": 0, "fnver": 0, "fourk": 0,
        "otype": "json", "platform": "html5",
    }
    d = get_json(API_PLAYURL + "?" + urllib.parse.urlencode(params), cookie)
    if d.get("code") != 0:
        raise SystemExit("取播放地址失败：%s %s" % (d.get("code"), d.get("message")))
    return d["data"]


def print_qualities(aid, cid, cookie):
    d = fetch_playurl(aid, cid, cookie)
    print("当前账号可用清晰度：")
    print("  接口实际返回 qn =", d.get("quality"),
          "| format =", d.get("format"))
    print("  提示：列表由服务端按你的账号权限返回，脚本不会伪造会员身份。")
    for q, desc in zip(d.get("accept_quality", []), d.get("accept_description", [])):
        print("    %-6s %s" % (q, desc))


def download(url: str, path: str, cookie: str):
    req = urllib.request.Request(url, headers={
        "User-Agent": UA,
        "Referer": "https://www.bilibili.com/",
        "Cookie": cookie,
    })
    with urllib.request.urlopen(req, timeout=120) as resp, open(path, "wb") as f:
        total = int(resp.headers.get("Content-Length") or 0)
        done = 0
        while True:
            chunk = resp.read(1024 * 256)
            if not chunk:
                break
            f.write(chunk)
            done += len(chunk)
            if total:
                sys.stdout.write("\r  %s  %.1f%%" % (
                    os.path.basename(path), done * 100.0 / total))
                sys.stdout.flush()
    print()


def merge(parts, out):
    listfile = out + ".ffconcat"
    with open(listfile, "w", encoding="utf-8") as f:
        f.write("ffconcat version 1.0\n")
        for p in parts:
            f.write("file '%s'\n" % os.path.abspath(p).replace("'", "'\\''"))
    subprocess.run(
        ["ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", listfile,
         "-c", "copy", out], check=True)
    os.remove(listfile)
    for p in parts:
        try:
            os.remove(p)
        except OSError:
            pass


def main():
    ap = argparse.ArgumentParser(description="PiliPlay 下载辅助（按账号权限取流）")
    ap.add_argument("video", help="BV 号或 B 站视频链接")
    ap.add_argument("-q", "--quality", type=int, default=0, help="qn，0=服务端默认")
    ap.add_argument("-o", "--output", default=".", help="输出目录")
    ap.add_argument("-p", "--page", type=int, default=0, help="指定分P，0=全部")
    ap.add_argument("--cookie-file", help="Netscape/简单 Cookie 文本，读 SESSDATA")
    ap.add_argument("--cookie", default="", help="额外 Cookie 片段")
    ap.add_argument("--list-quality", action="store_true", help="只列可用清晰度")
    ap.add_argument("--keep-parts", action="store_true", help="保留分段文件")
    args = ap.parse_args()

    sessdata = os.environ.get("PILIPLAY_SESSDATA", "")
    if args.cookie_file and os.path.isfile(args.cookie_file):
        m = re.search(r"SESSDATA\s*[=:]\s*([^;\s]+)",
                      open(args.cookie_file, encoding="utf-8", errors="replace").read())
        if m:
            sessdata = m.group(1)
    if not sessdata:
        print("提示：未设置 PILIPLAY_SESSDATA，将按游客权限取流（通常只有 360P）。",
              file=sys.stderr)
        print("      只在 Cookie 里填你自己的 SESSDATA，不要使用他人账号。",
              file=sys.stderr)
    cookie = cookie_header(sessdata, args.cookie)

    bvid = parse_bvid(args.video)
    aid, title, pages = fetch_pages(bvid, cookie)
    print("视频：%s (%s) · 共 %d 个分P" % (title, bvid, len(pages)))

    if args.list_quality:
        print_qualities(aid, pages[0]["cid"], cookie)
        return

    os.makedirs(args.output, exist_ok=True)
    targets = [p for p in pages if args.page == 0 or p["page"] == args.page]
    for p in targets:
        d = fetch_playurl(aid, p["cid"], cookie, args.quality)
        segs = d.get("durl") or []
        if not segs:
            print("  分P %s 无可用地址，跳过（多半是权限或地区限制）" % p["page"])
            continue
        base = os.path.join(args.output, "%s_P%s" % (title, p["page"]))
        print("分P %s · %s · qn=%s · %d 段" % (
            p["page"], p["part"], d.get("quality"), len(segs)))
        local = []
        for i, seg in enumerate(segs, 1):
            url = seg.get("url") or (seg.get("backup_url") or [None])[0]
            if not url:
                continue
            ext = ".flv" if "flv" in (d.get("format") or "").lower() else ".mp4"
            f = "%s_part%02d%s" % (base, i, ext)
            download(url, f, cookie)
            local.append(f)
        if not local:
            continue
        out = base + (".flv" if local[0].endswith(".flv") else ".mp4")
        if len(local) > 1 and not args.keep_parts:
            try:
                merge(local, out)
            except (subprocess.CalledProcessError, FileNotFoundError):
                print("  ffmpeg 不可用，保留分段文件")
                out = local[0]
        else:
            out = local[0]
        print("  →", out)


if __name__ == "__main__":
    main()
