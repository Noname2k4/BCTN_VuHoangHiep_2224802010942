# 📰 Newss — Ứng dụng đọc báo tiếng Anh tích hợp AI

Newss là ứng dụng đọc báo tiếng Anh được phát triển bằng Flutter, tích hợp AI tóm tắt nội dung và hỗ trợ dịch sang tiếng Việt. Ứng dụng giúp người dùng vừa cập nhật tin tức, vừa tiếp cận nội dung tiếng Anh dễ dàng hơn thông qua bản tóm tắt, dịch đoạn văn, tra cứu và lưu từ vựng, cùng chức năng nghe đọc bài báo.

## 🎯 Mục đích của ứng dụng

- Cung cấp không gian đọc báo tiếng Anh theo nhiều chủ đề.
- Giúp độc giả Việt Nam nắm bắt ý chính của bài báo thông qua bản tóm tắt bằng AI.
- Hỗ trợ đọc hiểu và tích lũy từ vựng tiếng Anh ngay trong quá trình đọc tin.
- Quản lý bài đã lưu, lịch sử đọc và nội dung tin tức trên cùng một ứng dụng.

## ✨ Các tính năng chính

### Đọc báo và hỗ trợ tiếng Anh

- Xem tin mới, duyệt bài viết theo danh mục và tìm kiếm bài báo.
- Đọc nội dung tiếng Anh và xem các bài viết liên quan.
- Tóm tắt bài báo bằng Gemini AI, trả về nội dung tiếng Việt để nhanh chóng nắm bắt ý chính.
- Dịch nội dung theo đoạn và dịch phần văn bản được chọn sang tiếng Việt.
- Lưu từ vựng kèm bản dịch để xem lại.
- Nghe đọc bài báo tiếng Anh bằng Text-to-Speech, hỗ trợ tạm dừng, tiếp tục và điều chỉnh tốc độ.

### Tài khoản và tương tác

- Đăng ký, đăng nhập bằng email hoặc Google; khôi phục mật khẩu.
- Lưu bài viết yêu thích, xem lịch sử đọc và chia sẻ bài báo.
- Bình luận bài viết, xem thông báo và điều chỉnh cài đặt thông báo.
- Quản lý hồ sơ, đổi mật khẩu và chuyển giao diện sáng/tối.

### Quản trị

- Theo dõi dashboard và biểu đồ thống kê.
- Quản lý bài viết, danh mục và bình luận.
- Quản lý hồ sơ người dùng theo quyền được cấp.

---

## 🎬 Demo

