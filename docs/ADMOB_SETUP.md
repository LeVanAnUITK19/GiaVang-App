# AdMob (chưa tích hợp)

Không có SDK quảng cáo hoặc banner placeholder trong bản hiện tại. Trước khi thêm quảng cáo:

1. Tạo app/ad units trong AdMob, khai báo package `vn.vangviet.vang_viet` và bundle ID `vn.vangviet.vangViet`.
2. Thêm Flutter Google Mobile Ads SDK và cấu hình app ID Android/iOS trong native manifest/plist bằng cấu hình môi trường. Không commit ID của ad unit dành cho production vào test screenshot.
3. Chỉ dùng test ad units cho development và CI; không click quảng cáo của chính mình.
4. Thêm consent flow theo vùng pháp lý (UMP nếu áp dụng), privacy policy, Data Safety và tracking disclosures trước khi tải quảng cáo cá nhân hóa.
5. Cho người dùng trả phí/gỡ quảng cáo chỉ sau khi thiết kế sản phẩm, thanh toán, restore purchase và quy định store đã được triển khai.
6. Kiểm tra cold start, offline, dark mode và layout 5 tab khi quảng cáo không tải được.

Không đặt ad unit ID, SDK hoặc quyền tracking trong production cho tới khi chủ ứng dụng phê duyệt chính sách và nội dung công bố.
