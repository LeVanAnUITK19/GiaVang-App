# REST API

Base path: `/api/v1`; mọi response thành công dùng envelope `{ success, data, meta? }`. Lỗi dùng `{ success:false, error:{code,message} }`. Swagger UI ở `/api/docs`, OpenAPI JSON ở `/api/openapi.json`.

| Phương thức | Đường dẫn | Mục đích |
|---|---|---|
| GET | `/config` | tên ứng dụng, trạng thái cấu hình provider, URL pháp lý |
| GET | `/sources/status` | trạng thái nguồn dữ liệu |
| GET | `/market/overview` | trạng thái giá mới nhất và độ cũ |
| GET | `/gold/products` | catalog, hỗ trợ brand/category/region/search |
| GET | `/gold/products/:id` | chi tiết sản phẩm và giá mới nhất |
| GET | `/gold/prices` | giá mới nhất, bộ lọc productId/brand/region |
| GET | `/gold/prices/:id` | giá mới nhất của một sản phẩm |
| GET | `/gold/prices/:id/history?days=7&limit=500` | lịch sử raw |
| GET | `/gold/prices/:id/statistics?days=30` | thống kê trong khoảng ngày |
| GET | `/gold/brands`, `/gold/regions`, `/gold/compare?ids=a,b` | bộ lọc và so sánh |
| GET | `/world/gold`, `/world/gold/history` | spot XAU/VND và lịch sử |
| POST | `/installations` | đăng ký client, nhận bearer token một lần |
| PATCH/DELETE | `/installations/me` | cập nhật metadata/xóa client và cảnh báo liên quan |
| PUT | `/installations/me/fcm-token` | cập nhật FCM token (backend endpoint; client hiện chưa tích hợp) |
| GET/POST | `/alerts` | liệt kê/tạo cảnh báo của client đã đăng ký |
| GET/PATCH/DELETE | `/alerts/:id` | đọc/sửa/xóa cảnh báo |
| POST | `/internal/jobs/collect-prices` | gọi adapter đã bật |
| POST | `/internal/jobs/aggregate-history?days=90` | tổng hợp OHLC ngày |
| POST | `/internal/jobs/evaluate-alerts` | đánh dấu các mức giá đã chạm |

`/alerts` và `/installations/me` yêu cầu `Authorization: Bearer <token>`. `/internal/jobs/*` yêu cầu `X-Internal-Job-Secret`. Không gửi khóa provider hoặc Mongo URI từ ứng dụng di động.

Health endpoints ngoài base path: `GET /health` và `GET /ready`. Mã lỗi phổ biến: `VALIDATION_ERROR`, `NOT_FOUND`, `UNAUTHORIZED`, `RATE_LIMITED`, `NOT_READY`.

## Ghi chú về tích hợp

Mobile gọi `GET /gold/prices` và `GET /world/gold`; biểu đồ truy vấn lịch sử. API hiện cung cấp quote nội địa khi một adapter đã ghi product + buy/sell snapshot. Chỉ có adapter GoldAPI XAU/VND trong mã hiện tại. Tác vụ đánh giá ngưỡng chưa gửi push cho tới khi tích hợp Firebase Admin và FCM.
