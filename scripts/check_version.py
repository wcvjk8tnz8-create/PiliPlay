#!/usr/bin/env python3
"""CI 守门：VERSION / version.json / version_info.dart / pubspec.yaml 必须一致。

0.2.1-beta 之前「VERSION 是 0.1.2.7-beta、关于页却显示 0.1.0」的根因是
显示取自 BuildConfig.versionName（CI 从 pubspec 注入），而小改动只递增
第四段与 build number，pubspec 的三段长期没跟着变。现在版本只有三段，
这个脚本在任何构建之前强制四者一致，不一致直接 fail，不再靠人肉同步。

  python3 scripts/check_version.py
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
errors = []


def check(cond, msg):
    if not cond:
        errors.append(msg)


v = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
check(
    re.fullmatch(r"\d+\.\d+\.\d+-beta", v) is not None,
    f"VERSION 必须是三段 + -beta（当前 {v!r}）；四段版本已废弃",
)
three = v.split("-")[0]

meta = json.loads((ROOT / "version.json").read_text(encoding="utf-8"))
check(meta.get("version") == v, f"version.json version {meta.get('version')!r} != VERSION {v!r}")
check(meta.get("channel") == "beta", "version.json channel 必须是 beta")
check(
    [meta.get("major"), meta.get("minor"), meta.get("patch")]
    == [int(x) for x in three.split(".")],
    "version.json major/minor/patch 与 VERSION 三段不一致",
)
check("small" not in meta, "version.json 不应再有 small（第四段已取消）")
build = meta.get("build")
check(isinstance(build, int) and build > 0, "version.json build 必须是正整数")
platform = meta.get("platform", "")
check(
    platform == f"{three}+{build}",
    f"version.json platform {platform!r} 应为 {three}+{build}",
)

pub = (ROOT / "pubspec.yaml").read_text(encoding="utf-8")
m = re.search(r"^version:\s*(\S+)\s*$", pub, flags=re.M)
check(m is not None, "pubspec.yaml 找不到 version 行")
if m:
    check(
        m.group(1) == f"{three}+{build}",
        f"pubspec.yaml version {m.group(1)!r} 应为 {three}+{build}"
        "（versionName 必须等于 VERSION 三段，否则关于页会显示旧版本）",
    )

info = (ROOT / "lib/version_info.dart").read_text(encoding="utf-8")
for key, expected in [
    ("version", v),
    ("channel", "beta"),
    ("three", three),
]:
    check(
        re.search(rf"static const String {key} = '{re.escape(expected)}';", info)
        is not None,
        f"lib/version_info.dart 的 {key} 应为 {expected!r}",
    )
check(
    re.search(rf"static const int build = {build};", info) is not None,
    f"lib/version_info.dart 的 build 应为 {build}",
)

about = (ROOT / "lib/pages/about/view.dart").read_text(encoding="utf-8")
check(
    "VersionInfo.version" in about,
    "关于页必须用 VersionInfo.version 显示，不能再用 BuildConfig.versionName",
)

if errors:
    print("✗ 版本一致性校验失败：", file=sys.stderr)
    for e in errors:
        print("  - " + e, file=sys.stderr)
    sys.exit(1)

print(f"✓ 版本一致：{v}  (pubspec {three}+{build}, tag ios-v{v} / android-v{v})")
print("  VERSION / version.json / lib/version_info.dart / pubspec.yaml / 关于页 全部对齐")
