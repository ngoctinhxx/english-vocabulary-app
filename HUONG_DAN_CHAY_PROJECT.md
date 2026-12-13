# HƯỚNG DẪN CHẠY PROJECT VOCALENS

> Dành cho Windows và PowerShell. Thư mục trên máy hiện tại: `E:\Đồ án\english-vocabulary-app`.

VocaLens gồm ứng dụng Flutter cho người học, web quản trị, server Node.js, dịch vụ nhận diện Python và MongoDB.

```text
Flutter / Web admin → Node.js API → MongoDB
                           ↓
                    FastAPI / YOLOv8
```

## 1. Chạy nhanh trên máy hiện tại

Máy hiện tại đã được chuẩn bị môi trường, model và database local. Không cần tạo MongoDB Atlas hay cài lại Android Studio để demo Chrome.

### Cách đơn giản nhất — nhấp đúp file BAT

Trong thư mục `E:\Đồ án\english-vocabulary-app`, nhấp đúp **`RUN_PROJECT.bat`**.

File sẽ kiểm tra môi trường, khởi động MongoDB/AI/server và mở app trên Chrome.
Nếu project đã chạy, dùng lại các dịch vụ và mở lại app hiện có. Giữ cửa sổ chạy Flutter trong lúc sử dụng.
Khi có lỗi, cửa sổ giữ lại thông báo để bạn đọc. Web quản trị ở `http://localhost:3000/admin/`.

Các bước bên dưới là cách chạy bằng terminal nếu bạn cần thao tác riêng từng phần.

### Bước 1 — Mở project

Mở VS Code → File → Open Folder → chọn:

```text
E:\Đồ án\english-vocabulary-app
```

Chọn Terminal → New Terminal, dùng PowerShell.

### Bước 2 — Khởi động các dịch vụ

```powershell
cd "E:\Đồ án\english-vocabulary-app"
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/start-local.ps1
```

Script khởi động MongoDB, AI và server dưới nền; dịch vụ đang chạy được giữ lại. Đợi script hoàn tất.

**Dữ liệu từ vựng:** script khởi động chỉ nhập 80 từ mẫu khi kho từ đang trống, giữ nguyên các chỉnh sửa trong admin ở những lần chạy sau. Lệnh `npm.cmd run seed` chạy thủ công vẫn cập nhật lại dữ liệu mẫu; không chạy lệnh đó nếu muốn giữ nguyên các nội dung đã sửa.

### Bước 3 — Chạy Flutter trên Chrome

Mở một terminal mới và chạy:

```powershell
cd "E:\Đồ án\english-vocabulary-app"
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-web.ps1
```

Chrome sẽ tự mở tại:

```text
http://localhost:5000
```

Lần biên dịch đầu hoặc sau khi thay đổi thư viện có thể mất khoảng 1–2 phút, tùy máy. Giữ terminal Flutter trong lúc dùng app.

Không chạy thêm một lệnh Flutter khác trên cùng cổng 5000 khi phiên này còn hoạt động.

### Bước 4 — Mở web quản trị

Mở đường dẫn sau trong trình duyệt:

```text
http://localhost:3000/admin/
```

Web admin được server phục vụ trực tiếp. Không cần chạy thêm `npm install` hoặc dev server trong `app/admin-web`.

## 2. Tài khoản và địa chỉ

Các tài khoản sau đã có trong database của máy hiện tại:

| Vai trò | Tài khoản | Mật khẩu | Địa chỉ |
|---|---|---|---|
| Người học | `user` | `Demo@123456` | http://localhost:5000 |
| Quản trị viên | `admin` | `Demo@123456` | http://localhost:3000/admin/ |

