#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LAKEHOUSE="${LAKEHOUSE_DIR:-$HOME/lakehouse}"
cd "$ROOT"

if [ ! -x "$LAKEHOUSE/.venv/bin/jupyter" ] || [ ! -f "$LAKEHOUSE/warehouse/catalog.db" ]; then
  echo "в $LAKEHOUSE нет окружения или хранилища ДЗ № 6: запусти там scripts/setup.sh и scripts/run.sh или задай путь через LAKEHOUSE_DIR"
  exit 1
fi

rm -rf spark-events
"$LAKEHOUSE/.venv/bin/jupyter" nbconvert --to notebook --execute --inplace \
  --ExecutePreprocessor.timeout=600 --ExecutePreprocessor.kernel_name=python3 pairs_plan.ipynb
