# MongoDB Atlas và collections

Database mặc định là `vang_viet`; đổi qua `MONGODB_DB_NAME`. Mongoose tạo index khi khởi động theo schema trong `backend/src/models/index.ts`.

| Collection | Nội dung | Chính sách |
|---|---|---|
| `gold_products` | mã, thương hiệu, loại vàng, độ tinh khiết, khu vực | mã `productId` duy nhất |
| `latest_gold_prices` | giá mua/bán nội địa hoặc spot, đơn vị, nguồn, thời điểm | truy vấn theo product và `collectedAt` |
| `gold_price_history` | quan sát raw theo thời điểm và nguồn | xóa raw sau 90 ngày |
| `daily_gold_aggregates` | OHLC ngày, số snapshot, nguồn | unique product + ngày |
| `app_installations` | HMAC token, nền tảng, lần hoạt động, FCM token tùy chọn | không lưu token bearer thô |
| `price_alerts` | product, hướng, giá đích và mốc đã kích hoạt | thuộc về một installation |
| `provider_status` | trạng thái/sự cố an toàn của adapter | không lưu thông tin bí mật |
| `job_runs` | thời gian/kết quả tác vụ | thông báo lỗi chỉ dùng mã an toàn |
| `app_config` | cài đặt backend có kiểm soát | không dùng để chứa secrets |

Giá lưu ở VND nguyên theo `VND/lượng` cho sản phẩm nội địa; quote quốc tế giữ đúng đơn vị provider (`VND/troy_ounce`). Không gộp hai đơn vị hoặc hiển thị chúng như cùng loại giá.

Tài sản và lịch sử mua/bán cá nhân hiện được lưu trong SQLite của thiết bị. Bản backup là JSON cục bộ do người dùng tự chuyển; không đồng bộ Cloud.