- Người học vào Flutter để nhận diện ảnh, học và lưu từ, xem thẻ ghi nhớ, làm quiz và xem tiến độ.
- Admin vào web để quản lý tài khoản, từ vựng, lịch sử ôn tập, lịch sử nhận diện và trạng thái hệ thống.
- Người học chọn **Trắc nghiệm ảnh A/B/C** trên trang chủ để làm đề tối đa 10 câu. Nếu ngân hàng chỉ đủ 5–9 câu, đề dùng số câu đó; dưới 5 câu app báo admin cần bổ sung.
- Admin mở **Ảnh trắc nghiệm** trên web để thêm ảnh JPG/PNG tối đa 5 MB, ghép đáp án đúng với từ vựng hoặc tạm ngưng ảnh. Ngân hàng ban đầu lấy ảnh từ bộ COCO128 kèm project.
- Đăng nhập admin trong Flutter sẽ hiện màn mở web quản trị, không hiện dashboard của người học.
- Tài khoản user không được đăng nhập vào không gian quản trị hay gọi API quản trị.
- Các tài khoản này thuộc ứng dụng; khác với tài khoản đăng nhập MongoDB Atlas.
- Khi chuyển sang database mới, tài khoản demo không tự xuất hiện. Xem mục 5 để khởi tạo.

| Thành phần | Địa chỉ / cổng |
|---|---|
| Flutter Chrome | http://localhost:5000 |
| Web admin | http://localhost:3000/admin/ |
| Server health | http://127.0.0.1:3000/health |
| Server API | http://localhost:3000/api |
| AI health | http://127.0.0.1:8000/health |
| Tài liệu API AI | http://127.0.0.1:8000/docs |
| MongoDB local | `127.0.0.1:27017` |

Cổng 5001 nếu từng xuất hiện là server dùng thử bản build trong lúc kiểm tra, không phải cổng chạy mặc định của project.

## 3. Kiểm tra hệ thống và thử chức năng

### Kiểm tra dịch vụ

```powershell
Invoke-RestMethod http://127.0.0.1:3000/health
Invoke-RestMethod http://127.0.0.1:8000/health
```

Server cần trả:

```json
{"status":"ok"}
```

AI cần trả:

```json
{"status":"ok","model_loaded":true}
```

### Thử bằng tài khoản người học

1. Mở `http://localhost:5000` và chờ intro hoặc bấm **Bỏ qua**.
2. Đăng nhập bằng `user` / `Demo@123456`.
3. Chọn **Khám phá bằng ảnh → Thư viện**.
4. Chọn ảnh JPG/JPEG hoặc PNG, tối đa 5 MB; bấm **Nhận diện**.
5. Chọn khung hoặc thẻ kết quả để xem từ, nghĩa, IPA/ví dụ nếu có và nghe phát âm.
6. Kiểm tra lại các dự đoán có cảnh báo độ tin cậy thấp trước khi lưu.
7. Lưu ít nhất **4 từ khác nhau** để làm quiz.
8. Vào bộ sưu tập/thẻ ghi nhớ để ôn, hoặc làm quiz rồi lưu kết quả.
9. Xem **Tiến độ học tập** để thấy lịch sử, tỷ lệ đúng và gợi ý ôn.

### Thử trắc nghiệm ảnh ngẫu nhiên

1. Tại trang chủ, chọn **Trắc nghiệm ảnh A/B/C** rồi bấm **Bóc đề ngẫu nhiên**.
2. Mỗi ảnh có đúng ba lựa chọn A/B/C khác nhau; sau khi chọn, app báo đáp án và nghĩa.
3. Trả lời hết đề rồi bấm **Lưu kết quả** để ghi điểm vào lịch sử học tập.
4. Nếu chưa đủ 5 câu, admin mở **Ảnh trắc nghiệm → Thêm ảnh**, chọn từ vựng đáp án đúng; sau đó người học bấm **Kiểm tra lại ngân hàng ảnh**.

YOLOv8 trong project hỗ trợ 80 lớp vật thể COCO, không nhận diện mọi vật thể hoặc mọi từ tiếng Anh. Chọn ảnh rõ, đủ sáng và có vật thể phổ biến.

### Thử bằng tài khoản quản trị

