#!/usr/bin/env bash
# =============================================================
#  Cài vn-stock vào CONTAINER Hermes (Coolify/Docker)
#  Chạy TRÊN HOST. Script tự exec vào container.
#
#  Mọi thứ đặt trong /opt/data vì đó là volume được mount.
#  Cài ra ngoài /opt/data sẽ mất khi Coolify redeploy.
# =============================================================
set -euo pipefail

CONTAINER="${HERMES_CONTAINER:-hermes-yz5chia6dgbf54dctcqu1e03}"
VENV="/opt/data/vn-stock/venv"
PIN="3.2.6"

echo "==> Container: $CONTAINER"
docker inspect "$CONTAINER" >/dev/null 2>&1 || {
  echo "LỖI: không tìm thấy container. Chạy: docker ps --format '{{.Names}}'"; exit 1; }

echo "==> Kiểm tra môi trường build trong container"
docker exec "$CONTAINER" sh -c '
  python3 --version || { echo "THIEU python3"; exit 1; }
  python3 -m venv --help >/dev/null 2>&1 || { echo "THIEU python3-venv"; exit 1; }
  command -v gcc >/dev/null && echo "gcc: co" || echo "gcc: KHONG CO (pandas-ta co the loi)"
'

echo "==> Tạo venv tại $VENV"
docker exec "$CONTAINER" python3 -m venv "$VENV"

echo "==> Cài vnstock-mcp-server"
docker exec "$CONTAINER" "$VENV/bin/pip" install -q --upgrade pip
docker exec "$CONTAINER" "$VENV/bin/pip" install -q vnstock-mcp-server

echo "==> Ghim vnstock==$PIN (BẮT BUỘC — bỏ bước này là crash)"
docker exec "$CONTAINER" "$VENV/bin/pip" install -q "vnstock==$PIN"

echo "==> Kiểm tra import"
docker exec "$CONTAINER" "$VENV/bin/python" -c \
  "import vnstock.explorer.tcbs; print('    OK - module tcbs co san')" 2>&1 | tail -2

echo "==> Kiểm tra lấy dữ liệu thật (FPT)"
docker exec "$CONTAINER" "$VENV/bin/python" - <<'PYEOF' 2>&1 | grep -vE "🔑|Lịch sử|⭐|Phiên bản" || true
import warnings; warnings.filterwarnings("ignore")
from vnstock import Vnstock
try:
    df = Vnstock().stock(symbol='FPT', source='VCI').quote.history(
        start='2026-08-01', end='2026-08-11')
    print(f"    OK — {len(df)} phiên, đóng cửa gần nhất: {df['close'].iloc[-1]}")
except Exception as e:
    print(f"    LỖI: {type(e).__name__}: {str(e)[:150]}")
    print("    -> Kiểm tra egress policy: docker exec -it CONTAINER hermes egress --help")
PYEOF

echo ""
echo "==> Cài skill"
docker exec "$CONTAINER" mkdir -p /opt/data/skills-src
docker cp ./hermes/vn-stock "$CONTAINER:/opt/data/skills-src/vn-stock"
docker exec "$CONTAINER" hermes skills install /opt/data/skills-src/vn-stock

echo ""
echo "==> Xác nhận"
docker exec "$CONTAINER" hermes skills list | grep -i vn-stock || \
  echo "    Chưa thấy — có thể cần duyệt: docker exec -it $CONTAINER hermes skills pending"

echo ""
echo "============================================================"
echo " XONG. Thử: docker exec -it $CONTAINER hermes -z '/vn-stock giá FPT hôm nay'"
echo "============================================================"