👉 [Video Demo](https://drive.google.com/drive/folders/177yKcX6GFxVLNSvL7BnklGrlpVgMoA1B?usp=sharing)

## ✨ Các tính năng chính

### 👤 Người dùng

- Đăng ký / Đăng nhập
- Đăng nhập bằng Google
- Xem bài viết theo chủ đề
- Tìm kiếm bài viết
- Tóm tắt bài viết bằng AI
- Lưu bài viết yêu thích
- Chia sẻ bài viết
- Gợi ý bài báo liên quan
- Thông báo bài báo mới
- Tài khoản & quản lý người dùng

### 🛠️ Admin

- Dashboard thống kê
- Quản lý danh mục
- Quản lý bài viết
- Quản lý người dùng

---

## 🖼️ Giao diện sản phẩm

<p align="center">
  Nhóm chức năng đăng nhập/đăng ký/quên mật khẩu
</p>

<div align="center">
  <table>
    <tr>
      <td><img src="screenshots/1.png" width="150"/></td>
      <td><img src="screenshots/2.png" width="150"/></td>
      <td><img src="screenshots/3.png" width="150"/></td>
      <td><img src="screenshots/4.png" width="150"/></td>
    </tr>
  </table>
</div>

<p align="center">
  Nhóm chức năng người dùng
</p>

<div align="center">
  <table>
    <tr>
      <td><img src="screenshots/5.png" width="150"/></td>
      <td><img src="screenshots/6.png" width="150"/></td>
      <td><img src="screenshots/7.png" width="150"/></td>
      <td><img src="screenshots/8.png" width="150"/></td>
    </tr>
    <tr>
      <td><img src="screenshots/9.png" width="150"/></td>
      <td><img src="screenshots/10.png" width="150"/></td>
      <td><img src="screenshots/11.png" width="150"/></td>
      <td><img src="screenshots/12.png" width="150"/></td>
    </tr>
    <tr>
      <td><img src="screenshots/21.png" width="150"/></td>
      <td><img src="screenshots/22.png" width="150"/></td>
      <td><img src="screenshots/23.png" width="150"/></td>
      <td><img src="screenshots/24.png" width="150"/></td>
    </tr>
  </table>
</div>

<p align="center">
  Nhóm chức năng quản trị viên
</p>

<div align="center">
  <table>
    <tr>
      <td><img src="screenshots/13.png" width="150"/></td>
      <td><img src="screenshots/14.png" width="150"/></td>
      <td><img src="screenshots/15.png" width="150"/></td>
      <td><img src="screenshots/16.png" width="150"/></td>
    </tr>
    <tr>
      <td><img src="screenshots/17.png" width="150"/></td>
      <td><img src="screenshots/18.png" width="150"/></td>
      <td><img src="screenshots/19.png" width="150"/></td>
      <td><img src="screenshots/20.png" width="150"/></td>
    </tr>
  </table>
</div>

---

## 🧰 Công nghệ sử dụng

| Thành phần | Công nghệ và vai trò |
| --- | --- |
| Ứng dụng | Flutter, Dart |
| Quản lý trạng thái | Provider, các lớp ViewModel |
| Xác thực | Firebase Authentication, Google Sign-In |
| Dữ liệu | Cloud Firestore |
| Tóm tắt AI | Gemini API qua HTTP |
| Dịch thuật | Gói `translator` hỗ trợ dịch sang tiếng Việt |
| Nghe đọc | `flutter_tts` |
| Giao diện và tiện ích | Google Fonts, FL Chart, Cached Network Image, Intl, Share Plus |
| Cấu hình | `flutter_dotenv` |

AI hiện được dùng cho chức năng tóm tắt; chức năng dịch sử dụng gói `translator`.

## 📂 Cấu trúc dự án

```text
lib/
├── core/                   # Màu sắc, chủ đề sáng/tối
├── features/
│   ├── authentication/     # Đăng nhập, đăng ký, quên mật khẩu
│   ├── admin/screens/      # Giao diện quản trị
│   ├── models/             # Mô hình dữ liệu
│   ├── viewmodel/          # Xử lý dữ liệu, AI, dịch và nghe đọc
│   ├── users/screens/      # Đọc báo, từ vựng, tìm kiếm, hồ sơ...
│   └── widgets/            # Thành phần giao diện dùng chung
├── firebase_options.dart   # Cấu hình Firebase theo nền tảng
└── main.dart               # Khởi tạo ứng dụng
screenshots/                # Hình ảnh giao diện và logo
functions/                  # Tệp npm cũ; hiện không dùng Cloud Functions
firestore.users.rules.example # Quy tắc mẫu cho collection users
```

## 🚀 Hướng dẫn chạy dự án

### 1. Chuẩn bị

- Cài Flutter và Dart tương thích với yêu cầu Dart `^3.9.2` trong `pubspec.yaml`.
- Chuẩn bị thiết bị thật hoặc trình giả lập để chạy ứng dụng.
- Chuẩn bị dự án Firebase và khóa Gemini API.

### 2. Cấu hình môi trường

Tại thư mục gốc dự án, tạo file `.env`:

```dotenv
GEMINI_API_KEY=your_api_key_here
```

Ứng dụng nạp file này khi khởi động; file đã được khai báo trong danh sách assets của `pubspec.yaml`.

### 3. Cấu hình Firebase

- Đăng ký ứng dụng với dự án Firebase của bạn và cập nhật `lib/firebase_options.dart` cho đúng dự án.
- Cấu hình Android bằng `android/app/google-services.json`; với iOS, cấu hình `ios/Runner/GoogleService-Info.plist` tương ứng.
- Bật phương thức đăng nhập Email/Password và Google trong Firebase Authentication; cấu hình đăng nhập Google cho nền tảng sử dụng.
- Tạo Cloud Firestore, cấu hình quyền truy cập theo vai trò và chuẩn bị dữ liệu danh mục, bài báo tiếng Anh để hiển thị trong ứng dụng.
- Tham khảo `firestore.users.rules.example` cho phần quản lý người dùng và kết hợp với quy tắc của các collection khác.

Luồng quản lý người dùng hiện chỉ xóa hồ sơ Firestore, tài khoản Firebase Authentication vẫn còn. Xem thêm tại [functions/README.md](functions/README.md).

### 4. Cài thư viện và chạy

Mở terminal tại thư mục gốc dự án:

```bash
flutter pub get
flutter run
```

## 🔐 Lưu ý cấu hình API

Không đưa khóa API thật vào tài liệu hoặc commit lên kho mã nguồn. File `.env` được đóng gói cùng ứng dụng nên không phải nơi bảo vệ bí mật khi phát hành. Khi triển khai thực tế, nên chuyển yêu cầu Gemini qua backend có xác thực và giới hạn sử dụng.

## ⚠️ Hạn chế hiện tại

- Chưa hỗ trợ đọc báo offline hoàn toàn; dữ liệu, tóm tắt AI và dịch thuật phụ thuộc kết nối mạng và dịch vụ bên ngoài.
- Bản tóm tắt và bản dịch có thể có sai sót; người đọc cần đối chiếu với nội dung gốc khi cần độ chính xác cao.
- Chất lượng nghe đọc phụ thuộc bộ máy Text-to-Speech và giọng đọc trên thiết bị.
- Các chức năng hỗ trợ ngôn ngữ hiện tập trung vào đọc báo tiếng Anh và hỗ trợ tiếng Việt.

## 📌 Hướng phát triển

- Hỗ trợ lưu nội dung để đọc offline.
- Bổ sung ôn tập từ vựng và theo dõi tiến độ học qua bài báo.
- Cá nhân hóa gợi ý bài đọc theo sở thích và trình độ tiếng Anh.
- Mở rộng ngôn ngữ dịch và cải thiện trải nghiệm đọc, nghe.
- Hoàn thiện backend để quản lý khóa API và hạn mức sử dụng AI khi phát hành.
