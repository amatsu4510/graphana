@echo off
setlocal

set "GRAFANA_ROOT=%~dp0.."
set "GRAFANA_CSV_DIR=%~dp0csv"
pushd "%GRAFANA_ROOT%" || exit /b 1

"%GRAFANA_ROOT%\bin\grafana.exe" server --homepath "%GRAFANA_ROOT%"
set "EXIT_CODE=%ERRORLEVEL%"

popd
exit /b %EXIT_CODE%
