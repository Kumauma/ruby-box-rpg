# 想定 Q&A

## 1. Module と何が違いますか？

Module は定数やメソッドをまとめ、名前空間や mixin として使えます。このデモの共有モードも、リセット用の名前空間に匿名 Module を使っています。Ruby Box はファイルの読み込み先を分け、同じファイルから Box ごとにクラスを定義したり、既存クラスへのパッチを Box 内に留めたりできます。 [Module](https://docs.ruby-lang.org/en/4.0/Module.html) · [Ruby Box の仕様](https://docs.ruby-lang.org/en/4.0/language/box_md.html)

## 2. Refinements と何が違いますか？

Refinements は `using` を書いた場所のレキシカルスコープでメソッド拡張を有効にします。Ruby Box は読み込んだファイル単位で定義を分け、そのファイル内で定義したメソッドもその Box の中で実行します。 [Refinements](https://docs.ruby-lang.org/en/4.0/syntax/refinements_rdoc.html) · [Ruby Box のスコープ](https://docs.ruby-lang.org/en/4.0/language/box_md.html#label-Ruby+Box+scopes)

## 3. Ractor と何が違いますか？

Ractor はオブジェクト共有に制約を設け、並列処理を行う仕組みです。Ruby Box はクラスやライブラリの定義を分ける仕組みで、このゲームでは 3 つの戦闘を同じスレッドで処理しています。 [Ractor](https://docs.ruby-lang.org/en/4.0/Ractor.html) · [Ruby::Box](https://docs.ruby-lang.org/en/4.0/Ruby/Box.html)

## 4. Ruby Box はセキュリティサンドボックスですか？

いいえ。Ruby Box の境界は同一プロセス内の定義に対するものです。プロセス全体を隔離する機能はありません。信頼できないコードを実行するには、別プロセスと適切な OS レベルの制限など、目的に合うセキュリティ境界が必要です。 [Ruby Box の仕様](https://docs.ruby-lang.org/en/4.0/language/box_md.html)

## 5. なぜ Ruby Box が必要なのですか？

ライブラリやテストが加えたパッチを、同じプロセスのほかのコードから分けたいときに使えます。意図的に挙動を書き換えるテストも、影響範囲を Box の中に絞れます。 [Ruby 4.0 リリースノート](https://www.ruby-lang.org/ja/news/2025/12/25/ruby-4-0-0-released/)

## 6. 実際には何に使えますか？

公式リリースノートでは、パッチのあるテストの分離、同じアプリケーションサーバー内での Blue-Green デプロイ、依存ライブラリ更新前後のレスポンス比較が想定されています。これらは公式文書が挙げる用途です。 [Ruby 4.0 リリースノート](https://www.ruby-lang.org/ja/news/2025/12/25/ruby-4-0-0-released/)

## 7. 本番で使ってもよいですか？

Ruby 4.0 では実験的機能です。まず検証環境で Ruby のバージョンと依存関係を固定し、既知の制限と実際の動作を確認します。公式リファレンスには、ネイティブ拡張のインストールや一部の組み込みメソッドとパッチの組み合わせに関する既知の問題が掲載されています。 [Ruby::Box の既知の問題](https://docs.ruby-lang.org/en/4.0/Ruby/Box.html#label-Known+issues)

## 8. Box の間でオブジェクトを渡せますか？

Box の外でも、`box::Battle.new` のように Box 内のクラスのインスタンスを作って使えます。このデモではメイン側が戦闘オブジェクトを保持し、攻撃力や HP を読み取ります。Box の中で定義したメソッドは、その Box の定義を使って実行されます。 [Ruby::Box の使用例](https://docs.ruby-lang.org/en/4.0/Ruby/Box.html)

## 9. なぜ Gosu を Box の中に入れなかったのですか？

アプリで分けたいのは戦闘のクラス定義です。Gosu はメイン側で一度読み込み、ひとつのウィンドウで全世界を描きます。Apple Silicon の macOS で、`RUBY_BOX=1` のプロセスに Gosu 1.5.0 を読み込んで実行しました。ネイティブ拡張をインストールする段階では公式の既知の問題を踏まえて環境変数を外しています。 [Gosu](https://www.libgosu.org/) · [Ruby::Box の既知の問題](https://docs.ruby-lang.org/en/4.0/Ruby/Box.html#label-Known+issues)

## 10. ゲーム開発に実用的ですか？

この RPG は、クラス定義の違いを見比べる教材です。普通の攻撃力調整は設定データで表現できます。Box の特徴が役立つのは、同じ名前の戦闘クラスや同じライブラリの異なる挙動を、同一プロセスで並べて検証したい場合です。 [Ruby Box の仕様](https://docs.ruby-lang.org/en/4.0/language/box_md.html)
