#!/bin/bash
# Run GenomeCraft from source (for development). Normal users: use the .dmg instead.
# Needs conda (Miniforge). The analysis tools are installed by the app itself.
set -euo pipefail
cd "$(dirname "$0")"
if ! command -v conda >/dev/null 2>&1; then
  for c in ~/miniforge3 ~/mambaforge ~/miniconda3 ~/anaconda3 /opt/homebrew/Caskroom/miniforge/base; do
    if [ -f "$c/etc/profile.d/conda.sh" ]; then source "$c/etc/profile.d/conda.sh"; break; fi
  done
fi
command -v conda >/dev/null 2>&1 || { echo "Install Miniforge first: brew install --cask miniforge"; exit 1; }
eval "$(conda shell.bash hook)"
conda env list | awk '{print $1}' | grep -qx genomecraft-gui || conda env create -f env/gui.yml
conda activate genomecraft-gui
exec python genomecraft_app.py
