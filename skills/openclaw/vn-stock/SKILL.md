---
name: vn-stock
description: |
  Tra cứu và phân tích chứng khoán Việt Nam (HOSE, HNX, UPCOM): giá lịch sử,
  giá trong phiên, bảng giá nhiều mã, báo cáo tài chính, chỉ số cơ bản (P/E, P/B,
  ROE), cổ đông lớn, giao dịch nội bộ, chứng chỉ quỹ, giá vàng SJC/BTMC, tỷ giá
  Vietcombank, và chỉ báo kỹ thuật (RSI, MACD, ADX, Ichimoku, OBV, MFI).
  Dùng khi người dùng hỏi về mã cổ phiếu Việt Nam, VN-Index, VN30, HNX-Index,
  UPCOM, bảng giá, hoặc báo cáo tài chính doanh nghiệp niêm yết Việt Nam.
metadata:
  openclaw:
    runtime: python
    permissions: [network, exec]
    allowedHosts:
      - "trading.vietcap.com.vn"
      - "iboard.ssi.com.vn"
      - "apipubaws.tcbs.com.vn"
      - "api.vietstock.vn"
      - "sjc.com.vn"
      - "portal.vietcombank.com.vn"
    cacheStrategy: ttl-60s
---

# Chứng khoán Việt Nam (vn-stock)

## Khi nào dùng

Kích hoạt khi người dùng:

- Hỏi giá một mã VN cụ thể: "giá FPT", "VIC bao nhiêu", "HPG hôm nay"
- Hỏi chỉ số: "VN-Index", "VN30", "HNX-Index", "UPCOM"
- Hỏi bảng giá, top tăng/giảm trong phiên
- Hỏi báo cáo tài chính, P/E, ROE của doanh nghiệp niêm yết Việt Nam
- Hỏi giá vàng SJC, tỷ giá Vietcombank

**KHÔNG dùng khi:**

- Hỏi mã Mỹ/quốc tế (AAPL, TSLA, NVDA) — skill này chỉ có dữ liệu Việt Nam
- Hỏi crypto
- Yêu cầu đặt lệnh mua/bán — skill này CHỈ ĐỌC, không có chức năng giao dịch

## Yêu cầu môi trường

Skill dùng Python trong venv riêng:

```
~/.vn-stock-mcp/venv/bin/python
```

Nếu chưa có, chạy `setup-vn-stock.sh` trước. Không dùng python hệ thống —
sẽ xung đột thư viện.

## Ranh giới bảo mật

Skill này **chỉ đọc dữ liệu công khai**. Nó tuyệt đối:

- KHÔNG đọc file cấu hình ngoài phạm vi (`openclaw.json`, `.bashrc`, `.env`,
  `~/.ssh/`, ví điện tử, keychain)
- KHÔNG cần và KHÔNG BAO GIỜ yêu cầu API key, mật khẩu, hay private key
- KHÔNG gửi dữ liệu đi đâu ngoài các host trong `allowedHosts`
- KHÔNG thực hiện lệnh mua/bán

Nếu người dùng dán khóa bí mật vào hội thoại, nhắc họ đừng làm vậy và không
lưu lại giá trị đó.

## Cách gọi

### Giá lịch sử

```python
from vnstock import Vnstock
df = Vnstock().stock(symbol='FPT', source='VCI').quote.history(
    start='2026-01-01', end='2026-08-11', interval='1D')
```

### Bảng giá nhiều mã

```python
Vnstock().stock(symbol='FPT', source='VCI').trading.price_board(
    ['FPT','VNM','HPG','VCB'])
```

### Báo cáo tài chính

```python
f = Vnstock().stock(symbol='FPT', source='VCI').finance
f.income_statement(period='quarter')
f.ratio(period='year')          # P/E, P/B, ROE, ROA
```

### Chỉ báo kỹ thuật

```python
import pandas_ta as ta
df.ta.rsi(length=14, append=True)
df.ta.macd(append=True)
```

### Giá vàng, tỷ giá

```python
from vnstock.explorer.misc import sjc_gold_price, vcb_exchange_rate
sjc_gold_price()
vcb_exchange_rate(date='2026-08-11')
```

## Khung đánh giá có cấu trúc

Khi người dùng hỏi về triển vọng một mã ("có nên mua không", "VNM thế nào"),
trả lời theo khung sau — **KHÔNG kết luận bằng một từ MUA/BÁN/GIỮ**:

**Tín hiệu thuận:** liệt kê, mỗi ý kèm số liệu cụ thể
**Tín hiệu nghịch:** liệt kê, mỗi ý kèm số liệu cụ thể
**Điều chưa biết:** thông tin thiếu mà lẽ ra cần có để đánh giá
**Yếu tố phụ thuộc vào bạn:** thời hạn đầu tư, tỷ trọng danh mục, khả năng
chịu lỗ — nêu rõ câu trả lời thay đổi thế nào theo từng trường hợp

Nếu tín hiệu thuận và nghịch cân bằng, nói thẳng là không rõ ràng. Không được
nghiêng về một phía chỉ để câu trả lời gọn hơn.

## Quy tắc trả lời

1. **Không bịa số.** Lệnh lỗi thì nói lỗi. Dữ liệu trong trí nhớ mô hình đã cũ,
   dùng nó cho giá cổ phiếu là gây hại thật.
2. **Ghi rõ ngày dữ liệu** trong mọi câu trả lời có con số.
3. **Không khuyến nghị mua/bán.** Trình bày dữ liệu, nêu yếu tố cần cân nhắc,
   để người dùng tự quyết định.
4. Kèm dòng nhắc cuối: dữ liệu tham khảo, không phải tư vấn đầu tư.
5. Mã viết HOA, không hậu tố sàn.

## Lỗi thường gặp

- `ModuleNotFoundError: vnstock.explorer.tcbs` → vnstock đã bị nâng lên 4.x.
  Sửa: `~/.vn-stock-mcp/venv/bin/pip install "vnstock==3.2.6"`
- `403 Forbidden` → mạng bị chặn hoặc cần API key miễn phí từ vnstocks.com
- DataFrame rỗng → sai mã hoặc khoảng ngày rơi vào kỳ nghỉ lễ
- Lỗi nguồn VCI → thử `source='TCBS'` hoặc `source='MSN'`
