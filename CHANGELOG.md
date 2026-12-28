# 変更履歴

Reflux API（Reflux のカスタム版）の版ごとの主な変更です。版は `<Reflux本家の版>-custom.<番号>` で、日付はその版を出した日（日本時間）です。どの版も [GitHub の Releases](https://github.com/kun-9821/reflux-api/releases) から入手でき、各リリースの説明に、入っているファイルと更新のしかたがあります。

クライアントの Beat Ledger の変更履歴は [beat-ledger の CHANGELOG.md](https://github.com/kun-9821/beat-ledger/blob/main/CHANGELOG.md) にあります。

## 1.16.6 — Reflux本家 1.16.6 がベース

| 版 | 日付 | 対応する INFINITAS | 内容 |
|---|---|---|---|
| 1.16.6-custom.5 | 2026-12-27 | P2D:J:B:A:2026121600 | ・設定で残さない区分のリザルト画像も、すぐには捨てずに `screenshots\pending\` にしばらく置くようにした（Reflux API Manager の設定「保存しないリザルトの保留（日）」、初期値 1 日、0 で今までどおり捨てる）。その間は Beat Ledger 0.14.1 の右クリック「保留中のリザルト画像を残す」で残せる<br>・「自己ベストを更新したリザルトは、上のチェックに関係なく保存する」を足した（初期値オフ。FAILED や途中で終えたプレーでも、自己ベストを更新していれば残せる）<br>・残すリザルト画像を、リザルト画面を抜ける直前の落ち着いた画面にした（BIT のダイアログが消えるのを待つ）<br>・画面の取り込みが途中で使えなくなったときに開き直すようにした<br>・API: `POST /api/screenshot/keep`（保留中の画像を残す）、プレーの記録に `improved`（自己ベストを更新したか） |
| 1.16.6-custom.4 | 2026-12-22 | P2D:J:B:A:2026121600 | ・`/api/status` に、ログイン中のプレイヤーの都道府県（`prefId`）と SP / DP の段位（`gradeSp` / `gradeDp`）を足した。段位は選曲画面に戻るたびに読み直す（Beat Ledger 0.13.0 で画面と HTML 書き出しに出る）<br>・`/api/masters` の段位の表に「-1 = なし」の行を足した |
| 1.16.6-custom.3 | 2026-12-16 | P2D:J:B:A:2026121600 | ・2026-12-16 の INFINITAS の更新に対応した（オフセットのほか、ゲージ・プロフィール・お気に入り・曲の読み・マスターの定数表の位置）<br>・楽曲パックの表（`/api/masters?tables=pack`）に「jubeat セレクション 楽曲パック vol.2」を足した<br>・同じ日の 22:30 に zip を差し替えた（それより前の zip の `Reflux.exe` は「hostpolicy.dll」が無いと出て起動できなかった） |
| 1.16.6-custom.2 | 2026-11-28 | P2D:J:B:A:2026111100 | ・公式サイトの INFINITAS のスコア CSV と同じ形式で、自分とライバルのスコアを返す API（`/api/export/csv/...`。日付の欄は `---`）<br>・MY FAVORITE（選曲画面の 6 キーで登録するお気に入り）を返す API（`/api/favorites`）<br>・プレミアムのオプションのプレーを記録する（ALL-SCR・REGUL-SPEED はプレー履歴にだけ残す。段位ゲージ（開始 % も）・浸食ゲージ。浸食レベルはまだ読めない）<br>・版の表示を `1.16.6-custom.2+日付` にし、`/api/status` の `customRevision` でクライアントが版を確かめられるようにした<br>・zip の中のフォルダ名を `RefluxAPIServer` にした |
| 1.16.6-custom.1 | 2026-11-24 | P2D:J:B:A:2026111100 | ・最初の公開版（[olji/Reflux](https://github.com/olji/Reflux) 1.16.6 に、HTTP の API サーバーとタスクトレイの管理ツール Reflux API Manager を足したもの） |