1. Mở `http://localhost:3000/admin/`.
2. Đăng nhập bằng `admin` / `Demo@123456`.
3. Các mục quản lý:
   - **Tổng quan:** số tài khoản, từ vựng, lượt nhận diện/ôn tập và biểu đồ hoạt động.
   - **Người dùng:** tạo/sửa tài khoản, đổi vai trò, khóa/mở, đặt lại mật khẩu và xem hoạt động.
   - **Kho từ vựng:** thêm/sửa/xóa, tìm kiếm và lọc danh mục.
   - **Ảnh trắc nghiệm:** xem ngân hàng dùng chung, thêm ảnh, chọn từ làm đáp án đúng và tạm ngưng/kích hoạt ảnh.
   - **Lịch sử ôn tập:** xem điểm, loại bài (từ đã lưu hoặc ảnh A/B/C) và đáp án từng câu.
   - **Lịch sử nhận diện:** xem nhãn, độ tin cậy và khung vị trí.
   - **Trạng thái hệ thống:** kiểm tra API, MongoDB và AI.

Khóa tài khoản hoặc đặt lại mật khẩu sẽ làm mất hiệu lực các phiên cũ. Admin không thể tự khóa hoặc tự hạ quyền tài khoản đang đăng nhập.

## 4. Chạy thủ công, giữ nguyên dữ liệu đã chỉnh sửa

Dùng cách này khi đã chỉnh sửa kho từ vựng trong admin, hoặc khi dùng MongoDB Atlas. Các lệnh sau không chạy seed.

### Terminal 1 — MongoDB local

Nếu MongoDB đã chạy như một Windows service thì bỏ qua terminal này.

Trên máy hiện tại, có thể dùng MongoDB đi kèm project:

```powershell
cd "E:\Đồ án\english-vocabulary-app"
New-Item -ItemType Directory -Force -Path .local/mongodb | Out-Null
& ".\.tools\mongodb\bin\mongod.exe" --dbpath ".\.local\mongodb" --bind_ip 127.0.0.1 --port 27017
```

Giữ terminal này. Chỉ chạy khi chưa có MongoDB lắng nghe cổng 27017. Nếu dùng Atlas thì bỏ qua bước MongoDB local và cấu hình URI Atlas trong `server/.env`.

### Terminal 2 — Dịch vụ AI

```powershell
cd "E:\Đồ án\english-vocabulary-app\ai"
.\.venv\Scripts\python.exe -m uvicorn main:app --host 127.0.0.1 --port 8000
```

### Terminal 3 — Server và web admin

```powershell
cd "E:\Đồ án\english-vocabulary-app\server"
npm.cmd start
```

Hoặc dùng `npm.cmd run dev` khi sửa code server và cần tự khởi động lại khi lưu file.

### Terminal 4 — Flutter Chrome

```powershell
cd "E:\Đồ án\english-vocabulary-app"
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-web.ps1
```

Nếu các dịch vụ do `start-local.ps1` khởi động vẫn đang chạy, hãy dùng lại chúng; không mở thêm bản khác trên cùng cổng.

## 5. Chuẩn bị khi chuyển project sang máy mới

Phần này chỉ cần làm khi máy chưa được chuẩn bị môi trường.

### Công cụ

- Flutter **3.50.3 trở lên**, Dart **3.14 trở lên**, theo `app/mobile/pubspec.yaml`.
- Node.js **20.19 trở lên** theo yêu cầu dependency của server.
- Python **3.11** là môi trường đã dùng trên máy này.
- Google Chrome để chạy bản web.
- MongoDB 7 local hoặc MongoDB Atlas.
- Nếu chạy Android: cần thêm Android SDK và môi trường Java/Gradle phù hợp; project đặt Java target 17.

Kiểm tra:

```powershell
node --version
npm.cmd --version
python --version
flutter --version
flutter devices
```

### Server

```powershell
cd "E:\Đồ án\english-vocabulary-app\server"
npm.cmd install
if (!(Test-Path -LiteralPath .env)) { Copy-Item .env.example .env }
notepad .env
```

Đối với MongoDB local, cấu hình tối thiểu:

```env
PORT=3000
MONGODB_URI=mongodb://127.0.0.1:27017
MONGODB_DB_NAME=english_vocabulary
JWT_SECRET=thay_bang_chuoi_ngau_nhien_dai
JWT_EXPIRES_IN=7d
AI_SERVICE_URL=http://127.0.0.1:8000
MAX_IMAGE_SIZE_MB=5
```

Không ghi đè `.env` đang dùng trên máy hiện tại. File này chứa cấu hình và secret, không đưa lên Git.

