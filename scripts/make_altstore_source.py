#!/usr/bin/env python3
"""生成 AltStore / SideStore source JSON。"""
import argparse, json
ap = argparse.ArgumentParser()
ap.add_argument("--repo", required=True)
ap.add_argument("--tag", required=True)
ap.add_argument("--ipa-name", required=True)
ap.add_argument("--size", required=True, type=int)
ap.add_argument("--app-version", default="")
ap.add_argument("--output", required=True)
a = ap.parse_args()
url = f"https://github.com/{a.repo}/releases/download/{a.tag}/{a.ipa_name}"
icon = f"https://raw.githubusercontent.com/{a.repo}/main/assets/images/logo/logo.png"
ver = (a.app_version or a.tag.replace("ios-v", "")).split("+")[0]
build = a.app_version.split("+")[1] if "+" in (a.app_version or "") else a.tag
src = {
    "name": "SmoothBili · 哔哩滑滑",
    "identifier": "com.smoothbili.flutter.source",
    "subtitle": "无广告 · 不追踪 · 非盈利",
    "description": ("基于 PiliNara（PiliPlus 增强分支, GPL-3.0）定制的第三方 B 站客户端。"
                    "IPA 为未签名构建，由 AltStore / SideStore 用你自己的 Apple ID 签名安装。"),
    "website": f"https://github.com/{a.repo}",
    "iconURL": icon,
    "tintColor": "#FB7299",
    "featuredApps": ["com.smoothbili.flutter"],
    "apps": [{
        "name": "哔哩滑滑",
        "bundleIdentifier": "com.smoothbili.flutter",
        "developerName": "SmoothBili 开源项目",
        "subtitle": "PiliNara 定制版 · 无广告 · 不追踪",
        "localizedDescription": ("完整保留 PiliPlus / PiliNara 功能：动态、直播、番剧、离线缓存、"
                                 "应用内小窗、双语字幕、合并弹幕、高能进度条、推荐过滤、多账号等。"
                                 "所有请求直连 B 站，不经过第三方服务器。"),
        "iconURL": icon,
        "tintColor": "#FB7299",
        "category": "entertainment",
        "versions": [{
            "version": ver,
            "buildVersion": build,
            "date": "",
            "localizedDescription": "未签名构建，需由 AltStore / SideStore 签名后安装。",
            "downloadURL": url,
            "size": a.size,
            "minOSVersion": "15.0",
        }],
    }],
    "news": [],
}
with open(a.output, "w", encoding="utf-8") as f:
    json.dump(src, f, ensure_ascii=False, indent=2); f.write("\n")
print("✓", a.output, "→", url)
