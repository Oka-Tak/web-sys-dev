## デザイン、動線の確認方法
poc/20261208に、修正後のhtmlモックアップが入っています
基本的にデザインはこの通りです

## localhostの立ち上げ方法
Rails及び関連ツールを導入後、ターミナル上で以下のコマンドを実行してください
ポート番号は3000に設定してあります
```bash
sudo service mysql start # 起動時
bundle exec rails db:prepare # 初回のみ(DB作成用)
bin/rails server
```

## Rails, MySQLの環境構築
環境構築の方法は添付の"setup_Rails_MySQL.md"を参照してください

## 実装済みの機能
- 全静的Webページの表示、遷移
- login時、adminの入力による管理者画面への遷移(認証は未実装)
- db登録情報を用いたlogin時パスワード認証
- db情報から計算された登録者統計の表示

# DB
wev-sys-dev
- users(id, name, age, gender, address, phone, email, password)