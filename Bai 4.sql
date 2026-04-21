CREATE DATABASE booking;
USE booking;

CREATE TABLE Bookings (
    id INT PRIMARY KEY,
    hotel_id INT,
    total_price DECIMAL(12,2),
    status VARCHAR(20)
);

INSERT INTO Bookings (id, hotel_id, total_price, status) VALUES
-- 60 đơn completed (giá cao)
(1, 1, 4000000, 'COMPLETED'),
(2, 1, 4200000, 'COMPLETED'),
(3, 1, 3800000, 'COMPLETED'),
(4, 1, 4500000, 'COMPLETED'),
(5, 1, 4100000, 'COMPLETED'),
(6, 1, 3900000, 'COMPLETED'),
(7, 1, 4300000, 'COMPLETED'),
(8, 1, 4700000, 'COMPLETED'),
(9, 1, 3600000, 'COMPLETED'),
(10, 1, 5000000, 'COMPLETED'),
(11, 1, 4100000, 'COMPLETED'),
(12, 1, 4200000, 'COMPLETED'),
(13, 1, 3900000, 'COMPLETED'),
(14, 1, 4300000, 'COMPLETED'),
(15, 1, 4400000, 'COMPLETED'),
(16, 1, 4100000, 'COMPLETED'),
(17, 1, 4200000, 'COMPLETED'),
(18, 1, 3900000, 'COMPLETED'),
(19, 1, 4100000, 'COMPLETED'),
(20, 1, 4300000, 'COMPLETED'),
(21, 1, 4500000, 'COMPLETED'),
(22, 1, 4700000, 'COMPLETED'),
(23, 1, 3800000, 'COMPLETED'),
(24, 1, 4200000, 'COMPLETED'),
(25, 1, 4100000, 'COMPLETED'),
(26, 1, 4300000, 'COMPLETED'),
(27, 1, 4400000, 'COMPLETED'),
(28, 1, 4600000, 'COMPLETED'),
(29, 1, 4200000, 'COMPLETED'),
(30, 1, 4100000, 'COMPLETED'),
(31, 1, 4300000, 'COMPLETED'),
(32, 1, 4500000, 'COMPLETED'),
(33, 1, 4700000, 'COMPLETED'),
(34, 1, 4800000, 'COMPLETED'),
(35, 1, 4000000, 'COMPLETED'),
(36, 1, 4200000, 'COMPLETED'),
(37, 1, 3900000, 'COMPLETED'),
(38, 1, 4100000, 'COMPLETED'),
(39, 1, 4300000, 'COMPLETED'),
(40, 1, 4500000, 'COMPLETED'),
(41, 1, 4600000, 'COMPLETED'),
(42, 1, 4200000, 'COMPLETED'),
(43, 1, 4100000, 'COMPLETED'),
(44, 1, 4300000, 'COMPLETED'),
(45, 1, 4400000, 'COMPLETED'),
(46, 1, 4500000, 'COMPLETED'),
(47, 1, 4700000, 'COMPLETED'),
(48, 1, 4800000, 'COMPLETED'),
(49, 1, 4900000, 'COMPLETED'),
(50, 1, 5000000, 'COMPLETED'),
(51, 1, 4100000, 'COMPLETED'),
(52, 1, 4200000, 'COMPLETED'),
(53, 1, 4300000, 'COMPLETED'),
(54, 1, 4400000, 'COMPLETED'),
(55, 1, 4500000, 'COMPLETED'),
(56, 1, 4600000, 'COMPLETED'),
(57, 1, 4700000, 'COMPLETED'),
(58, 1, 4800000, 'COMPLETED'),
(59, 1, 4900000, 'COMPLETED'),
(60, 1, 5000000, 'COMPLETED');

INSERT INTO Bookings (id, hotel_id, total_price, status) VALUES
-- 55 đơn completed nhưng giá thấp (~2 triệu)
(61, 2, 2000000, 'COMPLETED'),
(62, 2, 2100000, 'COMPLETED'),
(63, 2, 2200000, 'COMPLETED'),
(64, 2, 2300000, 'COMPLETED'),
(65, 2, 2000000, 'COMPLETED');

INSERT INTO Bookings (id, hotel_id, total_price, status) VALUES
(200, 3, 5000000, 'COMPLETED'),
(201, 3, 5200000, 'COMPLETED'),
(202, 3, 5100000, 'COMPLETED'),
(203, 3, 5300000, 'COMPLETED'),
(204, 3, 5400000, 'COMPLETED');

INSERT INTO Bookings (id, hotel_id, total_price, status) VALUES
(300, 4, 5000000, 'CANCELLED'),
(301, 4, 5000000, 'CANCELLED'),
(302, 4, 5000000, 'CANCELLED'),
(303, 4, 5000000, 'COMPLETED'),
(304, 4, 5000000, 'COMPLETED');

SELECT 
    hotel_id
FROM Bookings
WHERE status = 'COMPLETED'
GROUP BY hotel_id
HAVING 
    COUNT(*) >= 50
    AND AVG(total_price) > 3000000;
    
-- Có hai hướng tiếp cận
-- 1 – Lọc trễ (Bad Practice)
-- Ý tưởng: gom tất cả rồi mới lọc bằng HAVING.
SELECT 
    hotel_id,
    COUNT(CASE WHEN status = 'COMPLETED' THEN 1 END) AS completed_cnt,
    AVG(CASE WHEN status = 'COMPLETED' THEN total_price END) AS avg_revenue
FROM Bookings
GROUP BY hotel_id
HAVING 
    COUNT(CASE WHEN status = 'COMPLETED' THEN 1 END) >= 50
    AND AVG(CASE WHEN status = 'COMPLETED' THEN total_price END) > 3000000;
-- Vẫn đúng logic, nhưng có vấn đề lớn về hiệu năng.

-- 2 – Lọc sớm (Clean Code / Best Practice)
-- Ý tưởng: loại bỏ rác ngay từ đầu bằng WHERE.
SELECT 
    hotel_id,
    COUNT(*) AS completed_cnt,
    AVG(total_price) AS avg_revenue
FROM Bookings
WHERE status = 'COMPLETED'
GROUP BY hotel_id
HAVING 
    COUNT(*) >= 50
    AND AVG(total_price) > 3000000;
    
-- So sánh hiệu năng (Trade-off)
-- Cách 1 (Lọc trễ)
-- DB phải:
-- Scan toàn bộ bảng (cả đơn lỗi, hủy…)
-- Đưa tất cả vào bước GROUP BY
-- Tính toán COUNT, AVG trên data lớn hơn cần thiết

-- Hệ quả:
-- CPU: phải xử lý nhiều dòng hơn (aggregation nặng hơn)
-- RAM: cần nhiều memory hơn để giữ các group trung gian
-- Disk I/O: đọc nhiều block dữ liệu hơn
-- Latency: query chậm rõ rệt khi data lớn (triệu dòng)

-- Cách 2 (Lọc sớm)
-- DB:
-- Dùng WHERE để filter ngay từ đầu
-- Chỉ GROUP BY trên tập dữ liệu đã sạch

-- Lợi ích:
-- Ít dòng hơn → aggregation nhẹ hơn
-- Giảm memory footprint
-- Tận dụng được index (status) nếu có
-- Query plan tối ưu hơn (push-down predicate)