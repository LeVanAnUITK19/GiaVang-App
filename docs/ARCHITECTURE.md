# Kiến trúc

## Thành phần

```text
Flutter (Android / iOS)
  ├─ AppModel + SharedPreferences (tùy chọn, giao diện, cảnh báo và cache giá)
  ├─ SQLite (giao dịch vàng riêng trên thiết bị)
  └─ Dio → HTTPS API
             ├─ Express 5 / TypeScript / Zod / Helmet / rate limit
             └─ Mongoose → MongoDB Atlas
                  ├─ gold_products / latest_gold_prices
                  ├─ gold_price_history / daily_gold_aggregates
                  ├─ app_installations / price_alerts
                  └─ provider_status / job_runs / app_config
```

`AppModel` giữ trạng thái phiên chạy và tải bản cache cục bộ trước. API giá được gọi khi `API_BASE_URL` được thiết lập. Giao dịch, lượng vàng và giá vốn ở SQLite trên thiết bị; không đồng bộ danh mục tài sản lên Atlas ở bản hiện tại. Backend chỉ nhận dữ liệu cài đặt và cảnh báo khi client gọi API cài đặt có token.

## Nguồn giá

Backend có hai adapter giá tùy chọn: GoldAPI.io cho spot thế giới `XAU/VND` và Nhịp Số cho giá mua/bán vàng nội địa. Cả hai chỉ chạy khi có API key, bật provider và bật lịch thu thập; key chỉ nằm ở backend. Giá nội địa được chuẩn hóa về VND/lượng, ghi kèm nguồn và mốc cập nhật vào MongoDB. Lịch sử bắt đầu tích lũy từ lần thu thập đầu tiên, không có dữ liệu cũ để backfill. Khi chưa có snapshot thật, production hiển thị trạng thái trống.

## Bảo mật

- HTTPS ở môi trường deploy; Helmet, CORS allowlist, giới hạn body JSON và 120 yêu cầu/phút/IP.
- Tác vụ nội bộ dùng `X-Internal-Job-Secret` so sánh thời gian cố định.
- Token cài đặt chỉ lưu dạng HMAC-SHA256 với pepper ở MongoDB; token thô trả về một lần khi đăng ký.
- Giá giao dịch cá nhân chỉ ở SQLite. JSON backup do người dùng tự xuất/nhập.
- `/health` dùng kiểm tra tiến trình; `/ready` chỉ thành công khi MongoDB kết nối.

## Trạng thái degraded

API có thể khởi động khi chưa có MongoDB ở chế độ phát triển; endpoint phụ thuộc database trả lỗi và `/ready` là 503. Production bắt buộc `MONGODB_URI` và từ chối `ENABLE_DEMO_DATA=true`.
