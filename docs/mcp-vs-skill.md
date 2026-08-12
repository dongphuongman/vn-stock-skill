# Skill hay MCP?

`vnstock-mcp-server` cung cấp **36 MCP tool**. Bạn có thể dùng trực tiếp qua MCP
thay vì qua skill. Hai cách khác bản chất.

## So sánh

| | Skill | MCP |
|---|---|---|
| Cách hoạt động | Agent tự viết code Python | Agent gọi tool có sẵn |
| Context | Chỉ nạp khi kích hoạt | Nạp 36 tool **mọi lượt chat** |
| Tốc độ | Chậm hơn (sinh + chạy code) | Nhanh |
| Độ tin cậy | Có thể sinh code lỗi | Ổn định hơn |
| Linh hoạt | Vô hạn — backtest, lọc tuỳ ý, vẽ biểu đồ | Bó trong 36 tool |
| Slash command | `/vn-stock ...`, ghép được nhiều skill | Không |

## Khuyến nghị cho Hermes: Skill

Ba lý do:

**Chi phí context.** MCP nạp cả 36 tool vào context ở mọi lượt chat, kể cả khi
bạn đang hỏi chuyện không liên quan. Hermes hay được dùng cho phiên chạy dài
(cron, messaging gateway), nên context bị ăn mòn liên tục là vấn đề thật.

**Slash command ghép được.** Mọi skill đã cài tự động thành slash command, và
Hermes cho xâu chuỗi nhiều skill trong một tin nhắn:

```
/vn-stock /plan lọc VN30 có ROE > 15% rồi lên kế hoạch theo dõi
```

MCP tool không ghép được kiểu này.

**Vòng lặp tự học.** Hermes tự đúc pattern thành skill mới sau các tác vụ phức
tạp thành công. Skill là định dạng gốc của cơ chế đó — dùng `/vn-stock` vài lần
cho một loại phân tích, Hermes sẽ tự tạo skill hẹp hơn theo thói quen của bạn.
Đi đường MCP thì mất phần này.

## Khi nào chọn MCP

Nếu bạn chủ yếu tra cứu đơn giản, lặp đi lặp lại ("giá VNM hôm nay") và muốn
trả lời tức thì không qua bước sinh-chạy code.

**Đừng cài cả hai trên Hermes** — bạn sẽ trả giá context của MCP mà vẫn không
dùng tới.

## Cài MCP (nếu chọn hướng này)

```bash
hermes mcp add vnstock -- /opt/data/vn-stock/venv/bin/vnstock-mcp-server --transport stdio
hermes mcp list
```

Cú pháp có thể khác tuỳ phiên bản — kiểm tra `hermes mcp --help`.

Với OpenClaw, thêm vào cấu hình MCP:

```json
{
  "mcpServers": {
    "vnstock": {
      "command": "/đường/dẫn/tuyệt/đối/venv/bin/vnstock-mcp-server",
      "args": ["--transport", "stdio"]
    }
  }
}
```

Phải dùng **đường dẫn tuyệt đối** — agent thường không kế thừa PATH của shell.

## Chế độ mạng

Nếu agent chạy trên máy khác:

```bash
vnstock-mcp-server --transport streamable-http --host 0.0.0.0 --port 8000 --path /mcp
```

⚠️ Cổng này **không có xác thực**. Nếu mở ra Internet, đặt sau reverse proxy có
HTTPS + Basic Auth, hoặc bind `127.0.0.1` rồi đi qua SSH tunnel.

## Danh sách 36 tool

**Doanh nghiệp (13):** `get_company_overview`, `get_company_news`,
`get_company_events`, `get_company_shareholders`, `get_company_officers`,
`get_company_subsidiaries`, `get_company_reports`, `get_company_dividends`,
`get_company_insider_deals`, `get_company_ratio_summary`,
`get_company_trading_stats`, `list_all_companies_with_details`,
`list_all_icb_industries`

**Tài chính (5):** `get_income_statements`, `get_balance_sheets`,
`get_cash_flows`, `get_finance_ratios`, `get_raw_report`

**Giá (5):** `get_quote_history_price`, `get_quote_intraday_price`,
`get_quote_price_depth`, `get_price_board`, `get_quote_price_with_indicators`

**Danh mục mã (5):** `get_all_symbols`, `get_all_symbols_detailed`,
`get_all_symbol_groups`, `get_all_symbols_by_group`, `get_all_symbols_by_industry`

**Quỹ (6):** `list_all_funds`, `search_fund`, `get_fund_nav_report`,
`get_fund_top_holding`, `get_fund_industry_holding`, `get_fund_asset_holding`

**Khác (2):** `get_gold_price`, `get_exchange_rate`
