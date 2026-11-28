# Nguồn giá và quyền sử dụng dữ liệu

## Trạng thái hiện tại

- Adapter backend duy nhất là GoldAPI.io cho spot XAU/VND, dùng header `x-access-token` và chỉ chạy khi `WORLD_GOLD_PROVIDER_ENABLED=true` cùng `WORLD_GOLD_API_KEY`.
- Giá vàng miếng/nhẫn nội địa cần một nhà cung cấp khác. Chưa có API SJC/DOJI/PNJ/BTMC được cấp quyền hoặc được kết nối; production không tạo báo giá nội địa giả.
- Dữ liệu trong chế độ xem trước chỉ để kiểm tra giao diện và luôn được đánh dấu minh họa.

GoldAPI công bố endpoint XAU/VND và giới hạn gói miễn phí 150 requests/tháng trên [trang API/pricing](https://www.goldapi.io/). Mặc định backend thu thập mỗi 300 phút, tương đương khoảng 145 lần trong 30 ngày cộng một lần khởi động. Điều khoản [GoldAPI Terms](https://www.goldapi.io/kb/tos) cho phép hiển thị trong ứng dụng người dùng theo license nhưng không cho bán lại/tái phân phối độc lập dữ liệu; chủ tài khoản cần xác nhận gói phù hợp trước khi phát hành.

[Trang giá vàng trực tuyến SJC](https://www.sjc.com.vn/gia-vang-online) là nguồn tham khảo chính thức cho người dùng, nhưng chưa xác minh được API công khai và quyền tự động thu thập/tái hiển thị. Không scraping trang này hoặc trang thương hiệu khác.

## Kết nối nguồn nội địa

1. Chọn nhà cung cấp có quyền dùng cho ứng dụng thương mại, khu vực, tần suất, lịch sử, cache và hiển thị nguồn rõ ràng.
2. Viết adapter backend `src/providers`, xác thực schema/đơn vị/thời gian, đặt timeout, ghi lỗi an toàn, lưu health status.
3. Upsert `gold_products`, lưu `latest_gold_prices` và `gold_price_history` có `sourceId`, URL nguồn và timestamp.
4. Kiểm tra quote stale, thay đổi lớn bất thường và các trường giá dương trước khi cập nhật latest.
5. Thử endpoint staging và công bố nguồn dữ liệu/chú thích trong app.

Không đưa khóa provider vào Flutter. Liên hệ hỗ trợ trước khi bật giá production nếu license không cho phép hiển thị, cache hoặc biểu đồ lịch sử.
