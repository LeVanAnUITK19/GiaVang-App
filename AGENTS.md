# Hướng dẫn làm việc trong Vàng Việt

- Giữ giao diện tiếng Việt, phong cách kem/vàng nâu trong `mobile/lib/core/design.dart` và các ảnh thiết kế đã đính kèm.
- Giá mẫu phải luôn có nhãn “minh họa”, không dùng làm giá thật, lãi/lỗ thật hay lịch sử giá thật. Production build phải truyền `ENABLE_DEMO_DATA=false`.
- Không scraping trang vàng. Chỉ đưa vào ứng dụng dữ liệu từ nguồn đã có quyền truy cập, lưu trữ và tái hiển thị.
- Không nhúng URI MongoDB, API key, internal job secret, FCM key hoặc khóa ký vào ứng dụng di động hay Git.
- Backend thay đổi schema cần cập nhật `docs/DATABASE.md`; API thay đổi cần cập nhật `docs/API.md`.
- Dữ liệu khối lượng dùng nano-gram và tiền VND nguyên; tránh số thực trong phép tính tài sản.
- Chạy formatter, analyzer và test trước khi bàn giao thay đổi ảnh hưởng đến mã nguồn.
