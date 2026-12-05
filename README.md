# Streamhub Sources

Repo tự động kiểm tra nguồn IPTV và cập nhật [danh sách JSON](./output/iptv_channels_grouped.json). Mỗi kênh giữ các URL phát riêng trong danh sách server. Playlist M3U có thể được đọc làm đầu vào.

GitHub Actions chạy vào 00:00 thứ Hai hằng tuần (giờ Việt Nam), khi sửa mã xử lý hoặc khi bấm Run workflow. Mỗi lượt lấy danh sách nguồn và quy tắc chuẩn hóa từ nhánh main của Streamhub, lọc trùng URL rồi áp dụng quy tắc gộp kênh. Nếu có thay đổi, workflow commit JSON và dấu vân tay nguồn vào repo này. Nếu nguồn tạm lỗi, các server đã lưu được giữ lại và báo cáo cho biết nguồn nào gặp lỗi.

Danh sách chính của web và iOS tiếp tục ở [Streamhub](https://github.com/shunkzm0622/Streamhub/blob/main/iptv_channels_grouped.json). JSON ở repo này là kết quả kiểm tra độc lập dùng để đối chiếu với danh sách chính.

## Chạy thử

Cần Bash, Git, curl, jq và Node.js 22 trở lên. Truyền đường dẫn đến bản checkout của Streamhub vào scripts/check-feeds.sh. Tham số thứ hai là thư mục đầu ra và mặc định là output.
