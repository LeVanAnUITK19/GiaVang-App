# Chính sách quyền riêng tư — bản nháp để chủ ứng dụng hoàn thiện

**Cập nhật lần cuối:** 28/11/2026  
**Chủ sở hữu:** [Tên pháp nhân/chủ ứng dụng]  
**Liên hệ:** [Email hỗ trợ]  
**URL:** [URL công khai]

Vàng Việt lưu các giao dịch vàng, ghi chú, tùy chọn giao diện, mục tiêu tích lũy, yêu thích và cảnh báo cục bộ trên thiết bị. Dữ liệu danh mục cá nhân không được gửi tới máy chủ trong bản hiện tại. Người dùng có thể tự xuất/nhập bản backup JSON.

Khi kết nối API, ứng dụng gửi yêu cầu HTTPS để lấy giá và có thể gửi metadata cài đặt/cảnh báo nếu người dùng bật tính năng đồng bộ trong phiên bản tương lai. Backend có thể lưu dữ liệu thiết bị tối thiểu, token cài đặt đã hash và cảnh báo. Máy chủ deploy ghi log vận hành; không chủ định ghi URI, API key, token thô hoặc dữ liệu giao dịch cá nhân vào log.

Bản hiện tại không tích hợp analytics, advertising SDK, tracking SDK, Firebase push hoặc cloud sync trong ứng dụng Flutter. Nếu các tính năng đó được thêm, chủ app phải cập nhật policy, consent và khai báo store trước khi release.

Người dùng có thể xóa dữ liệu ứng dụng cục bộ bằng cách xóa app/dữ liệu hệ điều hành; bản backup do họ xuất nằm ngoài quyền kiểm soát của ứng dụng. Liên hệ [email] để yêu cầu xử lý dữ liệu server-side nếu tính năng/installation được bật. Chủ app cần nêu rõ retention, khu vực lưu, nhà cung cấp dịch vụ, quy trình xóa dữ liệu và yêu cầu quyền riêng tư theo pháp luật áp dụng trước khi xuất bản.

Đây là mẫu kỹ thuật, không phải tư vấn pháp lý. Thay mọi nội dung trong ngoặc vuông và xác minh với tư vấn phù hợp trước khi xuất bản.
