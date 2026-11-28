# Khắc phục sự cố

| Triệu chứng | Nguyên nhân thường gặp / cách xử lý |
|---|---|
| `/health` 200 nhưng `/ready` 503 | `MONGODB_URI` sai, IP deploy chưa nằm trong Atlas Network Access, DB user/password sai hoặc DNS SRV chưa hoạt động. |
| Android Emulator không gọi `localhost` | Dùng `10.0.2.2` trong `config/development.json`; thiết bị thật dùng IP LAN. |
| Giá nội địa trống | Chưa có adapter/nguồn nội địa; GoldAPI hiện chỉ cung cấp spot XAU/VND. Không bật demo trong production để che lỗi. |
| Giá thế giới trống | Kiểm tra `WORLD_GOLD_PROVIDER_ENABLED`, key/license, Atlas và `/api/v1/sources/status`; gọi job nội bộ có secret chỉ trong môi trường tin cậy. |
| Biểu đồ rỗng | Backend cần history snapshots; chart không tự tạo dữ liệu mẫu với quote live. Kiểm tra `gold_price_history` và khoảng ngày. |
| `AUTH_NOT_CONFIGURED` | Đặt `INSTALLATION_TOKEN_PEPPER` và restart; ứng dụng hiện chưa đồng bộ cảnh báo tự động. |
| Không có push alert | Firebase client/backend chưa tích hợp; job chỉ đánh dấu ngưỡng chạm, chưa gửi FCM. |
| `flutter pub get` lỗi | Kiểm tra Flutter/Dart phiên bản khớp `pubspec.yaml`, quyền mạng tới pub.dev và Android SDK. |
| Release build ký debug | Chưa cấu hình upload keystore; xem `docs/ANDROID_RELEASE.md`. |
| CORS chặn browser client | Thêm exact HTTPS origin vào `CORS_ALLOWED_ORIGINS`; không bật wildcard trong production. Flutter mobile không cần CORS header. |

Không gửi log có URI, provider key, internal secret, bearer token, FCM token hoặc file keystore lên issue/chat.
