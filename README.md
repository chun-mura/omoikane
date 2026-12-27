<img src="assets/logo.png" width="160" alt="巻物を持つ、埴輪風の思兼神">

# omoikane

**埋もれた用件を、岩戸の外へ。**

AI が書く文章（Issue・PR・コメント・コードレビュー・資料・議事録・チャット返答）を、指示しなくても最初から読みやすくするプラグイン。文章だけでなく、HTML の資料や PowerPoint（pptx）などのスライドにも使える。提案書や報告書など事実を載せる文書では、本文より先に事実と出典の表を作り、確かめた事実だけで書かせる。

<img src="assets/before-after.svg" width="800" alt="適用前は、見てほしい点が長い文章の最後に埋もれている。適用後は、見てほしい点が先頭にあり、変更は表になっている。">

名前は、天岩戸の神話で策を立てた知恵の神、思兼神（オモイカネ）から。キャラクターは、埴輪をもとにしたオリジナル（画像は生成 AI で作成）。

## Claude Code は2行で入る。Claude.ai には組織のオーナーが配る

```bash
/plugin marketplace add chun-mura/omoikane
/plugin install omoikane@omoikane
```

| 使う道具 | 手順 |
|---|---|
| Claude Code | 上の2行で入れる。Claude Team・Enterprise で組織が同期していれば、Claude アカウントでログインするだけで届く |
| Claude.ai（Team・Enterprise） | 組織のオーナーが、組織設定の Plugins & skills で、このリポジトリを GitHub から同期する。配り方（既定でインストール／必須）はオーナーが決める。スキルを使うには、組織で Code Execution と File Creation が有効になっている必要がある |
| Claude Code の返答の書き方 | 選択制。使う人は `/config` の Output style で `readable` を選ぶ |

## 中身はスキル2つと、選んで使う返答スタイル1つ

| 部品 | 働き |
|---|---|
| スキル `readable-writing` | 文章を書くとき・レビューするときに読み込まれ、ルール A〜D と場面別ルールを当てる |
| スキル `fact-first` | 提案書や報告書など、事実を載せる文書を作るときに読み込まれ、本文より先に事実と出典の表を作り、確かめた事実だけで書く。未確認のことは【要確認】と書く。できている資料のファクトチェックを頼むと、資料は書き換えずに、記述ごとの判定（一致・食い違い・未確認）を表で返す |
| output style `readable` | Claude Code のチャット返答に A〜D を常に効かせる（選んだ人だけ） |

ルール A〜D：**A.** 最初に用件がわかる／**B.** 余計なものを削る／**C.** 構造を目で見せる／**D.** 頭に抱えさせない。詳しくは [SKILL.md](skills/readable-writing/SKILL.md)。

## HTML やスライドでは、構成と見せ方も整える

| 形式 | omoikane が整えるもの |
|---|---|
| 文章（Markdown など） | 用件の順番、見出し、表、補足への振り分け |
| HTML の資料 | 上に加えて、1画面1章、改行の位置、状態の印、画面幅ごとの確認 |
| スライド（pptx など） | 上に加えて、1ページ1話題、結論の見出し、決めることを集めたページ |

pptx ファイルの作成・編集や、配色・フォントは、pptx を扱う別のスキルと組み合わせる。HTML とスライドでの決まりは [rendered-pages.md](skills/readable-writing/references/rendered-pages.md)。

## 困ったときは、下の項目を開く

<details><summary>常に効かせたいとき</summary>

スキルは、Claude が「文章を書く場面だ」と判断したときだけ読み込まれる。毎回効かせたい人は、Claude.ai の個人設定（Settings の Profile）に次の1行を書く。

> 文章を書くときとレビューするときは、readable-writing スキルに従う。

</details>

<details><summary>扱わないもの</summary>

| 内容 | 担当 |
|---|---|
| 中身の正しさ（出どころ・事実確認・数字の前提・資料どうしの整合） | 最終確認は人が行う。`fact-first` は出典と未確認の点を見えるようにするだけで、正しさは保証しない。`readable-writing` は中身の正しさを扱わない |
| ブランドデザイン（配色・フォント・ロゴ）と見た目のレビュー | ブランドや書式を決める別のスキル。併用するときは、見た目はそちらに従う。HTML やスライドの表示の読みやすさ（1画面1章・改行・状態の印）は omoikane が扱う |
| AI らしい日本語の修正 | 別のスキルに任せる |

入力してよい情報の判断は、所属組織の生成AI利用ルールに従う。

</details>

<details><summary>変更するとき</summary>

1. 公開・配布の前に、内容・表現・権利を担当者が確認する
2. `skills/` か `output-styles/` を変えたら、`.claude-plugin/plugin.json` の `version` を上げ、`CHANGELOG.md` に同じ版の項目を足す
3. `bash tests/contract-test.sh` と `claude plugin validate . --strict` を通す（CI でも走る）
4. 挙動を確かめるときは `claude plugin eval . --judge-model sonnet --no-publish`（Claude を繰り返し動かすので利用量を消費する）。既定の判定役（haiku）は、条件を満たす出力も不合格にすることがある
5. LLM 判定（`type: llm`）の基準は、front matter の `criteria:` の1行に、確かめる値や対象まで書く。判定役はこの1行で判定しているとみられ、本文にだけ書いた条件は効かない。1つの判定には1つの確認事項だけを書く
6. スキルが発動するか・しないかを点数に入れて確かめるときは、`--ablation none` を付ける（既定のプラグインあり・なしの比較では、発動の判定は点数に入らない）
7. 組織設定では、リポジトリから同期した版を前の版に戻せない。戻すときは git で戻してから同期し直す

</details>
