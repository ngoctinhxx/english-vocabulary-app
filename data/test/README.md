# Dữ liệu kiểm thử nhận diện

## COCO128

- Nguồn: Ultralytics COCO128 release artifact.
- URL tải: `https://github.com/ultralytics/assets/releases/download/v0.0.0/coco128.zip`
- Nội dung: 128 ảnh đầu của COCO train 2017 và nhãn bounding box định dạng YOLO.
- Lớp: 80 lớp COCO; 71 lớp xuất hiện trong tập ảnh.
- Giấy phép: CC BY 4.0 theo tài liệu COCO128; bản tải kèm file `LICENSE` gốc.
- Mục đích: sanity check cho pipeline và đo thời gian chạy trên máy cá nhân.

COCO128 sử dụng cùng ảnh cho train và validation. Vì vậy không dùng kết quả
trên tập này để tuyên bố độ chính xác tổng quát hoặc hiệu quả nghiên cứu.

## Cấu trúc

```text
data/test/coco128/
├── coco128.zip
└── coco128/
    ├── LICENSE
    ├── README.txt
    ├── images/train2017/   # 128 JPG
    └── labels/train2017/   # 128 TXT
```

## Chạy đánh giá

Từ thư mục gốc project:

```powershell
.\ai-service\.venv\Scripts\python.exe ai-service\evaluate_coco128.py
```

Để chạy nhanh hơn trên CPU, có thể giảm kích thước ảnh:

```powershell
.\ai-service\.venv\Scripts\python.exe ai-service\evaluate_coco128.py --imgsz 320 --batch 8
```

Kết quả gồm Precision, Recall, mAP50, mAP50-95 và thời gian inference trung
bình. File kết quả của Ultralytics nằm trong `test-results/coco128-yolov8n`.

Lần chạy kiểm tra ngày 16/11/2026 trên CPU Intel Core i5-6200U, `imgsz=320`,
`batch=8` cho kết quả: Precision 0.6702, Recall 0.4514, mAP50 0.5149,
mAP50-95 0.3819 và inference trung bình 81.13 ms/ảnh. Xem điều kiện đầy đủ
trong `docs/testing.md`.
