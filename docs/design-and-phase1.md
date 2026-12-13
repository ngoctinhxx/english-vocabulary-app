# VocaLens — thiết kế và phạm vi giai đoạn 1

Cập nhật 13/12/2026. Đối chiếu trực tiếp `../LeHoang_DeCuong.docx`, mục 3.1–3.9 và 6.1.

## Nhận diện ứng dụng

- Tên: **VocaLens** — kết hợp vocabulary và lens.
- Thông điệp: **Nhìn thế giới. Nhớ từ mới.**
- Logo tự thiết kế bằng SVG: sách mở, khung ngắm và kính quan sát. Không sử dụng logo của ứng dụng tham khảo.
- Màu chính `#6254E8`, điểm nhấn `#DDF49A`, nền `#F7F8FC`.
- Font: Be Vietnam Pro, đóng gói local, có đủ các trọng lượng 400–800 và giấy phép OFL.
- Biểu tượng: 41 SVG Lucide tải từ repository chính thức. `assets/icons/lucide/SOURCE.json` lưu commit và danh sách; `LICENSE` giữ nguyên ISC và thông báo MIT cho các icon kế thừa Feather.
- Một source SVG xuất thành favicon, PWA icon, Android launcher; logo cũng có mặt tại intro, xác thực, menu, hồ sơ và trang quản trị.
- Xem/chạy lại xuất icon: `python scripts/build-brand-assets.py` (công cụ phát triển; cần Playwright và Chrome).

## Tham khảo có chọn lọc

