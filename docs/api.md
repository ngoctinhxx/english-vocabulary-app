# REST API

Base URL: `http://localhost:3000/api`. Các endpoint trừ register/login cần `Authorization: Bearer <token>`.

| Method | Endpoint | Mục đích |
|---|---|---|
| POST | `/auth/register` | tạo tài khoản và trả token |
| POST | `/auth/login` | đăng nhập |
| GET | `/auth/profile` | hồ sơ hiện tại |
| GET | `/vocabularies?search=` | danh sách/tìm từ |
| GET | `/vocabularies/:id` | chi tiết từ |
| GET | `/vocabularies/label/:label` | tra theo nhãn COCO |
| POST | `/detection` | multipart field `image` JPG/PNG, tối đa 5 MB |
| GET/POST | `/saved-words` | liệt kê/lưu từ |
| GET/PATCH/DELETE | `/saved-words/:id` | xem/đổi trạng thái/xóa |
| POST | `/quiz/generate` | body `{ "count": 5 }`, cần ít nhất 4 từ |
| POST | `/quiz/submit` | lưu answers và learning events |
| GET | `/quiz/history` | 20 lượt gần nhất |
| GET | `/statistics` | thống kê cơ bản |
| GET | `/recommendations` | từ cần ôn và lý do theo quy tắc |

Detection trả `confidence_level`: high (>=0.70), low (0.40–0.69), very_low (<0.40) và cảnh báo dưới 0.70. Ngưỡng inference riêng được cấu hình bằng `YOLO_CONFIDENCE`.
