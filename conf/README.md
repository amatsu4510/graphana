# Grafana CSVサンプル設定

このフォルダーには、Grafanaの設定と5種類のローカルCSVサンプルがあります。Grafanaは既定のポート `http://localhost:3000` で起動し、CSVファイルは別のHTTPサーバーを介さずにディスクから直接読み込みます。

## ダウンロードから起動まで（Windows・コピー不要）

GrafanaのZIPを展開したフォルダーを、そのままGitの作業ツリーとして使います。展開先は空ではないため、そこへ直接 `git clone` はできません。代わりに、そのフォルダー内でGitを初期化して、このリポジトリをremoteとして登録します。

1. [Grafanaのダウンロードページ](https://grafana.com/grafana/download)からWindows用ZIPをダウンロードします。この設定はGrafana `13.4.1` で確認しています。
2. ZIPを新しいフォルダー `C:\Grafana` に展開します。
3. PowerShellで以下を実行します。`git checkout -f` は、リポジトリで管理している `.gitignore` と `conf` をリポジトリ版に置き換えます。既存のconf設定を残す必要がある場合は、先に退避してください。

   ```powershell
   Set-Location 'C:\Grafana'
   git init
   git remote add origin 'https://github.com/amatsu4510/graphana.git'
   git fetch origin
   git checkout -f -B main origin/main
   ```

   GitLabを使う場合は、GitLabにSSH公開鍵を登録してリポジトリへのアクセス権を設定したうえで、remote URLをSSH形式にします。初回からGitLabを使う場合は、上の `git remote add origin` を次の行に置き換えてください。

   ```powershell
   git remote add origin 'ssh://git@gitlab.com/グループ名/リポジトリ名.git'
   ```

   すでにGitHubの `origin` を追加済みの場合は、`git fetch origin` の前にURLを変更します。

   ```powershell
   git remote set-url origin 'ssh://git@gitlab.com/グループ名/リポジトリ名.git'
   git fetch origin
   ```

   GitLab側には、このリポジトリの内容と `main` ブランチが用意されている必要があります。URLを変更してもGitHubからGitLabへリポジトリの内容はコピーされません。GitLabがセルフホストの場合は、`gitlab.com` をGitLabサーバーのホスト名に置き換えてください。

4. 展開先の `conf` がGit管理されるようになったら、起動BATを実行します。設定ファイルのコピーは不要です。

   ```powershell
   & 'C:\Grafana\conf\start-grafana.bat'
   ```

5. ブラウザーで `http://localhost:3000` を開き、**Dashboards > CSV > CSV Sample Switcher** からCSVを選択します。プラグインが未導入の場合、初回起動時にダウンロードするためインターネット接続が必要です。

以降は `C:\Grafana` がGitリポジトリのルートです。設定を変更したら、その場で `git status`、`git commit`、`git push origin main` を実行できます。更新を取り込む場合は `git pull --ff-only` を実行してください。GitLabを使う場合も同じコマンドですが、`origin` の接続先はGitLabになります。

## Grafana ZIPのフォルダーとファイル

Grafana `13.4.1` のZIPを展開すると、主に次のフォルダーとファイルが含まれます。Grafana本体と実行中に生成されるデータはGit管理せず、設定とサンプルだけを `conf` に置いています。

| パス | 内容 |
| --- | --- |
| `bin\grafana.exe` | Windows版Grafanaの実行ファイル。`server` コマンドでWebサーバーを起動します。 |
| `conf\` | 設定ファイルとプロビジョニング設定を格納します。INI設定と `ldap.toml` などのLDAP設定例に加え、`provisioning\` があります。 |
| `conf\provisioning\` | YAML/JSONでデータソース、ダッシュボード、アラート、プラグイン、アクセス制御などを定義し、Grafanaに自動登録する場所です。 |
| `data\` | 実行時データの保存先です。SQLiteデータベース `grafana.db`、ログ、CSVなど追加インストールしたプラグイン (`plugins\`)、同梱プラグイン (`plugins-bundled\`)、画像やPDFなどが作成・保存されます。 |
| `docs\` | Grafanaのドキュメント関連ファイルです。 |
| `packaging\` | Linuxパッケージ、Docker、サービス起動用ラッパーなど、配布・パッケージング用のファイルです。 |
| `data\plugins-bundled\` | Grafana配布物に同梱されたプラグインです。 |
| `public\` | Grafanaの画面表示に使うJavaScript、画像、フォント、メールテンプレートなどの静的ファイルです。 |
| `Dockerfile` | Grafanaをコンテナーイメージとして構築するための定義ファイルです。 |
| `LICENSE`、`NOTICE.md` | ライセンスおよび著作権表示です。 |
| `README.md` | Grafana配布物についての説明です。 |
| `VERSION` | Grafanaのバージョン番号です。この環境では `13.4.1` です。 |

`data\` は起動や利用によって内容が変わるため、Gitに含めないでください。このリポジトリの `.gitignore` は、ルートの `.gitignore` と `conf\` だけをGit管理する設定です。

`conf\ldap.toml` と `conf\ldap_multiple.toml` はLDAP認証の設定例です。このサンプル環境ではLDAP認証を有効化していないため、CSV表示には使いません。`conf\provisioning\` にはGrafana配布物のサンプル設定もあります。CSVダッシュボードとデータソースの実設定は、後述の `csv-sample.yaml`、`csv-sample.json`、`csv-local.yaml` です。

## INI設定ファイル

Grafanaの基本設定は `conf\defaults.ini` に定義されています。このファイルはGrafana配布物の既定値なので編集せず、変更したい値だけを `conf\custom.ini` に記載します。Grafanaは既定値を読み込んだうえで `custom.ini` の指定を適用します。例えば、この環境のHTTPポート `3000` は `defaults.ini` の `[server]` セクションの既定値です。`custom.ini` ではポートを変更していません。

| ファイル | 役割 |
| --- | --- |
| `conf\defaults.ini` | Grafanaの既定設定一式です。`[paths]` はデータ・ログ・プラグイン・プロビジョニングの保存場所、`[server]` はHTTP/HTTPSや待受ポート・URL、`[database]` はDB接続、`[security]` と `[auth]` はセキュリティや認証、`[log]` はログの設定などを定義します。項目数が多いため、変更値は `custom.ini` に限定してください。 |
| `conf\custom.ini` | この環境で追加・上書きする設定です。現在はCSVプラグインのローカルファイル読み込み許可と、起動時のプラグイン導入だけを設定しています。 |
| `conf\sample.ini` | 設定項目の記述例です。Grafanaが通常の起動時に自動で読み込む設定ファイルではありません。 |

`custom.ini` の内容は次のとおりです。

```ini
[plugin.marcusolsson-csv-datasource]
allow_local_mode = true

[plugins]
preinstall_sync = marcusolsson-csv-datasource@1.0.8
```

- `[plugin.marcusolsson-csv-datasource]` は、このCSVデータソースプラグイン専用の設定セクションです。
- `allow_local_mode = true` は、CSVファイルをGrafanaサーバーのローカルディスクから読む機能を許可します。読み込み対象の場所は起動BATが `GRAFANA_CSV_DIR` で渡します。
- `[plugins]` はGrafana全体のプラグイン設定です。`preinstall_sync` は指定したプラグインが使える状態になるまで、プロビジョニングを進めずにインストールを待ちます。
- `marcusolsson-csv-datasource@1.0.8` はインストールするプラグインIDとバージョンです。未導入の初回起動ではダウンロードのためインターネット接続が必要です。

## このリポジトリのGrafana設定

| パス | 役割 |
| --- | --- |
| `conf\start-grafana.bat` | Grafanaのルートをホームパスに設定し、CSVディレクトリの環境変数を設定して `bin\grafana.exe server` を起動します。 |
| `conf\provisioning\datasources\csv-local.yaml` | `CSV Local` データソースを登録し、ローカルCSVを既定のデータソースにします。 |
| `conf\provisioning\dashboards\csv-sample.yaml` | `CSV Sample` ダッシュボードフォルダーと、ファイルからダッシュボードを読み込む場所を指定します。 |
| `conf\provisioning\dashboards\csv-sample.json` | CSVファイルを選択する変数と、選択したCSVを時系列グラフに表示するパネルを定義します。 |
| `conf\csv\` | ダッシュボードで切り替えて表示する5つのCSVサンプルです。 |

## Grafanaの起動

[`start-grafana.bat`](./start-grafana.bat) を実行してください。`GRAFANA_CSV_DIR` にこのフォルダー内の `csv` ディレクトリを設定し、Grafanaのインストール先をホームパスとして起動します。

## CSVプラグインとデータソース

[`custom.ini`](./custom.ini) では、CSVデータソースプラグインによるローカルファイルの読み込みを許可し、`marcusolsson-csv-datasource` バージョン `1.0.8` をプロビジョニング前に同期的にインストールします。プラグインの初回インストールにはインターネット接続が必要です。インストール後、CSVファイルはローカルから読み込まれます。

[`provisioning/datasources/csv-local.yaml`](./provisioning/datasources/csv-local.yaml) で、`GRAFANA_CSV_DIR` が示すディレクトリをデータソースとして設定しています。

## サンプルダッシュボード

**Dashboards > CSV > CSV Sample Switcher** を開き、画面上部の **CSVファイル** メニューから次のCSVを切り替えます。

- `temperature.csv`
- `humidity.csv`
- `cpu_usage.csv`
- `website_visitors.csv`
- `sales.csv`

各サンプルは `timestamp,value` の列を使用します。サンプルを追加する場合は、同じ列構成のCSVを `csv` フォルダーに置き、ファイル名を [`provisioning/dashboards/csv-sample.json`](./provisioning/dashboards/csv-sample.json) の選択肢に追加してください。

## Gitの対象範囲

リポジトリ直下の `.gitignore` により、Gitの対象は `.gitignore` と `conf` フォルダーのみに制限されています。`conf/defaults.ini` は変更していません。初期設定のremoteは `https://github.com/amatsu4510/graphana.git` です。GitLabを使う場合の切り替え方法は、上の手順を参照してください。変更をcommitした後、`git push origin main` でpushできます。

CSVデータソースプラグインは非推奨で、公式サポートは **2027年2月1日** に終了します。
