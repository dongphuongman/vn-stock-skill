# vn-stock-skill

> Skill chứng khoán Việt Nam cho AI Agent — Hermes Agent & OpenClaw

Cho AI agent của bạn truy cập dữ liệu chứng khoán Việt Nam **thật** (HOSE, HNX,
UPCOM) thay vì bịa số từ trí nhớ mô hình.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## ⚠️ Đọc trước: lỗi phải biết

`vnstock-mcp-server` khai dependency là `vnstock>=3.2.6` **không chặn trên**.
pip sẽ kéo về `vnstock 4.x`. Nhưng nhánh 4.x **đã bỏ module `explorer.tcbs`**
(chỉ còn `vci`, `msn`, `kbs`, `fmarket`, `misc`), trong khi `company_tools.py`
vẫn `import from vnstock.explorer.tcbs.company`.

Kết quả — server chết ngay dòng import đầu tiên:

```
ModuleNotFoundError: No module named 'vnstock.explorer.tcbs'
```

**Bắt buộc ghim `vnstock==3.2.6`.** Đã dò ngược từng bản: `4.0.5` hỏng,
`3.5.1` hỏng, `3.2.6` chạy được.

> 🚫 **Đừng dùng `uvx vnstock-mcp-server`** như README gốc gợi ý — `uvx` tự
> giải dependency và sẽ kéo vnstock 4.x về, hỏng lại.

Các script trong repo này đã ghim sẵn.

---

## Skill này làm được gì

| Nhóm | Nội dung |
|---|---|
| **Giá** | Lịch sử (1m→1M), trong phiên, độ sâu lệnh, bảng giá nhiều mã |
| **Tài chính** | KQKD, cân đối kế toán, lưu chuyển tiền tệ, P/E, P/B, ROE, ROA |
| **Doanh nghiệp** | Tổng quan, cổ đông lớn, ban lãnh đạo, công ty con, cổ tức, **giao dịch nội bộ**, sự kiện quyền |
| **Danh mục mã** | Toàn bộ mã, theo nhóm (VN30, HNX30...), theo ngành ICB |
| **Quỹ** | Danh sách, NAV, top nắm giữ, phân bổ ngành/tài sản |
| **Khác** | Giá vàng SJC/BTMC, tỷ giá Vietcombank |
| **Kỹ thuật** | RSI, MACD, ADX, Ichimoku, SuperTrend, OBV, MFI... (qua `pandas-ta`) |

