# Kiến trúc hệ thống

```text
Flutter mobile
  | REST/JSON + multipart image
  v
Node.js / Express ----> MongoDB
  |                       users, vocabularies, saved_words,
  | multipart image       recognition_history, quiz_sessions,
  v                       learning_events
FastAPI / YOLOv8n
```

Node.js là API duy nhất mobile truy cập. Endpoint detection chuyển ảnh trong bộ nhớ sang FastAPI, nhận danh sách `label/confidence/bbox`, ánh xạ `label` với collection vocabularies rồi trả kết quả giàu dữ liệu cho Flutter. Ảnh gốc không được lưu mặc định nhằm giảm dung lượng và bảo vệ riêng tư.

JWT xác định người dùng; mọi truy vấn dữ liệu học đều lọc theo `user_id`. YOLO được load một lần trong lifespan của FastAPI. Gợi ý Mức 1 dùng quy tắc dễ giải thích: chưa từng ôn, tỷ lệ đúng thấp, lần gần nhất sai, hoặc quá 7 ngày chưa ôn.

Logistic Regression là thử nghiệm độc lập. Feature tại mỗi sự kiện chỉ được tính từ các sự kiện trước nó để tránh rò rỉ dữ liệu.