| Nguồn | Ý tưởng áp dụng |
|---|---|
| [Duolingo: thiết kế đường học](https://blog.duolingo.com/new-duolingo-home-screen-design/) | Dẫn người mới qua các bước có hành động rõ: khám phá ảnh, tạo bộ từ, ôn tập. Trạng thái lấy từ số từ đã lưu và số lượt quiz, không tạo điểm/thành tích giả. |
| [Busuu: ôn từ vựng](https://help.busuu.com/hc/en-gb/articles/16941990776593-How-can-I-review-my-vocabulary) | Phân biệt học mới với ôn lại; thêm thẻ ghi nhớ hai mặt và bộ lọc từ đang học/đã thuộc. |
| [Lucide: giấy phép](https://lucide.dev/license) và [repository](https://github.com/lucide-icons/lucide) | Bộ icon nét thống nhất, dùng local, giữ giấy phép và attribution. |

Tham khảo cách tổ chức trải nghiệm; bố cục, logo và nội dung được làm cho luồng học từ ảnh của đề tài.

## Đối chiếu yêu cầu giai đoạn 1

| Yêu cầu đề cương | Nơi sử dụng | Kiểm tra |
|---|---|---|
| Đăng ký, đăng nhập, JWT, đăng xuất, hồ sơ | Xác thực và tài khoản | API smoke; widget đăng nhập/đăng ký |
| Chụp/chọn ảnh, xem trước | Khám phá qua ảnh | Upload JPEG/PNG bằng bytes và MIME; test lỗi định dạng/dung lượng |
| YOLOv8 pretrained, tên vật thể và độ tin cậy | Kết quả nhận diện | API smoke gọi AI thật |
| Bounding box, chọn từng vật thể | Khung ảnh và danh sách kết quả | Tiếp tục dùng tọa độ chuẩn hóa |
| Cảnh báo/xác nhận nhãn thiếu chắc chắn | Hộp xác nhận trước khi xem từ | Giữ logic ngưỡng và lời cảnh báo |
| Nghĩa Việt, IPA, ví dụ, phát âm | Chi tiết từ | Giữ TTS và xử lý lỗi âm thanh |
| Lưu, xem, tìm, xóa từ; trạng thái học | Bộ sưu tập | API smoke; kiểm thử bộ lọc kết hợp tìm kiếm |
| Quiz 4 đáp án từ bộ từ đã lưu, ảnh, phản hồi từng câu | Trắc nghiệm | API smoke kiểm tra ảnh và chấm điểm trên server |
| Tổng kết, lưu điểm và learning_events | Kết quả quiz | API smoke xác minh số câu đúng/lịch sử |
| Số từ, số lượt ôn, tỷ lệ đúng, kết quả từng lượt | Tiến độ | Giữ số liệu API; biểu đồ dùng các lượt quiz thật |
| Gợi ý từ cần ôn và lý do theo quy tắc | Tiến độ / Từ cần ôn | API smoke kiểm tra endpoint; không đổi cách xếp ưu tiên |
| ML cơ sở nếu đủ lịch sử thật | `ml/` | Giữ điều kiện dữ liệu; không tạo dữ liệu hoặc tuyên bố chất lượng ML giả |

## Bổ sung trải nghiệm

- Intro 3,4 giây mỗi lần khởi động/tải lại, có bỏ qua; không phát lại khi chuyển trang.
- Menu cạnh trên desktop, điều hướng dưới trên màn hình nhỏ.
- Lộ trình ba bước đều mở màn hình có chức năng thật.
- Thẻ ghi nhớ lật hai mặt, hình ảnh nếu có, IPA/ví dụ, phát âm và điều hướng trước/sau.
- Xem thẻ không tự đánh dấu đã thuộc hoặc ghi nhận như câu trả lời quiz.
- Bộ lọc tất cả/đang học/đã thuộc và tìm kiếm kết hợp.
- Biểu đồ tối đa năm lượt quiz thật, phản hồi kết quả quiz có chuyển động.
- Mục Về VocaLens và giấy phép nguồn mở.

## Giới hạn kiểm chứng

Kiểm thử API dùng ảnh thật qua Node → AI → MongoDB, tài khoản thử được dọn sau kiểm tra.
Kiểm thử giao diện tự động kiểm tra intro, lật thẻ, bộ lọc, asset và màn hình nhỏ/chữ lớn.
Chrome có thể chọn ảnh từ máy để demo. Camera và âm thanh thực tế trên Android vẫn cần kiểm tra trên thiết bị; API/widget pass không thay thế kiểm tra phần cứng.

## Kiểm tra lại trên máy này

Kết quả ngày 13/12/2026:

- `flutter analyze`: không có lỗi/cảnh báo.
- `flutter test`: 15/15 đạt.
- Backend `node scripts/smoke.js`: đạt luồng giai đoạn 1 với YOLO thật và chấm điểm server.
- Build web JavaScript: thành công qua `scripts/run-web.ps1 -BuildOnly`.
- `python scripts/check-web-demo.py`: đạt trên bản release phục vụ ở cổng 5001:
  đăng nhập, lật/chuyển thẻ, bộ lọc từ, quiz có ảnh, lưu kết quả, lịch sử/biểu đồ,
  bố cục điện thoại; không ghi nhận lỗi JavaScript. Tài khoản thử được dọn trong `finally`.
- Admin: đăng nhập/dashboard và logo/icon mới hoạt động trên Chrome.

```powershell
cd app/mobile
flutter analyze
flutter test
cd ../..
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run-web.ps1 -BuildOnly
```

Script dùng junction cùng cách với Android. Công cụ subset font trên Windows vẫn có thể resolve về đường dẫn có dấu,
nên bản web dùng `--no-tree-shake-icons` để giữ nguyên font Material fallback. Điều này tăng dung lượng font,
không thay đổi icon Lucide SVG hay tính năng ứng dụng.
Đích demo là JavaScript trên Chrome; `--no-wasm-dry-run` bỏ lượt thử WebAssembly không thuộc đích này.

Có thể kiểm tra giao diện bản build bằng cách phục vụ `app/mobile/build/web` tại cổng 5001 rồi chạy
`python scripts/check-web-demo.py`. Script dùng tài khoản tạm riêng và dọn đúng dữ liệu của tài khoản đó.
