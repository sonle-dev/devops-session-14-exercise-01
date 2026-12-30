# Bài tập 1: Giao tiếp giữa 2 người khổng lồ

* **Môn học:** [BE-105] DevOps
* **Session:** 14 - Tạo dashboard với Grafana
* **Học viên:** sonledev

## 1. Chạy

```bash
docker compose up -d
```

[`docker-compose.yml`](docker-compose.yml) có `prometheus` và `grafana`. Grafana mở port `3000`, vào `http://localhost:3000`, đăng nhập `admin` / `admin`, rồi đổi mật khẩu khi được hỏi. Trên VPS thật thì đặt sẵn mật khẩu khác: `GRAFANA_PASSWORD=... docker compose up -d`.

## 2. Thêm Prometheus làm Data Source

1. Menu bên trái: **Connections → Data sources → Add data source**.
2. Chọn **Prometheus**.
3. Ở ô **Prometheus server URL**, nhập `http://prometheus:9090`.
4. Kéo xuống cuối, bấm **Save & test**.
5. Hiện `Successfully queried the Prometheus API.` là xong.

(Tên nút theo Grafana 13.4.1.)

## 3. Bẫy: `localhost:9090` hay `prometheus:9090`?

Phải là **`http://prometheus:9090`**.

- Người gọi Prometheus là **container Grafana**, không phải trình duyệt. Trình duyệt chỉ gửi câu hỏi tới Grafana, Grafana đi lấy số liệu rồi trả về.
- Trong container Grafana, `localhost` là chính nó. Ở đó không có gì nghe cổng 9090 nên bị `connection refused`.
- Compose đặt các service vào chung một mạng và có DNS riêng, nên tên service `prometheus` được đổi thành IP của container Prometheus. IP có đổi sau khi tạo lại container thì tên vẫn đúng.

Dễ nhầm vì hai lý do: mở `localhost:9090` trên trình duyệt thì lại chạy được (do Compose publish cổng ra máy Host), và ô nhập URL của Grafana có chữ mờ gợi ý đúng `http://localhost:9090`.

Hai container gọi nhau không cần `ports`. Em chỉ mở 9090 ở `127.0.0.1` để tiện xem, bỏ đi Grafana vẫn chạy.

## Kiểm tra

`./test.sh`, kết quả ở [`test-output.txt`](test-output.txt):

| URL | Kết quả Save & test |
|---|---|
| `http://localhost:9090` | Lỗi `dial tcp [::1]:9090: connect: connection refused` |
| `http://prometheus:9090` | `Successfully queried the Prometheus API.` |

Test thêm Data Source bằng API của Grafana. Các bước trên giao diện em đã bấm thử với URL đúng. Chạy trên Docker Desktop, chưa chạy trên VPS.
