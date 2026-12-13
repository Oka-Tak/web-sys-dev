# Webシステム開発 環境構築手順書
**技術スタック:** Ruby on Rails / MySQL / Pure HTML  
**対象環境:** Windows 11 + WSL2 (Ubuntu) + VS Code + GitHub

---

## はじめに

本手順書は、Windows 11 の WSL2 (Ubuntu) 上に Ruby on Rails と MySQL の開発環境を構築し、GitHub での共同開発を開始するまでの手順をまとめたものです。フロントエンドは Pure HTML（Rails 標準の ERB 等を用いたシンプルな描画）を想定しているため、複雑な JavaScript ビルドツール（Node.js / Yarn 等）の導入は最小限、または不要な構成としています。

### 前提条件（導入済みであること）
* Windows 11
* WSL2 (Ubuntu 22.04 LTS または 24.04 LTS を想定)
* Visual Studio Code（拡張機能「WSL」導入済み）
* GitHub アカウントおよび対象リポジトリへのアクセス権限（Git 初期設定・SSH鍵またはPAT設定済み）

> **本書の読み方**  
> コマンドはすべて **WSL (Ubuntu) のターミナル** で実行してください。PowerShell やコマンドプロンプトではありません。

---

## Step 1: システムパッケージの更新とビルドツールの導入

### ① 事前確認と分岐
以下のコマンドで C コンパイラ（`gcc`）と MySQL 開発用ライブラリ（`libmysqlclient-dev`）が入っているか確認します。

```bash
gcc --version && dpkg -s libmysqlclient-dev | grep Status
```

* **分岐 A:** バージョン情報と `Status: install ok installed` が両方表示された場合 → **Step 2 へ進みます。**
* **分岐 B:** `command not found` や `is not installed` と表示された場合 → **以下のインストール手順を実行します。**

### ② インストールするものの役割
* **`build-essential`**: Ruby や各種 Gem（ライブラリ）をソースコードからコンパイルするために必要な基本ツール群。
* **`libssl-dev`, `libreadline-dev`, `zlib1g-dev`, `libyaml-dev`**: Ruby 本体のビルドに必要な依存ライブラリ。
* **`libmysqlclient-dev`**: Rails から MySQL に接続するための Gem (`mysql2`) をインストールする際に必須となるライブラリ。

### インストール手順
```bash
sudo apt update
sudo apt install -y build-essential libssl-dev libreadline-dev \
  zlib1g-dev libyaml-dev libffi-dev libmysqlclient-dev git curl
```

### ③ 完了確認
```bash
gcc --version
dpkg -s libmysqlclient-dev | grep Status
```
エラーが出ず、インストール済みであることが確認できれば完了です。

> **他環境（Mac / Linux）での注意事項**
> * **Mac:** `apt` の代わりに Homebrew を使用します。`xcode-select --install` を実行後、`brew install openssl readline libyaml gmp` などで依存ライブラリを導入します。
> * **Linux (RHEL/CentOS系):** `apt` の代わりに `dnf` や `yum` を使用します（パッケージ名は `mysql-devel` 等に読み替え）。

> **よくあるトラブルと解決策**
> * **症状:** `sudo apt update` でパスワードを求められたが、入力しても文字が表示されない。
>   * **解決策:** Linux の仕様上、セキュリティのためパスワードは画面に表示されません。そのまま入力して `Enter` を押してください。
> * **症状:** `Temporary failure resolving 'archive.ubuntu.com'` と表示される。
>   * **解決策:** WSL のネットワークが一時的に切れています。Windows 側の PowerShell で `wsl --shutdown` を実行し、再度 WSL を起動してから試してください。

---

## Step 2: Ruby バージョン管理ツール (`rbenv`) の導入

### ① 事前確認と分岐
```bash
rbenv --version
```
* **分岐 A:** `rbenv 1.x.x` のようにバージョンが表示された場合 → **Step 3 へ進みます。**
* **分岐 B:** `command not found` と表示された場合 → **以下のインストール手順を実行します。**

