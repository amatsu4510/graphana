# Grafana CSVサンプル設定

このフォルダーには、Grafanaの設定と5種類のローカルCSVサンプルがあります。Grafanaは既定のポート `http://localhost:3000` で起動し、CSVファイルは別のHTTPサーバーを介さずにディスクから直接読み込みます。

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

リポジトリ直下の `.gitignore` により、Gitの対象は `.gitignore` と `conf` フォルダーのみに制限されています。`conf/defaults.ini` は変更していません。

CSVデータソースプラグインは非推奨で、公式サポートは **2027年2月1日** に終了します。pushするには、Gitのリモートリポジトリを設定してください。
