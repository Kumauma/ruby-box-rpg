# アセットの出典

| アセット | 作者 | ダウンロード元 | ライセンス |
| --- | --- | --- | --- |
| 16x16 DungeonTileset II v1.7 | 0x72 (Robert) | [itch.io の公式配布ページ、0x72_DungeonTilesetII_v1.7.zip](https://0x72.itch.io/dungeontileset-ii) | [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/) |

配布ページの Asset license 欄で CC0 1.0 を確認しました。原文は [assets/dungeon/CC0-1.0.txt](assets/dungeon/CC0-1.0.txt) に同梱しています。プロジェクトの Ruby コードには [MIT License](LICENSE) が適用されます。

[オリジナルの 512×512 スプライトシート](assets/dungeon/0x72_DungeonTilesetII_v1.7.png)、[座標表](assets/dungeon/tile_list_v1.7.txt)、[配布元の README](assets/dungeon/README.upstream.txt) を収録しています。たとえば騎士の待機フレームは (128, 100) から横に 16 px 刻みで 4 枚、各 16×28 px です。ゴブリンの待機フレームは (368, 40) から横に 16 px 刻みで 4 枚、各 16×16 px です。剣は (323, 10, 10, 21) です。壁の炎には赤い噴水タイルの 3 フレームを使っています。ゲームは座標表を読み、Gosu の `retro: true` で描画します。

スライドの表紙画像は、原画の騎士の待機フレームを最近傍補間で拡大したものです。
