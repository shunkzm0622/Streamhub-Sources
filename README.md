# Streamhub Sources

Repo kiểm tra các nguồn IPTV của Streamhub. Mẫu tổ chức lấy từ [IPTV](https://github.com/shunkzm0622/IPTV) và [iptv-worldwide](https://github.com/shunkzm0622/iptv-worldwide), với danh sách nguồn, chương trình kiểm tra và kết quả được quản lý riêng.

GitHub Actions được cấu hình cho 00:00 thứ Hai hằng tuần theo giờ Việt Nam, với nút Run workflow để chạy theo yêu cầu. Mỗi lần chạy lấy cấu hình nguồn, quy tắc gộp kênh và danh sách hiện tại từ nhánh main của Streamhub. Nếu nguồn lỗi, kết quả nêu nguồn lỗi và bản danh sách thử giữ các URL đang có.

Artifact streamhub-source-check chứa báo cáo, danh sách thử và dấu vân tay của các nguồn đã kiểm tra. Danh sách phục vụ web và iOS vẫn được cập nhật bởi workflow hiện hành trên Streamhub. Repo này chạy kiểm tra độc lập và chỉ tạo kết quả để đối chiếu.

## Chạy thử

Cần Bash, Git, curl, jq và Node.js 22 trở lên. Truyền thư mục đã checkout của Streamhub vào scripts/check-feeds.sh. Tham số thứ hai là thư mục đầu ra và mặc định là output.
