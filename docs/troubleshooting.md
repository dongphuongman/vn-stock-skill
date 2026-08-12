# Gỡ rối

## `ModuleNotFoundError: No module named 'vnstock.explorer.tcbs'`

**Lỗi phổ biến nhất.** Server crash ngay khi khởi động.

Nguyên nhân: `vnstock-mcp-server` khai `vnstock>=3.2.6` không chặn trên, pip
kéo về vnstock 4.x — bản đã bỏ module `explorer.tcbs`.

```bash
# Kiểm tra
<venv>/bin/pip show vnstock | head -2
<venv>/bin/python -c "import vnstock.explorer.tcbs"

# Sửa
<venv>/bin/pip install "vnstock==3.2.6"
```

Đã dò ngược: `4.0.5` hỏng, `3.5.1` hỏng, `3.2.6` chạy được.

**Không sửa bằng cách nâng cấp** — càng mới càng hỏng.

---

## `403 Forbidden` / `ConnectionError`

Ba khả năng, kiểm tra theo thứ tự:

**1. Egress policy của agent chặn.** Với Hermes:

```bash
hermes egress --help
```

Cho phép các host trong [coolify.md](coolify.md#kiểm-tra-egress).

**2. Firewall / proxy của mạng.** Test trực tiếp:

```bash
curl -sI https://trading.vietcap.com.vn | head -1
```

**3. Nguồn yêu cầu API key.** vnstock có nhắc đăng ký key miễn phí ở
vnstocks.com. Nếu cần:

```python
from vnstock import vnai
vnai.setup_api_key('<key>')
```

---

## DataFrame rỗng

- **Sai mã.** Kiểm tra: `Listing().all_symbols()`
- **Khoảng ngày rơi vào kỳ nghỉ.** Thử mở rộng khoảng ngày.
- **Mã mới niêm yết.** Chưa có dữ liệu lịch sử dài.

---

## Lỗi ở `source='VCI'`

Đổi nguồn:

```python
Vnstock().stock(symbol='FPT', source='TCBS')   # hoặc 'MSN'
```

Lưu ý: mỗi nguồn hỗ trợ tập hàm khác nhau. `company.insider_deals()` chỉ có ở
TCBS.

---

## Agent báo "command not found"

**Trên Docker:** `hermes` nằm trong container, không phải trên host.

```bash
docker exec -it <container> hermes status
```

**Trên máy thường:** chưa nạp lại shell sau khi cài.

```bash
source ~/.bashrc
```

---

## `hermes run` không tồn tại

Bản hiện tại không có subcommand `run`. Dùng cờ `-z` để chạy prompt một lần:

```bash
hermes -z "prompt của bạn"
```

Hoặc `hermes chat` để vào phiên tương tác.

---

## Skill cài rồi nhưng agent không dùng

**1. Chưa duyệt.** Nếu bật cổng phê duyệt:

```bash
hermes skills pending
hermes skills diff <id>
hermes skills approve <id>
```

**2. Phiên chat cũ.** Skill đã load trong phiên hiện tại vẫn là bản cũ. Mở phiên
mới, hoặc gõ lại `/vn-stock` để nạp bản mới.

**3. Description không khớp.** Agent quyết định dùng skill dựa trên mô tả. Nếu
nó không kích hoạt, bổ sung từ khoá vào phần `description` trong SKILL.md.

---

## `pip install` lỗi biên dịch

`pandas-ta` cần compiler. Kiểm tra:

```bash
command -v gcc
```

Không có thì hoặc cài `build-essential`, hoặc bỏ `pandas-ta` và tự tính chỉ báo
bằng pandas thuần:

```python
delta = df['close'].diff()
gain = delta.clip(lower=0).rolling(14).mean()
loss = (-delta.clip(upper=0)).rolling(14).mean()
df['rsi'] = 100 - 100 / (1 + gain / loss)
```

---

## `--version` in ra 1.0.2 dù cài 1.0.4

Bình thường. Tác giả `vnstock-mcp-server` quên cập nhật version string trong
code. Không ảnh hưởng chức năng.

---

## Agent bịa số liệu

Nghiêm trọng nhất, và khó phát hiện nhất vì câu trả lời trông rất hợp lý.

**Cách phát hiện:** hỏi một mã không tồn tại (`XXXX`). Nếu agent vẫn trả về giá,
nó đang bịa.

**Cách sửa:** kiểm tra mục "Quy tắc quan trọng" trong SKILL.md còn nguyên không.
Nếu vẫn bịa, tăng cường:

```markdown
TUYỆT ĐỐI KHÔNG trả lời câu hỏi về giá/số liệu nếu chưa chạy lệnh Python
thành công. Nếu lệnh lỗi, nói rõ "không lấy được dữ liệu" và dừng.
Không được suy đoán từ kiến thức có sẵn — dữ liệu huấn luyện đã cũ.
```

---

## Vẫn không được?

Mở issue kèm:

```bash
<venv>/bin/pip list | grep -i vnstock
<venv>/bin/python -c "import vnstock; print(vnstock.__version__)"
hermes doctor    # hoặc docker exec -it <container> hermes doctor
```
