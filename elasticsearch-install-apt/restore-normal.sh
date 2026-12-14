#!/bin/bash
set -eu
base=http://127.0.0.1:9200
pidfile=/tmp/es.pid
stop_lab_node() {
    [[ -f "$pidfile" && ! -L "$pidfile" ]] || { echo "Missing or unsafe PID file" >&2; return 1; }
    pid=$(cat "$pidfile")
    if [[ ! "$pid" =~ ^[1-9][0-9]*$ ]] || [[ "$pid" == 1 ]] ||
       [[ $(ps -p "$pid" -o user:32= | tr -d ' ') != elasticsearch ]] ||
       ! grep -aqF 'org.elasticsearch.bootstrap.Elasticsearch' "/proc/$pid/cmdline"; then
        echo "Cannot identify lab Elasticsearch process. Check PID manually." >&2
        return 1
    fi
    kill -TERM "$pid"
    for ((i=0; i<30; i++)); do
        [[ -d /proc/$pid ]] || return 0
        sleep 2
    done
    echo "Elasticsearch did not stop within 60 seconds." >&2
    return 1
}
stop_lab_node
if [[ ${1:-} == --stop-only ]]; then exit 0; fi
timeout -k 5s 90s sudo -u elasticsearch env ES_PATH_CONF=/etc/elasticsearch \
  /usr/share/elasticsearch/bin/elasticsearch -d -p "$pidfile" || {
    echo "Startup failed or exceeded 90 seconds. Check the Elasticsearch log." >&2
    exit 1
}
for ((i=0; i<24; i++)); do
    if curl -fsS --max-time 3 "$base/_cluster/health" |
        python3 -c 'import json,sys; sys.exit(json.load(sys.stdin).get("status") not in ("yellow","green"))' 2>/dev/null; then
        curl -fsS --max-time 5 "$base/_cat/indices/logs-*?h=index,docs.count&s=index"
        exit 0
    fi
    sleep 2
done
echo "Cluster not ready after 24 checks. Check the Elasticsearch log." >&2
exit 1
