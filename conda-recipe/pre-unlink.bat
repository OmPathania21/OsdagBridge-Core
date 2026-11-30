@echo off
echo Running pre-unlink script for osdagbridge-core...

"%PREFIX%\python.exe" -m pip uninstall -y openseespy openseespywin opsvis setu || echo WARNING: pip cleanup skipped

echo Pre-unlink completed.
exit /b 0
