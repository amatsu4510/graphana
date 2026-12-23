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

4. 展開先の `conf` がGit管理されるようになったら、起動BATを実行します。設定ファイルのコピーは不要です。

   ```powershell
   & 'C:\Grafana\conf\start-grafana.bat'
   ```

5. ブラウザーで `http://localhost:3000` を開き、**Dashboards > CSV > CSV Sample Switcher** からCSVを選択します。プラグインが未導入の場合、初回起動時にダウンロードするためインターネット接続が必要です。

以降は `C:\Grafana` がGitリポジトリのルートです。設定を変更したら、その場で `git status`、`git commit`、`git push origin main` を実行できます。更新を取り込む場合は `git pull --ff-only` を実行してください。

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

リポジトリ直下の `.gitignore` により、Gitの対象は `.gitignore` と `conf` フォルダーのみに制限されています。`conf/defaults.ini` は変更していません。このリポジトリのremoteは `https://github.com/amatsu4510/graphana.git` です。変更をcommitした後、`git push origin main` でpushできます。

CSVデータソースプラグインは非推奨で、公式サポートは **2027年2月1日** に終了します。