Nếu dùng Atlas, thay `MONGODB_URI` bằng connection string của cluster; tạo database user và cho phép IP máy đang kết nối. URL-encode ký tự đặc biệt trong username/password của URI. Dùng cách chạy thủ công ở mục 4 vì script local vẫn kiểm tra MongoDB cổng 27017.

### AI

```powershell
cd "E:\Đồ án\english-vocabulary-app\ai"
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

Model dùng mặc định là `ai/yolov8n.pt`. Nếu chưa có, lần chạy đầu thư viện có thể cần Internet để tải model.

### Flutter

```powershell
cd "E:\Đồ án\english-vocabulary-app\app\mobile"
flutter pub get
```

Project đã có thư mục `web` và `android`; không cần chạy lại `flutter create`.

### Dữ liệu và tài khoản ban đầu

Sau khi database kết nối được, nhập từ vựng mẫu **một lần trên database mới**:

```powershell
cd "E:\Đồ án\english-vocabulary-app\server"
npm.cmd run seed
```

Để tạo admin đầu tiên, đặt `ADMIN_USERNAME`, `ADMIN_PASSWORD`, `ADMIN_FULL_NAME` trong `server/.env`, rồi chạy:

```powershell
npm.cmd run create-admin
```

Lệnh `create-admin` tạo hoặc cập nhật tài khoản có username cấu hình trong `.env`; chạy lại có thể thay đổi mật khẩu của tài khoản đó. Sau khi tạo admin, mở web quản trị để tạo tài khoản người học, hoặc tự đăng ký trong Flutter.

Các thư mục `.tools`, `.venv`, `node_modules` và file `.env` không đi kèm khi clone Git. Chỉ dùng script chạy nhanh sau khi đã chuẩn bị đủ môi trường và file mà script yêu cầu.

## 6. Chạy Android và build

### Android Emulator

Mở emulator trước, sau đó:

```powershell
cd "E:\Đồ án\english-vocabulary-app"
flutter devices
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-mobile.ps1
```

API mặc định cho Android Emulator là `http://10.0.2.2:3000/api`.

### Điện thoại Android thật

Bật USB debugging, cắm USB, chấp nhận quyền gỡ lỗi. Máy tính và điện thoại cùng mạng Wi-Fi.

```powershell
flutter devices
ipconfig
```

Lấy ID thiết bị và IPv4 của máy tính, rồi thay vào lệnh:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-mobile.ps1 -Device DEVICE_ID -ApiBaseUrl http://IP_MAY_TINH:3000/api
```

Cho phép Node.js qua Windows Firewall trên mạng riêng tư nếu được hỏi. `localhost` trên điện thoại là chính điện thoại, nên phải dùng IP LAN của máy tính.

### Build web

```powershell
cd "E:\Đồ án\english-vocabulary-app"
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-web.ps1 -BuildOnly
```

Kết quả ở `app/mobile/build/web`. Đây là giao diện web; khi dùng vẫn cần server, MongoDB và AI.

### Build APK debug

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-mobile.ps1 -BuildOnly
```

Kết quả ở `app/mobile/build/app/outputs/flutter-apk/app-debug.apk`. APK vẫn cần kết nối server; khi cài trên điện thoại thật cần build với `-ApiBaseUrl` là IP LAN phù hợp.

## 7. Dừng và khởi động lại

- Flutter: tại terminal đang chạy, nhấn `q` để thoát. Có thể dùng `Ctrl+C` nếu cần kết thúc tiến trình ở terminal.
- Server, AI và MongoDB **chạy thủ công trong terminal**: nhấn `Ctrl+C` tại từng terminal tương ứng.
- Với `start-local.ps1`, dịch vụ chạy dưới nền: đóng terminal gọi script hoặc thoát Flutter không đồng nghĩa tắt server/AI/MongoDB.
- Nếu chỉ cần mở lại app, chạy lại `run-web.ps1`; các dịch vụ còn hoạt động có thể dùng tiếp.
- Sau khi khởi động lại máy, chạy lại các bước khởi động dịch vụ và Flutter.
- Không xóa `.local/mongodb`, `.env` hay database để khởi động lại; đó là dữ liệu và cấu hình của project.

