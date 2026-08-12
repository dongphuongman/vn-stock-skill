# Changelog

## [1.0.0] - 2026-08-12

### Thêm
- Skill `vn-stock` cho Hermes Agent và OpenClaw
- Script cài cho máy thường (`setup-vn-stock.sh`) và Docker (`setup-in-docker.sh`)
- Tài liệu: Coolify/Docker, gỡ rối, so sánh MCP vs Skill, cài qua chat

### Ghi chú kỹ thuật
- Ghim `vnstock==3.2.6`. Bản 4.x bỏ module `explorer.tcbs` khiến
  `vnstock-mcp-server` crash lúc khởi động. Đã dò ngược: 4.0.5 hỏng,
  3.5.1 hỏng, 3.2.6 chạy được.
- Xác nhận server cung cấp 36 MCP tool (README gốc ghi "35+").
- Đã quét mã nguồn `vnstock-mcp-server` v1.0.4: không có `subprocess`,
  `eval`, `exec`, `base64`, `socket`, `urlopen`, `requests.post`. Dependency
  gồm 5 package công khai. Không yêu cầu API key.
- `vnstock-mcp-server --version` in ra `1.0.2` dù wheel là `1.0.4` — version
  string trong code chưa cập nhật, không ảnh hưởng chức năng.

### Quyết định thiết kế
- Skill **chỉ đọc**, không có chức năng đặt lệnh mua/bán.
- Ép agent trả lời theo khung Tín hiệu thuận / Tín hiệu nghịch / Điều chưa
  biết / Yếu tố phụ thuộc vào bạn, thay vì kết luận MUA/BÁN/GIỮ.
