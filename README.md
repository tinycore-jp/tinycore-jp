# Tiny Core Linux Japanese Edition

[日本語](#日本語) | [English](#english)

---

## 日本語

**Tiny Core Linux Japanese Edition** は、軽量 Linux「[Tiny Core Linux](http://tinycorelinux.net/)」をそのまま日本語で使えるようにした ISO と拡張（.tcz）です。

> **非公式プロジェクトです。** Tiny Core Linux 本家（Team Tiny Core）とは関係がありません。不具合の報告は本家ではなく、このリポジトリの Issues へお願いします。

公式サイト: https://tinycore-jp.github.io/

### 特長（0.1-alpha）
- 本家 TinyCore 17.1（x86）がベース。本家の `vmlinuz`・`core.gz` はそのままで、拡張を足しただけ
- 日本語表示（ja_JP.UTF-8）、日本語フォント M PLUS 1p
- 日本語入力：uim-SKK（`Shift+Space` または `Ctrl+J`）
- 日本語106キーボード、日本時間（JST）、Unicode 端末 urxvt
- 本家のユーザーも `tce-load` で使える単体の拡張 `tcjp-*.tcz`

ダウンロードは [Releases](https://github.com/tinycore-jp/tinycore-jp/releases) から。

### 自分でビルドする
Windows の Git Bash（Linux でも可）と QEMU があれば作れます。

```
bash build.sh
```

`out/TinyCore-17.1-ja.iso` と `out/tcz/` ができます（初回はダウンロードあり、2回目以降は約3分）。
Windows に無い道具（mksquashfs・localedef・mkisofs）は、QEMU で本家の Tiny Core を起動して、その中で使います。
しくみと拡張の作り方は [docs/build.md](docs/build.md)、[docs/extensions.md](docs/extensions.md) を見てください。

### 旧プロジェクトとクレジット
このプロジェクトは、2010〜2012年に OSDN で公開されていた「**Tiny Core Linux 日本語化プロジェクト**」（tinycore-jp、作者 **tinycore** さん、最終版 4.5.2）の後継として、2026年に有志が作り直したものです。
旧プロジェクトの作者に連絡する手段が見つからないため、名前とクレジットを残して引き継いでいます。

- 旧プロジェクト：tinycore さん（OSDN tinycore-jp、2010〜2012）
- 本家 GUI の日本語訳（`ja.po` / base-locale の tinycore.mo）：hatochan さんほか Launchpad の翻訳者の皆さん
- 使っているソフト・フォント・辞書の作者は [docs/third-party.md](docs/third-party.md)

### ライセンス
- このリポジトリのスクリプトと設定ファイル：**GNU GPL バージョン2**（[LICENSE](LICENSE)）
- ISO に入る本家の拡張・フォント・辞書は、それぞれのライセンスに従います（[docs/third-party.md](docs/third-party.md)）

### 寄付
寄付は JPEmu プロジェクトと共通の Ko-fi（https://ko-fi.com/jpemu）で受け付けています。寄付は Tiny Core Linux 本家には届きません。ISO と拡張は寄付しなくても無料で使えます。

---

## English

**Tiny Core Linux Japanese Edition** is an ISO image and a set of extensions (.tcz) that make [Tiny Core Linux](http://tinycorelinux.net/) usable in Japanese out of the box.

> **This is an unofficial project.** It is not affiliated with Team Tiny Core. Please report problems in this repository's Issues, not on the upstream forum.

Website (Japanese): https://tinycore-jp.github.io/

### Features (0.1-alpha)
- Based on TinyCore 17.1 (x86). Upstream `vmlinuz` and `core.gz` are unchanged; only extensions are added.
- Japanese locale (ja_JP.UTF-8) and the M PLUS 1p font
- Japanese input with uim-SKK (`Shift+Space` or `Ctrl+J`)
- JP106 keyboard, Japan Standard Time, urxvt Unicode terminal
- Stand-alone `tcjp-*.tcz` extensions that regular Tiny Core users can load with `tce-load`

Downloads: [Releases](https://github.com/tinycore-jp/tinycore-jp/releases)

### Building
Requirements: Git Bash on Windows (or Linux) and QEMU.

```
bash build.sh
```

This produces `out/TinyCore-17.1-ja.iso` and `out/tcz/`. Tools that Windows lacks (mksquashfs, localedef, mkisofs) are run inside upstream Tiny Core booted in QEMU. See [docs/build.md](docs/build.md) and [docs/extensions.md](docs/extensions.md) (Japanese).

### History and credits
This project is a 2026 rebuild and successor of the **Tiny Core Linux Japanese localization project** (OSDN "tinycore-jp", 2010–2012, last release 4.5.2) by **tinycore**. We could not find a way to contact the original author, so we keep their name and credit here.

- Original project: tinycore (OSDN tinycore-jp, 2010–2012)
- Japanese translation of the Tiny Core GUI tools (`ja.po`, base-locale): hatochan and other Launchpad translators
- Authors of bundled software, fonts and dictionaries: [docs/third-party.md](docs/third-party.md)

### License
- Scripts and configuration in this repository: **GNU GPL version 2** ([LICENSE](LICENSE))
- Upstream extensions, fonts and dictionaries in the ISO keep their own licenses ([docs/third-party.md](docs/third-party.md))

### Donations
Donations go to a Ko-fi page shared with the JPEmu project (https://ko-fi.com/jpemu). They do not reach Team Tiny Core. The ISO and extensions are free regardless.
