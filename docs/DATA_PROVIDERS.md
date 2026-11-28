# Nguồn giá và quyền sử dụng dữ liệu

## Trạng thái hiện tại

- Adapter GoldAPI.io cung cấp spot XAU/VND, dùng header `x-access-token` và chỉ chạy khi `WORLD_GOLD_PROVIDER_ENABLED=true` cùng `WORLD_GOLD_API_KEY`.
- Đã có adapter Nhịp Số cho giá mua/bán nội địa. Adapter dùng Secret API key ở backend, tải danh mục loại vàng rồi đọc watchlist theo lô tối đa 6 loại để lưu báo giá vào MongoDB. Chỉ chạy khi `NIPHSO_GOLD_PROVIDER_ENABLED=true`, `NIPHSO_GOLD_API_KEY` hợp lệ và `ENABLE_SCHEDULED_JOBS=true`.
- Tài liệu [API vàng](https://nhipso.vn/tai-lieu/api/gold) công bố 6 thương hiệu/24 loại vàng; [watchlist](https://nhipso.vn/tai-lieu/api/watchlist) nhận tối đa 6 mục mỗi lần gọi. Phản hồi live hiện có 42 loại, gồm một giá Kitco quốc tế nên adapter bỏ loại này khỏi bảng nội địa. Với 41 loại còn lại, chu kỳ 60 phút dùng khoảng 5.160 request/tháng (7 lô mỗi chu kỳ và tải catalog 6 giờ/lần); 30 phút sẽ hơi vượt quota Free 10.000. [Gói Free](https://nhipso.vn/bang-gia) ghi dành cho cá nhân/thử nghiệm; xác nhận quyền hiển thị với nhà cung cấp trước khi phát hành app công khai.
- Dữ liệu trong chế độ xem trước chỉ để kiểm tra giao diện và luôn được đánh dấu minh họa.

GoldAPI công bố endpoint XAU/VND và giới hạn gói miễn phí 150 requests/tháng trên [trang API/pricing](https://www.goldapi.io/). Mặc định backend thu thập mỗi 300 phút, tương đương khoảng 145 lần trong 30 ngày cộng một lần khởi động. Điều khoản [GoldAPI Terms](https://www.goldapi.io/kb/tos) cho phép hiển thị trong ứng dụng người dùng theo license nhưng không cho bán lại/tái phân phối độc lập dữ liệu; chủ tài khoản cần xác nhận gói phù hợp trước khi phát hành.

[Trang giá vàng trực tuyến SJC](https://www.sjc.com.vn/gia-vang-online) là nguồn tham khảo chính thức cho người dùng, nhưng chưa xác minh được API công khai và quyền tự động thu thập/tái hiển thị. Không scraping trang này hoặc trang thương hiệu khác.

## Kết nối nguồn nội địa

1. Tạo Secret API key tại Nhịp Số và nhập key trong Render Dashboard dưới biến `NIPHSO_GOLD_API_KEY`; không đưa key vào Flutter hoặc Git.
2. Sau khi xác nhận gói/điều khoản phù hợp, bật `NIPHSO_GOLD_PROVIDER_ENABLED=true` và `ENABLE_SCHEDULED_JOBS=true`. Chu kỳ mặc định là 60 phút để giữ quota Free.
3. Adapter kiểm tra giá mua/bán dương, chuẩn hóa đơn vị về VND/lượng, giữ mốc cập nhật/nguồn và ghi giá mới cùng lịch sử vào MongoDB.
4. Lịch sử được tích lũy từ lúc bật collector; biểu đồ không tự có dữ liệu cũ của nhà cung cấp.
5. Kiểm tra `/api/v1/sources/status`, `/api/v1/gold/prices` và nguồn hiển thị trong app.

Không đưa khóa provider vào Flutter. [Điều khoản Nhịp Số](https://nhipso.vn/dieu-khoan) yêu cầu giữ ghi nguồn khi hiển thị dữ liệu tổng hợp; nếu app được phát hành công khai, xác nhận gói và quyền sử dụng trước khi bật production.
