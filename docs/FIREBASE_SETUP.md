# Firebase và thông báo đẩy

Firebase chưa được thêm vào Flutter build. Backend hiện có schema, token endpoint và job đánh giá mức giá; job chưa gửi FCM. Không hiển thị UI như thể push đã đăng ký.

Để bật sau:

1. Tạo Firebase project và Android app `vn.vangviet.vang_viet`; iOS bundle ID hiện là `vn.vangviet.vangViet`.
2. Thêm `google-services.json` và `GoogleService-Info.plist` — cả hai đã được gitignore. Cấu hình Google Services plugin/CocoaPods theo Firebase SDK hiện hành.
3. Thêm `firebase_core`/`firebase_messaging` tương thích với Flutter, xin quyền iOS/Android notification, xử lý token refresh, deep links và opt-out.
4. Gửi token thiết bị qua `PUT /api/v1/installations/me/fcm-token` kèm installation bearer token. Không ghi FCM token vào log.
5. Khởi tạo Firebase Admin ở backend bằng workload identity hoặc secret file ngoài repo. Giới hạn service account chỉ gửi message và luân phiên khóa.
6. Thực hiện push sau khi đánh dấu crossing idempotent; xử lý token không hợp lệ, rate limit, quiet hours, timezone và tắt cảnh báo.
7. Kiểm tra staging trên thiết bị thật, cả foreground/background/terminated, trước khi bật `evaluate-alerts` theo lịch.

Hiện client lưu cảnh báo trên thiết bị; chưa đồng bộ cảnh báo qua API và chưa gửi notification.
