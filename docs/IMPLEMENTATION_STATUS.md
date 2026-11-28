# Trạng thái bàn giao

## Đã triển khai trong workspace

- Flutter app phong cách kem/vàng theo tham chiếu, 5 tab chính và màn hình chi tiết cho giá, biểu đồ, danh mục/giao dịch, công cụ tiện ích, cài đặt, kiến thức, backup/restore và pháp lý.
- Logo/icon Vàng Việt tạo trong workspace; icon Android adaptive và icon iOS theo bộ asset.
- Lưu giao dịch cục bộ SQLite, tùy chọn/favorites/cache ở thiết bị; tính khối lượng bằng fixed-point và cost basis theo bình quân gia quyền.
- Giá mẫu cho xem trước được gắn nhãn; production define có thể tắt mẫu. Chart production đọc history API và để trạng thái trống khi chưa có history.
- Backend REST TypeScript/Express/Mongoose, health/readiness, validation, rate limit, OpenAPI, token installation, alert CRUD, protected jobs, Mongo schema/index/TTL và GoldAPI adapter cho XAU/VND.
- Cấu hình development/production mẫu, Docker, Render blueprint, CI và hướng dẫn Atlas/Firebase/AdMob/release/store/privacy.

## Còn cần dữ liệu/tài khoản của chủ app

1. MongoDB Atlas URI, database user/IP access, cùng domain HTTPS backend sau khi deploy.
2. Nhà cung cấp giá nội địa có giấy phép hiển thị và adapter cho bảng SJC/DOJI/PNJ/BTMC. Không có nguồn đó nên production không có quote nội địa.
3. GoldAPI license/key nếu muốn bật XAU/VND; kiểm tra mức gói/điều khoản trước khi publish.
4. Tên/email/domain pháp lý thật, chính sách hoàn chỉnh và support email.
5. Firebase project, FCM credentials/client plugin nếu muốn push; AdMob app/ad unit/consent nếu muốn quảng cáo.
6. Keystore upload và tài khoản store của chủ app.

## Chưa được bật trong bản này

- Đồng bộ transaction portfolio lên cloud; danh mục tài sản riêng nằm trên thiết bị.
- Firebase push delivery và đồng bộ cảnh báo local sang API.
- Sản phẩm/quy trình người dùng đăng nhập; app dùng dữ liệu cục bộ và API giá công khai.
- Quảng cáo, analytics, mua gói/gỡ quảng cáo.
- Giá mua/bán vàng nội địa và lịch sử thực cho các thương hiệu Việt.

## Lệnh bàn giao đã chạy

Kiểm tra cuối: `npm run typecheck`, `npm test` (3/3) và `npm run build` đều đạt. Flutter `dart format`, `flutter analyze` và `flutter test` (3/3) đều đạt; APK debug được build thành công gồm icon/UI hiện tại. Smoke check local cho `/health` trả 200; `/ready` trả 503 khi chưa cấu hình Atlas như dự kiến.

## Phát hành

Chưa phát hành được: production API/Atlas/provider/legal URL chưa cấu hình; Firebase chưa tích hợp; release Android hiện dùng debug signing; iOS build cần môi trường macOS/Xcode.
