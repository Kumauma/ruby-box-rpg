---
marp: true
title: Ruby Boxでパラレルワールドを作ってみた
size: 16:9
style: |
  section {
    background: #10121e;
    color: #f8ecdf;
    border-top: 10px solid #d5678c;
    font-family: "Hiragino Sans", "Noto Sans CJK JP", sans-serif;
    padding: 56px 72px;
    justify-content: center;
    font-size: 34px;
  }
  h1, h2 { color: #ffb6cc; line-height: 1.28; }
  h1 { font-size: 60px; }
  h2 { font-size: 48px; }
  section.lead { align-content: start; }
  section.lead h1 { max-width: 800px; }
  section.shot { justify-content: start; padding-top: 34px; }
  section.shot h2 { margin: 0 0 8px; }
  section.shot p { margin: 6px 0; font-size: 27px; }
  section.shot p:has(img) { text-align: center; }
  pre { background: #1c2336; border-left: 5px solid #d5678c; padding: 20px; }
  code { font-family: Menlo, monospace; }
  pre code.language-ruby, pre code.language-ruby span { color: #f1e9f4; }
  pre code.language-ruby .hljs-keyword { color: #ffaac4; }
  pre code.language-ruby .hljs-title { color: #cfc0ff; }
  pre code.language-ruby .hljs-number { color: #b3e5c4; }
  strong { color: #b3e5c4; }
  a { color: #a9d4fa; }
  img { background: transparent; }
---

<!-- _class: lead -->

![bg right:34% 53% 騎士のピクセルアート](../assets/dungeon/knight-cover.png)

# Ruby Boxで<br>パラレルワールドを<br>作ってみた

Ruby 4.0の新機能 × 2Dゲーム

Okayama.rb · 2026.12.11

---

## 作ったクラスを、あとから開ける

```ruby
class Hero
  def attack_power = 100
end

class Hero
  def attack_power = 9999
end
```

パッチを当てると、**作成済みの勇者**の攻撃力も変わる。

---

<!-- _class: shot -->

## Without Ruby Box

**P** でパッチを適用。**Space** で一斉攻撃。

![w:900](screenshots/without-ruby-box.png)

---

## Box ごとに同じファイルを読み込む

```ruby
boxes = Array.new(3) do
  box = Ruby::Box.new
  box.load(hero_path)
  box
end

boxes.last.load(patch_path)
```

`RUBY_BOX=1` で起動し、最後の Box だけで `Hero` を再定義。

---

<!-- _class: shot -->

## With Ruby Box

**B** で切り替え。**P** と **Space** でもう一度。

![w:900](screenshots/with-ruby-box.png)

---

## 変わったのは、パッチが届く範囲

- 共有クラスでは、3 世界の勇者が変わる
- Box ごとに読むと、チート世界の勇者だけが変わる

**Ruby 4.0 の実験的機能**

定義を分離する仕組み。セキュリティ境界には使えません。

[ゲームとコードを見る](https://github.com/Kumauma/ruby-box-rpg)
