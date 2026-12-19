#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LAKEHOUSE="${LAKEHOUSE_DIR:-$HOME/lakehouse}"
PORT="${PORT:-18080}"

log=$(ls "$ROOT"/spark-events/local-* 2>/dev/null | tail -n 1 || true)
if [ -z "$log" ]; then
  echo "нет журнала в spark-events: сначала запусти bash scripts/run.sh"
  exit 1
fi
if [ ! -x "$LAKEHOUSE/.venv/bin/python" ]; then
  echo "нет окружения ДЗ № 6 в $LAKEHOUSE: запусти там scripts/setup.sh или задай путь через LAKEHOUSE_DIR"
  exit 1
fi

export JAVA_HOME="$LAKEHOUSE/.tools/jdk"
export SPARK_HOME="$("$LAKEHOUSE/.venv/bin/python" -c 'import os, pyspark; print(os.path.dirname(pyspark.__file__))')"
export SPARK_LOCAL_IP=127.0.0.1
export SPARK_HISTORY_OPTS="-Dspark.history.fs.logDirectory=file://$ROOT/spark-events -Dspark.history.fs.eventLog.rolling.onDemandLoadEnabled=false -Dspark.history.ui.port=$PORT -Dlog4j2.configurationFile=$LAKEHOUSE/lake/log4j2.properties"

echo "spark ui: http://localhost:$PORT/history/$(basename "$log" .zstd)/jobs/"
echo "откроется через несколько секунд, остановить: ctrl+c"
exec "$SPARK_HOME/bin/spark-class" org.apache.spark.deploy.history.HistoryServer
