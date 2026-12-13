# Rà soát Mức 1 — 12/12/2026

## Phạm vi

Đã đọc `../LeHoang_DeCuong.docx` ở thư mục cha của project. “Giai đoạn 1” được triển khai theo **MỨC 1 – Thực tập chuyên ngành**: app có luồng học thực tế và YOLOv8 pretrained. Không chỉ dừng ở bước khởi tạo của master prompt. Không bổ sung ML nâng cao của Mức 2.

Luồng: Flutter → Node.js/Express → FastAPI/YOLOv8n CPU → nhãn COCO → MongoDB → từ vựng → lưu ảnh thu nhỏ và từ → trắc nghiệm → learning events → thống kê/gợi ý theo quy tắc.

## Môi trường và sửa lỗi

- Flutter 3.50.3, Dart 3.14.3 tại `E:\flutter_sdk\flutter`; đặt SDK trong VS Code. Terminal mới nhận Flutter từ user PATH đã có trên máy.
- Đã cài Dart-Code.flutter và Dart-Code.dart-code; các extension Python/Pylance đã có. Cung cấp `.vscode/settings.json`, `extensions.json`, `launch.json`. Không gỡ các extension ngoài dự án.
- Tạo đầy đủ Android host, Gradle wrapper, MainActivity; sửa ba lỗi cú pháp ở detection, quiz, statistics. Dùng `material_ui` theo template Flutter 3.50.3; giữ lockfile Dart và npm.
- Cấu hình Gradle tối đa 2 GB heap và hai worker, phù hợp laptop 8 GB RAM.
- Java trên máy không tìm thấy class Gradle khi classpath chứa `Đồ án`. `scripts/run-mobile.ps1` tạo junction `%LOCALAPPDATA%\vision-vocabulary-workspace` để build/run mà không di chuyển source.
- Bổ sung truy vấn TTS service trong AndroidManifest, đánh dấu camera không bắt buộc để vẫn chọn ảnh thư viện.
- Mongoose lên 9.13.4 và cập nhật `returnDocument: 'after'`; `npm audit` sau cập nhật báo 0 lỗ hổng.
- Server tự chấm quiz theo từ trong MongoDB, kiểm tra từ thuộc danh sách người dùng và thời gian phản hồi; bỏ tin cậy `is_correct` từ client.
- Quiz hiển thị đúng/sai sau từng câu, có nút tiếp tục và lưu kết quả, cho thử lại khi lưu lỗi. Không nuốt lỗi rồi thông báo thành công.
- Ảnh nhận diện được thu nhỏ tối đa 480×480 JPEG và chỉ lưu cùng từ khi người dùng lưu, phục vụ quiz hình ảnh; không lưu toàn bộ ảnh gốc lên ổ đĩa. Mỗi ảnh lưu giới hạn 500.000 ký tự.
- Xử lý lỗi mở camera/thư viện, lỗi xóa từ, phản hồi API không phải JSON và timeout mạng. Xóa thống kê cũ khi đăng xuất.
- AI dùng đường dẫn model tương đối với file source và mặc định CPU.

## Tham khảo source IZI

Đã xem `E:\izi\p37booking-flutter` và manifest `p43odinbi-flutter`. Source dùng Flutter 3.7.x, Dart <3.0, nhiều plugin cũ. Tham khảo việc tách màn hình, model, lớp API và xử lý lỗi (`lib/data/datasource/remote/exception/api_error_handler.dart`). Giữ Provider + service + model phù hợp đồ án một người; không sao chép dependency hoặc cấu hình Gradle cũ sang Flutter 3.50.3.

## Chạy trên máy này

Mở PowerShell ở thư mục `english-vocabulary-app`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/start-local.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-mobile.ps1
```

Script local dùng MongoDB đã đặt tại `.tools/mongodb/bin/mongod.exe`, dữ liệu `.local/mongodb`, AI `.venv` và `server/.env` local. `.env` có secret được sinh ngẫu nhiên, không in hoặc commit. Script không ghi đè cấu hình Atlas đang có. Dùng thủ công theo README nếu chọn Atlas. ExecutionPolicy Bypass chỉ áp dụng cho tiến trình script này.

Build APK debug:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-mobile.ps1 -BuildOnly
```

Điện thoại thật: bật USB debugging, cắm USB, kiểm tra `flutter devices`, chạy:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-mobile.ps1 -Device DEVICE_ID -ApiBaseUrl http://IP_LAN_MAY_TINH:3000/api
```

Đăng ký tài khoản mới trong app. Lưu ít nhất bốn từ trước khi làm quiz. YOLOv8 chỉ nhận 80 lớp COCO, không nhận mọi đồ vật.

Server health: http://127.0.0.1:3000/health. AI API: http://127.0.0.1:8000/docs. Log dịch vụ ở `.local`. Khi đóng/mở lại máy, chạy lại script local.

## Kiểm thử đã chạy

- `flutter analyze`: No issues found sau sửa cú pháp và lint.
- `flutter test`: 2/2 pass, gồm cấu hình API và mở đăng ký từ đăng nhập.
- Server `npm test`: 2/2 pass.
- `node scripts/smoke.js` trong server: đã qua đăng ký, đăng nhập, profile, multipart ảnh thật qua Node → YOLOv8 → từ vựng, lưu/xóa từ, quiz chấm trên server, lịch sử, thống kê, gợi ý. Script tạo tài khoản tạm và xóa đúng dữ liệu của tài khoản đó khi kết thúc.
- AI `/health`: model_loaded=true. `/detect`: HTTP 200 cho ảnh COCO128, HTTP 400 cho ảnh hỏng.
- `pip check`: không có dependency bị thiếu/xung đột ở lần kiểm tra.
- COCO128 đủ 128 ảnh/128 nhãn. Đã chạy YOLOv8n CPU: Precision 0.6314, Recall 0.5296, mAP50 0.6034, mAP50–95 0.4462, inference khoảng 225.56 ms/ảnh ở lần đo. Đây là kiểm tra pipeline trên tập có thể trùng dữ liệu pretrained, **không phải đánh giá tập độc lập**.

Đã build APK debug thành công trong lần hoàn thiện tiếp theo; xem [nhật ký hoàn thiện](phase1-completion.md) cho cấu hình Kotlin/JNI và kết quả mới nhất. Máy ảo chưa có hypervisor driver; chưa kiểm tra camera và âm thanh trên thiết bị. Không suy diễn unit test/API pass thành camera, âm thanh hoặc giao diện Android đã được kiểm tra trên thiết bị.

## Giới hạn

ML baseline chỉ chạy khi có lịch sử học thật; app hiện dùng quy tắc. Mốc 50 sự kiện chỉ là điều kiện kỹ thuật tối thiểu, không bảo đảm chất lượng. Không có kết quả ML giả. Phần admin-web có sẵn là phần bổ sung, không phải điều kiện nghiệm thu luồng chính Mức 1.

