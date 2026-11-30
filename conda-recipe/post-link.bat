@echo off
setlocal
echo Running post-link script for osdagbridge-core...

set "PY=%PREFIX%\python.exe"

REM The OsdagBridge standalone installer sets this variable and installs
REM pip-only packages (openseespy, opsvis, setu) from bundled wheels
REM (no internet needed). Nothing to do here in that case.
if "%OSDAGBRIDGE_OFFLINE_INSTALL%"=="1" (
    echo Standalone installer detected: pip dependencies are installed from bundled wheels.
    exit /b 0
)

REM Already present (e.g. package update / reinstall): skip the network round-trip.
"%PY%" -c "import importlib.util as u, sys; sys.exit(0 if all(u.find_spec(m) for m in ('openseespy', 'opsvis', 'setu')) else 1)" >nul 2>&1
if not errorlevel 1 (
    echo openseespy, opsvis, and setu already installed.
    exit /b 0
)

REM Plain "conda install osdagbridge-core": fetch the pip-only dependencies.
REM Short timeout / few retries so an offline machine fails fast instead of hanging.
"%PY%" -m pip install --disable-pip-version-check --no-warn-script-location --no-deps --timeout 20 --retries 2 "openseespy>=3.7.0.3,<3.9" openseespywin opsvis "setu @ git+https://github.com/nishikantmandal007/setu.git@main"
if errorlevel 1 (
    echo WARNING: Optional pip dependencies failed to install.
    echo Please run manually: pip install --no-deps openseespy openseespywin opsvis "setu @ git+https://github.com/nishikantmandal007/setu.git@main"
)

REM Never fail conda/constructor install because of pip
echo Post-link completed.
exit /b 0
