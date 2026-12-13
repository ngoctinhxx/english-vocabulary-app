# VocaLens — Đồ án Mức 1

**Nhìn thế giới. Nhớ từ mới.** Ứng dụng học từ ảnh với logo riêng, icon Lucide miễn phí,
font tiếng Việt local và giao diện thích ứng. Xem [thiết kế và đối chiếu giai đoạn 1](docs/design-and-phase1.md)
cho nguồn tham khảo, giấy phép và các chức năng được giữ đầy đủ.

**Web quản trị riêng:** mở `http://localhost:3000/admin/` và đăng nhập bằng tài khoản admin.
Người học dùng Flutter tại `http://localhost:5000`. Đăng nhập admin trong Flutter sẽ vào màn mở web quản trị,
không vào dashboard học tập. Xem [chức năng quản trị và phân quyền](docs/admin-management.md).

**Chạy bằng một lần nhấp:** mở [RUN_PROJECT.bat](RUN_PROJECT.bat) trên Windows đã cài đủ môi trường.
File khởi động dịch vụ và mở app Chrome; hướng dẫn chi tiết tại [HUONG_DAN_CHAY_PROJECT.md](HUONG_DAN_CHAY_PROJECT.md).

Giao diện dùng bộ theme xanh ngọc, component dùng chung và cấu trúc phân lớp. Xem [cấu trúc mã nguồn](docs/code-structure.md) và [nhật ký hoàn thiện](docs/phase1-completion.md). Nhận diện hỗ trợ khung chọn vật thể, xác nhận dự đoán thiếu chắc chắn; bộ sưu tập hỗ trợ tìm kiếm nghĩa tiếng Việt và đánh dấu đã thuộc.

**Cập nhật kiểm tra 12/12/2026:** dùng Flutter **3.50.3 / Dart 3.14.3**. Hướng dẫn phù hợp máy hiện tại và kết quả xác minh nằm trong [docs/phase1-review.md](docs/phase1-review.md). Dataset nhỏ: [docs/datasets.md](docs/datasets.md).

Chạy các dịch vụ local từ thư mục gốc:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/start-local.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-mobile.ps1
```

`run-mobile.ps1` xử lý đường dẫn Windows có dấu bằng junction; dữ liệu vẫn ở thư mục project. Android đã được khởi tạo, **không cần chạy lại `flutter create`**. Với điện thoại thật, thêm `-ApiBaseUrl http://IP_LAN_MAY_TINH:3000/api`. Hai thiết bị cần cùng mạng.

Ứng dụng di động hỗ trợ học từ vựng tiếng Anh từ ảnh thực tế. Flutter gửi ảnh qua Node.js, FastAPI chạy YOLOv8n pretrained, Node.js ánh xạ nhãn COCO sang từ vựng trong MongoDB. Người dùng có thể nghe phát âm, lưu từ, làm quiz, xem thống kê và nhận gợi ý ôn theo quy tắc.

## Demo trên Chrome

Từ thư mục gốc, khởi động dịch vụ rồi chạy bản web:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/start-local.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-web.ps1
```

Demo ở `http://localhost:5000`; API mặc định `http://localhost:3000/api`.
Chọn ảnh JPG/PNG tối đa 5 MB trong **Nhận diện → Thư viện**. Bản web gửi ảnh
bằng bytes và MIME JPEG/PNG, không dùng đường dẫn file trên thiết bị.

Giao diện dùng font Be Vietnam Pro đóng gói trong app (giấy phép OFL tại
`app/mobile/assets/fonts/OFL.txt`), bố cục thích ứng và intro 3,4 giây mỗi lần
khởi động/tải lại app. Intro có nút bỏ qua, không lặp khi chuyển trang hay đăng nhập.

## Thành phần

- `app/mobile`: Flutter Material 3, Provider, image_picker, flutter_tts.
- `server`: Node.js/Express, MongoDB/Mongoose, JWT.
- `ai`: FastAPI và YOLOv8n pretrained (CPU được hỗ trợ).
- `app/admin-web`: website quản trị responsive.
- `ml`: Logistic Regression; chỉ huấn luyện khi có đủ learning events thật.
- `docs`: kiến trúc, database, API và kiểm thử.

## Cấu trúc thư mục

```text
english-vocabulary-app/
├── server/             # Node.js REST API, MongoDB models, seeds, tests
├── ai/                  # FastAPI, YOLOv8, demo và đánh giá COCO128
├── app/
│   ├── mobile/          # Flutter Android application
│   └── admin-web/       # Website quản trị HTML/CSS/JavaScript
├── ml/                  # Logistic Regression baseline
├── data/                # Dữ liệu kiểm thử COCO128
├── docs/                # Tài liệu kỹ thuật và kiểm thử
└── test-results/        # Ảnh nhận diện và biểu đồ đánh giá
```

## Yêu cầu môi trường

- Flutter 3.50.3 và Android SDK.
- Node.js 20.19+ (đã kiểm tra bằng Node 26.13.0), Mongoose 9.
- Python 3.10 hoặc 3.11.
- MongoDB 7 hoặc Docker Desktop.

## Chạy nhanh

1. Tạo MongoDB Atlas database, Database User và cho phép IP hiện tại trong **Network Access**.
2. Server:

   ```powershell
   cd server
   Copy-Item .env.example .env
   # Mở .env và thay MONGODB_URI bằng connection string Atlas thật
   npm install
   npm run seed
   npm run dev
   ```

3. AI service (lần đầu Ultralytics tự tải `yolov8n.pt` từ nguồn chính thức):

   ```powershell
   cd ai
   python -m venv .venv
   .venv\Scripts\python -m pip install -r requirements.txt
   .venv\Scripts\python -m uvicorn main:app --reload --port 8000
   ```

4. Mobile:

   ```powershell
   cd app/mobile
   flutter pub get
   # Trên Windows có đường dẫn chứa dấu, dùng scripts/run-mobile.ps1 từ thư mục gốc.
   ```

   Mặc định Android emulator gọi server tại `http://10.0.2.2:3000`. Với điện thoại thật, chạy bằng IP LAN của máy tính:

   ```powershell
   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api
   ```

   AndroidManifest đã có quyền camera, Internet và khai báo TTS cho Android 11+.

## Dữ liệu và ML

`MONGODB_DB_NAME=english_vocabulary` giúp dự án luôn dùng đúng database ngay cả khi connection string Atlas không chứa tên database. Nếu username hoặc password có ký tự đặc biệt (`@`, `:`, `/`, `#`, `%`), phải URL-encode chúng trước khi đặt vào URI. Không commit file `.env` lên Git.

`npm run seed` nhập đúng 80 nhãn COCO vào Atlas. Quiz tự ghi `learning_events`. Sau khi có ít nhất 50 sự kiện thật và cả hai lớp đúng/sai:

```powershell
cd ml
python -m pip install -r requirements.txt
python prepare_dataset.py
python train_model.py
```

Script ML tự đọc `MONGODB_URI` và `MONGODB_DB_NAME` từ `server/.env`, nên không cần đưa mật khẩu Atlas vào câu lệnh hoặc lịch sử terminal.

Nếu chưa đủ dữ liệu, script chủ động dừng và ứng dụng tiếp tục dùng gợi ý theo quy tắc; dự án không tạo số liệu ML giả.

## Kiểm tra

```powershell
cd server
npm run check

cd ..\ai
python -m compileall -q main.py detector.py

cd ..\app\mobile
flutter analyze
flutter test
```

Chi tiết API và kịch bản kiểm thử nằm trong thư mục `docs`.

# english-vocabulary-app
