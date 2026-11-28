# GitHub Actions

Workflow `.github/workflows/ci.yml` chạy khi push hoặc mở pull request:

- Backend: `npm ci`, TypeScript typecheck/build và unit tests không gọi mạng.
- Mobile: Flutter pub get, format check, analyzer, unit/widget test và debug APK.
- Không cần secrets cho CI vì giá demo có nhãn và API key/MongoDB không nằm trong repository.

Sau khi publish API, có thể thêm smoke job staging riêng với `API_BASE_URL` secret nhưng không in secret ra log. Không lưu production signing key trong build artifact công khai. Để deploy tự động, dùng Render deploy hook secret hoặc provider integration ở GitHub Actions secret và chỉ chạy sau khi protected branch được merge.
