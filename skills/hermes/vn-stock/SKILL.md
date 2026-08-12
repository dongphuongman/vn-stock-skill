---
name: vn-stock
description: |
  Tra cứu và phân tích chứng khoán Việt Nam (HOSE, HNX, UPCOM) — giá lịch sử,
  giá trong phiên, bảng giá, báo cáo tài chính, chỉ số cơ bản, cổ đông, giao dịch
  nội bộ, chứng chỉ quỹ, giá vàng SJC/BTMC và tỷ giá. Tính được chỉ báo kỹ thuật
  (RSI, MACD, ADX, Ichimoku, OBV, MFI...). Dùng skill này BẤT CỨ KHI NÀO người
  dùng nhắc tới mã cổ phiếu Việt Nam (FPT, VNM, VIC, HPG, VCB...), VN-Index,
  VN30, HNX-Index, UPCOM, "bảng giá", "sàn HOSE", "báo cáo tài chính quý",
  "giá vàng", "tỷ giá" — kể cả khi họ không nói rõ là chứng khoán Việt Nam.
triggers:
  - "giá cổ phiếu"
  - "mã chứng khoán"
  - "VN-Index"
  - "VN30"
  - "bảng giá chứng khoán"
  - "báo cáo tài chính"
  - "giá vàng SJC"
  - "phân tích kỹ thuật cổ phiếu"
metadata:
  hermes:
    runtime: python
---

# Chứng khoán Việt Nam (vn-stock)

Skill này gọi thư viện `vnstock` qua môi trường ảo đã cài sẵn.

## Đường dẫn bắt buộc

Luôn dùng Python trong venv riêng, **không dùng python hệ thống**:

```
/opt/data/vn-stock/venv/bin/python
```

Đường dẫn nằm trong `/opt/data` vì đó là volume được mount — cài ở chỗ khác
sẽ mất khi container bị recreate.

Nếu đường dẫn này không tồn tại, báo người dùng chạy `setup-vn-stock.sh` trước.

## Kiểm tra egress trước khi báo lỗi

Container này có thể bật kiểm soát mạng ra ngoài (`hermes egress`). Nếu lệnh
lấy dữ liệu trả về lỗi kết nối hoặc 403, kiểm tra egress policy trước khi kết
luận là mã sai hoặc nguồn hỏng. Các host cần cho phép:

- `trading.vietcap.com.vn` (nguồn VCI)
- `apipubaws.tcbs.com.vn` (nguồn TCBS)
- `iboard.ssi.com.vn` (nguồn SSI)
- `sjc.com.vn`, `portal.vietcombank.com.vn` (vàng, tỷ giá)

## Quy tắc quan trọng

1. **Không bao giờ bịa số liệu.** Nếu lệnh trả về lỗi hoặc rỗng, nói thẳng là
   không lấy được dữ liệu. Tuyệt đối không suy đoán giá từ trí nhớ — dữ liệu
   huấn luyện đã cũ và sai lệch sẽ gây thiệt hại tài chính thật.
2. **Luôn ghi rõ ngày của dữ liệu** trong câu trả lời (ví dụ: "đóng cửa phiên
   11/08/2026"), để người dùng biết số liệu tính tới thời điểm nào.
3. **Mã cổ phiếu viết HOA**, không hậu tố sàn: `FPT`, không phải `FPT.HM`.
4. **Không đưa khuyến nghị mua/bán.** Trình bày dữ liệu và chỉ báo; việc diễn
   giải để người dùng tự quyết. Nếu họ hỏi "có nên mua không", đưa ra các yếu tố
   cần cân nhắc thay vì một câu trả lời có/không.
5. Nguồn dữ liệu mặc định là `VCI`. Nếu lỗi, thử `TCBS` hoặc `MSN`.

## Công thức gọi

### Giá lịch sử

```python
from vnstock import Vnstock
df = Vnstock().stock(symbol='FPT', source='VCI').quote.history(
    start='2026-01-01', end='2026-08-11', interval='1D')
```

`interval` nhận: `1m`, `5m`, `15m`, `30m`, `1H`, `1D`, `1W`, `1M`.

### Giá trong phiên (intraday)

```python
df = Vnstock().stock(symbol='FPT', source='VCI').quote.intraday(page_size=100)
```

### Bảng giá nhiều mã

```python
from vnstock import Vnstock
df = Vnstock().stock(symbol='FPT', source='VCI').trading.price_board(
    ['FPT','VNM','HPG','VCB'])
```

### Báo cáo tài chính

```python
c = Vnstock().stock(symbol='FPT', source='VCI').finance
c.income_statement(period='quarter')   # hoặc period='year'
c.balance_sheet(period='year')
c.cash_flow(period='year')
c.ratio(period='quarter')              # P/E, P/B, ROE, ROA...
```

### Thông tin doanh nghiệp

```python
co = Vnstock().stock(symbol='FPT', source='TCBS').company
co.overview()          # tổng quan
co.shareholders()      # cổ đông lớn
co.insider_deals()     # giao dịch nội bộ
co.dividends()         # lịch sử cổ tức
co.events()            # sự kiện quyền
```

### Danh sách mã

```python
from vnstock import Listing
Listing().all_symbols()                      # toàn bộ mã
Listing().symbols_by_group('VN30')           # VN30, HNX30, VNMID...
Listing().symbols_by_industries()            # theo ngành ICB
```

### Giá vàng & tỷ giá

```python
from vnstock.explorer.misc import sjc_gold_price, vcb_exchange_rate
sjc_gold_price()
vcb_exchange_rate(date='2026-08-11')
```

### Chỉ báo kỹ thuật

Lấy OHLCV trước, rồi dùng `pandas_ta`:

```python
import pandas_ta as ta
df = Vnstock().stock(symbol='FPT', source='VCI').quote.history(
    start='2026-01-01', end='2026-08-11')
df.ta.rsi(length=14, append=True)
df.ta.macd(fast=12, slow=26, signal=9, append=True)
df.ta.adx(append=True)
print(df.tail(5))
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

## Cách trình bày kết quả

- Số tiền: dùng đơn vị nghìn/triệu/tỷ đồng cho dễ đọc, đừng in số thô dài.
- So sánh nhiều mã: dùng bảng.
- Chuỗi giá dài: tóm tắt (cao/thấp/trung bình/biến động %), đừng đổ hết từng phiên.
- Luôn kèm một dòng nhắc: đây là dữ liệu tham khảo, không phải khuyến nghị đầu tư.

## Xử lý lỗi thường gặp

| Lỗi | Nguyên nhân | Cách xử lý |
|---|---|---|
| `ModuleNotFoundError: vnstock.explorer.tcbs` | vnstock bị nâng lên 4.x | `/opt/data/vn-stock/venv/bin/pip install "vnstock==3.2.6"` |
| `403 Forbidden` | Chặn mạng, hoặc cần API key | Kiểm tra mạng; đăng ký key miễn phí ở vnstocks.com |
| DataFrame rỗng | Mã sai, hoặc khoảng ngày rơi vào kỳ nghỉ | Kiểm tra mã bằng `Listing().all_symbols()` |
| Lỗi ở `source='VCI'` | Nguồn tạm lỗi | Thử `source='TCBS'` hoặc `source='MSN'` |
