#!/usr/bin/env bash
# =============================================================
#  Cài vnstock-mcp-server cho AI Agent (Hermes / OpenClaw)
#  QUAN TRỌNG: bắt buộc ghim vnstock==3.2.6
#  Lý do: package khai "vnstock>=3.2.6" không chặn trên,
#  pip sẽ kéo vnstock 4.x — bản 4.x đã BỎ module explorer.tcbs
#  -> server crash ngay dòng import đầu tiên:
#     ModuleNotFoundError: No module named 'vnstock.explorer.tcbs'
# =============================================================
set -euo pipefail

VENV_DIR="${VN_STOCK_VENV:-$HOME/.vn-stock-mcp/venv}"
PIN_VNSTOCK="3.2.6"

echo "==> Kiểm tra Python (cần >= 3.12)"
PYBIN="$(command -v python3.12 || command -v python3)"
"$PYBIN" -c 'import sys; assert sys.version_info >= (3,12), f"Can Python 3.12+, dang co {sys.version.split()[0]}"' \
  || { echo "LỖI: Python quá cũ. Cài Python 3.12+ rồi chạy lại."; exit 1; }
echo "    Dùng: $PYBIN ($($PYBIN --version))"

echo "==> Tạo môi trường ảo tại: $VENV_DIR"
mkdir -p "$(dirname "$VENV_DIR")"
"$PYBIN" -m venv "$VENV_DIR"

echo "==> Cài vnstock-mcp-server"
"$VENV_DIR/bin/pip" install --quiet --upgrade pip
"$VENV_DIR/bin/pip" install --quiet vnstock-mcp-server

echo "==> Ghim vnstock==$PIN_VNSTOCK (BƯỚC BẮT BUỘC)"
"$VENV_DIR/bin/pip" install --quiet "vnstock==$PIN_VNSTOCK"

echo "==> Kiểm tra server khởi động được"
if "$VENV_DIR/bin/vnstock-mcp-server" --version >/dev/null 2>&1; then
  echo "    OK — server chạy được."
else
  echo "    LỖI: server không khởi động. Chi tiết:"
  "$VENV_DIR/bin/vnstock-mcp-server" --version 2>&1 | tail -5
  exit 1
fi

echo "==> Kiểm tra lấy dữ liệu thật (FPT)"
"$VENV_DIR/bin/python" - <<'PYEOF' 2>&1 | grep -vE "🔑|Lịch sử|⭐|Phiên bản" || true
import warnings; warnings.filterwarnings("ignore")
from vnstock import Vnstock
try:
    df = Vnstock().stock(symbol='FPT', source='VCI').quote.history(
        start='2026-07-01', end='2026-08-11')
    print(f"    OK — lấy được {len(df)} phiên. Giá đóng cửa gần nhất: {df['close'].iloc[-1]}")
except Exception as e:
    print(f"    CẢNH BÁO — chưa lấy được dữ liệu: {type(e).__name__}: {str(e)[:120]}")
    print("    Nếu là 403/Forbidden: thử đăng ký API key miễn phí tại vnstocks.com")
    print("    Nếu là lỗi mạng: kiểm tra firewall/proxy.")
PYEOF

echo ""
echo "============================================================"
echo " XONG. Đường dẫn binary (dùng cho cấu hình MCP bên dưới):"
echo "   $VENV_DIR/bin/vnstock-mcp-server"
echo "============================================================"
