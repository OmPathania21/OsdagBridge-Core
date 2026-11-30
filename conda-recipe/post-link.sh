#!/bin/bash
echo "Running post-link script for osdagbridge-core..."

PY="$PREFIX/bin/python"

# The OsdagBridge standalone installer sets this variable and installs
# openseespy/opsvis/setu itself from wheels bundled inside the installer
# (no internet needed). Nothing to do here in that case.
if [ "${OSDAGBRIDGE_OFFLINE_INSTALL:-0}" = "1" ]; then
    echo "Standalone installer detected: pip dependencies are installed from bundled wheels."
    exit 0
fi

# Already present (e.g. package update / reinstall): skip the network round-trip.
if "$PY" -c "import importlib.util as u, sys; sys.exit(0 if all(u.find_spec(m) for m in ('openseespy', 'opsvis', 'setu')) else 1)" >/dev/null 2>&1; then
    echo "openseespy, opsvis, and setu already installed."
    exit 0
fi

# Plain "conda install osdagbridge-core": fetch the pip-only dependencies.
# Short timeout / few retries so an offline machine fails fast instead of hanging.
if ! "$PY" -m pip install --disable-pip-version-check --no-warn-script-location \
        --no-deps --timeout 20 --retries 2 \
        "openseespy>=3.7.0.3,<3.9" openseespylinux opsvis \
        "setu @ git+https://github.com/nishikantmandal007/setu.git@main"; then
    echo "WARNING: Optional pip dependencies failed."
    echo "Run manually: pip install --no-deps openseespy openseespylinux opsvis \"setu @ git+https://github.com/nishikantmandal007/setu.git@main\""
fi

# Never fail conda/constructor install because of pip
echo "Post-link completed."
exit 0
