# Grafana環境構築とGitLab運用

## このGitHubリポジトリの位置づけ

このGitHub環境は、Grafana本体をGitで配布するためではなく、**社内GitLabを使ってGrafanaを管理する方法の参考例**です。実際のオフライン環境では、このリポジトリをclone/importせず、社内GitLabに独自の設定リポジトリを作成してください。

オフライン環境に既にある独自の `conf` を正本として、そのままGitLabに登録します。このREADME後半のINI・CSV設定はこのGitHub環境のサンプルなので、既存の `conf` に上書き・追加しないでください。Grafana本体のZIPや必要なプラグインはNASなどから用意し、GitLabでは主に設定を管理します。

## 管理するものと保存する内容

| 管理するもの | 保存する内容 |
| --- | --- |
| ダッシュボードJSON（GitLab） | パネル、配置、クエリ、変数など。UIで編集した後にエクスポートして管理します。 |
| データソースYAML（GitLab） | データソースの種類、UID、接続先など。パスワードなどの秘密情報は環境変数等で別管理します。 |
| GrafanaオフラインZIP（NAS） | Grafana本体と、対応するバージョンのプラグイン。バージョン別に保管します。 |
| Grafana内部DB（SQLite / PostgreSQL） | Grafanaの実行時データベース。UIで保存した変更（JSONへ未エクスポートのもの）、ユーザー・チーム・権限、ユーザーごとの設定、APIキーなどを保持します。 |

ここで「JSON/YAMLだけでは管理できない」とは、上記のダッシュボードJSONとデータソースYAMLだけでは、ユーザーや権限、APIキーなどを定義・復元できないという意味です。注釈の記録などもダッシュボードJSONには含まれません。一方、アラートなど別のGrafana機能には専用のプロビジョニング設定があります。ダッシュボードやデータソースの定義はGitLab上のファイルを正本とし、Grafana内部DBは実行時の保存先として扱います。

## バッチファイルの役割

| ファイル | 役割・使い方 |
| --- | --- |
| `setup-grafana.bat` | NASから選んだZIPのコピーと同じ作業フォルダーに置いて実行します。ZIPを `C:\Grafana` に展開し、GitLabから設定を取得します。 |
| `conf\start-grafana.bat` | Grafanaを起動します。初回登録時にまだない場合は新しく作成し、他の人はセットアップ後にこのファイルを実行します。 |

`setup-grafana.bat` は既存の `C:\Grafana` があってもZIPを展開し、GitLab管理下の `.gitignore` と `conf` をチェックアウトで置き換えます。大切な既存ファイルがある場合は、実行前に退避してください。

## NASでGrafana本体をバージョン別に保管する

Grafana本体のZIPはGitに登録せず、NASにバージョンごとのフォルダーを作って保管します。既存のZIPは上書きせず、更新時は新しいバージョンのフォルダーを追加します。

```text
\\NAS\share\Grafana\
  13.4.1\<13.4.1用オフラインZIP（必要なプラグイン同梱）>
  13.5.0\<13.5.0用オフラインZIP（必要なプラグイン同梱）>
```

セットアップ時は使用するバージョンを選び、そのZIPを作業用フォルダーへコピーします。GitLabから取得した `setup-grafana.bat` も同じ作業用フォルダーに置き、そこから実行してください。バッチはZIPを `C:\Grafana` に移動して展開するため、**NASに保管した原本のZIPと同じフォルダーから直接実行しないでください**。作業用フォルダーにはZIPを1つだけ置きます。

Grafanaの更新時は、新しいZIPを別フォルダーに追加して設定との組み合わせを確認し、使用中のGrafanaバージョンをGitLabのREADMEやNASの管理表に記録します。以前のZIPは削除せずに残しておけば、必要なときに旧バージョンへ戻せます。

オフライン環境で使うプラグインは、インターネット接続できる環境でGrafanaのZIPと対応するプラグインZIPを用意し、オフライン用Grafana ZIPにあらかじめ含めてからNASへ保存します。Grafana ZIPを展開し、`defaults.ini` の `[paths] plugins` で指定された場所（標準では `data\plugins`）へプラグインを展開して、`bin` などがZIPのルートにある構成で再圧縮します。Grafana本体とプラグインのバージョンを確認してテストし、NASにはバージョン別に保管してください。配布時はこのオフライン用ZIPを使い、元のZIPは上書きしません。プラグインの署名や互換性も確認してください。