### ② インストールするものの役割
* **`rbenv` / `ruby-build`**: プロジェクトごとに異なる Ruby のバージョンを簡単に切り替えられるようにするツールです。共同開発において、チーム全員で Ruby のバージョンを完全に一致させるために使用します。

### インストール手順
```bash
# rbenv 本体の取得
git clone https://github.com/rbenv/rbenv.git ~/.rbenv

# ruby-build プラグインの取得
git clone https://github.com/rbenv/ruby-build.git \
  ~/.rbenv/plugins/ruby-build

# パスを通す（Bashを使用している場合）
echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init - bash)"' >> ~/.bashrc

# 設定を反映
source ~/.bashrc
```

### ③ 完了確認
```bash
rbenv --version
```
バージョン番号が表示されれば完了です。

> **他環境（Mac / Linux）での注意事項**
> * **Mac (zsh):** デフォルトシェルが `zsh` のため、`~/.bashrc` の代わりに `~/.zshrc` へ追記し、`eval "$(rbenv init - zsh)"` としてください。また `brew install rbenv ruby-build` での導入も可能です。

> **よくあるトラブルと解決策**
> * **症状:** `source ~/.bashrc` を実行しても `rbenv: command not found` になる。
>   * **解決策:** シェルが `bash` 以外（`zsh` など）になっていないか `echo $SHELL` で確認してください。また、一度ターミナルを完全に閉じて開き直すと解決することがあります。

---

## Step 3: Ruby のインストール

### ① 事前確認と分岐
プロジェクトで指定されている Ruby のバージョン（例：`4.0.10` ※実際のプロジェクトの `.ruby-version` ファイルに合わせて読み替えてください）が入っているか確認します。

```bash
ruby -v
```
* **分岐 A:** プロジェクト指定のバージョンと一致している場合 → **Step 4 へ進みます。**
* **分岐 B:** 異なるバージョン、または `command not found` の場合 → **以下のインストール手順を実行します。**

### ② インストールするものの役割
* **Ruby**: Ruby on Rails を動作させるためのプログラミング言語本体です。

### インストール手順
※インストールには数分〜10分程度かかります。

```bash
# 指定バージョンをインストール（例: 4.0.10）
rbenv install 4.0.10

# デフォルトのバージョンとして設定
rbenv global 4.0.10
```

### ③ 完了確認
```bash
ruby -v
which ruby
```
指定したバージョンが表示され、`which ruby` の結果が `/home/<ユーザー名>/.rbenv/shims/ruby` のように `.rbenv` 配下を指していれば完了です。

> **よくあるトラブルと解決策**
> * **症状:** `rbenv install` 時に `definition not found` と表示される。
>   * **解決策:** `ruby-build` が古く新しいバージョンを知らない状態です。`git -C ~/.rbenv/plugins/ruby-build pull` で最新化してから再実行してください。
> * **症状:** `BUILD FAILED` でコンパイルに失敗する。
>   * **解決策:** Step 1 の依存ライブラリ（特に `libyaml-dev` や `libssl-dev`）が不足している可能性が高いです。Step 1 を再実行してください。

---

## Step 4: MySQL のインストールと初期設定

### ① 事前確認と分岐
```bash
mysql --version
```
* **分岐 A:** `mysql  Ver 8.x.x` のように表示された場合 → サービス起動とユーザー認証設定（下記「初期設定」）のみ確認し、問題なければ **Step 5 へ進みます。**
* **分岐 B:** `command not found` と表示された場合 → **以下のインストール手順を実行します。**

### ② インストールするものの役割
* **MySQL**: Webシステムのデータ（ユーザー情報や業務データなど）を永続的に保存・管理するためのリレーショナルデータベース管理システム（RDBMS）です。

### インストール手順
```bash
sudo apt install -y mysql-server
```

