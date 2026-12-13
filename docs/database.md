# Thiết kế MongoDB

| Collection (Mongoose) | Nội dung | Ràng buộc chính |
|---|---|---|
| `users` | tài khoản | username unique, password bcrypt |
| `vocabularies` | 80 từ ứng với nhãn COCO | label unique |
| `savedwords` | từ riêng của người dùng | unique `(user_id, vocabulary_id)` |
| `recognitionhistories` | nhãn, confidence, bbox | không lưu ảnh mặc định |
| `quizsessions` | tổng điểm và câu trả lời | thuộc một user |
| `learningevents` | từng lần trả lời | index user, word, time |

Mongoose tự tạo `_id`. `user_id` và `vocabulary_id` là ObjectId tham chiếu. Tên collection thực tế theo quy tắc pluralize của Mongoose; code ML đọc `learningevents`.

Không có `recommendation_logs` ở Mức 1. Kết quả gợi ý được tính khi gọi API, không giả định đây là kết quả của ML.