Khi Flutter đang chạy: `r` cập nhật giao diện, `R` khởi động lại app. Nếu vừa thêm plugin/package mới, thoát bằng `q` rồi chạy lại lệnh Flutter hoàn toàn.

## 8. Lỗi thường gặp

| Hiện tượng | Cách xử lý |
|---|---|
| `flutter` không được nhận diện | Mở terminal mới sau khi cài SDK/PATH. SDK máy hiện tại ở `E:\flutter_sdk\flutter`. |
| `npm.ps1 cannot be loaded` | Dùng `npm.cmd` thay cho `npm`. |
| Script PowerShell không chạy | Dùng đúng lệnh `powershell -NoProfile -ExecutionPolicy Bypass -File ...` trong tài liệu. |
| `Local mongod missing` | Script nhanh cần `.tools/mongodb/bin/mongod.exe`. Cài/chạy MongoDB local riêng hoặc dùng Atlas và chạy thủ công. |
| Thiếu `ai/.venv/Scripts/python.exe` | Tạo virtualenv và cài requirements như mục 5. |
| `EADDRINUSE` / cổng đã được sử dụng | Có thể một bản project đang chạy. Dùng lại phiên đó hoặc dừng đúng tiến trình project trước khi chạy lại. |
| Không mở được app Chrome | Kiểm tra terminal Flutter, `flutter devices` và cổng 5000. |
| Không đăng nhập được | Kiểm tra server health, username/password, tài khoản có bị khóa hay không. Database mới không tự có các tài khoản demo cũ. |
| User bị từ chối ở web admin | Đúng phân quyền; dùng tài khoản admin hoặc quay lại Flutter. |
| Admin vào màn khác người học trong Flutter | Đúng thiết kế; bấm **Mở web quản trị** hoặc mở `http://localhost:3000/admin/`. |
| Token hết hạn sau khi đổi mật khẩu | Đăng nhập lại bằng mật khẩu mới; phiên cũ đã bị thu hồi. |
| Không kết nối được MongoDB | Kiểm tra `.env`, MongoDB local đang chạy; nếu Atlas thì kiểm tra URI, database user và IP được phép. |
| Không nhận diện được | Kiểm tra AI health có `model_loaded: true`, server đang chạy và `AI_SERVICE_URL` đúng. |
| Ảnh bị từ chối | Chọn JPG/JPEG hoặc PNG hợp lệ, không quá 5 MB. |
| Nhận diện không ra vật thể | Thử ảnh rõ và có vật thể thuộc bộ COCO. Kết quả rỗng không nhất thiết là lỗi hệ thống. |
| Quiz yêu cầu 4 từ | Lưu ít nhất 4 từ vựng khác nhau rồi thử lại. |
| Không phát được âm thanh | Kiểm tra âm lượng/quyền trình duyệt hoặc giọng đọc tiếng Anh trên thiết bị. |
| Lỗi đường dẫn Windows có dấu khi build | Dùng `run-web.ps1`/`run-mobile.ps1`; script có đường dẫn junction tương thích. Bản web đã có cấu hình tránh lỗi subset font. |

### Xem log khi chạy bằng script local

Tại thư mục gốc:

```powershell
Get-Content .local/server.err.log -Tail 40
Get-Content .local/ai.err.log -Tail 40
Get-Content .local/mongodb.log -Tail 40
```

Có thể xem thêm `.local/server.out.log` và `.local/ai.out.log`. Không chia sẻ nội dung `.env` khi gửi thông tin lỗi.

## 9. Kiểm tra mã nguồn

```powershell
cd "E:\Đồ án\english-vocabulary-app\server"
npm.cmd test

cd "E:\Đồ án\english-vocabulary-app\app\mobile"
flutter analyze
flutter test
```

Không cần chạy thư mục `ml` để demo các chức năng giai đoạn 1. Ứng dụng đang có gợi ý ôn theo quy tắc; phần ML cơ sở chỉ thử nghiệm khi đủ lịch sử học thật.

Tài liệu liên quan:

- [Tính năng web admin và phân quyền](docs/admin-management.md)
- [Thiết kế, logo/icon và đối chiếu giai đoạn 1](docs/design-and-phase1.md)
- [README](README.md)

