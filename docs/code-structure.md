# Cấu trúc mã nguồn và nguyên tắc phát triển

## Phạm vi giai đoạn 1

Ứng dụng học từ vựng qua ảnh với YOLOv8 pretrained, giới hạn 80 nhãn COCO. Luồng chính: đăng nhập → chụp/chọn ảnh → nhận diện → xác nhận khi độ tin cậy thấp → xem nghĩa/phát âm → lưu từ và ảnh → ôn tập → xem tiến độ/gợi ý.

## Flutter

```text
app/mobile/lib/
├── main.dart                       # Điểm khởi động, Provider, điều hướng xác thực
├── config/app_config.dart          # API_BASE_URL theo môi trường
├── core/theme/app_theme.dart       # Màu sắc và theme dùng chung
├── models/
│   ├── vocabulary.dart             # Từ vựng và ánh xạ JSON
│   ├── saved_word.dart             # Từ cá nhân, trạng thái, ảnh đã lưu
│   ├── detection.dart              # Nhãn, độ tin cậy, tọa độ chuẩn hóa
│   └── models.dart                 # Export các model
├── providers/app_provider.dart     # Phiên đăng nhập và trạng thái dùng chung
├── services/
│   ├── api_service.dart            # Endpoint, JWT và secure storage
│   └── http/                       # HTTP client, timeout và lỗi mạng
├── shared/widgets/
│   ├── feedback_panel.dart         # Thông báo và thử lại
│   ├── section_heading.dart        # Tiêu đề nhóm nội dung
│   └── vocabulary_image.dart       # Ảnh data URI/URL và fallback
└── screens/
    ├── auth/                       # Đăng nhập, đăng ký
    ├── home/
    │   └── widgets/                # Thẻ tiến độ và lối vào chức năng
    ├── detection/
    │   └── widgets/                # Ảnh nhận diện và khung chọn vật thể
    ├── vocabulary/                 # Bộ sưu tập và chi tiết từ
    ├── quiz/                       # Trắc nghiệm và phản hồi từng câu
    ├── statistics/                 # Tiến độ, lịch sử, gợi ý
    └── profile/                    # Thông tin tài khoản, đăng xuất
```

Widget dùng ở nhiều chức năng đặt trong `shared/widgets`; widget chỉ phục vụ một màn đặt trong `screens/<chức năng>/widgets`. Màn hình không tự tạo HTTP request hoặc truy cập token. JSON được chuyển thành model trong lớp dữ liệu. Provider điều phối dữ liệu dùng chung; trạng thái cục bộ như câu quiz hiện tại hoặc ảnh đang chọn nằm trong màn tương ứng.

Đây là kiến trúc phân lớp gọn cho đồ án một sinh viên. Chưa thêm repository/use-case chỉ để bọc lại các hàm API. Khi xuất hiện nhiều nguồn dữ liệu hoặc yêu cầu offline, có thể tách repository theo chức năng.

## Server và AI

`server/src/routes` khai báo endpoint và middleware; `controllers` điều phối request/response; `services/recommendationService.js` chứa quy tắc gợi ý thuần có thể kiểm thử độc lập; `models` định nghĩa MongoDB; `config` kết nối DB; `middleware` xử lý xác thực, phân quyền và lỗi. Dữ liệu từ vựng nằm trong `server/seeds`.

`ai/main.py` xử lý HTTP, giới hạn ảnh và thumbnail; `ai/detector.py` tải model và suy luận CPU. Ảnh được chuẩn hóa hướng EXIF trước khi tạo thumbnail và nhận diện. Tọa độ pixel phục vụ lịch sử; tọa độ chuẩn hóa phục vụ khung trên app khi ảnh thay đổi kích thước.

`ml` chứa thử nghiệm baseline tách khỏi luồng nhận diện. Gợi ý hiện tại dùng quy tắc theo lịch sử học. Chưa có bằng chứng để tuyên bố mô hình ML cá nhân hóa tốt hơn quy tắc.

## Quy ước bảo trì

- Không đặt mật khẩu, token hoặc địa chỉ API riêng của máy vào widget.
- Khi thêm màn hình, dùng theme và component sẵn có; tách widget khi có nhiệm vụ riêng hoặc được sử dụng lại.
- Gọi bất đồng bộ phải xử lý lỗi và kiểm tra `mounted` trước khi cập nhật giao diện.
- Server chấm điểm quiz; client không quyết định kết quả lưu trữ.
- Lỗi tải dữ liệu phải được hiển thị và có cách thử lại.
- Chỉ ghi kết quả kiểm thử thực tế; không dùng dữ liệu giả để kết luận chất lượng AI.

## Hướng mở rộng sản phẩm

Giai đoạn 1 là MVP để trình diễn và thử nghiệm với người học. Hướng tiếp theo có thể là bộ từ theo ngữ cảnh cho người mới học, đánh giá khả năng ghi nhớ bằng thử nghiệm người dùng, và cá nhân hóa có kiểm chứng ở Mức 2. Trước khi kinh doanh cần rà soát giấy phép mô hình/thư viện, chính sách xử lý ảnh, vận hành máy chủ và chi phí thực tế. Chưa xem đây là sản phẩm đã sẵn sàng thương mại.

