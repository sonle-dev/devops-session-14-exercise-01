#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
fail() { echo "FAIL: $1"; exit 1; }
dc() { docker compose -p s14e1 -f docker-compose.yml -f test/ports.yml "$@"; }
trap 'dc down -v -t 1 >/dev/null 2>&1' EXIT
G=http://127.0.0.1:3141; api() { curl -s -u admin:admin -H 'Content-Type: application/json' "$@"; }
dc up -d >/dev/null 2>&1 || fail "không khởi động được"
for i in $(seq 60); do api $G/api/health | grep -q '"ok"' && break; sleep 1; done
echo "== 1. Đăng nhập admin/admin: $(api $G/api/org)"

add() { api -X POST $G/api/datasources -d "{\"name\":\"$1\",\"uid\":\"$1\",\"type\":\"prometheus\",\"access\":\"proxy\",\"url\":\"$2\"}" >/dev/null
  echo "$2"; echo "  Save & test: $(api $G/api/datasources/uid/$1/health | cut -c1-260)"; }
echo "== 2. Bẫy: thử hai URL"
add sai http://localhost:9090
add dung http://prometheus:9090
api $G/api/datasources/uid/sai/health | grep -q '"status":"OK"' && fail "localhost lại chạy được?"
api $G/api/datasources/uid/dung/health | grep -q '"status":"OK"' || fail "prometheus không nối được"

echo "== 3. Trong container Grafana"
docker compose -p s14e1 exec -T grafana sh -c 'getent hosts prometheus; getent hosts localhost'
echo "IP container prometheus: $(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$(dc ps -q prometheus)")"

echo "== 4. Truy vấn up qua Grafana"
for i in $(seq 25); do r=$(api "$G/api/datasources/uid/dung/resources/api/v1/query?query=up"); [[ $r == *'"1"'* ]] && break; sleep 1; done
echo "$r"; [[ $r == *'"1"'* ]] || fail "không có dữ liệu"
echo "== PASS"
