# CalibCheck — bản triển khai Demo Day (Render)

Kho này chỉ chứa công thức build (Dockerfile và danh sách thư viện) cho bản trình diễn CalibCheck
của nhóm RAV-08 (Đội 161), AI20K Cohort 5. Mã nguồn và dữ liệu demo được tải từ kho dữ liệu riêng
tư khi build, thông qua biến môi trường `HF_TOKEN`.

Biến môi trường cần khai báo trên Render:

| Biến | Ý nghĩa |
|---|---|
| `HF_TOKEN` | Token chỉ đọc để tải gói ứng dụng khi build |
| `JWT_SECRET` | Khóa ký phiên đăng nhập |
| `CORS_ORIGINS` | Địa chỉ công khai của dịch vụ, ví dụ `https://<tên-dịch-vụ>.onrender.com` |

Health check: `/health`.
