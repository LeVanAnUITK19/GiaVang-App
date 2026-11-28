# Tạo MongoDB Atlas

1. Tạo project và cluster Atlas theo vùng gần API; chọn phiên bản MongoDB đang được hỗ trợ.
2. Tạo database user riêng cho ứng dụng với quyền read/write trên database `vang_viet`; không dùng tài khoản quản trị Atlas.
3. Trong Network Access, thêm IP outbound của dịch vụ deploy. Chỉ dùng `0.0.0.0/0` tạm thời nếu nhà cung cấp deploy không có egress IP tĩnh, sau đó giới hạn lại.
4. Sao chép URI SRV, encode ký tự đặc biệt trong password, chọn database `vang_viet`:

   `mongodb+srv://<user>:<password>@<cluster>/vang_viet?retryWrites=true&w=majority`

5. Đặt URI trong secret `MONGODB_URI` của backend; đặt `MONGODB_DB_NAME=vang_viet`. Không đặt URI trong app Flutter, file config được commit, issue hoặc log.
6. Khởi động staging, kiểm tra `/health` trả `database: connected`, `/ready` trả 200, `/api/v1/sources/status` và Atlas metrics.
7. Bật backup/retention phù hợp; đặt cảnh báo cho dung lượng, kết nối thất bại và egress. Raw history trong schema tự hết hạn sau 90 ngày.

## Kiểm tra từ máy phát triển

Trong `backend/.env`:

```dotenv
NODE_ENV=development
MONGODB_URI=mongodb+srv://...
MONGODB_DB_NAME=vang_viet
```

`backend/.env` nằm trong `.gitignore`. Không gửi URI qua chat; hãy thêm secret trực tiếp vào môi trường deploy.
