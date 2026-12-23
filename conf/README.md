# Grafana CSV sample setup

This folder contains the Grafana configuration and five local CSV examples. Grafana runs on its default port, `http://localhost:3000`; CSV files are read directly from disk, with no separate HTTP server.

## Start Grafana

Run [`start-grafana.bat`](./start-grafana.bat). It sets `GRAFANA_CSV_DIR` to this folder's `csv` directory, then starts Grafana with this installation as its home path.

## CSV plugin and datasource

[`custom.ini`](./custom.ini) enables local-file access for the CSV datasource plugin and installs `marcusolsson-csv-datasource` version `1.0.8` synchronously before provisioning. The first installation requires internet access; after the plugin is installed, the CSV files are local.

[`provisioning/datasources/csv-local.yaml`](./provisioning/datasources/csv-local.yaml) configures the datasource to use the directory supplied by `GRAFANA_CSV_DIR`.

## Sample dashboard

Open **Dashboards > CSV > CSV Sample Switcher**. Use the **CSVファイル** dropdown to switch between:

- `temperature.csv`
- `humidity.csv`
- `cpu_usage.csv`
- `website_visitors.csv`
- `sales.csv`

The samples share the columns `timestamp,value`. To add a sample, put another CSV with those columns in `csv` and add its filename to the variable options in [`provisioning/dashboards/csv-sample.json`](./provisioning/dashboards/csv-sample.json).

## Git scope

The repository-root `.gitignore` excludes everything except `.gitignore` and this `conf` directory. `conf/defaults.ini` is kept unchanged.

The CSV datasource plugin is deprecated and its support ends on **February 1, 2027**. Configure a Git remote before pushing this repository.