**Không làm được:** đặt lệnh mua/bán. Xem [Vì sao](#-vì-sao-không-có-chức-năng-đặt-lệnh).

---

## Cài đặt

Skill là lớp mỏng gọi thư viện `vnstock` trong một **venv riêng**. Vì vậy cài
đặt luôn gồm 2 phần: **(A) backend** (venv + `vnstock-mcp-server`, ghim
`vnstock==3.2.6`) và **(B) skill** cho agent bạn dùng. Backend cài **một lần**,
cả Hermes lẫn OpenClaw dùng chung.

### Bước A — Backend (bắt buộc, làm trước)

Cần **Python 3.12+**.

```bash
git clone https://github.com/dongphuongman/vn-stock-skill.git
cd vn-stock-skill
./scripts/setup-vn-stock.sh
```

Script tạo venv tại `~/.vn-stock-mcp/venv`, cài server, **ghim `vnstock==3.2.6`**,
rồi tự test lấy dữ liệu FPT thật. Đổi vị trí venv bằng biến `VN_STOCK_VENV`.

> Cài trong container Hermes (Coolify/Docker) thì **bỏ qua** script này — dùng
> `setup-in-docker.sh` ở bước B (nó tạo venv tại `/opt/data/vn-stock/venv` cho
> đúng volume được mount).

---

### Bước B1 — Cài cho **Hermes Agent**

**Máy thường / cùng host với backend:**

```bash
hermes skills install ./skills/hermes/vn-stock
hermes skills list | grep vn-stock          # xác nhận
hermes -z '/vn-stock giá FPT hôm nay'       # thử
```

**Trong container (Coolify / Docker) — chạy trên host:**

```bash
HERMES_CONTAINER=<tên-container> ./scripts/setup-in-docker.sh
```

Script tự: tạo venv tại `/opt/data/vn-stock/venv`, cài + ghim vnstock, kiểm tra
`import vnstock.explorer.tcbs`, copy và `hermes skills install` skill, rồi test
lấy dữ liệu. Lấy tên container bằng `docker ps --format '{{.Names}}'`.

- Persistence rất quan trọng — cài sai chỗ là mất khi redeploy. Xem
  [docs/coolify.md](docs/coolify.md).
- Nếu egress bị chặn (lỗi 403 / connection), mở các host trong
  [docs/troubleshooting.md](docs/troubleshooting.md).

**Không có terminal?** Hermes tự cài qua chat — xem
[docs/install-via-chat.md](docs/install-via-chat.md).

---

### Bước B2 — Cài cho **OpenClaw**

OpenClaw dùng chung backend ở Bước A (venv `~/.vn-stock-mcp/venv`). Chỉ cần copy
skill vào thư mục skills của OpenClaw:

```bash
mkdir -p ~/.openclaw/skills
cp -r ./skills/openclaw/vn-stock ~/.openclaw/skills/
```

Khởi động lại (hoặc reload) OpenClaw để nạp skill. Bản OpenClaw khai sẵn quyền
trong frontmatter `SKILL.md`:

- `permissions: [network, exec]` — cần chạy Python và gọi mạng ra ngoài.
- `allowedHosts` — chỉ 6 host dữ liệu (Vietcap, SSI, TCBS, Vietstock, SJC,
  Vietcombank). **Lần gọi dữ liệu đầu tiên OpenClaw sẽ hỏi duyệt các host này —
  cứ duyệt.** Skill không bao giờ yêu cầu API key hay khóa bí mật.
- `cacheStrategy: ttl-60s` — cache 60 giây, giá trong phiên vẫn đủ mới.

Thử: hỏi *"giá FPT hôm nay"* hoặc *"P/E của VNM"* trong OpenClaw.

---

## Cấu trúc repo

```
vn-stock-skill/
├── skills/
│   ├── hermes/vn-stock/SKILL.md      # Skill cho Hermes Agent
│   └── openclaw/vn-stock/SKILL.md    # Skill cho OpenClaw
├── scripts/
│   ├── setup-vn-stock.sh             # Cài trên máy thường
│   └── setup-in-docker.sh            # Cài vào container
├── docs/
│   ├── coolify.md                    # Deploy qua Coolify
│   ├── troubleshooting.md            # Gỡ rối
│   └── mcp-vs-skill.md               # Nên chọn cách nào
└── README.md
```

---

## Skill hay MCP?

Server `vnstock-mcp-server` cung cấp **36 MCP tool**. Bạn có thể dùng nó trực
tiếp thay vì qua skill.

| | Skill (repo này) | MCP trực tiếp |
|---|---|---|
| Context | Chỉ nạp khi cần | Nạp 36 tool **mọi lượt chat** |
| Linh hoạt | Agent tự viết code — backtest, lọc tuỳ ý | Bó trong 36 tool |
| Tốc độ | Chậm hơn (sinh + chạy code) | Nhanh, gọi thẳng |
| Slash command | `/vn-stock ...`, ghép được nhiều skill | Không |

**Khuyến nghị cho Hermes: dùng Skill.** Chi tiết:
[docs/mcp-vs-skill.md](docs/mcp-vs-skill.md)

---

## Ví dụ

```
/vn-stock giá FPT 3 tháng gần nhất, kèm RSI và MACD
/vn-stock so sánh P/E, P/B, ROE của VNM, MSN, SAB
/vn-stock cổ đông lớn và giao dịch nội bộ của HPG
/vn-stock bảng giá VN30 hôm nay
/vn-stock giá vàng SJC và tỷ giá USD
/vn-stock báo cáo tài chính 4 quý gần nhất của VCB
```

---

## 🚫 Vì sao không có chức năng đặt lệnh

Skill này **chỉ đọc**. Đó là chủ ý, ba lý do:

**Pháp lý.** Để AI agent tự động đặt lệnh là chuyển từ "phân tích danh mục"
sang "thực hiện giao dịch tuỳ ý" — lĩnh vực chịu quản lý chặt theo luật chứng
khoán Việt Nam.

**Kỹ thuật.** LLM không có cơ chế "tôi không đủ tin cậy để phán". Nó sẽ luôn
trả lời trôi chảy và tự tin, kể cả khi dữ liệu không đủ để kết luận. Sự trôi
chảy đó nguy hiểm hơn sự thiếu chính xác.

**Thực tế.** MUA/BÁN/GIỮ chỉ có nghĩa khi biết vốn, thời hạn đầu tư, tỷ trọng
danh mục, khả năng chịu lỗ. Skill chỉ thấy giá và báo cáo tài chính.

Vì vậy SKILL.md ép agent trả lời theo khung có cấu trúc — **Tín hiệu thuận /
Tín hiệu nghịch / Điều chưa biết / Yếu tố phụ thuộc vào bạn** — thay vì một từ
kết luận. Mục "Điều chưa biết" là quan trọng nhất: nó buộc mô hình lộ ra chỗ
đang đoán, thay vì lấp liếm bằng văn phong tự tin.

Muốn đổi thì cứ sửa SKILL.md — repo của bạn, tuỳ bạn. Nhưng tối thiểu hãy bắt
nó kèm **mức giá căn cứ**, **điều kiện khiến kết luận sai**, và **khung thời
gian**. Khuyến nghị không kiểm chứng được thì không phải khuyến nghị.

---

## Ghi công

Repo này chỉ là lớp đóng gói. Công sức thật thuộc về:

- **[vnstock](https://github.com/thinh-vu/vnstock)** — Thịnh Vũ. Thư viện dữ
  liệu gốc, MIT.
- **[vnstock-mcp-server](https://github.com/MaoBui2907/vnstock-mcp-server)** —
  Mao Bui. MCP wrapper không chính thức, MIT.
- **[vnstock-agent-guide](https://github.com/vnstock-hq/vnstock-agent-guide)** —
  tài liệu tham chiếu API cho AI agent.

Dữ liệu đến từ public API của **VCI (Vietcap)**, **TCBS**, **SSI**.

---

## ⚠️ Miễn trừ trách nhiệm

Công cụ này phục vụ **nghiên cứu và phân tích**, không phải tư vấn đầu tư.

- Kể cả khi số liệu đúng, kết luận vẫn do LLM suy ra — có thể sai.
- Dữ liệu từ API công khai bên thứ ba, không đảm bảo chính xác hay kịp thời.
- Đầu tư chứng khoán có rủi ro mất vốn. Bạn tự chịu trách nhiệm cho quyết định
  của mình.
- Tác giả repo không chịu trách nhiệm cho bất kỳ thiệt hại tài chính nào.

---

## Giấy phép

[MIT](LICENSE)
