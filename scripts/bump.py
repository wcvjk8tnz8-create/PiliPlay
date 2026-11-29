#!/usr/bin/env python3
"""PiliPlay 版本迭代（本地用，无需令牌）。

  python3 scripts/bump.py small    # 0.2.1-beta → 0.2.2-beta
  python3 scripts/bump.py major    # 0.2.2-beta → 0.3.0-beta
  python3 scripts/bump.py huge     # 0.3.0-beta → 1.0.0-beta
  python3 scripts/bump.py status

规则（0.2.1-beta 起，全部只有三段，第四段已取消）：
  · 小改  第三段 +1
  · 大改  第二段 +1，第三段清零
  · 超大改 第一段 +1，其余清零 → 1.0.0
所有版本一律 -beta。

VERSION 是唯一真源。本脚本同步派生：
  version.json / lib/version_info.dart / pubspec.yaml /
  README.md 头部 / VERSIONING.md 当前行。
build 号单调递增（覆盖安装不能被判降级）；CI 里 build.ps1 会用
git rev-list --count 再覆盖一次，仓库里的静态值只作真源记录。
"""
import datetime
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
CHANNEL = "beta"


def parse(v):
    s = v.strip().split("-")[0]
    parts = s.split(".")
    if len(parts) != 3:
        raise SystemExit(
            f"版本 {v!r} 不是三段；0.2.1-beta 起取消第四段，"
            "请先把 VERSION 手动归一为 X.Y.Z-beta"
        )
    return [int(x) for x in parts]


def fmt(p):
    return ".".join(str(x) for x in p)


def bump(v, level):
    a, b, c = parse(v)
    if level == "small":
        out = [a, b, c + 1]
    elif level == "major":
        out = [a, b + 1, 0]
    elif level == "huge":
        out = [a + 1, 0, 0]
    else:
        raise SystemExit("level: small / major / huge / status")
    return fmt(out) + "-" + CHANNEL


def current_build():
    f = ROOT / "version.json"
    if f.is_file():
        try:
            b = json.loads(f.read_text(encoding="utf-8")).get("build")
            if isinstance(b, int):
                return b
        except Exception:
            pass
    m = re.search(r"^version:\s*\S+\+(\d+)\s*$",
                  (ROOT / "pubspec.yaml").read_text(encoding="utf-8"), flags=re.M)
    return int(m.group(1)) if m else 1


def replace(path, pattern, repl, count=1):
    p = ROOT / path
    if not p.is_file():
        print(f"  · 跳过 {path}（不存在）")
        return
    t = p.read_text(encoding="utf-8")
    out, n = re.subn(pattern, repl, t, count=count, flags=re.M)
    if n:
        p.write_text(out, encoding="utf-8")
        print(f"  ✓ {path}")


def version_info_dart(v, three, build):
    return f"""/// 由 `scripts/bump.py` 从 VERSION 生成，请勿手改。
///
/// 0.2.1-beta 起版本只有**三段**，不再有第四段；应用内显示必须以这里
/// 为准，而不是 BuildConfig.versionName（它由 CI 从 pubspec 注入，
/// Android 还会追加 commit hash，曾导致「VERSION 是 0.2.1 但显示 0.2.0」）。
abstract final class VersionInfo {{
  static const String version = '{v}';
  static const String channel = 'beta';
  static const String three = '{three}';
  static const int build = {build};
}}
"""


def main():
    level = sys.argv[1] if len(sys.argv) > 1 else "status"
    vf = ROOT / "VERSION"
    cur = vf.read_text(encoding="utf-8").strip() if vf.is_file() else "0.2.0-beta"
    if level == "status":
        print("当前版本:", cur)
        for k in ("small", "major", "huge"):
            print(f"  {k:5s} → {bump(cur, k)}")
        print("下次 tag: ios-v%s / android-v%s" % (cur, cur))
        return

    new = bump(cur, level)
    three = new.split("-")[0]
    a, b, c = parse(new)
    build = current_build() + 1
    plat = f"{three}+{build}"
    print(f"{cur} → {new}  (platform {plat}, build {build})")

    vf.write_text(new + "\n", encoding="utf-8")
    print("  ✓ VERSION")

    (ROOT / "version.json").write_text(
        json.dumps({
            "version": new,
            "channel": CHANNEL,
            "major": a, "minor": b, "patch": c,
            "build": build,
            "platform": plat,
            "iosTag": "ios-v" + new,
            "androidTag": "android-v" + new,
            "updated": datetime.date.today().isoformat(),
        }, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print("  ✓ version.json")

    ip = ROOT / "lib/version_info.dart"
    ip.parent.mkdir(parents=True, exist_ok=True)
    ip.write_text(version_info_dart(new, three, build), encoding="utf-8")
    print("  ✓ lib/version_info.dart")

    replace("pubspec.yaml", r"^version:\s*.*$", "version: " + plat)
    replace("package.json", r'("version"\s*:\s*")[^"]+(")',
            lambda m: m.group(1) + plat + m.group(2))

    # README 头部三行：标题 / 规则 / 旧回退说明
    replace("README.md", r"^# PiliPlay · .*$", "# PiliPlay · " + new)
    nxt_small, nxt_major, nxt_huge = (bump(new, k) for k in ("small", "major", "huge"))
    replace(
        "README.md",
        r"^> 小改 .*$",
        f"> 小改 `{nxt_small}` / 大改 `{nxt_major}` / 超大改 `{nxt_huge}`。",
    )
    replace(
        "README.md",
        r"^> 本版\*\*完全回退到 0\.1\.0 发布点\*\*再做修改，0\.2\.x 系列全部弃用。$",
        "> 版本只有三段（第四段已取消），关于页显示与 `VERSION` 同源，"
        "由 `scripts/check_version.py` 在 CI 强制校验。",
    )

    replace(
        "VERSIONING.md",
        r"^当前：\*\*.*$",
        f"当前：**{new}**（版本规则改为三段 + 修显示脱节）；",
    )

    print("\n下次 CI tag: ios-v%s / android-v%s" % (new, new))
    print("校验: python3 scripts/check_version.py")
    print("提交建议: git add -A && git commit -m 'chore(version): %s'" % new)


if __name__ == "__main__":
    main()