### 初期設定（サービス起動と開発用ユーザーの認証設定）
WSL 環境では MySQL サービスが自動起動しない場合があるため、起動コマンドを実行します。また、Ubuntu 標準の MySQL では `root` ユーザーが `sudo` 経由でしか接続できない設定（`auth_socket` 認証）になっているため、Rails から接続できるよう認証設定を変更します。

```bash
# MySQL サービスの起動
sudo service mysql start

# root ユーザーでパスワードなし接続を許可（ローカル開発用）
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY ''; FLUSH PRIVILEGES;"
```

### ③ 完了確認
```bash
sudo service mysql status
```
`active (running)` または `Server version` 等が表示され、さらに以下のコマンドでエラーなく接続できれば完了です（終了時は `exit` または `\q` を入力して Enter）。

```bash
mysql -u root
```

> **他環境（Mac / Linux）での注意事項**
> * **Mac:** `brew install mysql` で導入し、`brew services start mysql` で起動します。Mac の Homebrew 版ではインストール直後から `root` ユーザー（パスワードなし）で接続できるため、上記の `ALTER USER` は不要な場合があります。
> * **Linux (systemd有効環境):** `sudo systemctl enable --now mysql` で自動起動を有効化できます。

> **よくあるトラブルと解決策**
> * **症状:** `mysql -u root` 実行時に `ERROR 1698 (28000): Access denied for user 'root'@'localhost'` と出る。
>   * **解決策:** 上記の `ALTER USER` コマンドが未実行です。`sudo mysql -e "..."` を実行して認証設定を変更してください。
> * **症状:** `ERROR 2002 (HY000): Can't connect to local MySQL server through socket '/var/run/mysqld/mysqld.sock'` と出る。
>   * **解決策:** MySQL が停止しています。WSL 再起動後は毎回 `sudo service mysql start` を実行する必要があります。

---

## Step 5: リポジトリのクローンと VS Code での起動

### ① 事前確認と分岐
すでに開発対象のプロジェクトフォルダが手元（WSL内）にあるか確認します。
* **分岐 A:** すでにクローン済みの場合 → プロジェクトフォルダへ移動し、**Step 6 へ進みます。**
* **分岐 B:** まだ取得していない場合 → **以下の手順を実行します。**

### ② 作業の役割
* **Git Clone**: GitHub 上の共同開発リポジトリを自分の WSL 環境に複製します。
* **WSL 内への配置**: Windows 側のフォルダ（`/mnt/c/...`）ではなく、Linux 側のホームディレクトリ（`~/`）配下に配置することで、Rails のファイル読み込み速度低下やパーミッションエラーを防ぎます。

### 実行手順
```bash
# 作業用ディレクトリを作成して移動
mkdir -p ~/projects
cd ~/projects

# リポジトリをクローン（URLは実際のものに置き換えてください）
git clone git@github.com:<組織名>/<リポジトリ名>.git
cd <リポジトリ名>

# VS Code を WSL 連携モードで起動
code .
```

### ③ 完了確認
VS Code が起動し、画面左下の青い（または緑の）ステータスバーに **`WSL: Ubuntu`** と表示されていれば完了です。以降のコマンドは VS Code 内の統合ターミナル（`` Ctrl + @ `` または `` Ctrl + ` ``）でも実行できます。

> **よくあるトラブルと解決策**
> * **症状:** `git clone` 時に `Permission denied (publickey)` と表示される。
>   * **解決策:** GitHub に SSH 鍵が登録されていないか、WSL 内に秘密鍵がありません。SSH 設定を見直すか、HTTPS URL と Personal Access Token (PAT) を使用してください。
> * **症状:** `code .` を実行しても VS Code が開かない。
>   * **解決策:** Windows 側で VS Code を一度起動し、拡張機能「WSL」がインストールされているか確認してください。

---

## Step 6: Bundler および依存 Gem (Rails 等) のインストール

### ① 事前確認と分岐
プロジェクトディレクトリ内で以下を実行します。
```bash
bundle check
```
* **分岐 A:** `The Gemfile's dependencies are satisfied` と表示された場合 → **Step 7 へ進みます。**
* **分岐 B:** エラーや不足 Gem が表示された場合 → **以下のインストール手順を実行します。**

