# Kiểm tra dự án

## Flutter

```powershell
cd mobile
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=../config/development.json
```

Test hiện có kiểm tra giá vốn bình quân khi bán một phần, chặn bán quá số lượng đã mua và quy đổi đơn vị bằng integer/fixed-point.

## Backend

```powershell
cd backend
npm ci
npm run typecheck
npm test
npm run build
```

Unit test provider chỉ kiểm tra parse response; không gọi GoldAPI hoặc MongoDB. Tích hợp Atlas/nguồn dữ liệu cần staging riêng: kiểm tra `/health`, `/ready`, `/api/docs`, `/sources/status`, snapshot mới, lịch sử, stale quote, giới hạn request và secret route.

## Kiểm tra thủ công trước phát hành

- Xóa app data rồi hoàn thành onboarding; đổi tab liên tục và kiểm tra state không mất.
- Tạo mua/venda, sửa/xóa giao dịch, bán một phần, kiểm tra cost basis, lãi đã/chưa thực hiện và backup/restore.
- Đổi đơn vị lượng/chỉ/phân/gram/ounce, tính mua/bán với giá trống và giá nhập tay.
- Tắt mạng; xác nhận cache rõ nguồn/thời gian, không hiển thị chart/giá demo như thật.
- Kiểm tra cảnh báo local, dark mode, font scaling và legal text trên thiết bị thật.
