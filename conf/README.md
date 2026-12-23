# Grafana CSVサンプル設定

このフォルダーには、Grafanaの設定と5種類のローカルCSVサンプルがあります。Grafanaは既定のポート `http://localhost:3000` で起動し、CSVファイルは別のHTTPサーバーを介さずにディスクから直接読み込みます。

## ダウンロードから起動まで（Windows）

1. [Grafanaのダウンロードページ](https://grafana.com/grafana/download)からWindows用ZIPをダウンロードします。この設定はGrafana `13.4.1` で確認しています。
2. ZIPを `C:\Grafana` に展開します。
3. 展開先の中に、この設定リポジトリをcloneします。Grafanaの展開先は既にファイルがあるため、clone先にはその中の空のサブフォルダーを指定します。

   ```powershell
   $GrafanaHome = 'C:\Grafana'
   $ConfigRepo = Join-Path $GrafanaHome 'grafana-conf'
   $RepoUrl = 'https://github.com/amatsu4510/graphana.git'
   git clone $RepoUrl $ConfigRepo
   ```

   clone後は次の構成になります。

   ```text
   C:\Grafana\
   ├─ bin\                 # ダウンロードしたGrafana本体
   ├─ conf\                # 実行時に使う設定
   └─ grafana-conf\        # Git cloneした開発用リポジトリ
      └─ conf\             # Git管理する設定とCSVサンプル
   ```

4. cloneしたリポジトリの `conf` をGrafanaの展開先にコピーします。

   ```powershell
   Copy-Item -Path (Join-Path $ConfigRepo 'conf') -Destination $GrafanaHome -Recurse -Force
   ```

5. Grafana本体側にコピーされた起動BATを実行し、ブラウザーで `http://localhost:3000` を開きます。

   ```powershell
   & (Join-Path $GrafanaHome 'conf\start-grafana.bat')
   ```

   **Dashboards > CSV > CSV Sample Switcher** を開くと、CSVファイルを選択できます。プラグインが未導入の場合、初回起動時にダウンロードするためインターネット接続が必要です。

設定を変更した場合は、Git管理する `grafana-conf\conf` を編集し、Grafana本体側の `conf` に再コピーしてください。Gitの操作（`git status`、`git commit`、`git push origin main`）は `C:\Grafana\grafana-conf` で行います。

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