### ② インストールするものの役割
* **Bundler (`bundle`)**: プロジェクト内の `Gemfile` および `Gemfile.lock` に記載された Rails や MySQL 接続用ライブラリ (`mysql2`) などを、チーム全員で全く同じバージョンで一括インストール・管理するツールです。

### インストール手順
```bash
# プロジェクトディレクトリ内で実行
bundle install
```

### ③ 完了確認
```bash
bundle exec rails -v
```
プロジェクトで指定された Rails のバージョン（例：`Rails 7.x.x` や `Rails 8.x.x`）が表示されれば完了です。

> **よくあるトラブルと解決策**
> * **症状:** `An error occurred while installing mysql2` で止まる。
>   * **解決策:** Step 1 の `libmysqlclient-dev` がインストールされていません。`sudo apt install -y libmysqlclient-dev` を実行してから再度 `bundle install` を試してください。
> * **症状:** `Your Ruby version is x.x.x, but your Gemfile specified y.y.y` と表示される。
>   * **解決策:** プロジェクトが要求する Ruby バージョンと現在のバージョンが異なります。Step 3 に戻り、指定のバージョンをインストールして `rbenv local y.y.y` を実行してください。

---

## Step 7: データベース構築とサーバー起動確認（Pure HTML 描画）

### ① 事前確認と分岐
データベースがすでに作成されているか確認します。
```bash
bundle exec rails db:migrate:status
```
* **分岐 A:** テーブル一覧と `up` ステータスが表示された場合 → データベースは構築済みです。下記の「サーバー起動」のみ実行します。
* **分岐 B:** `Unknown database '...'` と表示された場合 → **以下の手順を実行します。**

### ② 作業の役割
* **`rails db:prepare`**: 開発用データベースの作成、テーブル構造の反映（マイグレーション）、および初期データ（`seeds.rb`）の投入を一括で行います。
* **`rails server`**: ローカル開発用 Web サーバー（Puma）を起動し、ブラウザから Pure HTML 画面にアクセスできる状態にします。

### 実行手順
```bash
# データベースの作成とマイグレーション
bundle exec rails db:prepare

# Webサーバーの起動
bundle exec rails server
```

### ③ 完了確認
1. ターミナルに `Listening on http://127.0.0.1:3000` と表示されることを確認します。
2. Windows 側のブラウザ（Chrome や Edge）を開き、URL バーに以下を入力します。  
   `http://localhost:3000`
3. アプリケーションの画面（Pure HTML）が正常に描画されれば、**環境構築はすべて完了です！**
4. サーバーを停止する場合は、ターミナル上で `Ctrl + C` を押します。

> **よくあるトラブルと解決策**
> * **症状:** `rails db:prepare` で `Mysql2::Error::ConnectionError: Access denied for user ...` と表示される。
>   * **解決策:** `config/database.yml` にパスワード認証の設定が書かれている場合があります。チームの README を確認し、`.env` ファイルの作成や MySQL ユーザーへのパスワード設定（`ALTER USER 'root'@'localhost' IDENTIFIED BY '...';`）を行ってください。
> * **症状:** `Address already in use - bind(2) for "127.0.0.1" port 3000` と表示される。
>   * **解決策:** すでに別のプロセスがポート 3000 を使用しています。別のターミナルで起動している Rails を終了するか、`-p 3001` を付けて別ポートで起動してください。

---

## 付録：共同開発時の日常的な起動・作業フロー

PC を再起動した翌日以降、開発を再開する際は以下のコマンドを実行します。

```bash
# 1. MySQL の起動（WSL再起動後は毎回必要）
sudo service mysql start

# 2. プロジェクトフォルダへ移動
cd ~/projects/<リポジトリ名>

# 3. 最新のソースコードを取得
git pull origin main

# 4. 追加されたGemやDB変更があれば反映
bundle install
bundle exec rails db:migrate

# 5. サーバー起動
bundle exec rails server
```