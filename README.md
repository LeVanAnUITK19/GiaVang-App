# Vàng Việt

Ứng dụng Flutter cho Android/iOS theo dõi giá vàng, biểu đồ, tài sản cá nhân và các công cụ tính toán; API Node.js/TypeScript dùng MongoDB Atlas để lưu sản phẩm, báo giá, lịch sử, cài đặt và cảnh báo.

## Bắt đầu nhanh

Yêu cầu: Flutter/Dart theo `mobile/pubspec.yaml`, Node.js 22, npm và (tùy chọn) Docker.

```powershell
# API — chạy được ở chế độ degraded khi chưa có MongoDB; /ready sẽ báo 503.
cd backend
Copy-Item .env.example .env
npm ci
npm run dev

# Ứng dụng — mở terminal khác.
cd mobile
flutter pub get
flutter run --dart-define-from-file=../config/development.json
```

Trên Android Emulator, cấu hình phát triển dùng `10.0.2.2` để gọi máy chủ trên máy phát triển. Thiết bị thật cần đổi URL sang IP LAN của máy. Giá mẫu chỉ phục vụ xem UI và được gắn nhãn; ứng dụng không giả lập giá trong cấu hình production.

## Cấu trúc

- `mobile/`: Flutter, 5 tab chính, màn hình chi tiết, biểu đồ, tài sản/giao dịch, tiện ích, onboarding và lưu dữ liệu cục bộ.
- `backend/`: Express/TypeScript, REST API `/api/v1`, OpenAPI `/api/docs`, MongoDB/Mongoose, bộ thu thập giá vàng thế giới và nội địa tùy chọn.
- `config/`: cấu hình `--dart-define-from-file` cho phát triển và mẫu production.
- `docs/`: kiến trúc, dữ liệu, bảo mật, cấu hình dịch vụ và phát hành.

## Giá và dữ liệu

Backend có adapter GoldAPI.io cho giá vàng thế giới XAU/VND và adapter tùy chọn Nhịp Số cho giá nội địa. Provider nội địa mặc định tắt; cần Secret API key, quyền hiển thị dữ liệu phù hợp và bật lịch thu thập ở backend trước khi có giá thật. Không scraping trang vàng. Xem [docs/DATA_PROVIDERS.md](docs/DATA_PROVIDERS.md).

## Lệnh kiểm tra và build

```powershell
cd backend
npm run typecheck
npm test
npm run build

cd ../mobile
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=../config/development.json
```

## Trước khi đưa lên production

1. Tạo MongoDB Atlas, cấp IP access list và điền URI vào secret `MONGODB_URI`.
2. Deploy backend HTTPS, cấu hình `INTERNAL_JOB_SECRET`, `INSTALLATION_TOKEN_PEPPER`, CORS, email hỗ trợ và URL chính sách.
3. Xác nhận gói/quyền hiển thị của nguồn giá, thêm Secret API key vào Render và bật provider cùng lịch thu thập. GoldAPI.io cung cấp spot XAU/VND; Nhịp Số cung cấp giá mua/bán nội địa.
4. Sao chép `config/production.example.json` thành `config/production.json`, thay URL API thật; tệp production đã được gitignore.
5. Cấu hình Firebase, khóa ký Android, trang quyền riêng tư/điều khoản và hoàn tất các bước trong [docs/IMPLEMENTATION_STATUS.md](docs/IMPLEMENTATION_STATUS.md).

Không commit `.env`, URI, khóa API, Firebase service account hoặc khóa ký ứng dụng. Hướng dẫn thiết lập và các phần tích hợp còn chờ thông tin nằm trong thư mục `docs/`.