プラグインを `conf` に記述するだけではオフライン端末へ本体は届きません。サンプル `custom.ini` の `preinstall_sync` はオンラインでの取得を前提とするため、そのまま使わず、オフライン用ZIPに含めたプラグインを起動時に外部から取得しようとしない設定になっていることを確認します。詳しくは[Grafana公式のオフライン環境向けプラグイン導入手順](https://grafana.com/docs/grafana/latest/administration/plugin-management/plugin-install/#install-a-plugin-in-air-gapped-environment)を参照してください。

## 初回：オフライン環境のGitLabに登録する

1. 社内GitLabで空のプロジェクトを作成します。READMEなどは初期作成せず、SSH接続する端末の公開鍵をGitLabに登録します。
2. 既にGrafanaを展開して独自の `conf` がある環境を使います。この既存の `conf` は上書き・置き換えず、そのままGitLabに登録します。Grafana ZIPを既存フォルダーに重ねて展開しないでください。
3. エディターでGrafanaルートの `.gitignore` と `setup-grafana.bat` を作成し、次の内容を書き込みます。既存の `conf` 設定ファイルは変更せず、まだない起動用の `conf\start-grafana.bat` だけ新規作成します。

   `.gitignore`:

   ```gitignore
   # Keep only Grafana configuration and its bootstrap script in Git.
   *
   !.gitignore
   !setup-grafana.bat
   !conf/
   !conf/**
   ```

   `setup-grafana.bat`:

   ```bat
   @echo off
   setlocal
   set "GRAFANA_ROOT=C:\Grafana"

   set "ZIP_PATH="
   for %%I in ("%~dp0*.zip") do if not defined ZIP_PATH if exist "%%~fI" set "ZIP_PATH=%%~fI"
   if not defined ZIP_PATH goto :error
   for %%I in ("%ZIP_PATH%") do set "ZIP_NAME=%%~nxI"

   if exist "%GRAFANA_ROOT%\." echo Existing folder will be reused; extraction may overwrite matching files.
   if not exist "%GRAFANA_ROOT%\" mkdir "%GRAFANA_ROOT%"
   if errorlevel 1 goto :error
   set "ZIP_DEST=%GRAFANA_ROOT%\%ZIP_NAME%"
   if /I not "%ZIP_PATH%"=="%ZIP_DEST%" (
       if exist "%ZIP_DEST%" goto :error
       move "%ZIP_PATH%" "%ZIP_DEST%"
       if errorlevel 1 goto :error
   )

   set "GRAFANA_ZIP=%ZIP_DEST%"
   powershell.exe -NoProfile -Command "Expand-Archive -LiteralPath $env:GRAFANA_ZIP -DestinationPath $env:GRAFANA_ROOT -Force"
   if errorlevel 1 goto :error
   if not exist "%GRAFANA_ROOT%\bin\grafana.exe" goto :error

   cd /d "%GRAFANA_ROOT%"
   git init
   if errorlevel 1 goto :error
   set "REMOTE_URL="
   set /p "REMOTE_URL=GitLab remote URL (without quotes): "
   if not defined REMOTE_URL goto :error
   git remote get-url origin >nul 2>&1
   if errorlevel 1 git remote add origin "%REMOTE_URL%"
   if errorlevel 1 goto :error
   git remote set-url origin "%REMOTE_URL%"
   if errorlevel 1 goto :error
   git fetch origin
   if errorlevel 1 goto :error
   echo WARNING: checkout -f replaces repository-managed .gitignore and conf files.
   git checkout -f -B main origin/main
   if errorlevel 1 goto :error

   echo Setup complete. Start Grafana with conf\start-grafana.bat.
   git status --short --branch
   pause
   exit /b 0

   :error
   echo Setup failed. Check the output above.
   pause
   exit /b 1
   ```

   新規作成する `conf\start-grafana.bat`:

   ```bat
   @echo off
   setlocal

   set "GRAFANA_ROOT=%~dp0.."
   set "GRAFANA_CSV_DIR=%~dp0csv"
   pushd "%GRAFANA_ROOT%" || exit /b 1

   "%GRAFANA_ROOT%\bin\grafana.exe" server --homepath "%GRAFANA_ROOT%"
   set "EXIT_CODE=%ERRORLEVEL%"

   popd
   exit /b %EXIT_CODE%
   ```

4. GitLabのプロジェクト画面にあるSSH URLを使って、GrafanaルートをGitリポジトリにして初回pushします。

   ```powershell
   Set-Location 'C:\Grafana'
   git init
   git branch -M main
   git remote add origin 'ssh://git@gitlab.example.local/group/project.git'
   git add .gitignore setup-grafana.bat conf
   git commit -m "Add Grafana configuration"
   git push -u origin main
   ```

   `gitlab.example.local/group/project.git` は実際のGitLab SSH URLに置き換えてください。GitLab側の `main` に設定ファイルを登録した後は、GitLabを設定の正本として更新します。

## 他の人の環境を作成

1. NASのバージョン別フォルダーから使うGrafanaのWindows ZIPを作業用フォルダーへコピーし、GitLabに登録した `setup-grafana.bat` も同じフォルダーに置きます。ZIPは展開しません。NASに保管した原本は使わないでください。
2. Git for WindowsとWindows標準のPowerShellがある端末から、NAS上の `setup-grafana.bat` を実行します。
3. 社内GitLabのSSH URLをクォートなしで入力します。バッチは隣のZIPを `C:\Grafana` に移動して展開し、GitLabから `main` と設定ファイルを取得します。`C:\Grafana` がなければ作成します。
4. `C:\Grafana\conf\start-grafana.bat` でGrafanaを起動し、`http://localhost:3000` を開きます。**Dashboards > CSV > CSV Sample Switcher** からCSVを選択します。

ZIPはバッチと同じフォルダーに1つだけ置いてください。既存の `C:\Grafana` ではZIP展開で同名ファイルが上書きされ、checkoutで管理対象の `.gitignore` と `conf` が置き換わるため、残したい設定は事前に退避してください。

## GrafanaのUIで編集し、JSONをGitで管理する

1. GrafanaのUIでダッシュボードを編集し、変更を保存します。編集には対象ダッシュボードへの編集権限が必要です。プロビジョニングされたダッシュボードの場合は、プロバイダー設定で `editable: true` になっていることを確認します。
2. ダッシュボードの **Export > Export as code** を開き、既存のファイルプロビジョニングで使える **Classic** モデルのJSONをダウンロードします。UI上の名称はGrafanaのバージョンで異なる場合があります。
3. ダウンロードしたJSONで、対応するGit管理下のファイルを更新します。例: `conf\provisioning\dashboards\csv-sample.json`。データソースUIDなど、既存のYAML設定との整合性も確認します。
4. Grafanaのルートで差分を確認し、変更したJSONだけをGitLabにcommit/pushします。

   ```powershell
   Set-Location 'C:\Grafana'
   git status --short
   git diff -- conf\provisioning\dashboards\csv-sample.json
   git add conf\provisioning\dashboards\csv-sample.json
   git commit -m "Update Grafana dashboard"
   git push
   ```

UIでの保存内容はGrafanaのDBに保存されますが、プロビジョニング元のJSONファイルは自動更新されません。エクスポートしたJSONをGitLabへ反映する前に設定の再読み込みや再配布をすると、JSON側の内容に戻ることがあります。実際の環境では、該当ダッシュボードのプロバイダー設定と保存先パスを確認してください。JSONには主にダッシュボードの構成が入り、データソースの認証情報やプラグイン本体は別管理です。

詳しくは[Grafana公式のダッシュボードJSONエクスポート手順](https://grafana.com/docs/grafana/latest/visualizations/dashboards/share-dashboards-panels/#export-a-dashboard-as-code)を参照してください。

## Grafana ZIPの主なフォルダーとファイル

この説明はGrafana `13.4.1` のWindows ZIPを基準にしています。

| パス | 内容 |
| --- | --- |
| `bin\grafana.exe` | Windows版Grafanaの実行ファイルです。 |
| `conf\` | `defaults.ini` などの設定、LDAP設定例、プロビジョニング設定を格納します。 |
| `conf\provisioning\` | YAML/JSONでデータソース、ダッシュボード、アラートなどを自動登録する設定です。 |
| `data\` | SQLiteデータベース、ログ、プラグイン、画像、PDFなどの実行時データです。Gitには登録しません。 |
| `data\plugins-bundled\` | Grafana配布物に同梱されたプラグインです。 |
| `docs\` | Grafanaのドキュメント関連ファイルです。 |
| `packaging\` | Linuxパッケージ、Docker、サービス起動用の配布ファイルです。 |
| `public\` | Grafana画面のJavaScript、画像、フォントなどの静的ファイルです。 |
| `Dockerfile` | Grafanaコンテナーイメージの構築定義です。 |
| `LICENSE`、`NOTICE.md`、`README.md`、`VERSION` | ライセンス、配布物の説明、バージョン情報です。 |

## INI設定

Grafanaの基本設定は `conf\defaults.ini` です。配布物の既定値なので編集せず、追加・変更する値は `conf\custom.ini` に記載します。`http://localhost:3000` のポートは `defaults.ini` の `[server]` の既定値です。

| ファイル | 役割 |
| --- | --- |
| `defaults.ini` | `[paths]`、`[server]`、`[database]`、`[security]`、`[auth]`、`[log]` などGrafanaの既定設定です。 |
| `custom.ini` | この環境固有の設定を上書きします。 |
| `sample.ini` | 設定項目の例です。通常の起動では自動で読み込まれません。 |

この作業ツリーのサンプル `custom.ini` は、CSVプラグインのローカルファイル読み込みを許可し、バージョン `1.0.8` を起動時にインストールします。プラグインの取得にはインターネット接続が必要なため、これはサンプルの説明であり、社内の既存 `custom.ini` に追記する指示ではありません。オフライン環境では、上記のとおりプラグインを含めたGrafana ZIPを準備し、起動時の設定も確認してください。

```ini
[plugin.marcusolsson-csv-datasource]
allow_local_mode = true

[plugins]
preinstall_sync = marcusolsson-csv-datasource@1.0.8
```

## この作業ツリーのサンプルconf

以下はこの作業ツリーのサンプル `conf` の内容です。社内の既存confに同じファイルがない場合でも、サンプルを新たに作る必要はありません。

| サンプルのパス | 役割 |
| --- | --- |
| `conf\custom.ini` | CSVプラグインの設定と起動時インストール指定です。 |
| `conf\start-grafana.bat` | `GRAFANA_CSV_DIR` を設定してGrafanaを起動します。 |
| `conf\provisioning\datasources\csv-local.yaml` | `CSV Local` データソースを登録します。 |
| `conf\provisioning\dashboards\csv-sample.yaml` | CSVダッシュボードの読み込み場所を指定します。 |
| `conf\provisioning\dashboards\csv-sample.json` | CSV切り替え変数と時系列グラフを定義します。 |
| `conf\csv\` | ダッシュボードで切り替える5つのCSVサンプルです。 |

サンプルCSVは `temperature.csv`、`humidity.csv`、`cpu_usage.csv`、`website_visitors.csv`、`sales.csv` です。各ファイルは `timestamp,value` の列を使います。CSVを追加する場合は、ファイルを `conf\csv\` に置き、`csv-sample.json` の選択肢にも追加します。

CSVデータソースプラグインは非推奨で、公式サポートは **2027年2月1日** に終了します。

## おまけ: SQLiteからPostgreSQLへ切り替える場合

以下はあくまで参考例です。実際に適用する際は、使用するGrafanaのバージョン、DBやテーブルの仕様、既存設定、認証・TLS方針を確認し、環境の仕様に合わせて実装してください。例をそのまま適用しないでください。

PostgreSQLへの切り替えには、Grafana自身が使う**内部DB**を変える場合と、ダッシュボードが読む**データソース**をPostgreSQLに変える場合があります。この2つは別の変更です。

### Grafana内部DBを切り替える場合

Grafana内部DBをPostgreSQLにすると、複数のGrafanaサーバーで状態を共有する構成にしやすくなり、UIで保存したダッシュボードなども共有できます。ただし、同じGrafanaサーバーを複数人で使うだけならSQLiteでも共有でき、PostgreSQLへの切り替えは必須ではありません。また、同時編集の競合がなくなるわけではありません。ダッシュボードやデータソースをJSON/YAMLで管理する場合、設定ファイルを正本にする運用には内部DBの変更は特に必要ありません。

1. Grafanaを停止し、現在の `data\grafana.db` と `conf` をバックアップします。移行中はSQLiteのバックアップを削除しないでください。
2. PostgreSQLサーバーを用意し、Grafanaから接続できることを確認します。Grafana用のデータベースとユーザーを作り、必要な権限を設定します。
3. `conf\custom.ini` の `[database]` に接続先を設定します。`defaults.ini` は変更しません。

   ```ini
   [database]
   type = postgres
   host = postgres-host:5432
   name = grafana
   user = grafana
   password = $__env{GF_DATABASE_PASSWORD}
   ```

   `postgres-host` は実際のサーバー名に置き換えます。`GF_DATABASE_PASSWORD` はGrafanaを起動する環境に設定し、パスワード自体はGitに登録しないでください。TLSが必要な環境では、Grafana公式設定に従ってSSL関連項目も設定します。
4. 検証環境で起動し、PostgreSQLへの接続とダッシュボード・データソースなどを確認してから本番環境へ適用します。設定変更だけではSQLite内の既存データはPostgreSQLへコピーされず、PostgreSQL側は新しいGrafana用DBとして初期化されます。
5. 既存のユーザー、ダッシュボード、注釈なども引き継ぐ場合は、利用中のGrafanaバージョンに対応した移行方法を別途選び、必ずバックアップから検証します。`conf` からプロビジョニングされる設定は再作成できますが、SQLite内のすべての状態が自動で移るわけではありません。問題があればGrafanaを停止し、SQLiteの設定に戻してバックアップから復旧します。

ダッシュボードJSONで復元できるのは、主にパネル・配置・クエリなどのダッシュボード構成です。データソースやプラグインは別途用意し、ユーザー・権限・注釈などのDB内データもJSONだけでは復元できません。データソースの接続情報や秘密情報も別途設定してください。

データベース設定の詳細は[Grafana公式ドキュメント](https://grafana.com/docs/grafana/latest/setup-grafana/configure-grafana/#database)を参照してください。

### ダッシュボードの参照先もPostgreSQLに変える場合

これはGrafana内部DBの切り替えとは別の変更です。ダッシュボードのデータ取得先をPostgreSQLにするには、データソースYAMLに接続先を定義するだけでなく、各パネルのデータソースUIDとクエリもPostgreSQLのテーブル・列に合わせて変更します。SQLite用データソースプラグインなどを使っていた場合、クエリの書き換えも必要です。

例として、`conf\provisioning\datasources\metrics-postgres.yaml` に次のデータソースを定義します。`PG_PASSWORD` はGrafanaの起動環境に設定し、パスワードをYAMLやGitに直接書かないでください。

```yaml
apiVersion: 1
datasources:
  - name: Metrics PostgreSQL
    uid: metrics-postgres
    type: postgres
    access: proxy
    url: postgres-host:5432
    user: grafana_reader
    database: metrics
    secureJsonData:
      password: $PG_PASSWORD
```

パネル側も同じUIDのデータソースを参照し、テーブル名・列名に合わせたPostgreSQLクエリにします。次の例は `metrics` テーブルに `measured_at` と `value` 列がある想定です。

```json
{
  "datasource": {
    "type": "postgres",
    "uid": "metrics-postgres"
  },
  "targets": [
    {
      "refId": "A",
      "format": "time_series",
      "rawSql": "SELECT measured_at AS \"time\", value FROM metrics WHERE $__timeFilter(measured_at) ORDER BY measured_at"
    }
  ]
}
```

接続先のホスト、DB名、テーブル・列名、SQL関数などは実際のPostgreSQL環境に合わせます。現在のサンプルダッシュボードはCSVプラグイン用なので、PostgreSQLへ変更する場合はCSV用のパネルクエリも書き換えます。Grafana内部DBだけをPostgreSQLへ切り替える場合は、このデータソース・パネルの変更は不要です。[データソースのプロビジョニング](https://grafana.com/docs/grafana/latest/administration/provisioning/#data-sources)も参照してください。
