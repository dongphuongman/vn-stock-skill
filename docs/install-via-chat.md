# Cài qua chat (không dùng terminal)

Hermes có tool shell nên nó tự cài được. Bạn chỉ cần dán prompt.

## Trước tiên: vào được chat

Container Hermes thường chỉ mở port nội bộ. Ba lối:

- **Coolify → resource Hermes → Domains**, gán domain cho port của Hermes, mở
  dashboard trên trình duyệt
- **Messaging gateway** (Telegram/Discord/Slack) — chat từ điện thoại
- `docker exec -it <container> hermes chat` — một lệnh duy nhất, rồi chat từ đó

## Tin nhắn 1 — Cài môi trường

```
C�i cho tôi một skill truy cập dữ liệu chứng khoán Việt Nam. Làm theo đúng
thứ tự sau, dừng lại và báo tôi nếu bước nào lỗi:

BƯỚC 1 — Kiểm tra môi trường:
- In ra $HERMES_HOME và nội dung /opt/data
- Kiểm tra python3 --version và python3 -m venv có dùng được không
- Kiểm tra egress policy có chặn mạng ra ngoài không

BƯỚC 2 — Tạo venv tại /opt/data/vn-stock/venv
(BẮT BUỘC nằm trong /opt/data vì đó là volume duy nhất được mount;
cài chỗ khác sẽ mất khi container recreate)

BƯỚC 3 — Cài package, đúng thứ tự:
  /opt/data/vn-stock/venv/bin/pip install vnstock-mcp-server
  /opt/data/vn-stock/venv/bin/pip install "vnstock==3.2.6"

QUAN TRỌNG: dòng thứ hai bắt buộc, không được bỏ. Package khai
"vnstock>=3.2.6" không chặn trên nên pip sẽ kéo vnstock 4.x, mà bản 4.x
đã bỏ module explorer.tcbs -> crash với lỗi
"ModuleNotFoundError: No module named 'vnstock.explorer.tcbs'".
Đã kiểm chứng: 3.5.1 cũng hỏng, chỉ 3.2.6 chạy được.

BƯỚC 4 — Test lấy dữ liệu thật:
  /opt/data/vn-stock/venv/bin/python -c "
  from vnstock import Vnstock
  df = Vnstock().stock(symbol='FPT', source='VCI').quote.history(
      start='2026-08-01', end='2026-08-11')
  print(df.tail(3))"

Nếu lỗi 403 hoặc connection: kiểm tra egress trước khi kết luận.
Host cần cho phép: trading.vietcap.com.vn, apipubaws.tcbs.com.vn,
iboard.ssi.com.vn, sjc.com.vn, portal.vietcombank.com.vn

BƯỚC 5 — Tạo /opt/data/skills-src/vn-stock/SKILL.md với nội dung tôi gửi ở
tin nhắn tiếp theo, rồi chạy:
  hermes skills install /opt/data/skills-src/vn-stock

BƯỚC 6 — Xác nhận: hermes skills list | grep vn-stock
và kiểm tra skill có nằm trong /opt/data không.

Báo cáo kết quả từng bước.
```

## Tin nhắn 2 — Nội dung skill

Mở `skills/hermes/vn-stock/SKILL.md`, copy toàn bộ, dán vào với câu mở đầu:

```
Đây là nội dung SKILL.md, ghi vào /opt/data/skills-src/vn-stock/SKILL.md:

<dán toàn bộ nội dung file>
```

## Lưu ý

**Approvals.** Nếu Hermes ở chế độ duyệt tay, nó sẽ hỏi xác nhận từng lệnh
shell. Cứ duyệt — đó là hành vi đúng, đừng tắt đi chỉ để cho nhanh.

**Đừng bảo nó "tự tìm cách cài".** Prompt trên cố ý viết rõ từng bước và nói rõ
*vì sao* phải ghim 3.2.6. Nếu để agent tự xoay, nó sẽ chạy
`pip install vnstock-mcp-server`, thấy crash, rồi thử `uvx` hoặc nâng cấp
vnstock — cả hai hướng đều sai. Đây là lỗi không đọc changelog thì không đoán ra.

## Cập nhật skill sau này

```
Mở /opt/data/skills-src/vn-stock/SKILL.md, chèn mục dưới đây vào ngay TRƯỚC
mục "## Cách trình bày kết quả", giữ nguyên phần còn lại:

<nội dung mới>

Sau đó chạy: hermes skills install /opt/data/skills-src/vn-stock
Rồi in ra 20 dòng đầu của file đã cài để tôi xác nhận.
```

Nhớ mở phiên chat mới sau khi cập nhật — phiên cũ vẫn giữ bản skill cũ.
