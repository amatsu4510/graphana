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
