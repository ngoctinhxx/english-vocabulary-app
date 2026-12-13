# VocaLens Admin — quản trị riêng và phân quyền

Cập nhật 13/12/2026.

## Hai giao diện

| Vai trò | Giao diện | Địa chỉ local |
|---|---|---|
| Người học (`user`) | Flutter: nhận diện, lưu từ, phát âm, thẻ ghi nhớ, quiz, tiến độ | http://localhost:5000 |
| Quản trị viên (`admin`) | Web quản lý toàn hệ thống, đăng nhập riêng | http://localhost:3000/admin/ |

Flutter trước đây dùng cùng `HomeScreen` cho mọi tài khoản đã đăng nhập. Nay root kiểm tra vai trò:
người học vào trang học, admin vào `AdminPortalScreen` với nút mở web quản trị và lối tắt tới từng mục.
Nút mở web lấy host từ `API_BASE_URL`; không chuyển JWT qua URL. Web admin yêu cầu đăng nhập admin.

## Chức năng web quản trị

1. **Tổng quan:** số người học/admin, kho từ, lượt nhận diện, lượt ôn, tỷ lệ trả lời đúng, số từ đã lưu;
   biểu đồ hoạt động 7 ngày, tài khoản mới và kết quả gần đây lấy từ MongoDB.
2. **Người dùng:** tìm kiếm, lọc vai trò/trạng thái, phân trang, tạo tài khoản, sửa thông tin,
   đổi vai trò, khóa/mở tài khoản, đặt lại mật khẩu; xem bộ từ và hoạt động của từng tài khoản.
3. **Kho từ:** tìm theo từ/nghĩa/nhãn, lọc danh mục, phân trang, thêm/sửa/xóa từ, IPA và câu ví dụ.
   Không xóa từ đã được lưu hoặc có quiz/learning event tham chiếu.
4. **Lịch sử ôn:** 100 lượt gần nhất, lọc người học/kết quả; mở từng lượt để xem đáp án đã chọn và đúng/sai.
5. **Lịch sử nhận diện:** 200 lượt gần nhất, tìm người học/nhãn, lọc có/không có vật thể;
   xem độ tin cậy và bounding box, không trả ảnh gốc trong endpoint này.
6. **Hệ thống:** kiểm tra API, MongoDB, AI và trạng thái nạp model; thời điểm kiểm tra và uptime thực tế.

Giao diện có trạng thái tải, thông báo lỗi, xác nhận thao tác, xử lý hết phiên và menu thích ứng màn hình nhỏ.

## Ranh giới quyền

- `/api/admin/auth/login` chỉ cấp phiên quản trị cho tài khoản admin đang hoạt động.
- Các endpoint `/api/admin/*` khác yêu cầu JWT và middleware kiểm tra vai trò admin từ database.
- Người học bị trả HTTP 403 khi gọi API quản trị; chưa đăng nhập bị trả HTTP 401.
- Đăng ký công khai luôn tạo `user`, kể cả request gửi kèm `role: admin`.
- Admin không được tự khóa hoặc tự hạ quyền tài khoản đang đăng nhập.
- Khóa tài khoản chặn đăng nhập/truy cập API và tăng `session_version`, khiến phiên cũ không dùng lại được sau khi mở khóa.
- Đặt lại mật khẩu tăng `session_version`, vô hiệu hóa toàn bộ token cũ. Đổi mật khẩu của chính mình sẽ thoát web admin.
- Mật khẩu vẫn băm bằng bcrypt. Response quản trị không trả `password_hash` hay `session_version`.
- Token quản trị dùng `sessionStorage`; khi đăng xuất, đóng hộp thoại và xóa dữ liệu đã tải khỏi giao diện.
- Tài khoản cũ thiếu `is_active`/`session_version` được xem là đang hoạt động/phiên bản 0; giữ tương thích JWT cũ phiên bản 0.

Không thay đổi danh sách từ hay kết quả học của tài khoản hiện có khi triển khai.

## Kiểm chứng

- `flutter analyze`: không có lỗi/cảnh báo.
- `flutter test`: 17/17, gồm kiểm tra admin vào portal và user vào dashboard học tập.
- `npm.cmd test` tại `server`: 5/5.
- `node server/scripts/smoke.js`: luồng giai đoạn 1 qua YOLO thật, lưu từ, quiz chấm điểm server, lịch sử/thống kê/gợi ý đều đạt.
- `node server/scripts/admin-smoke.js`: kiểm tra quyền user/admin, CRUD tài khoản, khóa/mở,
  đổi vai trò, đặt lại mật khẩu và thu hồi token, chặn tự khóa/hạ quyền, CRUD từ và bảo vệ tham chiếu.
- `python scripts/check-admin-web.py`: kiểm tra thao tác thực tế trong Chrome cho sáu mục quản trị và bố cục điện thoại.
- Đã thử trên Chrome: đăng nhập admin trong Flutter, bấm mở web quản trị thành công;
  đăng xuất và đăng nhập user thì vào dashboard học tập. Sau khi thêm plugin mở liên kết cần khởi động lại Flutter hoàn toàn.

Hai script quản trị yêu cầu biến môi trường `ADMIN_SMOKE_PASSWORD` (và tùy chọn `ADMIN_SMOKE_USERNAME`, mặc định `admin`).
Chỉ tạo/sửa dữ liệu tạm của lượt kiểm tra, dọn đúng các ID đó trong `finally`.

