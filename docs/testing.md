# Kế hoạch và nhật ký kiểm thử

## Kiểm tra tự động có thể chạy

| Thành phần | Lệnh | Kỳ vọng |
|---|---|---|
| Backend | `npm run check` và `node --check` toàn bộ JS | không lỗi cú pháp |
| Seed | parse JSON, đếm nhãn | đúng 80, label không trùng |
| Python | compile các file `.py` của dự án, không quét `.venv` | không lỗi cú pháp |
| Flutter | `flutter analyze`, `flutter test` | không lỗi (cần Flutter SDK) |

## Ca kiểm thử tích hợp cần thực hiện khi đủ dịch vụ

1. Đăng ký hợp lệ; username trùng trả 409; mật khẩu ngắn trả 400.
2. Đăng nhập đúng/sai; API riêng tư không token trả 401.
3. Gửi JPG/PNG <= 5 MB; file sai loại trả 415; ảnh quá lớn trả 413.
4. Ảnh có nhãn COCO trả label/confidence/bbox và vocabulary; ảnh ngoài miền trả mảng rỗng.
5. Confidence dưới 0.70 hiển thị cảnh báo xác nhận.
6. Lưu cùng một từ hai lần trả 409; người dùng khác không xem/xóa được.
7. Dưới 4 từ không tạo quiz; từ 4 từ tạo bốn đáp án không trùng.
8. Submit quiz tạo quiz session và một learning event mỗi câu.
9. Statistics khớp dữ liệu; recommendations nêu lý do theo lịch sử.
10. TTS đọc từ tiếng Anh; logout xóa token.

## Đánh giá YOLO thực tế

Chuẩn bị bộ ảnh có nguồn gốc rõ ràng gồm vật thể COCO hỗ trợ và không hỗ trợ. Ghi thủ công nhãn mong đợi, nhãn dự đoán, confidence và thời gian phản hồi. Không ghi tỷ lệ nhận diện cho tới khi đã chạy bộ ảnh này. Tương tự, không báo hiệu quả ML cho tới khi có tối thiểu 50 learning events thật và tập kiểm tra theo thời gian có đủ hai lớp.

## Kết quả COCO128 đã chạy

Ngày chạy: 16/11/2026.

Điều kiện:

- Model: YOLOv8n pretrained, không fine-tune.
- Dataset: COCO128 chính thức từ Ultralytics, 128 ảnh, 929 instances.
- Thiết bị: CPU Intel Core i5-6200U.
- Kích thước inference: 320.
- Batch size: 8.
- Ultralytics: 8.3.59; PyTorch CPU: 2.15.0.

| Chỉ số | Kết quả |
|---|---:|
| Precision | 0.6702 |
| Recall | 0.4514 |
| mAP50 | 0.5149 |
| mAP50–95 | 0.3819 |
| Preprocess | 1.4 ms/ảnh |
| Inference | 81.13 ms/ảnh |
| Postprocess | 3.4 ms/ảnh |

Lệnh tái lập:

```powershell
.\ai\.venv\Scripts\python.exe ai\evaluate_coco128.py --imgsz 320 --batch 8
```

Đây là sanity check để xác nhận model, loader, nhãn và quy trình đánh giá hoạt động. COCO128 dùng cùng 128 ảnh cho train/validation nên không được diễn giải là đánh giá độc lập hoặc bằng chứng về hiệu quả học tập của ứng dụng.
