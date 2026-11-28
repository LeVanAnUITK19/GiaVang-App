# Deploy backend lên Render

Repo có Blueprint tại `render.yaml` cho Node Web Service. Tạo Blueprint từ repo ở thư mục gốc:

- Root directory: `backend`
- Build command: `npm ci --include=dev && npm run build`
- Start command: `npm start`
- Health check: `/ready` (chỉ khỏe khi MongoDB đã kết nối)
- Runtime: Node 22. Render tự cấp `PORT`; không đặt cứng biến này.

## Secrets và biến môi trường

Blueprint đánh dấu `MONGODB_URI` là secret cần nhập trong Render. Hai secret nội bộ được Render tạo tự động bằng giá trị ngẫu nhiên riêng. Không đưa URI hay provider key vào Git, file cấu hình Flutter hoặc log.

| Key | Cấu hình |
|---|---|
| `MONGODB_URI` | Secret: Atlas SRV URI; chỉ nhập trong Render Dashboard |
| `MONGODB_DB_NAME` | `vang_viet` |
| `INTERNAL_JOB_SECRET` | Render tự sinh bằng `generateValue` |
| `INSTALLATION_TOKEN_PEPPER` | Render tự sinh bằng `generateValue` |
| `NODE_ENV` | `production` |
| `NODE_VERSION` | `22` |
| `LOG_LEVEL` | `info` |
| `CACHE_TTL_SECONDS` | `120` |
| `PRICE_STALE_AFTER_MINUTES` | `360` |
| `ENABLE_DEMO_DATA` | `false` |
| `ENABLE_SCHEDULED_JOBS` | `false` cho lần deploy đầu |
| `WORLD_GOLD_PROVIDER_ENABLED` | `false` cho đến khi có key và quyền dùng nguồn giá |
| `WORLD_GOLD_REFRESH_MINUTES` | `300` phút; chỉnh theo hạn mức nguồn dữ liệu |
| `WORLD_GOLD_API_KEY` | Chỉ thêm dưới dạng secret trong Dashboard khi bật provider |
| `NIPHSO_GOLD_PROVIDER_ENABLED` | `false` cho đến khi xác nhận key/gói được phép dùng |
| `NIPHSO_GOLD_API_KEY` | Secret key Nhịp Số; chỉ nhập trong Dashboard |
| `NIPHSO_GOLD_REFRESH_MINUTES` | `60`; catalog hiện trả 42 loại, ước tính khoảng 5.160 API calls/tháng sau khi loại Kitco khỏi giá nội địa |
| `CORS_ALLOWED_ORIGINS` | Để trống cho app Flutter native; nếu có web client, nhập đúng các HTTPS origin, phân cách bằng dấu phẩy |
| `PRIVACY_POLICY_URL` | URL chính sách quyền riêng tư đã xuất bản; có thể bổ sung sau |
| `SUPPORT_EMAIL` | Email hỗ trợ thật; có thể bổ sung sau |

`sync: false` chỉ được Render hỏi khi tạo Blueprint lần đầu; khi đã có service, thêm hoặc đổi secret ở Dashboard. Không dán URI Atlas vào `render.yaml`.

## Atlas Network Access

Sau khi Render tạo service, mở trang service → **Connect** → **Outbound**, lấy các CIDR outbound của service và thêm chúng vào Atlas **Network Access**. Dùng các CIDR Render công bố cho đúng region; nếu cần IP outbound cố định, cấu hình Dedicated IP trên Render. Tránh mở Atlas cho mọi IP nếu không cần.

Tạo database user với quyền tối thiểu trên database `vang_viet`. Nếu password có ký tự đặc biệt, URL-encode password trong URI. `/ready` cần báo thành công sau khi Atlas vừa được cấu hình và deploy lại.

## Kiểm tra sau deploy

Kiểm tra `/health`, `/ready`, `/api/docs`, `/api/v1/config` và `/api/v1/sources/status`. Adapter Nhịp Số có sẵn nhưng mặc định tắt; bảng giá nội địa chỉ hiện sau khi nhập key hợp lệ, bật provider và lịch, rồi collector ghi quote đầu tiên vào MongoDB. Giá thế giới cũng cần key hợp lệ và `WORLD_GOLD_PROVIDER_ENABLED=true`.

Sau khi biết URL `onrender.com`, cập nhật `API_BASE_URL` trong file cấu hình production Flutter trước khi build app. Không đặt MongoDB URI, provider key hoặc secret nội bộ trong Flutter.

Local Docker: từ repo root chạy `docker compose up --build`; Compose tạo MongoDB local để development. Atlas không cần container.
