# Dataset cho Mức 1

Chọn YOLOv8n pretrained với 80 nhãn COCO; không cần huấn luyện lại để chạy ứng dụng.

## Bộ ảnh kiểm tra nhỏ

- COCO8: 8 ảnh, dùng kiểm tra nhanh môi trường và API. Nguồn: https://docs.ultralytics.com/datasets/detect/coco8/
- COCO128: 128 ảnh và nhãn YOLO, đã có tại `data/test/coco128/coco128`. Nguồn: https://docs.ultralytics.com/datasets/detect/coco128/
- COCO chính thức và điều khoản dữ liệu: https://cocodataset.org/#termsofuse

COCO128 phù hợp quy mô đồ án, nhưng lấy từ COCO train2017. YOLOv8 pretrained đã học COCO: không coi các chỉ số trên bộ này là kết quả tổng quát hóa trên tập độc lập. Giữ nguyên nguồn và giấy phép ảnh; không suy diễn giấy phép mã nguồn thành giấy phép toàn bộ ảnh.

Chạy kiểm tra pipeline, không train:

```powershell
cd ai
.\.venv\Scripts\python.exe evaluate_coco128.py --device cpu
```

Đánh giá thực tế: tự chụp thêm khoảng 30–50 ảnh các đồ vật sẵn có như chai, cốc, ghế, laptop, chuột, sách và trái cây; có ảnh đủ sáng, thiếu sáng, nhiều vật và vật ngoài 80 nhãn. Ghi nhãn thật, kết quả, confidence và thời gian phản hồi. Không lấy kết quả dự đoán làm nhãn thật.

## Dữ liệu từ vựng và lịch sử học

`server/seeds/vocabularies.json` cung cấp ánh xạ 80 nhãn sang nghĩa tiếng Việt. Đây là dữ liệu nội dung ứng dụng, khác với dataset nhận diện.

ML ôn tập lấy từ `learning_events` thật của ứng dụng. Chưa đủ dữ liệu thì dùng gợi ý theo quy tắc; không tải dataset ảnh để thay cho lịch sử học, không tạo dữ liệu giả để công bố chất lượng Logistic Regression.

