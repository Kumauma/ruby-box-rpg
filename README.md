# Ruby Box RPG

**Ruby Boxでパラレルワールドを作ってみた**

Ruby 4.0の新機能 × 2Dゲーム · Okayama.rb · 2026年12月11日

3 つのダンジョンで2 種類のパッチを試す 2D ピクセル RPG です。勇者の攻撃力は全員 100、敵の HP は全員 1000 から始まります。Power World 用のパッチは `Hero#attack_power` を 200 に、Cheat World 用のパッチは 9999 に再定義します。

**W → P → Space** の順に押すと、二つのパッチの影響と戦闘結果を比べられます。

| 画面モード | Power パッチ後の ATK | Cheat パッチ後の ATK | 一斉攻撃後の敵 HP |
| --- | --- | --- | --- |
| Without Ruby Box | 200 / 200 / 200 | 9999 / 9999 / 9999 | 0 / 0 / 0 |
| With Ruby Box | 100 / 200 / 100 | 100 / 200 / 9999 | 900 / 800 / 0 |

## 実行画面

### Without Ruby Box

![共有モードの戦闘結果。3 体とも撃破され、敵 HP はすべて 0。](docs/screenshots/without-ruby-box.png)

### With Ruby Box

![Box モードの戦闘結果。敵 HP は左から 900、800、0。](docs/screenshots/with-ruby-box.png)

## macOS Apple Silicon で起動

Ruby **4.0.10**、Gosu **1.5.0**、Bundler **4.0.20** で確認しました。既存のバージョンマネージャー（mise や rbenv）からこのディレクトリの `.ruby-version` を選び、`ruby -v` を確認してください。Gosu のネイティブビルドには Xcode Command Line Tools、SDL3、pkg-config が必要です。未導入の場合は `xcode-select --install` と `brew install sdl3 pkgconf` で用意できます。詳細は [Gosu Wiki](https://github.com/gosu/gosu/wiki) を参照してください。

```sh
env -u RUBY_BOX bundle config set --local path vendor/bundle
env -u RUBY_BOX bundle install
RUBY_BOX=1 bundle exec ruby main.rb
```

Bundler 4.0.20 が Ruby 環境にない場合、Bundler はロックファイルのバージョンへの切り替えを試みます。Gem をインストールする段階では `RUBY_BOX` を外し、起動する段階で `1` を指定します。

| キー | 操作 |
| --- | --- |
| 1 / 2 / 3 | 対応する世界を選んで攻撃 |
| Space | Attack All |
| W | Apply Power Patch（ATK 200） |
| P | Apply Cheat Patch（ATK 9999） |
| B | Switch Mode |
| R | 現在のモードをリセット |
| Esc | 終了 |

マウスでは世界をクリックして選択し、下の **Attack** で攻撃します。ほかの操作も画面内のボタンから行えます。通常攻撃を受けて生き残った敵は 40 ダメージで反撃します。

## Ruby Box の境界

起動時に `RUBY_BOX=1` を指定するので、画面右上の VM 状態は両モードで有効です。モード切り替えはアプリ内のクラスの読み込み先を切り替えます。

- **Without Ruby Box** では、普通の匿名モジュールに読み込んだ 1 つの `Hero` クラスを 3 世界が共有します。
- **With Ruby Box** では、3 個の `Ruby::Box.new` それぞれに同じ戦闘コードを `load` し、各パッチを対象の Box だけに読み込みます。Normal World は比較の基準として ATK 100 のままです。
- リセットとモード切り替えは、新しいクラス定義と新しい戦闘状態を作ります。Gosu はメイン側でウィンドウと描画を担当します。

Ruby Box は同一プロセス内でクラスなどの定義を分離する実験的機能です。プロセス全体を隔離する仕組みやセキュリティサンドボックスの機能はありません。このゲームは定義の分離を体験するためのデモです。 [Ruby 4.0 リリースノート](https://www.ruby-lang.org/ja/news/2025/12/25/ruby-4-0-0-released/) · [Ruby::Box 公式リファレンス](https://docs.ruby-lang.org/en/4.0/Ruby/Box.html)

## テストと予備デモ

```sh
RUBY_BOX=1 bundle exec ruby test/game_test.rb
RUBY_BOX=1 ruby demo/compare.rb
```

CLI 版は Gosu や Bundler を使わず、同じ戦闘コードで両モードのクラス ID、攻撃力、敵 HP を表示します。

[Marp スライド](docs/presentation.md) · [5 分の発表台本](docs/speaker_notes.md) · [想定 Q&A](docs/qa.md) · [アセットの出典](ASSET_CREDITS.md) · [MIT License](LICENSE)
