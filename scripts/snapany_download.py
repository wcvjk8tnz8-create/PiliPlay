#!/usr/bin/env python3
"""PiliPlay · 下载到本机（SnapAny 桥接脚本）

「下载」在这里的意思是：**把视频变成你设备/电脑上的一个 MP4 文件**，
不是应用内离线缓存。走 SnapAny 的官方 REST API 解析出直链后直接落盘。

  ① 去 https://platform.snapany.com 创建 API Key（新用户有 50 次免费额度）
  ② export SNAPANY_API_KEY='sk_snapany_xxx'
  ③ python3 scripts/snapany_download.py BV1xx411c7mD -o ~/Downloads

也可以只用网页版，不填 Key：
  python3 scripts/snapany_download.py BV1xx411c7mD --web
  → 复制链接并打印 https://snapany.com/zh/bilibili ，粘贴即可保存

边界（与 App 内一致）：
  ✅ 只解析你提供的公开链接，Key 只从本机环境变量读取
  ✅ 清晰度以 SnapAny 按该链接实际返回的为准
  ❌ 不伪造登录态、不篡改参数、不绕过会员鉴权或计费
  ❌ 不提供解锁大会员专属画质的能力

依赖：Python 3.8+，无第三方包。
"""
import argparse
import json
import os
import re
import sys
import urllib.request
import urllib.error

WEB = "https://snapany.com/zh/bilibili"
API = "https://api.snapany.com/openapi/v1/extract/post"
UA = ("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
      "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36")
REFERER = "https://www.bilibili.com/"


def parse_target(text):
    m = re.search(r"(BV[0-9A-Za-z]{10})", text)
    if m:
        return "https://www.bilibili.com/video/" + m.group(1)
    if text.startswith("http"):
        return text
    raise SystemExit("无法识别目标，请给 BV 号或完整 B 站链接")


def extract(link, key):
    if not key:
        raise SystemExit(
            "缺少 SNAPANY_API_KEY。\n"
            "  · 去 https://platform.snapany.com 创建 Key（50 次免费额度）\n"
            "  · export SNAPANY_API_KEY='sk_snapany_xxx'\n"
            "  · 或者加 --web 只用网页版自己粘贴"
        )
    body = json.dumps({"url": link}).encode()
    req = urllib.request.Request(API, data=body, headers={
        "Authorization": "Bearer " + key,
        "Content-Type": "application/json",
        "User-Agent": UA,
    }, method="POST")
    with urllib.request.urlopen(req, timeout=30) as resp:
        if resp.status != 200:
            raise SystemExit("SnapAny 返回 HTTP %s，检查 Key 与额度" % resp.status)
        data = json.loads(resp.read().decode("utf-8", "replace"))
    medias = data.get("medias") or []
    videos = [m for m in medias if m.get("media_type") == "video" and m.get("resource_url")]
    return data.get("title") or "PiliPlay", (videos or medias)


def safe_name(name):
    cleaned = re.sub(r'[/\\:*?"<>|]', "_", name).strip()
    return (cleaned[:80] or "piliplay") + ".mp4"


def save(url, out_dir, name):
    os.makedirs(out_dir, exist_ok=True)
    dest = os.path.join(out_dir, safe_name(name))
    req = urllib.request.Request(url, headers={
        "User-Agent": UA,
        "Referer": REFERER,
    })
    with urllib.request.urlopen(req, timeout=120) as resp, open(dest, "wb") as f:
        total = 0
        while True:
            chunk = resp.read(1024 * 256)
            if not chunk:
                break
            f.write(chunk)
            total += len(chunk)
            print("\r  已写入 %.1f MB" % (total / 1024 / 1024), end="", flush=True)
    print()
    return dest, total


def main():
    ap = argparse.ArgumentParser(description="PiliPlay 下载到本机（SnapAny）")
    ap.add_argument("target", help="BV 号或 B 站链接")
    ap.add_argument("-o", "--out", default=os.path.expanduser("~/Downloads/PiliPlay"),
                    help="本机输出目录（默认 ~/Downloads/PiliPlay）")
    ap.add_argument("--web", action="store_true", help="只用网页版，打印链接与复制提示")
    ap.add_argument("--list", action="store_true", help="只列出解析到的清晰度，不下载")
    args = ap.parse_args()

    link = parse_target(args.target)
    print("目标:", link)

    if args.web:
        print("网页版:", WEB)
        print("请把上面的「目标」链接复制后粘贴到 SnapAny 输入框，选清晰度保存到设备。")
        return

    key = os.environ.get("SNAPANY_API_KEY", "").strip()
    title, medias = extract(link, key)
    if not medias:
        raise SystemExit("SnapAny 没有解析出可用媒体")

    print("标题:", title)
    for i, m in enumerate(medias):
        print("  [%d] %s %s" % (i, m.get("media_type", "?"), m.get("quality") or ""))
    if args.list:
        return

    chosen = medias[0]
    print("下载:", chosen.get("quality") or chosen.get("media_type"))
    try:
        dest, size = save(chosen["resource_url"], args.out, title)
        print("✓ 已保存到本机: %s (%.2f MB)" % (dest, size / 1024 / 1024))
    except (urllib.error.URLError, OSError) as e:
        print("直链下载失败：%s" % e, file=sys.stderr)
        print("可改用网页版：python3 scripts/snapany_download.py %s --web" % args.target)
        sys.exit(1)


if __name__ == "__main__":
    main()
