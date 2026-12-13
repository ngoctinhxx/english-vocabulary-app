# Nhật ký hoàn thiện giai đoạn 1 — 12/12/2026

## Cơ sở

Đã đọc `LeHoang_DeCuong.docx` ở thư mục cha và kiểm tra mã nguồn hiện hữu. Giai đoạn 1 được hiểu là Mức 1 trong đề cương, gồm luồng học qua ảnh và lịch sử học. Tài liệu này ghi các thay đổi và lần kiểm tra hiện tại; các số đo YOLO trong tài liệu cũ không được coi là kết quả đo lại của lần này.

## Thay đổi

- Bộ theme xanh ngọc, trang chủ với khu khám phá ảnh, tiến độ và các lối vào học tập.
- Đăng nhập có validation, ẩn/hiện mật khẩu, trạng thái chờ; đăng ký kiểm tra mật khẩu tối thiểu và giải phóng controller đúng vòng đời.
- Khôi phục phiên có giao diện chờ. Dashboard có tiến trình, lỗi và thử lại; chặn kết quả tải cũ sau đăng xuất.
- Mỗi model có file riêng; HTTP client và exception được tách riêng; component chung được đặt trong `shared/widgets`.
- Nhận diện có khung chọn vật thể theo tọa độ chuẩn hóa, đánh số khớp các thẻ từ và hộp xác nhận nếu confidence dưới 70%.
- AI chuẩn hóa EXIF để khung nhận diện và thumbnail cùng hướng.
- Ảnh đã lưu được giữ khi mở chi tiết từ. Chi tiết và quiz dùng chung component hiển thị ảnh, có fallback.
- Bộ sưu tập tìm theo từ Anh hoặc nghĩa Việt và đổi trạng thái đang học/đã thuộc.
- Quiz có thanh tiến độ; thống kê có nút thử lại khi tải lỗi; phát âm báo lỗi nếu thiếu giọng tiếng Anh.
- Icon Android đồng bộ màu thương hiệu.
- Quy tắc gợi ý được tách thành service có kiểm thử, tải lịch sử bằng một truy vấn thay vì truy vấn riêng từng từ. Từ mới chưa ôn không bị diễn giải nhầm là đã lâu chưa ôn.

## Kiểm chứng

- `flutter analyze`: không có vấn đề trong lần chạy sau thay đổi nhận diện và giao diện.
- `flutter test`: 6/6 qua, gồm cấu hình API, mở đăng ký, validation đăng nhập, ánh xạ ảnh đã lưu, đọc tọa độ nhận diện và bố cục điện thoại 360px với cỡ chữ 130%.
- Server `npm test`: 5/5 qua, gồm health, trang admin và ba tình huống gợi ý: từ mới, vừa trả lời sai, lâu chưa ôn.
- `node server/scripts/smoke.js`: qua luồng tài khoản → ảnh COCO128 thật qua Node/FastAPI/YOLOv8 → ánh xạ từ → lưu → đổi trạng thái → quiz chấm phía server → lịch sử/thống kê/gợi ý → xóa từ. Kiểm tra cả tọa độ chuẩn hóa và ảnh được dùng lại trong quiz. Tài khoản tạo cho kiểm thử được dọn sau khi kết thúc.
- Python compile `ai/main.py`, `ai/detector.py`: qua.
- `scripts/run-mobile.ps1 -BuildOnly`: build APK debug thành công sau khi xử lý cache Kotlin và output JNI. Tệp: `app/mobile/build/app/outputs/flutter-apk/app-debug.apk`. Đây là bản debug dùng để thử nghiệm, cấu hình API mặc định dành cho Android emulator (`10.0.2.2:3000/api`).
- APK khoảng 158 MiB; `apksigner verify` thành công. Đã kiểm tra gói có AndroidManifest, mã Flutter, engine ARM64 và `libdartjni.so`.

## Giới hạn nghiệm thu

Camera, quyền truy cập và âm thanh cần kiểm tra trực tiếp trên Android. Widget test và API test không thay thế kiểm tra thiết bị. ML baseline chờ đủ dữ liệu học thật; ứng dụng hiện gợi ý theo quy tắc. Không kết luận hiệu quả ghi nhớ hoặc mức sẵn sàng thương mại khi chưa thử nghiệm người dùng.

Máy hiện có AVD `VisionVocabulary_API37`, nhưng `emulator -accel-check` báo chưa cài hypervisor driver. Chưa chạy nghiệm thu trên máy ảo Android. Không thay đổi driver hệ thống trong lần hoàn thiện này.

## Môi trường Android

- Khôi phục NDK 28.2.13676358 từ gói chính thức sau khi phát hiện bản cài trước chỉ còn metadata hỏng; bổ sung platform 34, 35, 36 theo yêu cầu của app/plugin.
- Giữ junction trong script để hỗ trợ đường dẫn Windows có dấu.
- Đặt `kotlin.incremental=false` và `kotlin.compiler.execution.strategy=in-process` trong cấu hình project để tránh lỗi đóng incremental cache khi build plugin trên Windows và giảm số JVM chạy đồng thời.
- Output của plugin JNI trên Windows đặt ở `%LOCALAPPDATA%/vision-vocabulary-native-build/jni` để tránh lỗi Ninja dùng filesystem ANSI với đường dẫn `Đồ án`. APK vẫn xuất trong thư mục build chuẩn của Flutter.
- `run-mobile.ps1` tìm Flutter từ PATH thay vì gắn cứng vị trí SDK trên máy.
- Việc dọn tệp tải NDK tạm bị cơ chế tự động chặn theo chính sách; tệp còn trong `.tools`, vốn đã được bỏ qua trong `.gitignore`.

## Chạy lại

Từ thư mục gốc project:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/start-local.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-mobile.ps1
```

Đăng ký tài khoản trong app. Lưu ít nhất 4 từ trước khi làm quiz. Điện thoại thật cần `-ApiBaseUrl http://IP_LAN_MAY_TINH:3000/api` và kết nối cùng mạng với máy chủ.

