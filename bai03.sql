-- 1. THIẾT KẾ I/O & LUỒNG XỬ LÝ (LOGIC Ý TƯỞNG)
-- Đầu vào (Input): Bảng lưu trữ thông tin đặt phòng của khách hàng.
-- Thách thức: Làm sao đếm riêng số đơn Hủy khi đang gom nhóm theo user_id?
-- Giải pháp Logic:
--   - Để đếm tổng đơn: Dùng COUNT(*) như bình thường sau khi GROUP BY user_id.
--   - Để đếm riêng đơn 'CANCELLED': Sử dụng kỹ thuật "Đếm có điều kiện" (Conditional Aggregation).
--   - Ý tưởng: Dùng CASE WHEN để kiểm tra: "Nếu trạng thái là CANCELLED thì gán giá trị 1, ngược lại gán 0".
--   - Sau đó dùng hàm SUM() cộng dồn các giá trị 1 đó lại. Kết quả chính là tổng số đơn bị hủy của riêng khách hàng đó.


-- 2. TRIỂN KHAI CÂU LỆNH SQL (MYSQL)

-- Lấy mã khách hàng, tổng số đơn và số đơn hủy để báo cáo cho đội Anti-Fraud
SELECT 
    user_id, 
    -- Đếm tất cả các dòng thuộc về khách hàng này (tổng số lần đặt)
    COUNT(*) AS total_bookings,
    -- Kỹ thuật CASE WHEN bên trong SUM để chỉ đếm những đơn bị hủy
    SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_count
-- Truy xuất từ bảng quản lý đặt phòng
FROM Bookings
-- Gom nhóm theo từng khách hàng để tính toán
GROUP BY user_id
-- Sử dụng HAVING để lọc sau khi đã tính toán xong các hàm tổng hợp
HAVING 
    -- Tiêu chí 1: Tổng số lần đặt phòng >= 10
    total_bookings >= 10 
    -- Tiêu chí 2: Số lượng đơn bị hủy > 5 (lấy từ kết quả SUM CASE ở trên)
    AND cancelled_count > 5
-- Sắp xếp khách hàng có tỷ lệ hủy cao nhất lên đầu để ưu tiên xử lý
ORDER BY cancelled_count DESC;