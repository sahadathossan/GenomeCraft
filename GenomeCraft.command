#!/bin/bash
# Double-click to start GenomeCraft without the .app (useful while editing the code).
cd "$(dirname "$0")"
for c in ~/miniforge3 ~/mambaforge ~/miniconda3 ~/anaconda3 ~/opt/miniconda3 /opt/homebrew/Caskroom/miniforge/base; do
  if [ -f "$c/etc/profile.d/conda.sh" ]; then source "$c/etc/profile.d/conda.sh"; break; fi
done
conda activate genomecraft-gui && exec python genomecraft_app.py
