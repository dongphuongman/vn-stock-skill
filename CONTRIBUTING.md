# Đóng góp

## Báo lỗi

Mở issue kèm output của:

```bash
<venv>/bin/pip list | grep -i vnstock
<venv>/bin/python -c "import vnstock; print(vnstock.__version__)"
hermes doctor
```

## Sửa SKILL.md

SKILL.md là tài liệu chỉ dẫn cho LLM, không phải code. Vài nguyên tắc:

- **Phần `description` quyết định skill có được kích hoạt hay không.** Viết đủ
  từ khoá người dùng thật sẽ gõ, gồm cả cách nói không chính thức.
- **Ví dụ code phải chạy được thật.** Test trước khi commit.
- **Giữ nguyên các ràng buộc an toàn** — không bịa số liệu, không khuyến nghị
  mua/bán. Nếu muốn đổi, mở issue thảo luận trước.

## Test

Trước khi gửi PR, chạy:

```bash
bash -n scripts/*.sh                    # kiểm tra cú pháp
./scripts/setup-vn-stock.sh             # cài thật
```

Và test skill với ít nhất: một mã hợp lệ, một mã không tồn tại (phải báo lỗi
chứ không bịa), một khoảng ngày rơi vào kỳ nghỉ.

## Thêm nền tảng mới

Muốn thêm skill cho agent khác (Claude Code, Cursor...), tạo
`skills/<nền-tảng>/vn-stock/SKILL.md` theo định dạng frontmatter của nền tảng
đó. Phần nội dung tiếng Việt dùng chung được.
