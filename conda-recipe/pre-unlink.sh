#!/bin/bash
echo "Running pre-unlink script for osdagbridge-core..."

if ! "$PREFIX/bin/python" -m pip uninstall -y openseespy openseespylinux opsvis setu; then
    echo "WARNING: pip cleanup failed, continuing..."
fi

echo "Pre-unlink completed."
exit 0
