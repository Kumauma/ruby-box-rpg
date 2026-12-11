---
marp: true
theme: default
lang: ja
title: Ruby Boxでパラレルワールドを作ってみた
size: 16:9
style: |
  section {
    background: #10121e;
    color: #f8ecdf;
    border-top: 8px solid #d5678c;
    font-family: "Hiragino Sans", "Hiragino Kaku Gothic ProN", "Noto Sans CJK JP", sans-serif;
    padding: 56px 76px;
    font-size: 30px;
    line-height: 1.4;
    justify-content: flex-start;
  }
  h1, h2, p { margin: 0; }
  h1, h2 { color: #ffc0d5; line-height: 1.22; }
  h1 { font-size: 70px; }
  h2 { font-size: 55px; }
  code, .mono { font-family: Menlo, "SF Mono", monospace; }
  section pre {
    margin: 0;
    padding: 22px 26px;
    background: #1b2235;
    border: 0;
    border-left: 4px solid #d5678c;
    border-radius: 0;
    font-size: 30px;
    line-height: 1.65;
  }
  section pre code { color: #f5edf8; font-size: 1em; }
  section pre code :is(.hljs-variable, .hljs-symbol, .hljs-params, .hljs-built_in, .hljs-literal, .hljs-operator) { color: #f5edf8; }
  section pre code .hljs-comment { color: #c2b8cf; }
  section pre code .hljs-keyword { color: #ffabc7; }
  section pre code .hljs-title { color: #d6c9ff; }
  section pre code .hljs-number { color: #abe7c4; }
  section.lead { justify-content: center; }
  section.lead > p:first-of-type { margin-top: 26px; font-size: 33px; }
  section.lead > p:last-of-type { margin-top: 48px; color: #c3bacd; font-size: 25px; }
  section.worlds { padding-top: 36px; }
  section.worlds h2 { margin-bottom: 10px; }
  section.worlds p { text-align: center; }
  section.worlds p:has(img) { line-height: 0; }
  .stats { display: flex; justify-content: center; gap: 80px; margin-top: 10px; color: #e2daea; font-size: 28px; }
  .stats strong { color: #abe7c4; font-family: Menlo, monospace; font-size: 36px; margin-left: 12px; }
  section.patch { display: grid; grid-template-columns: 1fr 1fr; grid-template-rows: auto 1fr auto auto 1fr; gap: 16px 32px; }
  section.patch h2 { grid-column: 1 / -1; }
  section.patch > p { grid-row: 3; color: #d9ccdf; font-size: 25px; }
  section.patch > p:nth-of-type(1), section.patch > pre:nth-of-type(1) { grid-column: 1; }
  section.patch > p:nth-of-type(2), section.patch > pre:nth-of-type(2) { grid-column: 2; }
  section.patch > pre { grid-row: 4; font-size: 28px; }
  section.patch > pre:nth-of-type(2) { border-left-color: #ff9dbc; }
  section.shared { justify-content: flex-start; }
  .shared-layout { margin-top: 72px; text-align: center; }
  .shared-class { display: inline-block; border: 2px solid #e59ab6; background: #35243a; padding: 14px 70px; font-size: 52px; }
  .tree { display: grid; grid-template-columns: repeat(3, 1fr); gap: 22px; }
  .trunk { width: 2px; height: 36px; margin: auto; background: #a39ab6; }
  .branches { margin: 0 calc((100% - 44px) / 6); height: 2px; background: #a39ab6; }
  .world-card { padding: 21px 10px; border-top: 3px solid var(--accent); background: #1b2235; text-align: center; color: var(--accent); font-size: 30px; }
  .tree .world-card::before { content: ""; display: block; width: 2px; height: 34px; margin: -58px auto 24px; background: #a39ab6; }
  .tree .world-card { margin-top: 34px; }
  .normal { --accent: #a3d3ff; }
  .power { --accent: #a9ebc0; }
  .cheat { --accent: #f1b4df; }
  section.boxes { display: grid; grid-template-columns: 1.72fr 1fr; grid-template-rows: auto 1fr auto 1fr; column-gap: 34px; }
  section.boxes h2 { grid-column: 1 / -1; }
  section.boxes > pre { grid-row: 3; grid-column: 1; font-size: 24px; line-height: 1.5; }
  section.boxes > .box-list { grid-row: 3; grid-column: 2; display: grid; gap: 14px; align-self: center; }
  .box-list .world-card { padding: 20px 23px; text-align: left; display: flex; justify-content: space-between; font-size: 29px; }
  .box-list .world-card span { color: #f8ecdf; }
  section.demo { justify-content: center; }
  section.demo h2 { margin-top: 25px; font-size: 73px; }
  section.demo p { color: #d9ccdf; font-size: 29px; }
  section.demo p:last-child { margin-top: 44px; color: #d6cfdf; font-size: 25px; }
---

<!-- _class: lead -->

![bg right:34% 58% 騎士のピクセルアート](../assets/dungeon/knight-cover.png)

# Ruby Boxで<br>パラレルワールドを<br>作ってみた

Ruby 4.0の新機能 × 2Dゲーム

Okayama.rb · 2026.12.11

---

<!-- _class: worlds -->

## 3つの世界

![w:900 3つの世界を並べたパッチ前のゲーム画面](screenshots/start-without-ruby-box.png)

<div class="stats"><span>勇者の ATK<strong>100</strong></span><span>敵の HP<strong>1000</strong></span></div>

---

<!-- _class: patch -->

## オープンクラスとモンキーパッチ

hero.rb

```ruby
class Hero
  def attack_power = 100
end
```

cheat_patch.rb

```ruby
class Hero
  def attack_power = 9999
end
```

---

<!-- _class: shared -->

## 1つの Hero を共有

<div class="shared-layout" role="img" aria-label="3つの世界が同じHeroクラスを共有">
  <div class="shared-class mono">Hero</div>
  <div class="trunk"></div>
  <div class="branches"></div>
  <div class="tree">
    <div class="world-card normal">Normal World</div>
    <div class="world-card power">Power World</div>
    <div class="world-card cheat">Cheat World</div>
  </div>
</div>

---

<!-- _class: boxes -->

## Box ごとに Hero を読み込む

```ruby
PATCHES = { power: [1, POWER_PATCH],
            cheat: [2, CHEAT_PATCH] }

@boxes = Array.new(3) do
  box = Ruby::Box.new
  box.load(HERO)
  box.load(BATTLE)
  box
end

# apply_patch(kind)
index, path = PATCHES.fetch(kind)
@boxes.fetch(index).load(path)
```

<div class="box-list" aria-label="各Boxに個別のHeroクラス">
  <div class="world-card normal mono">Box 1 <span>Hero</span></div>
  <div class="world-card power mono">Box 2 <span>Hero</span></div>
  <div class="world-card cheat mono">Box 3 <span>Hero</span></div>
</div>

---

<!-- _class: demo -->

ライブデモ

## どの世界が変わる？

Ruby 4.0 の実験的機能
