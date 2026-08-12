# Deploy qua Coolify / Docker

Hướng dẫn này dành cho trường hợp Hermes Agent chạy trong container do Coolify
quản lý.

## Vấn đề cốt lõi: persistence

Container do Coolify deploy có tên kèm hậu tố ngẫu nhiên
(`hermes-yz5chia6dgbf54dctcqu1e03`). Mọi thứ bạn cài bằng `docker exec` sẽ
**mất khi redeploy**, trừ khi nằm trong volume được mount.

Kiểm tra volume:

```bash
C=<tên-container>
docker inspect $C --format '{{json .Mounts}}' | python3 -m json.tool
```

Kết quả điển hình của image `nousresearch/hermes-agent`:

```json
[
  {
    "Type": "volume",
    "Name": "<id>_hermes-data",
    "Source": "/var/lib/docker/volumes/<id>_hermes-data/_data",
    "Destination": "/opt/data",
    "RW": true
  }
]
```

**Chỉ `/opt/data` được mount.** Vì vậy:

- venv phải đặt ở `/opt/data/vn-stock/venv`
- skill nguồn đặt ở `/opt/data/skills-src/`
- `HERMES_HOME` là `/opt/data`, nên skill đã cài nằm ở `/opt/data/skills/`

Đặt vào `/root/...` hay `/home/...` là mất.

## Tìm tên container

```bash
docker ps --format '{{.Names}}\t{{.Image}}' | grep hermes
```

## Cài

```bash
git clone https://github.com/<user>/vn-stock-skill.git
cd vn-stock-skill
HERMES_CONTAINER=<tên-container> ./scripts/setup-in-docker.sh
```

Script tự làm: kiểm tra môi trường build, tạo venv trong `/opt/data`, ghim
`vnstock==3.2.6`, test lấy giá FPT, `docker cp` skill vào rồi
`hermes skills install`.

## Xác nhận skill nằm đúng chỗ

```bash
docker exec -it $C sh -c 'ls -la /opt/data/skills/ | grep vn-stock'
```

Không thấy thì kiểm tra `HERMES_HOME`:

```bash
docker exec -it $C sh -c 'echo $HERMES_HOME'
```

## Kiểm tra egress

Hermes có subcommand `egress` kiểm soát mạng ra ngoài. Nếu đang bật whitelist,
`vnstock` sẽ không gọi được API và báo lỗi trông như "mã sai" trong khi thực ra
là mạng bị chặn.

```bash
docker exec -it $C hermes egress --help
```

Các host cần cho phép:

```
trading.vietcap.com.vn      # nguồn VCI (mặc định)
apipubaws.tcbs.com.vn       # nguồn TCBS
iboard.ssi.com.vn           # nguồn SSI
sjc.com.vn                  # giá vàng
portal.vietcombank.com.vn   # tỷ giá
```

## Cài qua chat (không dùng terminal)

Hermes có tool shell, nên nó tự cài được. Xem
[install-via-chat.md](install-via-chat.md).

## Chống mất khi Coolify xoá volume

Coolify có tuỳ chọn "Delete volumes" khi redeploy. Hai cách phòng:

### Cách A — Persistent Storage riêng

Coolify → resource Hermes → **Persistent Storage** → thêm mount cho
`/opt/data/vn-stock` và `/opt/data/skills` thành volume tách biệt. Xoá volume
chính không đụng tới chúng.

### Cách B — Post-deployment command

Coolify → resource Hermes → **Post-deployment Command**:

```bash
/opt/data/vn-stock/venv/bin/pip install -q vnstock-mcp-server "vnstock==3.2.6" \
  && hermes skills install /opt/data/skills-src/vn-stock
```

Tự phục hồi sau mọi lần deploy, nhưng chậm hơn mỗi lần.

## Cấu hình browser (Lightpanda)

Image `nousresearch/hermes-agent` đóng gói sẵn **Lightpanda**, headless browser
tương thích CDP, chạy ở `127.0.0.1:9222` **bên trong container**.

Kiểm tra:

```bash
docker exec -it $C sh -c 'curl -s http://127.0.0.1:9222/json/version'
```

Cấu hình (chạy trong container, không phải trên host):

```bash
docker exec -it $C hermes config set browser.cdp_url 'ws://127.0.0.1:9222/'
```

Config ghi vào `/opt/data/config.yaml` nên sống qua redeploy.

> Lightpanda nhẹ nhưng không phải Chromium đầy đủ — site nặng JavaScript có thể
> render thiếu. Nếu cần scrape CafeF/Vietstock mà lỗi, dựng thêm container
> Chromium (browserless) cùng network rồi trỏ `cdp_url` sang tên container đó,
> ví dụ `ws://chrome-cdp:3000`.

## Lưu ý bảo mật

Nếu VPS đang chạy Coolify, kiểm tra các cổng mở ra Internet:

```bash
docker ps --format '{{.Names}}\t{{.Ports}}' | grep '0.0.0.0'
```

Dashboard Traefik (`:8080`), Coolify (`:8000`), Grafana (`:3001`) nên đặt sau
xác thực hoặc giới hạn IP. Bạn sắp cho một AI agent có quyền chạy shell trên
chính máy này — bề mặt tấn công đáng thu hẹp trước.

Cũng nên cân nhắc chạy Hermes dưới user không phải root nếu môi trường cho phép.
