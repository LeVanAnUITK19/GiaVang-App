# Build Android release

Debug APK có thể build cục bộ. Release hiện chưa cấu hình khóa riêng và không sẵn sàng phát hành: Gradle còn dùng debug signing khi build `release`.

1. Tạo upload keystore ngoại tuyến và backup an toàn. Đặt alias/password trong `mobile/android/key.properties` (đã gitignore); không gửi khóa lên repo.
2. Sửa `mobile/android/app/build.gradle.kts` để đọc properties/secret và chỉ ký release bằng upload key; bỏ cấu hình debug signing cho release.
3. Cập nhật application ID, version/build number, target/compile SDK nếu cần theo yêu cầu Google Play tại thời điểm phát hành.
4. Sao chép `config/production.example.json` thành `config/production.json`, điền HTTPS URL backend thật và tắt demo.
5. Chạy:

   ```powershell
   cd mobile
   flutter analyze
   flutter test
   flutter build appbundle --release --dart-define-from-file=../config/production.json
   ```

6. Kiểm tra AAB ký đúng, cài thử internal track, xem startup/offline/đăng ký quyền riêng tư, logcat, link API và phiên bản.

Biến `API_BASE_URL` phải là public HTTPS endpoint `/api/v1`. Không nhúng MongoDB URI, GoldAPI key hoặc `INTERNAL_JOB_SECRET` vào app.
