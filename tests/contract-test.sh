#!/usr/bin/env bash
# Pin short core phrases in the prompt files so a rewording cannot silently drop a rule.
# Pin a phrase, not a sentence: rewording around it must not fail the test.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

fails=0
assert_has() {
  if ! grep -qF -- "$2" "$1" 2>/dev/null; then
    echo "FAIL: ${1/#${body:-\/nonexistent}/$skill (body)} lacks: $2"
    fails=$((fails + 1))
  fi
}
assert_absent() {
  if [ ! -f "$1" ]; then
    echo "FAIL: $1 is missing"
    fails=$((fails + 1))
  elif grep -qF -- "$2" "$1"; then
    echo "FAIL: $1 must not contain: $2"
    fails=$((fails + 1))
  fi
}

# --- skill: readable-writing ---
skill=skills/readable-writing/SKILL.md
# Rule pins check the body only: the description repeats several phrases,
# so a pin on the whole file would still pass after a rule's body is deleted.
body=$(mktemp "${TMPDIR:-/tmp}/skill-body.XXXXXX")
trap 'rm -f "$body"' EXIT
awk 'n >= 2; /^---$/ { n++ }' "$skill" > "$body"
assert_has "$skill" "name: readable-writing"
assert_absent "$skill" "disable-model-invocation"
# shared rules A-D
assert_has "$body" "最初に用件がわかる"
assert_has "$body" "余計なものを削る"
assert_has "$body" "構造を目で見せる"
assert_has "$body" "頭に抱えさせない"
assert_has "$body" "3〜5"
assert_has "$body" "入れ子"
assert_has "$body" "すべての見出し"
assert_has "$body" "前置き"
assert_has "$body" "後書き"
# the five scenes
assert_has "$body" "| Issue・PR 概要 |"
assert_has "$body" "| コメント・コードレビュー |"
assert_has "$body" "| 資料（社内・提案・MTG） |"
assert_has "$body" "| 議事録 |"
assert_has "$body" "| AI のチャット返答 |"
# two uses
assert_has "$body" "**書くとき**："
assert_has "$body" "**レビューするとき**："
# language, plain-text destinations, other skills' brand rules, scope
assert_has "$body" "対象の言語"
assert_has "$body" "文字の印"
assert_has "$body" "ブランド"
assert_has "$body" "中身の正しさ"
# rewriting must not change facts; deliverable first; plain-text fallback; templates win
assert_has "$body" "確度"
assert_has "$body" "書き直した文章を先に"
assert_has "$body" "項目：値"
assert_has "$body" "テンプレート"
assert_has "$body" "読んで判断する"
# hiding, status marks, whose words, verbal notes, open decisions, rendered pages
assert_has "$body" "畳まない"
assert_has "$body" "色だけに頼らない"
assert_has "$body" "誰の言葉か"
assert_has "$body" "口頭で補う内容は洗い出し"
assert_has "$body" "専用の1ページ"
assert_has "$body" "表の行も数える"
assert_has "$body" "冒頭の段落に書かず"
assert_has "$body" "1つの表にまとめる"
assert_has "$body" "移した先を示すだけ"
assert_has "$body" "references/rendered-pages.md"
rendered=skills/readable-writing/references/rendered-pages.md
assert_has "$rendered" "1画面に1つの章"
assert_has "$rendered" "auto-phrase"
assert_has "$rendered" "実物に寄せる"
assert_has "$rendered" "ブランド"
# input classification is the organization instructions' job; forcing is not used
assert_absent "$skill" "マスキング"
assert_absent "$skill" "force-for-plugin"

# --- skill: fact-first ---
skill=skills/fact-first/SKILL.md
awk 'n >= 2; /^---$/ { n++ }' "$skill" > "$body"
assert_has "$skill" "name: fact-first"
assert_absent "$skill" "disable-model-invocation"
# fact table before the text, with source, quote and status
assert_has "$body" "本文より先に"
assert_has "$body" "表を保存してから"
assert_has "$body" "原文の引用"
assert_has "$body" "確認済み・見込み・未確認"
assert_has "$body" "検索結果の要約"
assert_has "$body" "古い版"
assert_has "$body" "今の公式ページを開いて確かめる"
assert_has "$body" "Web を使えないとき"
assert_has "$body" "一次情報を優先する"
assert_has "$body" "元にした番号と前提を書く"
assert_has "$body" "本文にも前提を書く"
assert_has "$body" "題名・見出し・冒頭・表の中でも"
assert_has "$body" "1つずつに付ける"
assert_has "$body" "外部の検索に"
# checking an existing document: verdicts only, the document stays as it is
assert_has "$body" "一致・食い違い・未確認"
assert_has "$body" "元の資料を書き換えない"
assert_has "$body" "確かめる資料そのものを、根拠にしない"
assert_has "$body" "確定のように書いていれば「食い違い」"
# unverified facts stay visible, and a person makes the final check
assert_has "$body" "【要確認：何を、誰に】"
assert_has "$body" "番号と【要確認】は「余計なもの」として削らない"
assert_has "$body" "人が確かめる"

# --- output style: readable (opt-in, keeps Claude Code's coding instructions) ---
style=output-styles/readable.md
assert_has "$style" "name: readable"
assert_has "$style" "keep-coding-instructions: true"
assert_has "$style" "最初に用件がわかる"
assert_has "$style" "頭に抱えさせない"
assert_has "$style" "作業の経過"
assert_absent "$style" "force-for-plugin"

# --- README and CHANGELOG ---
readme=README.md
assert_has "$readme" "Code Execution"
assert_has "$readme" "File Creation"
assert_has "$readme" "個人設定"
assert_has "$readme" "/config"
assert_has "$readme" "既定でインストール"
assert_has "$readme" "前の版に戻せない"
assert_has "$readme" "担当者が確認"
assert_has "$readme" "--ablation none"
assert_has "$readme" "criteria:"
# public repository: install from the personal marketplace, no placeholders
assert_has "$readme" "/plugin marketplace add chun-mura/omoikane"
assert_has "$readme" "/plugin install omoikane@omoikane"
assert_has .claude-plugin/plugin.json '"name": "omoikane"'
assert_has .claude-plugin/marketplace.json '"name": "omoikane"'
assert_has LICENSE "MIT License"
assert_absent .claude-plugin/plugin.json "TBD-org"
assert_absent .claude-plugin/marketplace.json "TBD-org"
version=$(python3 -c 'import json; print(json.load(open(".claude-plugin/plugin.json"))["version"])')
top=$(grep -m1 -oE '^## [0-9]+\.[0-9]+\.[0-9]+' CHANGELOG.md 2>/dev/null | cut -c4-)
if [ "$top" != "$version" ]; then
  echo "FAIL: CHANGELOG.md top version ($top) differs from plugin.json version ($version)"
  fails=$((fails + 1))
fi

if [ "$fails" -gt 0 ]; then
  echo "$fails contract check(s) failed"
  exit 1
fi
echo "All contract checks passed"
