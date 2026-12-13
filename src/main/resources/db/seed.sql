-- =====================================================================================
-- HỆ THỐNG YOFASO SHOP VTON — KỊCH BẢN CLEAN SEED CHO CSDL 30 BẢNG SẠCH
-- Chỉ nạp dữ liệu nền vận hành (KHÔNG có khách hàng mẫu, đơn hàng, giỏ hàng, VTON cũ):
--   1. 6 VaiTro (VT001..VT006, gồm ROLE_WALK_IN_CUSTOMER)
--   2. 10 Tài khoản nội bộ (1 Chủ shop + 3 Thu ngân + 3 Thủ kho + 3 Giao vận)
--   3. 31 DanhMuc + 121 SanPham + Toàn bộ BienTheSanPham & HinhAnhSanPham
--   4. KhuyenMai sạch (SoLuongDaDung = 0)
--   5. Tự động sinh sổ cái tồn đầu kỳ BienDongKho cho 100% biến thể có tồn > 0
-- =====================================================================================

USE yofasoshop_db;
SET NAMES utf8mb4;
SET time_zone = '+07:00';
SET FOREIGN_KEY_CHECKS = 0;

-- -------------------------------------------------------------------------------------
-- BẢNG 1: VaiTro (6 vai trò chuẩn RBAC theo yêu cầu hệ thống: VT001..VT006)
-- -------------------------------------------------------------------------------------
INSERT IGNORE INTO VaiTro (MaVaiTro, TenVaiTro, TenHienThi, MoTa, NgayTao) VALUES
('VT001', 'ROLE_SHOP_ADMIN', 'Quản trị viên', 'Toàn quyền quản trị hệ thống, danh mục, đơn hàng và cấu hình shop', '2026-01-01 00:00:00'),
('VT002', 'ROLE_CUSTOMER', 'Khách hàng', 'Khách hàng mua sắm online, thử đồ ảo AI và đánh giá sản phẩm', '2026-01-01 00:00:00'),
('VT003', 'ROLE_STAFF_CASHIER', 'Nhân viên thu ngân', 'Bán lẻ tại quầy Web POS, tra cứu tích điểm và chốt kết ca', '2026-01-01 00:00:00'),
('VT004', 'ROLE_STAFF_WAREHOUSE', 'Nhân viên kho', 'Quản lý xuất nhập kho, nhặt hàng đóng gói và kiểm kê hàng hóa', '2026-01-01 00:00:00'),
('VT005', 'ROLE_STAFF_SHIPPER', 'Nhân viên giao hàng', 'Tiếp nhận kiện hàng xuất kho, giao hàng, thu tiền COD và bàn giao hoàn', '2026-01-01 00:00:00'),
('VT006', 'ROLE_WALK_IN_CUSTOMER', 'Khách vãng lai', 'Khách mua trực tiếp tại quầy được lưu họ tên và SĐT để tích và đổi điểm thưởng', '2026-01-01 00:00:00');


-- -------------------------------------------------------------------------------------
-- BẢNG 2: NguoiDung (Chỉ 10 tài khoản nội bộ: 1 Admin + 3 Thu ngân + 3 Thủ kho + 3 Giao vận)
-- Lưu ý: Giữ nguyên MaNguoiDung ND00000001 & ND00000007..15 để khớp folder avatars/ trên R2 private.
-- Nếu bạn xóa trắng thư mục avatars/ trên R2, hãy chạy: UPDATE NguoiDung SET AnhDaiDien = NULL;
-- -------------------------------------------------------------------------------------
INSERT INTO NguoiDung (MaNguoiDung, TenDangNhap, MatKhau, HoVaTen, SoDienThoai, Email, AnhDaiDien, DiemTichLuy, HangThanhVien, NgaySinh, GioiTinh, TrangThaiHoatDong, PhienBanXacThuc, KhuVucPhuTrach, NgayTao) VALUES
('ND00000001', 'adminyofaso', '$2a$10$7R9rR5tV3uW6lO.P1kK5ceM9xT4rW2yZ1q8bJ4s5s8p.n8rT8v9Ou', 'Nguyễn Vũ Khanh', '0901234567', 'nguyenvukhanh392@gmail.com', NULL, 0, 'KIM_CUONG', '1988-05-15', 'NAM', 'HOAT_DONG', 0, NULL, '2026-01-01 08:00:00'),
('ND00000002', 'cashierlanphuong', '$2a$10$7R9rR5tV3uW6lO.P1kK5ceM9xT4rW2yZ1q8bJ4s5s8p.n8rT8v9Ou', 'Đặng Lan Phương', '0967890123', 'nguyenvukhanh09112004@gmail.com', NULL, 0, 'DONG', '2004-07-14', 'NU', 'HOAT_DONG', 0, NULL, '2026-01-01 08:00:00'),
('ND00000003', 'cashierducthinh', '$2a$10$7R9rR5tV3uW6lO.P1kK5ceM9xT4rW2yZ1q8bJ4s5s8p.n8rT8v9Ou', 'Bùi Đức Thịnh', '0978901234', 'nguyenvukhanh09112004+1@gmail.com', NULL, 0, 'DONG', '2004-09-30', 'NAM', 'HOAT_DONG', 0, NULL, '2026-01-01 08:00:00'),
('ND00000004', 'cashierbichngoc', '$2a$10$7R9rR5tV3uW6lO.P1kK5ceM9xT4rW2yZ1q8bJ4s5s8p.n8rT8v9Ou', 'Ngô Bích Ngọc', '0989012345', 'nguyenvukhanh09112004+2@gmail.com', NULL, 0, 'DONG', '2002-04-08', 'NU', 'HOAT_DONG', 0, NULL, '2026-01-01 08:00:00'),
('ND00000005', 'whmanhhung', '$2a$10$7R9rR5tV3uW6lO.P1kK5ceM9xT4rW2yZ1q8bJ4s5s8p.n8rT8v9Ou', 'Đỗ Mạnh Hùng', '0990123456', 'nguyenvukhanh09112004+3@gmail.com', NULL, 0, 'DONG', '1993-11-22', 'NAM', 'HOAT_DONG', 0, NULL, '2026-01-01 08:00:00'),
('ND00000006', 'whvankhai', '$2a$10$7R9rR5tV3uW6lO.P1kK5ceM9xT4rW2yZ1q8bJ4s5s8p.n8rT8v9Ou', 'Trương Văn Khải', '0909876543', 'nguyenvukhanh09112004+4@gmail.com', NULL, 0, 'DONG', '1994-01-19', 'NAM', 'HOAT_DONG', 0, NULL, '2026-01-01 08:00:00'),
('ND00000007', 'whgiahuy', '$2a$10$7R9rR5tV3uW6lO.P1kK5ceM9xT4rW2yZ1q8bJ4s5s8p.n8rT8v9Ou', 'Lý Gia Huy', '0918765432', 'nguyenvukhanh09112004+5@gmail.com', NULL, 0, 'DONG', '1997-06-27', 'NAM', 'HOAT_DONG', 0, NULL, '2026-01-01 08:00:00'),
('ND00000008', 'shipquocbao', '$2a$10$7R9rR5tV3uW6lO.P1kK5ceM9xT4rW2yZ1q8bJ4s5s8p.n8rT8v9Ou', 'Phan Quốc Bảo', '0927654321', 'nguyenvukhanh09112004+6@gmail.com', NULL, 0, 'DONG', '1996-08-11', 'NAM', 'HOAT_DONG', 0, 'Hải Châu, Thanh Khê', '2026-01-01 08:00:00'),
('ND00000009', 'shiptuankiet', '$2a$10$7R9rR5tV3uW6lO.P1kK5ceM9xT4rW2yZ1q8bJ4s5s8p.n8rT8v9Ou', 'Dương Tuấn Kiệt', '0936543210', 'nguyenvukhanh09112004+7@gmail.com', NULL, 0, 'DONG', '1998-10-03', 'NAM', 'HOAT_DONG', 0, 'Sơn Trà, Ngũ Hành Sơn', '2026-01-01 08:00:00'),
('ND00000010', 'shiptiendat', '$2a$10$7R9rR5tV3uW6lO.P1kK5ceM9xT4rW2yZ1q8bJ4s5s8p.n8rT8v9Ou', 'Lương Tiến Đạt', '0945432109', 'nguyenvukhanh09112004+8@gmail.com', NULL, 0, 'DONG', '2000-12-16', 'NAM', 'HOAT_DONG', 0, 'Liên Chiểu, Cẩm Lệ, Hòa Vang', '2026-01-01 08:00:00');

-- -------------------------------------------------------------------------------------
-- BẢNG 3: NguoiDung_VaiTro (10 liên kết vai trò nhân sự nội bộ)
-- -------------------------------------------------------------------------------------
INSERT INTO NguoiDung_VaiTro (MaNguoiDung, MaVaiTro, NgayGan) VALUES
('ND00000001', 'VT001', '2026-01-01 08:00:00'),
('ND00000002', 'VT003', '2026-01-01 08:00:00'),
('ND00000003', 'VT003', '2026-01-01 08:00:00'),
('ND00000004', 'VT003', '2026-01-01 08:00:00'),
('ND00000005', 'VT004', '2026-01-01 08:00:00'),
('ND00000006', 'VT004', '2026-01-01 08:00:00'),
('ND00000007', 'VT004', '2026-01-01 08:00:00'),
('ND00000008', 'VT005', '2026-01-01 08:00:00'),
('ND00000009', 'VT005', '2026-01-01 08:00:00'),
('ND00000010', 'VT005', '2026-01-01 08:00:00');

-- -------------------------------------------------------------------------------------
-- BẢNG 5: DanhMuc (Cây phân cấp 31 danh mục thời trang Nam, Nữ, Đầm váy)
-- -------------------------------------------------------------------------------------
INSERT INTO DanhMuc (MaDanhMuc, TenDanhMuc, MaDanhMucCha, MoTa, ThuTuHienThi, TrangThai) VALUES
('DM000001', 'Thời trang Nam', NULL, 'Danh mục toàn bộ trang phục thời trang dành cho nam giới', 1, 'HIEN_THI'),
('DM000002', 'Thời trang Nữ', NULL, 'Danh mục toàn bộ trang phục thời trang dành cho nữ giới', 2, 'HIEN_THI'),
('DM000003', 'Áo nam', 'DM000001', 'Các dòng áo nam thời thượng, lịch lãm', 1, 'HIEN_THI'),
('DM000004', 'Quần nam', 'DM000001', 'Các kiểu quần nam chuẩn form, phong cách', 2, 'HIEN_THI'),
('DM000005', 'Áo nữ', 'DM000002', 'Các kiểu áo nữ duyên dáng, hiện đại', 1, 'HIEN_THI'),
('DM000006', 'Quần nữ', 'DM000002', 'Các mẫu quần nữ tôn dáng', 2, 'HIEN_THI'),
('DM000007', 'Đầm & Chân váy', 'DM000002', 'Đầm liền và chân váy quý phái, thanh lịch', 3, 'HIEN_THI'),
('DM000008', 'Áo gile & Vest nam', 'DM000003', 'Áo gile, vest sang trọng phong cách quý ông', 1, 'HIEN_THI'),
('DM000009', 'Áo len & Cardigan nam', 'DM000003', 'Áo len mỏng, cardigan thu đông ấm áp', 2, 'HIEN_THI'),
('DM000010', 'Áo nỉ & Hoodie nam', 'DM000003', 'Áo nỉ chui đầu, hoodie trẻ trung năng động', 3, 'HIEN_THI'),
('DM000011', 'Áo polo nam', 'DM000003', 'Áo polo thể thao, công sở co giãn cao cấp', 4, 'HIEN_THI'),
('DM000012', 'Áo sơ mi nam', 'DM000003', 'Áo sơ mi công sở, sơ mi dạo phố lịch thiệp', 5, 'HIEN_THI'),
('DM000013', 'Áo thun nam', 'DM000003', 'Áo thun cổ tròn, cổ tim cotton thoáng mát', 6, 'HIEN_THI'),
('DM000014', 'Quần jeans nam', 'DM000004', 'Quần jeans nam slimfit, ống đứng cá tính', 1, 'HIEN_THI'),
('DM000015', 'Quần jogger & Thể thao nam', 'DM000004', 'Quần jogger bo gấu, thể thao đường phố', 2, 'HIEN_THI'),
('DM000016', 'Quần kaki & Chinos nam', 'DM000004', 'Quần kaki cao cấp, chinos thanh lịch', 3, 'HIEN_THI'),
('DM000017', 'Quần short nam', 'DM000004', 'Quần short dạo phố, thể thao mùa hè', 4, 'HIEN_THI'),
('DM000018', 'Quần tây âu nam', 'DM000004', 'Quần âu may đo chuẩn form công sở', 5, 'HIEN_THI'),
('DM000019', 'Áo gile & Croptop nữ', 'DM000005', 'Áo gile dạ, croptop phong cách sành điệu', 1, 'HIEN_THI'),
('DM000020', 'Áo kiểu & Blouses nữ', 'DM000005', 'Áo kiểu cách điệu, blouse thắt nơ nữ tính', 2, 'HIEN_THI'),
('DM000021', 'Áo len & Cardigan nữ', 'DM000005', 'Áo len dệt kim, cardigan tiểu thư', 3, 'HIEN_THI'),
('DM000022', 'Áo nỉ nữ', 'DM000005', 'Áo nỉ sweater form rộng cá tính', 4, 'HIEN_THI'),
('DM000023', 'Áo sơ mi nữ', 'DM000005', 'Áo sơ mi lụa, voan thanh lịch công sở', 5, 'HIEN_THI'),
('DM000024', 'Áo thun & Polo nữ', 'DM000005', 'Áo thun và polo nữ phom ôm tôn dáng', 6, 'HIEN_THI'),
('DM000025', 'Quần jeans nữ', 'DM000006', 'Quần jeans cạp cao hack dáng thon dài', 1, 'HIEN_THI'),
('DM000026', 'Quần nỉ nữ', 'DM000006', 'Quần nỉ ống rộng thoải mái mặc nhà, dạo phố', 2, 'HIEN_THI'),
('DM000027', 'Quần short nữ', 'DM000006', 'Quần short jeans, kaki cá tính mùa hè', 3, 'HIEN_THI'),
('DM000028', 'Quần tây công sở nữ', 'DM000006', 'Quần âu xếp ly, ống suông công sở hiện đại', 4, 'HIEN_THI'),
('DM000029', 'Áo dài truyền thống & Cách tân', 'DM000007', 'Áo dài lụa thêu tơ tằm thanh tao', 1, 'HIEN_THI'),
('DM000030', 'Chân váy nữ', 'DM000007', 'Chân váy chữ A, xếp ly, đuôi cá tôn dáng', 2, 'HIEN_THI'),
('DM000031', 'Đầm liền thân', 'DM000007', 'Đầm xòe, đầm suông, đầm dạ hội quý phái', 3, 'HIEN_THI');

-- -------------------------------------------------------------------------------------
-- BẢNG 6: SanPham (121 sản phẩm thực tế bóc tách từ kho AI Service)
-- -------------------------------------------------------------------------------------
INSERT INTO SanPham (MaSanPham, MaDanhMuc, TenSanPham, MoTaChiTiet, ChatLieu, KieuDang, LoaiCapQuan, ChieuDaiTrangPhuc, LoaiHoaTiet, PhanLoaiVTON, TieuLoaiTrangPhuc, BangMauTrichXuat, DuongDanMatNaVungThayDo, TrangThaiSanPham, NgayTao) VALUES
('SP00000001', 'DM000019', 'ÁO GILE TUYTXI 2 LỚP CỔ TRÒN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Gile / Croptop
- Phom dáng (Fit): Form Fitted (Dáng ôm vừa vặn)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo gile dáng ôm sát nách với thiết kế cổ tròn thanh lịch mang lại diện mạo hiện đại và thời thượng. Cấu trúc may 2 lớp cao cấp giúp áo giữ phom đứng đắn và tạo cảm giác chỉn chu. Thiết kế tôn lên đường cong tự nhiên của phái đẹp, dễ dàng phối nhiều lớp cho outfit công sở hoặc dạo phố cuốn hút.

- Thiết kế cổ & tay: Cổ tròn thanh thoát; thiết kế sát nách gọn gàng, tôn bờ vai thon thả.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc bấm bọc vải đồng màu tinh tế; phối túi ốp giả cách điệu phía trước tạo điểm nhấn sang trọng.
- Điểm nổi bật: Cấu trúc 2 lớp đứng dáng, tôn vòng eo thon gọn, đường kim mũi chỉ hoàn thiện chuẩn may đo cao cấp.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải tuytxi cao cấp: 75% Polyester, 20% Rayon, 5% Spandex
- Đặc tính: Bề mặt vải mịn màng, chống nhăn hiệu quả, co giãn nhẹ tạo sự thoải mái tối đa khi vận động.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng sơ mi dài tay, quần tây ống suông cạp cao và giày cao gót cho phong cách nữ lãnh đạo hiện đại.
- Phong cách trẻ trung / Dạo phố: Mặc đơn lẻ cùng chân váy chữ A hoặc quần jeans ống loe kết hợp boots cổ lửng sành điệu.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay hoặc giặt máy ở chế độ nhẹ với nước mát (dưới 30°C).
- Không sử dụng thuốc tẩy hoặc bột giặt có chất tẩy mạnh.
- Lộn mặt trái khi phơi, phơi trong bóng râm thoáng gió.
- Ủi ở nhiệt độ thấp hoặc ủi hơi nước chuyên dụng.', 'Vải tuytxi cao cấp: 75% Polyester, 20% Rayon, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_CROPTOP', 'VAI_TRON', 'upper_body', 'vest', '[[{"name": "đen", "hex": "#1A1919", "share": 1.0}]]', 'catalog-processing/products/w-ao-Gile-tuytxi-hai-lop-co-tron/w-ao-Gile-tuytxi-hai-lop-co-tron--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000002', 'DM000019', 'ÁO GILE NỮ VẢI TUYTXI CỔ HAI VE LIỀN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Gile / Croptop
- Phom dáng (Fit): Form Slimfit (Dáng ôm tôn dáng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo gile cao cấp được thiết kế với phom ôm vừa vặn, tôn lên đường nét thanh thoát và vẻ đẹp nữ tính hiện đại. Điểm nhấn cổ hai ve liền cách điệu từ âu phục cổ điển tạo nên diện mạo sang trọng, thời thượng, phù hợp xuất hiện trong các sự kiện quan trọng hay môi trường công sở chuyên nghiệp.

- Thiết kế cổ & tay: Cổ hai ve liền sắc nét mang âm hưởng âu phục cao cấp; thiết kế sát nách khoét nách chuẩn xác.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc cài cao cấp nổi bật; vạt áo cắt vát chữ V hiện đại kéo dài đôi chân.
- Điểm nổi bật: Đường cắt cúp ôm trọn vòng eo, form dáng đứng chuẩn mực, tôn vẻ sang trọng quý phái.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải tuytxi cao cấp: 100% Polyester
- Đặc tính: Vải đanh dày dặn vừa phải, không bai dão, chống nhăn tối ưu, giữ nếp hoàn hảo suốt ngày dài.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Kết hợp cùng quần âu đồng bộ tuytxi hoặc chân váy bút chì cạp cao mang lại vẻ ngoài đẳng cấp.
- Phong cách trẻ trung / Dạo phố: Khoác ngoài áo thun basic cùng quần short cạp cao và giày loafer cho buổi cà phê thanh lịch.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Ưu tiên giặt khô hoặc giặt tay nước lạnh để giữ cấu trúc ve áo.
- Tránh vắt mạnh tay; treo bằng móc áo có đệm vai.
- Ủi mặt trái với bàn là hơi nước ở nhiệt độ trung bình.', 'Vải tuytxi cao cấp: 100% Polyester', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_CROPTOP', 'VAI_TRON', 'upper_body', 'vest', '[[{"name": "trắng", "hex": "#EEEEEC", "share": 1.0}]]', 'catalog-processing/products/w-ao-Gile-nu-vai-tuytxi-co-hai-ve-lien/w-ao-Gile-nu-vai-tuytxi-co-hai-ve-lien--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000003', 'DM000019', 'ÁO XUÂN HÈ DÁNG CROPTOP', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Croptop / Gile
- Phom dáng (Fit): Form Croptop / Regular Fit (Dáng lửng eo)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế áo croptop Xuân Hè mang đậm hơi thở thời trang hiện đại với độ dài lửng chạm eo tinh tế, giúp tôn lên vòng eo thon gọn và tỉ lệ cơ thể chuẩn mực. Phom áo trẻ trung, phóng khoáng, mang lại cảm giác nhẹ nhàng, dễ chịu trong mọi hoạt động những ngày thời tiết ấm áp.

- Thiết kế cổ & tay: Cổ vuông hiện đại khoe khéo xương quai xanh thanh mảnh; thiết kế sát nách bản to trẻ trung.
- Chi tiết phụ liệu & điểm nhấn: Đường viền nẹp tỉ mỉ, khóa kéo giọt lệ bên hông kín đáo, gấu áo cắt thẳng gọn gàng.
- Điểm nổi bật: Thiết kế lửng tôn dáng hack chiều cao cực đỉnh, phong cách tối giản thanh lịch dễ phối đồ.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Cotton lạnh: 70% Polyester, 25% Cotton, 5% Spandex
- Đặc tính: Bề mặt vải mát mịn, thấm hút mồ hôi tốt, ít nhăn và giữ form chuẩn suốt ngày dài.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng blazer khoác ngoài và quần tây cạp cao cho phong cách công sở trẻ trung, phá cách.
- Phong cách trẻ trung / Dạo phố: Mix cùng quần jeans ống suông/ống rộng hoặc chân váy midi xếp ly và sneakers trắng năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở chế độ êm dịu, giặt chung với quần áo cùng màu.
- Không ngâm quá lâu trong xà phòng có chất tẩy mạnh.
- Phơi trong bóng râm thoáng mát, tránh ánh nắng trực tiếp gay gắt.', 'Vải Tuytxi Cotton lạnh: 70% Polyester, 25% Cotton, 5% Spandex', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_CROPTOP', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "kem", "hex": "#CAD8D4", "share": 0.555}, {"name": "be", "hex": "#BBC9C6", "share": 0.332}, {"name": "trắng", "hex": "#F1EBDF", "share": 0.113}], [{"name": "be", "hex": "#CABEB2", "share": 1.0}], [{"name": "be", "hex": "#D5C3C3", "share": 0.522}, {"name": "trắng", "hex": "#E7E5E5", "share": 0.255}, {"name": "kem", "hex": "#E0D8D8", "share": 0.222}]]', 'catalog-processing/products/w-ao-Xuan-He-dang-croptop/w-ao-Xuan-He-dang-croptop--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000004', 'DM000019', 'ÁO SƠ MI CROPTOP PHỐI CỔ VÀ MĂNG SÉC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Sơ Mi Croptop
- Phom dáng (Fit): Form Boxy Croptop (Dáng lửng suông)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế sơ mi croptop là sự giao thoa hoàn hảo giữa nét cổ điển chỉn chu của sơ mi truyền thống và phom dáng lửng croptop năng động, thời thượng. Điểm nhấn phối màu tương phản ở cổ áo và cổ tay áo (măng séc) tạo hiệu ứng thị giác sắc sảo, mang hơi hướng phong cách thời trang học đường cao cấp (preppy style).

- Thiết kế cổ & tay: Cổ sơ mi cổ Đức đứng dáng phối viền tương phản; tay dài phối măng séc tinh xảo cài cúc ngọc trai.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc phía trước giấu nẹp chỉn chu; gấu áo bo ngang eo phẳng phiu tôn dáng.
- Điểm nổi bật: Thiết kế cổ và măng séc phối màu độc đáo, tôn vòng hai thon thả, diện mạo trẻ trung cá tính.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Kate Silk cao cấp: 65% Cotton, 35% Polyester
- Đặc tính: Mềm mịn, đứng phom, bề mặt mượt mà, chống bám bụi và đặc biệt hạn chế tối đa độ nhăn gãy.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần âu ống rộng cạp cao và giày cao gót mũi nhọn thanh lịch.
- Phong cách trẻ trung / Dạo phố: Kết hợp chân váy xếp ly ngắn tennis skirt hoặc quần short denim cạp cao dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay hoặc giặt máy chế độ nhẹ với túi giặt.
- Cài hết nút cổ và măng séc trước khi giặt để giữ phom áo.
- Ủi nhẹ nhàng ở nhiệt độ trung bình, ưu tiên ủi cổ và măng séc trước.', 'Vải Kate Silk cao cấp: 65% Cotton, 35% Polyester', 'RONG_OVERSIZE', 'KHONG_AP_DUNG', 'AO_CROPTOP', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "trắng", "hex": "#EBEAEC", "share": 1.0}], [{"name": "xanh navy", "hex": "#203454", "share": 1.0}]]', 'catalog-processing/products/w-ao-so-mi-croptop-phoi-co-va-mang-sec/w-ao-so-mi-croptop-phoi-co-va-mang-sec--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000005', 'DM000019', 'ÁO CROPTOP CỔ ĐỨC CÁCH ĐIỆU ĐÍNH NƠ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Croptop / Kiểu
- Phom dáng (Fit): Form Fitted Croptop (Dáng ôm vừa lửng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo mang phong cách tiểu thư đài các với phom croptop ôm nhẹ và chi tiết nơ đính cách điệu nơi cổ áo. Thiết kế vừa giữ được nét thanh lịch chốn công sở, vừa mang đến nét ngọt ngào quyến rũ cho phái đẹp trong những buổi hẹn hò hay dạo phố cuối tuần.

- Thiết kế cổ & tay: Cổ Đức cách điệu vạt nhọn gắn nơ thắt rủ mềm mại; tay cộc bồng nhẹ nữ tính.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc kim loại bọc viền sang trọng; chi tiết nơ tháo rời linh hoạt theo sở thích.
- Điểm nổi bật: Tôn vinh vòng eo và đường cong nữ tính, chi tiết nơ đính tạo điểm nhấn tiểu thư sang chảnh.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuyết Mưa dệt tơ: 80% Polyester, 15% Rayon, 5% Spandex
- Đặc tính: Độ dày dặn vừa phải, mặt vải đanh mịn, không xù lông, co giãn nhẹ dễ cử động.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng chân váy bút chì hoặc quần ống đứng cạp cao tôn dáng thanh lịch.
- Phong cách trẻ trung / Dạo phố: Phối cùng chân váy xòe hoa nhí hoặc quần jeans ống đứng trẻ trung.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Tháo nơ (nếu có thể) hoặc lộn trái áo khi giặt để bảo vệ phụ kiện đính.
- Không vắt xoắn mạnh, phơi ngang trên móc áo.
- Là ủi hơi nước ở nhiệt độ vừa phải.', 'Vải Tuyết Mưa dệt tơ: 80% Polyester, 15% Rayon, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_CROPTOP', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "be", "hex": "#CEAF87", "share": 0.628}, {"name": "xanh olive", "hex": "#B5936B", "share": 0.372}], [{"name": "be", "hex": "#C6B8A8", "share": 1.0}], [{"name": "xám", "hex": "#9F9890", "share": 0.51}, {"name": "be", "hex": "#B9B4AB", "share": 0.49}]]', 'catalog-processing/products/w-ao-croptop-co-duc-cach-dieu-dinh-no/w-ao-croptop-co-duc-cach-dieu-dinh-no--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000006', 'DM000020', 'ÁO KIỂU CỔ ĐỨC DÁNG ÔM', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Kiểu / Blouse
- Phom dáng (Fit): Form Fitted (Dáng ôm tôn eo)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo kiểu nữ công sở phom dáng ôm vừa vặn, được cắt may tỉ mỉ tôn lên đường cong thon thả của người mặc. Cổ áo kiểu sơ mi Đức giữ nét chuẩn mực, thanh tao, rất lý tưởng để tạo nên những set đồ công sở sang trọng nhưng không gò bó.

- Thiết kế cổ & tay: Cổ sơ mi Đức thanh lịch, đứng dáng; tay cộc bo viền nhẹ nhàng.
- Chi tiết phụ liệu & điểm nhấn: Đường ly chiết eo trước và sau ôm dáng khéo léo; nẹp áo cúc bấm giấu kín tinh tế.
- Điểm nổi bật: Tôn dáng tối đa, che khuyết điểm bụng dưới nhờ đường chiết eo chuẩn xác, thoáng mát suốt ngày dài.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thô Tencel cao cấp: 70% Tencel, 25% Cotton, 5% Spandex
- Đặc tính: Vải mềm rủ tự nhiên, thấm hút mồ hôi vượt trội, bề mặt mát lạnh mịn màng khi chạm vào da.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng quần tây công sở ống suông, thắt lưng da mảnh và giày gót nhọn.
- Phong cách trẻ trung / Dạo phố: Mix cùng chân váy denim chữ A hoặc quần ống loe tạo phong cách retro quyến rũ.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nước mát dưới 30°C với xà phòng dịu nhẹ.
- Không vắt mạnh, phơi nơi râm mát.
- Là ủi nhiệt độ thấp thích hợp cho sợi Tencel.', 'Vải Thô Tencel cao cấp: 70% Tencel, 25% Cotton, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "trắng", "hex": "#F0EBE2", "share": 0.431}, {"name": "kem", "hex": "#DFD7C7", "share": 0.352}, {"name": "be", "hex": "#CEC8BE", "share": 0.217}], [{"name": "đen", "hex": "#1C2837", "share": 0.429}, {"name": "xanh navy", "hex": "#2B3846", "share": 0.287}, {"name": "trắng", "hex": "#E8E9EC", "share": 0.199}, {"name": "be", "hex": "#C3C4CB", "share": 0.085}]]', 'catalog-processing/products/w-ao-kieu-co-duc-dang-om/w-ao-kieu-co-duc-dang-om--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000007', 'DM000020', 'ÁO KIỂU CỔ TRÒN DÁNG ÔM SUÔNG KHĂN BUỘC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Kiểu / Blouse
- Phom dáng (Fit): Form Regular / Ôm suông nhẹ nhàng
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Một thiết kế áo blouse đầy chất thơ dành cho phái đẹp với phom dáng suông nhẹ nhàng bay bổng cùng điểm nhấn dải khăn lụa buộc nơ mềm mại nơi cổ áo. Thiết kế khéo léo dung hòa giữa phong cách Parisian thanh lịch và nét duyên dáng Á Đông hiện đại.

- Thiết kế cổ & tay: Cổ tròn xếp ly viền kết hợp dải khăn lụa cùng màu buộc nơ bay bổng; tay lỡ dài chạm khuỷu bồng nhẹ.
- Chi tiết phụ liệu & điểm nhấn: Dải khăn cổ có thể linh hoạt buộc nơ điệu đà hoặc buông thả phóng khoáng; gấu áo bo vạt tôm mềm mại.
- Điểm nổi bật: Dáng suông nhẹ giấu khuyết điểm vòng 2 tuyệt đối, dải khăn cổ biến hóa đa dạng phong cách.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Voan Cát Lụa cao cấp: 100% Polyester
- Đặc tính: Vải mềm rủ êm ái, bồng bềnh, bề mặt có độ xước cát nhẹ sang trọng, không nhăn nhàu khi ngồi lâu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin với chân váy xòe xếp ly hoặc quần âu ống đứng cho vẻ ngoài ngọt ngào, tinh tế.
- Phong cách trẻ trung / Dạo phố: Thả suông cùng quần culottes lụa hoặc chân váy xẻ tà dạo phố cuối tuần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Khuyến khích giặt tay hoặc dùng túi giặt khi giặt máy.
- Tránh xa vật sắc nhọn để không gây xước mặt vải cát.
- Phơi ngay sau khi giặt trong bóng râm.', 'Vải Voan Cát Lụa cao cấp: 100% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "xám", "hex": "#A38873", "share": 0.513}, {"name": "trắng", "hex": "#EEECE2", "share": 0.282}, {"name": "be", "hex": "#CBC1BA", "share": 0.134}, {"name": "nâu", "hex": "#725844", "share": 0.072}], [{"name": "đen", "hex": "#111F33", "share": 0.595}, {"name": "trắng", "hex": "#EBEAE7", "share": 0.217}, {"name": "be", "hex": "#C1C2C3", "share": 0.106}, {"name": "xanh navy", "hex": "#3E4655", "share": 0.082}], [{"name": "trắng", "hex": "#EBE7DD", "share": 0.42}, {"name": "đen", "hex": "#121C28", "share": 0.274}, {"name": "be", "hex": "#C8C5BF", "share": 0.172}, {"name": "xanh navy", "hex": "#313841", "share": 0.133}]]', 'catalog-processing/products/w-ao-kieu-co-tron-dang-om-suong-khan-buoc/w-ao-kieu-co-tron-dang-om-suong-khan-buoc--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000008', 'DM000020', 'ÁO KIỂU CỔ POLO CỘC TAY', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Kiểu / Polo Nữ
- Phom dáng (Fit): Form Fitted (Ôm nhẹ tôn dáng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Sự kết hợp tinh tế giữa phong cách thể thao khỏe khoắn của áo polo và phom dáng ôm mềm mại của áo kiểu nữ. Thiết kế mang lại cảm giác năng động, trẻ trung nhưng vẫn đủ lịch sự để đồng hành cùng nàng nơi làm việc, giảng đường hay những buổi hẹn hò.

- Thiết kế cổ & tay: Cổ polo dệt bo gân thanh lịch; cộc tay viền dệt đồng bộ tạo sự khỏe khoắn.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc ngọc trai tinh xảo tạo điểm nhấn trang nhã trước ngực áo.
- Điểm nổi bật: Độ co giãn 4 chiều vượt trội, thoáng khí, tôn dáng thon gọn mà không gây cảm giác bó chẽn.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Thun Dệt Kim Borip cao cấp: 95% Cotton, 5% Spandex
- Đặc tính: Thớ vải dệt tăm mịn, độ đàn hồi cực tốt, giữ phom áo nguyên vẹn sau nhiều lần giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần âu ống rộng và blazer cho diện mạo smart-casual trẻ trung.
- Phong cách trẻ trung / Dạo phố: Mix cùng chân váy tennis xếp ly ngắn hoặc quần short jeans cá tính.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt thông thường.
- Không phơi bằng cách treo cổ áo để tránh giãn cổ, nên vắt ngang mắc.
- Ủi mặt trái ở nhiệt độ vừa.', 'Thun Dệt Kim Borip cao cấp: 95% Cotton, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "đen", "hex": "#181818", "share": 1.0}], [{"name": "trắng", "hex": "#D9E4EF", "share": 0.794}, {"name": "be", "hex": "#C1B3A6", "share": 0.136}, {"name": "xanh mint", "hex": "#B9C7D8", "share": 0.07}], [{"name": "trắng", "hex": "#EFEEED", "share": 1.0}]]', 'catalog-processing/products/w-ao-kieu-co-polo-coc-tay/w-ao-kieu-co-polo-coc-tay--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000009', 'DM000020', 'ÁO XUÂN HÈ KIỂU 2 HÀNG CÚC PHỐI SƠ MI CỔ NƠ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Kiểu / Áo Giả Vest
- Phom dáng (Fit): Form Fitted (Dáng ôm vừa vặn)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế cao cấp mang phong cách quý cô sang trọng với thiết kế giả áo khoác 2 hàng cúc quyền lực phối liền lớp sơ mi thắt nơ nữ tính bên trong. Đây là lựa chọn hoàn hảo cho những dịp gặp gỡ đối tác, hội nghị quan trọng hay những buổi tiệc trà đẳng cấp.

- Thiết kế cổ & tay: Cổ nơ tơ lụa mềm mại nổi bật trên nền cổ vest sắc nét; tay dài thanh lịch có khuy măng séc cài.
- Chi tiết phụ liệu & điểm nhấn: 2 hàng cúc kim loại mạ vàng sang trọng; nẹp túi ốp viền nắp tinh xảo hai bên.
- Điểm nổi bật: Cấu trúc layer 2 trong 1 thời thượng, tôn trọn khí chất thanh cao, đường nét sang trọng đỉnh cao.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Biên Dệt phối Voan Tơ: 75% Polyester, 20% Rayon, 5% Spandex
- Đặc tính: Đứng phom dáng hoàn hảo, không nhăn, bề mặt mịn màng sang trọng.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Kết hợp chân váy bút chì đồng chất liệu hoặc quần âu ống côn thanh lịch.
- Phong cách trẻ trung / Dạo phố: Phối cùng quần jeans skinny tối màu và giày cao gót sang chảnh.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Khuyến khích giặt khô hoặc giặt hấp chuyên nghiệp.
- Không vắt sấy nhiệt độ cao để bảo vệ cúc mạ kim loại.
- Treo mắc áo gỗ bản to giữ phom vai.', 'Vải Tuytxi Biên Dệt phối Voan Tơ: 75% Polyester, 20% Rayon, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "kem", "hex": "#E4D8CD", "share": 0.476}, {"name": "be", "hex": "#C5B5A5", "share": 0.3}, {"name": "trắng", "hex": "#F2E8DB", "share": 0.224}], [{"name": "trắng", "hex": "#CED6E3", "share": 0.403}, {"name": "xanh navy", "hex": "#242E3B", "share": 0.34}, {"name": "be", "hex": "#C1C8D8", "share": 0.257}]]', 'catalog-processing/products/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000010', 'DM000020', 'ÁO KIỂU DÁNG ÔM PHỐI BÈO', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Kiểu / Blouse
- Phom dáng (Fit): Form Fitted (Dáng ôm nhẹ)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo kiểu tôn vinh nét nữ tính ngọt ngào với chi tiết bèo nhún xếp tầng mềm mại được nhấn nhá khéo léo trước ngực và vai áo. Phom ôm nhẹ nhàng giúp tôn lên vóc dáng thanh mảnh, mang đến nét duyên dáng cuốn hút khó cưỡng cho nàng mỗi khi xuất hiện.

- Thiết kế cổ & tay: Cổ tròn viền bèo mềm mại; tay bồng nhẹ nhàng với bo chun co giãn thoải mái.
- Chi tiết phụ liệu & điểm nhấn: Chi tiết bèo xếp nếp thủ công tinh xảo; cúc cài sau lưng giọt lệ điệu đà.
- Điểm nổi bật: Tạo hiệu ứng ngực đầy đặn hơn nhờ chi tiết bèo trước ngực, che khuyết điểm bắp tay hiệu quả.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Voan Tơ Ánh Kim: 85% Polyester, 15% Rayon
- Đặc tính: Bề mặt óng ánh nhẹ dưới ánh sáng, mỏng nhẹ, thoáng mát và mềm mại thân thiện với làn da.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng chân váy chữ A cạp cao và túi xách quai xách nhỏ xinh.
- Phong cách trẻ trung / Dạo phố: Mix cùng quần short trắng hoặc quần jeans ống đứng thanh lịch.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay nhẹ nhàng trong nước lạnh, không chà xát mạnh phần bèo nhún.
- Ủi hơi nước mặt trái ở nhiệt độ thấp để bèo vào nếp đẹp mắt.', 'Vải Voan Tơ Ánh Kim: 85% Polyester, 15% Rayon', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "trắng", "hex": "#F1EBDF", "share": 0.656}, {"name": "kem", "hex": "#E4DDD1", "share": 0.208}, {"name": "be", "hex": "#DAD1C4", "share": 0.136}]]', 'catalog-processing/products/w-ao-kieu-dang-om-phoi-beo/w-ao-kieu-dang-om-phoi-beo--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000011', 'DM000021', 'ÁO LEN CỔ TRÒN DÀI TAY HAI LỚP', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Len Nữ
- Phom dáng (Fit): Form Regular (Dáng suông vừa vặn)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn đàn hồi tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo len dệt hai lớp mang lại khả năng giữ ấm vượt trội trong những ngày se lạnh mà vẫn giữ được phom dáng gọn gàng, thanh thoát. Thiết kế cổ tròn basic cùng bảng màu thời thượng giúp chiếc áo trở thành item kinh điển không thể thiếu trong tủ đồ mùa thu đông.

- Thiết kế cổ & tay: Cổ tròn dệt bo gân chắc chắn; tay dài bo thun nhẹ ôm cổ tay giữ ấm.
- Chi tiết phụ liệu & điểm nhấn: Cấu trúc dệt sợi 2 lớp độc đáo cách nhiệt; gấu áo bo gân giữ ấm và tạo độ bồng nhẹ.
- Điểm nổi bật: Khả năng giữ ấm êm ái, bề mặt len mịn màng không gây châm chích, không bai dão sau khi giặt.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Sợi Len Dệt Tự Nhiên: 60% Cotton, 40% Acrylic
- Đặc tính: Sợi bông cotton tự nhiên thấm hút thoáng khí kết hợp acrylic giữ nhiệt, siêu mềm mịn và không xù lông.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc lót trong áo măng tô hoặc phối cùng sơ mi trắng bẻ cổ ra ngoài và chân váy dạ.
- Phong cách trẻ trung / Dạo phố: Mặc cùng quần jeans ống suông và giày sneaker ấm áp dạo phố mùa đông.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay bằng nước lạnh với nước giặt len dịu nhẹ.
- Không vắt xoắn, ép ráo nước bằng khăn bông và phơi trên mặt phẳng.
- Bảo quản gấp gọn trong tủ, tránh treo móc làm dão áo.', 'Sợi Len Dệt Tự Nhiên: 60% Cotton, 40% Acrylic', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "đen", "hex": "#0C0C0C", "share": 1.0}], [{"name": "trắng", "hex": "#EDE8E1", "share": 0.738}, {"name": "kem", "hex": "#E3DCD6", "share": 0.186}, {"name": "be", "hex": "#D9D1C8", "share": 0.076}]]', 'catalog-processing/products/w-ao-len-co-tron-dai-tay-hai-lop/w-ao-len-co-tron-dai-tay-hai-lop--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000012', 'DM000021', 'ÁO LEN PHỐI CỔ ĐỨC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Len Nữ / Áo Phối Layer
- Phom dáng (Fit): Form Regular (Vừa vặn thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế kết hợp hoàn hảo giữa nét trẻ trung của áo len dệt kim và vẻ đứng đắn của cổ áo sơ mi Đức. Bạn có ngay một outfit chuẩn layer 2 trong 1 mà không hề có cảm giác cộm dày khó chịu, cực kỳ phù hợp cho môi trường văn phòng hay học đường.

- Thiết kế cổ & tay: Cổ áo sơ mi Đức màu trắng tương phản sắc nét; tay dài dệt bo ôm cổ tay.
- Chi tiết phụ liệu & điểm nhấn: Cổ sơ mi gắn liền cố định tinh xảo; thân áo dệt họa tiết vặn thừng hoặc trơn thanh lịch.
- Điểm nổi bật: Hiệu ứng layer 2 trong 1 tiện lợi, tiết kiệm thời gian phối đồ, tôn diện mạo trí thức thanh lịch.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Len Dệt Kim Pha Viscose: 50% Viscose, 30% Polyester, 20% Nylon
- Đặc tính: Mềm mượt như lụa, độ co giãn đàn hồi cao, không gây kích ứng da, giữ ấm nhẹ nhàng.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng chân váy chữ A, tất da chân và giày búp bê hoặc loafer chuẩn phong cách tiểu thư.
- Phong cách trẻ trung / Dạo phố: Kết hợp quần jeans cạp cao hoặc quần kaki ống suông trẻ trung.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nước mát ở chế độ giặt len, sử dụng túi giặt chuyên dụng.
- Phơi ngang trên giá phơi nơi bóng mát.
- Ủi phần cổ sơ mi ở nhiệt độ trung bình, thân len dùng bàn là hơi.', 'Len Dệt Kim Pha Viscose: 50% Viscose, 30% Polyester, 20% Nylon', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'IN_HINH', 'upper_body', 'long_sleeved_shirt', '[[{"name": "đen", "hex": "#25262A", "share": 1.0}], [{"name": "be", "hex": "#C39F7A", "share": 0.778}, {"name": "xanh olive", "hex": "#A5825F", "share": 0.114}, {"name": "trắng", "hex": "#E5E4DF", "share": 0.107}]]', 'catalog-processing/products/w-ao-len-phoi-co-duc/w-ao-len-phoi-co-duc--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000013', 'DM000021', 'ÁO CARDIGAN SLIMME NỮ CỔ TRÒN ĐÓNG CÚC FORM FITTED', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Len Cardigan
- Phom dáng (Fit): Form Fitted (Dáng ôm gọn gàng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo cardigan nữ tay dài cổ tròn cài nút mang phong cách thanh lịch, nữ tính với chi tiết hàng nút cài phía trước tạo điểm nhấn duyên dáng. Phom fitted ôm vừa vặn tôn trọn đường nét cơ thể, có thể mặc đóng cúc như một chiếc áo thun dài tay hoặc mở cúc khoác ngoài nhẹ nhàng.

- Thiết kế cổ & tay: Cổ tròn dệt bo thanh thoát; tay dài ôm vừa vặn giữ ấm cổ tay.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc nhỏ cài dọc thân trước đồng màu tinh xảo; viền dệt tỉ mỉ từng chi tiết.
- Điểm nổi bật: Ứng dụng linh hoạt 2 cách mặc (đóng cúc hoặc khoác ngoài), chất len mỏng nhẹ ôm dáng mềm mại.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Len Sợi Dệt Mịn: 70% Viscose, 30% Polyamide
- Đặc tính: Chất vải dệt kim mềm rũ, co giãn vượt trội, mang lại cảm giác nhẹ tênh, thoáng mát cả ngày.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Đóng kín cúc sơ vin cùng quần tây ống đứng cạp cao hoặc khoác ngoài váy liền công sở.
- Phong cách trẻ trung / Dạo phố: Khoác hờ trên vai kết hợp áo thun hai dây và quần jeans ống rộng dạo phố thời thượng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt ở nhiệt độ bình thường với quần áo cùng màu.
- Không sử dụng hóa chất tẩy rửa mạnh.
- Lộn mặt trái khi giặt và phơi; phơi nơi thoáng gió tránh ánh nắng gắt.', 'Len Sợi Dệt Mịn: 70% Viscose, 30% Polyamide', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "trắng", "hex": "#F7E0DB", "share": 0.373}, {"name": "kem", "hex": "#EFD1CC", "share": 0.337}, {"name": "be", "hex": "#BBCBD3", "share": 0.29}], [{"name": "trắng", "hex": "#EDEEE9", "share": 1.0}]]', 'catalog-processing/products/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000014', 'DM000021', 'ÁO CARDIGAN DÁNG DÀI HỌA TIẾT', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Cardigan / Khoác Len
- Phom dáng (Fit): Form Relax / Oversize (Dáng dài thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo khoác cardigan dáng dài phủ qua hông với các đường nét dệt họa tiết jacquard thời thượng là điểm nhấn tuyệt vời cho mùa thu đông. Thiết kế mang lại cảm giác ấm cúng, sang trọng và phóng khoáng, dễ dàng khoác ngoài mọi set trang phục thường nhật.

- Thiết kế cổ & tay: Cổ chữ V mở sâu phóng khoáng kéo dài vóc dáng; tay dài suông thả nhẹ.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết hình học dệt chìm tinh xảo; phối 2 túi ốp tiện ích bên hông giữ ấm tay.
- Điểm nổi bật: Dáng dài che khuyết điểm hông và đùi hoàn hảo, giữ ấm toàn diện, phong cách thời trang phương Tây.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Len Dệt Jacquard Cao Cấp: 50% Wool Acrylic, 35% Polyester, 15% Nylon
- Đặc tính: Dày dặn, giữ ấm cực tốt, cấu trúc dệt chặt chẽ chống gió lùa và hạn chế bai xù tối đa.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Khoác ngoài set áo sơ mi quần âu, thắt thêm đai eo da tạo điểm nhấn thon gọn.
- Phong cách trẻ trung / Dạo phố: Khoác ngoài áo thun trơn ôm, quần skinny jeans và boots cao cổ sành điệu.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt khô hoặc giặt tay nước mát nhẹ nhàng.
- Không giặt bằng máy giặt chế độ vắt mạnh.
- Gấp gọn gàng khi cất giữ để tránh dão chiều dài áo.', 'Len Dệt Jacquard Cao Cấp: 50% Wool Acrylic, 35% Polyester, 15% Nylon', 'RONG_OVERSIZE', 'KHONG_AP_DUNG', 'AO_DANG_DAI', 'IN_HINH', 'upper_body', 'long_sleeved_shirt', '[[{"name": "xám", "hex": "#8F7E81", "share": 0.518}, {"name": "be", "hex": "#B2A1A5", "share": 0.326}, {"name": "nâu", "hex": "#4E4040", "share": 0.082}, {"name": "be", "hex": "#D8CECE", "share": 0.074}], [{"name": "be", "hex": "#DFC6C7", "share": 0.737}, {"name": "kem", "hex": "#F3D7D5", "share": 0.263}], [{"name": "đen", "hex": "#131213", "share": 1.0}]]', 'catalog-processing/products/w-ao-cardigan-dang-dai-hoa-tiet/w-ao-cardigan-dang-dai-hoa-tiet--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000015', 'DM000021', 'ÁO LEN CASHMERE CỔ TRÒN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Len Cashmere Cao Cấp
- Phom dáng (Fit): Form Regular (Phom dáng cơ bản vừa vặn)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tự nhiên tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo len thượng hạng được dệt hoàn toàn từ sợi Cashmere tự nhiên trứ danh - được ví như ''vàng mềm'' của ngành dệt may. Áo sở hữu độ mềm mại vượt trội, mỏng nhẹ tựa lông hồng nhưng giữ ấm cơ thể gấp nhiều lần sợi len thông thường, mang lại đẳng cấp quý phái vượt bậc cho người mặc.

- Thiết kế cổ & tay: Cổ tròn dệt bo cổ điển tinh xảo; tay dài với đường may vai thả vừa vặn.
- Chi tiết phụ liệu & điểm nhấn: Đường may tỉ mỉ giấu chỉ chuẩn may đo cao cấp; gấu áo bo nhẹ tôn vóc dáng thanh lịch.
- Điểm nổi bật: 100% Cashmere nguyên chất siêu mềm mịn, không gây dính ngứa, mỏng nhẹ thoáng khí và giữ ấm hoàn hảo.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Cashmere (Len Casomia tự nhiên thượng hạng)
- Đặc tính: Sợi tơ len tự nhiên siêu mảnh, mềm mại đỉnh cao, chạm vào cảm giác êm ái tuyệt đối và giữ nhiệt hoàn mỹ.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng chân váy dạ xòe, quần âu ống rộng và áo trench coat dài cho mùa đông thanh lịch.
- Phong cách trẻ trung / Dạo phố: Mặc đơn lẻ cùng quần jeans ống đứng và giày búp bê tối giản thanh nhã.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Khuyến khích giặt khô hoặc giặt tay thật nhẹ bằng nước lạnh với dầu gội dịu nhẹ.
- Không vắt xoắn; dùng khăn tắm thấm ráo nước và phơi phẳng nơi râm mát.
- Tuyệt đối không sấy khô bằng máy.', '100% Cashmere (Len Casomia tự nhiên thượng hạng)', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "kem", "hex": "#EBE9BC", "share": 1.0}], [{"name": "xanh navy", "hex": "#2A324A", "share": 1.0}], [{"name": "trắng", "hex": "#F8F2E2", "share": 1.0}], [{"name": "hồng", "hex": "#FB4A7B", "share": 1.0}], [{"name": "xanh mint", "hex": "#AFCFF1", "share": 0.811}, {"name": "trắng", "hex": "#BFDCFB", "share": 0.189}], [{"name": "be", "hex": "#C4C4C2", "share": 0.737}, {"name": "xanh mint", "hex": "#B1B0AF", "share": 0.263}], [{"name": "đen", "hex": "#212121", "share": 1.0}], [{"name": "đen", "hex": "#392826", "share": 0.832}, {"name": "nâu", "hex": "#46352F", "share": 0.168}], [{"name": "be", "hex": "#C2B1A0", "share": 1.0}]]', 'catalog-processing/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000016', 'DM000022', 'ÁO NỈ CHUI ĐẦU CÀI NÚT', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Nỉ / Sweatshirt
- Phom dáng (Fit): Form Relax / Dáng rộng thoải mái
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo nỉ chui đầu với phom dáng rộng rãi hiện đại kết hợp cổ đứng cài khuy phong cách mang lại vẻ ngoài tinh tế, ấm áp. Thiết kế phù hợp để mặc riêng hoặc phối lớp trong mùa lạnh, mang đến tinh thần năng động và sự tự do tối đa trong từng chuyển động.

- Thiết kế cổ & tay: Cổ đứng cài khuy bấm kim loại hiện đại; tay dài với cổ tay bo thun gân chắc chắn.
- Chi tiết phụ liệu & điểm nhấn: Cổ tay và gấu áo bo thun gân dày dặn giúp cản gió và giữ phom dáng áo luôn gọn gàng.
- Điểm nổi bật: Chất nỉ dày dặn ấm áp, phom rộng giấu dáng cực tốt, độ bền cao và không bai dão sau nhiều lần giặt.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ Chân Cua: Thân áo 86% Cotton, 14% Polyester tái chế / Phần bo gân 82% Cotton, 18% Polyester
- Đặc tính: Mặt ngoài mịn đanh, mặt trong dệt vòng chân cua thoáng khí giữ ấm tối ưu, thân thiện môi trường.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối bên trong áo vest oversize cùng quần âu suông cho phong cách normcore hiện đại.
- Phong cách trẻ trung / Dạo phố: Kết hợp cùng quần jogger nỉ đồng bộ hoặc quần jeans suông và sneaker cá tính.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt nhẹ.
- Giặt cùng sản phẩm có màu tương tự; lộn mặt trái khi giặt.
- Không sử dụng máy sấy khô nhiệt độ cao.', 'Vải Nỉ Chân Cua: Thân áo 86% Cotton, 14% Polyester tái chế / Phần bo gân 82% Cotton, 18% Polyester', 'RONG_OVERSIZE', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "đỏ đô", "hex": "#652B32", "share": 0.488}, {"name": "nâu", "hex": "#73373F", "share": 0.387}, {"name": "đen", "hex": "#4A1D23", "share": 0.126}], [{"name": "be", "hex": "#BFC1C0", "share": 0.791}, {"name": "xanh mint", "hex": "#A3A4A4", "share": 0.209}], [{"name": "đen", "hex": "#1D1D1C", "share": 1.0}], [{"name": "xanh navy", "hex": "#2E3953", "share": 1.0}], [{"name": "trắng", "hex": "#EEEDE2", "share": 0.74}, {"name": "kem", "hex": "#DEDCCF", "share": 0.26}]]', 'catalog-processing/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000017', 'DM000022', 'ÁO CHUI ĐẦU NỈ THÊU TRANG TRÍ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Nỉ Nữ
- Phom dáng (Fit): Form Regular / Dáng suông trẻ trung
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế áo nỉ chui đầu dáng suông mang lại cảm giác dễ chịu và năng động. Chi tiết thêu trang trí mang dấu ấn nghệ thuật tinh tế của YoFaSo Shop làm nổi bật tổng thể thiết kế mà vẫn giữ trọn vẹn nét tối giản hiện đại, phù hợp cho những bản phối thường nhật giàu phong cách.

- Thiết kế cổ & tay: Cổ tròn bo gân dày dặn; tay dài bo chun ôm cổ tay gọn gàng.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết thêu chữ/logo nghệ thuật sắc sảo trên ngực áo; gấu áo bo thun giữ phom chỉn chu.
- Điểm nổi bật: Chất nỉ mềm mại, ấm áp vừa phải, ứng dụng linh hoạt từ đi học, đi làm đến dạo phố.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ Cao Cấp: 65% Cotton, 35% Polyester
- Đặc tính: Bề mặt vải mềm mại, hạn chế bám bụi, giữ nhiệt tốt trong tiết trời thu đông se lạnh.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng sơ mi bên trong để lộ cổ sơ mi thanh lịch kết hợp cùng quần âu ống đứng.
- Phong cách trẻ trung / Dạo phố: Phối cùng chân váy tennis ngắn hoặc quần short đạp xe và giày chunky sneakers dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay hoặc giặt máy chế độ êm với nước mát.
- Không dùng thuốc tẩy, không chà bàn chải lên hình thêu.
- Phơi trong bóng mát, là ở nhiệt độ thấp mặt trái.', 'Vải Nỉ Cao Cấp: 65% Cotton, 35% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'IN_HINH', 'upper_body', 'long_sleeved_shirt', '[[{"name": "đỏ đô", "hex": "#66293A", "share": 0.655}, {"name": "đen", "hex": "#36111B", "share": 0.345}], [{"name": "nâu", "hex": "#3A4F43", "share": 0.458}, {"name": "xanh lá", "hex": "#475F50", "share": 0.347}, {"name": "đen", "hex": "#121B15", "share": 0.195}]]', 'catalog-processing/products/w-ao-chui-dau-ni-theu-trang-tri/w-ao-chui-dau-ni-theu-trang-tri--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000018', 'DM000022', 'ÁO CHUI ĐẦU NỈ CỔ CAO', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Nỉ Thể Thao / Athleisure
- Phom dáng (Fit): Form Loose / Dáng suông rộng rãi
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo nỉ cổ cao khóa kéo dáng suông rộng rãi mang lại cảm giác ấm áp và phong cách Athleisure thể thao cực kỳ thời thượng. Thiết kế tay raglan mang lại sự thoải mái tuyệt đối cho bờ vai, giúp nàng dễ dàng tạo nên những bản phối đường phố khỏe khoắn và sành điệu.

- Thiết kế cổ & tay: Cổ cao giữ ấm tích hợp khóa kéo nửa ngực (half-zip); tay raglan dài thể thao năng động.
- Chi tiết phụ liệu & điểm nhấn: Khóa kéo kim loại kéo êm mượt; gấu áo bo chun thể thao phối túi ốp tiện ích phía trước.
- Điểm nổi bật: Phong cách thể thao đường phố sành điệu, giữ ấm cổ tối đa trong gió lạnh, form áo rộng thoải mái.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ Thể Thao Cao Cấp: 100% Polyester
- Đặc tính: Trọng lượng nhẹ, giữ nhiệt tốt, nhanh khô và cản gió hiệu quả khi hoạt động ngoài trời.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối bên trong trench coat dài cùng quần âu tối màu cho ngày gió mùa thời trang.
- Phong cách trẻ trung / Dạo phố: Kết hợp cùng quần jogger đồng chất liệu hoặc quần legging và sneakers để hoàn thiện set đồ athleisure.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay hoặc giặt máy nước mát.
- Kéo khóa cổ kín trước khi giặt để không làm xước vải.
- Phơi trong bóng râm, tránh sấy nhiệt độ cao.', 'Vải Nỉ Thể Thao Cao Cấp: 100% Polyester', 'RONG_OVERSIZE', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "xanh olive", "hex": "#958D5D", "share": 0.669}, {"name": "be", "hex": "#B7B487", "share": 0.172}, {"name": "nâu", "hex": "#6D6237", "share": 0.158}]]', 'catalog-processing/products/w-ao-chui-dau-ni-co-cao/w-ao-chui-dau-ni-co-cao--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000019', 'DM000023', 'ÁO SƠ MI VẢI THÔ ỐP EO, XẾP NẾP TRANG TRÍ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Sơ Mi Nữ Công Sở
- Phom dáng (Fit): Form Fitted (Dáng ôm tạo eo gọn gàng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Tinh tế và đầy nữ tính, mẫu sơ mi mang đến diện mạo công sở hiện đại với phom dáng ôm gọn gàng và phần eo được tạo hình khéo léo. Cổ Đức giữ trọn nét chỉn chu, tay ngắn trẻ trung, trong khi chi tiết ốp eo kết hợp các nếp gấp trang trí giúp tổng thể có chiều sâu và tôn dáng người mặc rõ rệt.

- Thiết kế cổ & tay: Cổ Đức truyền thống sắc nét đứng dáng; tay ngắn tạo cảm giác năng động, mát mẻ.
- Chi tiết phụ liệu & điểm nhấn: Chi tiết ốp eo kèm các đường xếp nếp trang trí tinh tế; hàng cúc đính máy tỉ mỉ, cấu trúc hai lớp hoàn thiện.
- Điểm nổi bật: Khả năng ''hack eo'' thần thánh nhờ cấu trúc xếp nếp ôm eo, giữ phom đứng dáng suốt cả ngày.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thô Cao Cấp: 85% Tencel, 15% Polyester
- Đặc tính: Cảm giác chạm tự nhiên, mềm nhẹ thoáng mát, thân thiện với làn da và bền màu vượt trội.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần âu ống đứng hoặc chân váy bút chì công sở cho vẻ ngoài chuyên nghiệp.
- Phong cách trẻ trung / Dạo phố: Kết hợp với quần denim ống loe hoặc chân váy xòe cho những buổi cà phê, dạo phố cuối tuần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nước mát, không ngâm lâu trong hóa chất tẩy rửa.
- Không vắt xoắn mạnh, phơi nơi râm mát.
- Là ở nhiệt độ thấp hoặc ủi bàn là hơi nước.', 'Vải Thô Cao Cấp: 85% Tencel, 15% Polyester', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "trắng", "hex": "#F2EEEA", "share": 0.512}, {"name": "kem", "hex": "#E4DDD6", "share": 0.357}, {"name": "be", "hex": "#CFC6BF", "share": 0.131}]]', 'catalog-processing/products/w-ao-so-mi-vai-tho-op-eo-xep-nep-trang-tri/w-ao-so-mi-vai-tho-op-eo-xep-nep-trang-tri--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000020', 'DM000023', 'ÁO SƠ MI TAY NGẮN NỮ VẢI TEXTURE REGULAR', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Sơ Mi Nữ
- Phom dáng (Fit): Form Regular (Phom dáng vừa vặn tự nhiên)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu sơ mi tay ngắn mang đến vẻ đẹp tinh tế và hiện đại cho phong cách thường nhật. Thiết kế tối giản kết hợp cùng bề mặt vải có hiệu ứng dệt gân texture nổi nhẹ tạo điểm nhấn độc đáo, giúp tổng thể trang phục trở nên thanh lịch, mới lạ mà không hề đơn điệu.

- Thiết kế cổ & tay: Cổ bẻ sơ mi gọn gàng; tay ngắn cộc tay vừa vặn che khuyết điểm bắp tay trên.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc cài đồng màu áo; đường viền may tỉ mỉ, vạt áo cắt bằng phẳng phiu.
- Điểm nổi bật: Bề mặt vải dệt nổi texture sang trọng, phom dáng tôn nét tự nhiên, thoáng mát ngày hè.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Texture Dệt Nổi: 70% Cotton, 30% Polyester
- Đặc tính: Bề mặt có độ gân nổi nhẹ mềm mại, thoáng mát thấm mồ hôi, hạn chế tối đa nhăn nhàu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin với quần tây âu hoặc chân váy midi xếp ly thanh lịch chốn công sở.
- Phong cách trẻ trung / Dạo phố: Thả suông cùng quần short lụa hoặc quần jeans ống suông dạo phố năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt ở nhiệt độ bình thường với đồ có màu tương tự.
- Không được dùng hóa chất tẩy.
- Hạn chế sử dụng máy sấy, ủi ở nhiệt độ trung bình.
- Lột mặt trái khi giặt và phơi.', 'Vải Texture Dệt Nổi: 70% Cotton, 30% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "trắng", "hex": "#EEEDEB", "share": 1.0}], [{"name": "be", "hex": "#E8B8B5", "share": 0.393}, {"name": "kem", "hex": "#F7D0CE", "share": 0.345}, {"name": "trắng", "hex": "#FCDFDD", "share": 0.262}]]', 'catalog-processing/products/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000021', 'DM000023', 'ÁO SƠ MI BÈO CỔ TRÒN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Sơ Mi Kiểu / Blouse
- Phom dáng (Fit): Form Regular (Dáng suông thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế sơ mi kiểu tôn vinh nét đẹp dịu dàng, trong trẻo của phái đẹp với chi tiết bèo nhún viền quanh cổ tròn tinh tế. Từng nếp bèo uốn lượn mềm mại tạo nét chấm phá điệu đà, biến chiếc áo sơ mi đơn giản trở thành điểm nhấn nổi bật trong mọi set đồ.

- Thiết kế cổ & tay: Cổ tròn xếp bèo bồng bềnh nữ tính; tay lỡ dáng bồng nhẹ bo chun viền duyên dáng.
- Chi tiết phụ liệu & điểm nhấn: Hàng khuy ngọc trai ánh xà cừ sang trọng; vạt áo may cuốn biên tỉ mỉ.
- Điểm nổi bật: Chi tiết bèo nhún tạo hiệu ứng gương mặt thanh tú hơn, tay bồng nhẹ che bắp tay khéo léo.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tơ Tencel Lụa: 80% Tencel, 20% Polyester
- Đặc tính: Mềm mượt, óng ả nhẹ nhàng, rủ tà bay bổng và đặc biệt mát lịm khi chạm vào da.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng chân váy chữ A hoặc chân váy đuôi cá công sở tôn vóc dáng kiêu sa.
- Phong cách trẻ trung / Dạo phố: Kết hợp với quần skinny trắng hoặc quần jeans ống đứng trẻ trung.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay nước lạnh, tránh vò mạnh lên chi tiết bèo cổ.
- Treo móc trong bóng mát thoáng gió.
- Là ủi hơi nước ở mức nhiệt vừa phải.', 'Vải Tơ Tencel Lụa: 80% Tencel, 20% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "be", "hex": "#CFC3B3", "share": 0.723}, {"name": "kem", "hex": "#E7E0D3", "share": 0.277}], [{"name": "xám", "hex": "#B37D6F", "share": 0.708}, {"name": "be", "hex": "#D39C90", "share": 0.218}, {"name": "trắng", "hex": "#FCFCFB", "share": 0.074}]]', 'catalog-processing/products/w-ao-so-mi-beo-co-tron/w-ao-so-mi-beo-co-tron--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000022', 'DM000023', 'ÁO SƠ MI VẢI COTTON TAY PHỒNG KẺ SỌC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Sơ Mi Nữ Thời Trang
- Phom dáng (Fit): Form Loose / Dáng rộng thoải mái phóng khoáng
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu sơ mi kẻ sọc kinh điển được tái hiện với phong cách thời trang đương đại đầy cuốn hút tại YoFaSo Shop. Thiết kế tay phồng điệu đà kết hợp cùng chi tiết xếp nếp độc đáo ở phía sau lưng tạo nên độ bồng bềnh thanh thoát, vừa che khuyết điểm cơ thể khéo léo vừa mang lại vẻ ngoài trẻ trung, sành điệu.

- Thiết kế cổ & tay: Cổ áo tròn đặc trưng cách điệu thanh nhã; tay dài thiết kế bồng nhẹ với măng séc cài nút gọn gàng.
- Chi tiết phụ liệu & điểm nhấn: Chi tiết xếp nếp bồng bềnh ở phía sau lưng tạo phom dáng xòe nhẹ; họa tiết kẻ sọc dọc hack chiều cao; logo YoFaSo Shop thêu tinh tế ở gấu áo.
- Điểm nổi bật: 100% Cotton tự nhiên thoáng khí, tay phồng nữ tính tôn dáng, họa tiết sọc dọc tạo cảm giác thân hình thon gọn cao ráo.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Bông tự nhiên (Premium Cotton)
- Đặc tính: Vải dệt từ sợi bông cotton cao cấp mềm mại, thấm hút mồ hôi tối ưu, thân thiện tuyệt đối với làn da, giữ phom áo đứng chuẩn mực.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng quần âu cạp cao ống đứng hoặc chân váy bút chì công sở chỉn chu.
- Phong cách trẻ trung / Dạo phố: Mặc buông thả tự nhiên cùng quần jeans ống suông, hoặc mở cúc khoác ngoài áo hai dây bên trong cho outfit dạo phố năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt nhẹ nhàng.
- Không sử dụng hóa chất tẩy rửa mạnh.
- Phơi nơi râm mát thoáng gió, tránh ánh nắng mặt trời gắt.
- Ủi ở nhiệt độ thích hợp cho vải cotton (khuyến khích ủi bàn là hơi nước).', '100% Bông tự nhiên (Premium Cotton)', 'RONG_OVERSIZE', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'KE_SOC', 'upper_body', 'long_sleeved_shirt', '[[{"name": "be", "hex": "#D4B7BE", "share": 0.35}, {"name": "xám", "hex": "#AC909A", "share": 0.328}, {"name": "kem", "hex": "#EFD2D6", "share": 0.322}], [{"name": "kem", "hex": "#D3D8D0", "share": 0.447}, {"name": "trắng", "hex": "#F0ECDF", "share": 0.35}, {"name": "be", "hex": "#B4BCB4", "share": 0.203}]]', 'catalog-processing/products/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000023', 'DM000023', 'ÁO SƠ MI VẢI THÔ DÁNG ÔM', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Sơ Mi Nữ
- Phom dáng (Fit): Form Fitted (Dáng ôm gọn gàng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc áo sơ mi cơ bản với đường may chiết eo tinh tế giúp định hình vóc dáng thon gọn. Thiết kế tối giản nhưng sắc sảo trong từng chi tiết, là món đồ nền tảng dễ mặc và dễ phối nhất cho mọi quý cô thanh lịch nơi công sở.

- Thiết kế cổ & tay: Cổ Đức nhọn đứng dáng chuẩn mực; tay dài cài cúc thanh lịch.
- Chi tiết phụ liệu & điểm nhấn: Đường ly chiết ngực và eo chuẩn xác; nẹp cúc may chìm phẳng phiu.
- Điểm nổi bật: Tôn vinh vòng eo con kiến, cấu trúc may ôm chuẩn phom không gây nhăn nhúm khi cử động.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thô Lụa: 80% Cotton, 17% Polyester, 3% Spandex
- Đặc tính: Vừa có độ đanh của thô vừa có độ mịn của lụa, co giãn nhẹ nhàng mang lại cảm giác thoải mái khi làm việc.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng quần tây ống côn hoặc chân váy chữ A công sở.
- Phong cách trẻ trung / Dạo phố: Mix cùng quần jeans rách gối nhẹ nhàng hoặc chân váy mini trẻ trung.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nước mát, lộn mặt trái khi giặt.
- Phơi ngang móc áo, tránh ánh nắng gay gắt.
- Là ủi ở nhiệt độ trung bình.', 'Vải Thô Lụa: 80% Cotton, 17% Polyester, 3% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "trắng", "hex": "#E9EAEB", "share": 0.851}, {"name": "kem", "hex": "#DADADC", "share": 0.149}]]', 'catalog-processing/products/w-ao-so-mi-vai-tho-dang-om/w-ao-so-mi-vai-tho-dang-om--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000024', 'DM000023', 'ÁO SƠ MI VẢI THÔ PHỐI VẢI THÊU TRANG TRÍ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Sơ Mi Thêu Kiểu
- Phom dáng (Fit): Form Regular (Phom suông vừa)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Sự kết hợp tinh tế giữa nền vải thô cotton mộc mạc và mảng phối vải thêu họa tiết nghệ thuật tinh xảo trước ngực. Thiết kế mang hơi thở cổ điển lãng mạn, tôn vinh nét duyên ngầm và phong cách thời trang trang nhã của phái đẹp.

- Thiết kế cổ & tay: Cổ sơ mi bẻ góc tròn mềm mại; tay dài bo măng séc cài khuy chỉn chu.
- Chi tiết phụ liệu & điểm nhấn: Mảng ngực phối ren thêu thủ công hoa văn độc quyền YoFaSo; khuy cài xà cừ sang trọng.
- Điểm nổi bật: Chi tiết thêu nổi bật sang trọng, chất liệu thô cotton thoáng mát tự nhiên, giữ phom tốt.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thô 100% Cotton tự nhiên phối ren thêu cao cấp
- Đặc tính: Bền bỉ, thoáng khí, thấm hút mồ hôi tối ưu, đem lại cảm giác dễ chịu suốt ngày dài.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng chân váy xòe midi hoặc quần tây màu be/trắng trang nhã.
- Phong cách trẻ trung / Dạo phố: Kết hợp quần yếm denim hoặc quần culottes linen mộc mạc đầy cá tính.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay nhẹ nhàng để giữ gìn đường chỉ thêu bền đẹp.
- Không vò mạnh vào vị trí hoa thêu.
- Là ủi mặt trái của áo ở nhiệt độ vừa phải.', 'Vải Thô 100% Cotton tự nhiên phối ren thêu cao cấp', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'IN_HINH', 'upper_body', 'short_sleeved_shirt', '[[{"name": "xám", "hex": "#7B84A3", "share": 0.426}, {"name": "xanh cyan", "hex": "#929BB6", "share": 0.418}, {"name": "trắng", "hex": "#F7F7F8", "share": 0.156}]]', 'catalog-processing/products/w-ao-so-mi-vai-tho-phoi-vai-theu-trang-tri/w-ao-so-mi-vai-tho-phoi-vai-theu-trang-tri--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000025', 'DM000024', 'ÁO POLO CỔ SEN, PHỐI VIỀN CỔ VÀ GẤU TAY', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Polo Nữ Kiểu
- Phom dáng (Fit): Form Fitted (Dáng ôm vừa vặn)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo polo nữ với thiết kế cổ sen (Peter Pan) cách điệu mang đến diện mạo ngọt ngào, trẻ trung như nữ sinh nhưng vẫn vẹn nguyên nét thanh lịch. Điểm nhấn viền màu tương phản ở cổ và gấu tay tạo nét sắc sảo, khỏe khoắn cho tổng thể trang phục.

- Thiết kế cổ & tay: Cổ sen bo dệt phối viền màu tương phản; cộc tay viền sọc bo ôm nhẹ bắp tay.
- Chi tiết phụ liệu & điểm nhấn: Trụ cổ khoét sâu đính cúc bấm ngọc trai sang trọng; đường may kép bền chắc.
- Điểm nổi bật: Cổ sen trẻ trung hack tuổi cực đỉnh, co giãn 4 chiều mềm mịn, thấm hút mồ hôi tốt.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Pique Cotton Cá Sấu Cao Cấp: 95% Cotton, 5% Spandex
- Đặc tính: Mắt dệt tổ ong thoáng khí, mặt vải đanh chắc không bai dão, co giãn đàn hồi cao.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần âu ống đứng hoặc chân váy midi xếp ly công sở.
- Phong cách trẻ trung / Dạo phố: Kết hợp với chân váy ngắn chữ A hoặc quần short kaki và giày sneaker năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình thông thường.
- Lộn trái áo khi giặt và phơi để giữ viền màu bền lâu.
- Ủi mặt trái ở nhiệt độ vừa.', 'Vải Pique Cotton Cá Sấu Cao Cấp: 95% Cotton, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "đen", "hex": "#171E2C", "share": 0.76}, {"name": "xanh navy", "hex": "#2A3240", "share": 0.157}, {"name": "trắng", "hex": "#EEE8E3", "share": 0.083}], [{"name": "trắng", "hex": "#F4EFE8", "share": 0.821}, {"name": "kem", "hex": "#E2DDD2", "share": 0.179}]]', 'catalog-processing/products/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000026', 'DM000024', 'ÁO THUN SLIMME NỮ TAY NGẮN CỔ CHỮ U PHỐI CÚC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Thun Nữ Cổ Chữ U
- Phom dáng (Fit): Form Fitted (Áo ôm fit trọn đường cong cơ thể)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tuyệt đối

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo thun Slimme cổ chữ U khoét sâu vừa phải khéo léo khoe trọn xương quai xanh thanh mảnh và tôn vòng một quyến rũ. Chi tiết hàng cúc đính dọc thân trước tạo điểm nhấn thon gọn, là món đồ thiết yếu cho tủ đồ của những cô nàng mê phong cách quyến rũ hiện đại.

- Thiết kế cổ & tay: Cổ chữ U mở rộng thanh thoát; cộc tay ngắn ôm gọn bắp tay thon thả.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc nhỏ xinh đính dọc trước ngực; viền may co giãn tỉ mỉ không lo cọ xát da.
- Điểm nổi bật: Độ rũ nhẹ, ít nhăn, ôm khít đường cong cơ thể tạo hiệu ứng thon gọn tự nhiên.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Poly Visco Spandex Cao Cấp: 65% Polyester, 30% Viscose, 5% Spandex
- Đặc tính: Siêu mềm mại, thoáng khí, bề mặt vải mướt mịn và có độ đàn hồi co giãn tuyệt vời.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc trong áo blazer hoặc vest công sở tôn nét nữ tính tinh tế.
- Phong cách trẻ trung / Dạo phố: Mix cùng quần jeans ống rộng cạp cao hoặc chân váy xẻ tà quyến rũ dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nhẹ nhàng ở nhiệt độ thường.
- Không vắt xoắn quá kiệt để giữ form cổ chữ U.
- Phơi ngang trên mắc áo nơi râm mát.', 'Vải Poly Visco Spandex Cao Cấp: 65% Polyester, 30% Viscose, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'KE_SOC', 'upper_body', 'short_sleeved_shirt', '[[{"name": "trắng", "hex": "#EDECE8", "share": 1.0}], [{"name": "kem", "hex": "#EFD9D3", "share": 0.721}, {"name": "trắng", "hex": "#FBE8E4", "share": 0.172}, {"name": "nâu", "hex": "#444240", "share": 0.108}]]', 'catalog-processing/products/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000027', 'DM000024', 'ÁO THUN SLIMME NỮ CỔ POLO HÀNG CÚC FORM FITTED', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Thun Polo Nữ
- Phom dáng (Fit): Form Fitted (Dáng ôm tôn eo)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo polo nữ với kiểu dáng thời thượng và chất liệu cao cấp mang đến vẻ đẹp tinh tế và cuốn hút cho người mặc. Thiết kế cổ polo kết hợp hàng cúc kéo dài phía trước tạo điểm nhấn thanh lịch, giúp tôn lên đường nét nữ tính mà vẫn giữ trọn sự chỉn chu.

- Thiết kế cổ & tay: Cổ bẻ dệt polo thanh lịch; tay ngắn bo gân nhẹ nhàng ôm sát.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc dài phía trước tạo hiệu ứng kéo dài thân người; logo YoFaSo đính kim loại ở gấu áo.
- Điểm nổi bật: Tôn dáng tối ưu, chất thun tăm gân cao cấp thấm hút mồ hôi và nâng niu làn da.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thun Gân Tăm Cotton: 92% Cotton, 8% Spandex
- Đặc tính: Co giãn cực đại, ôm sát nhưng không bí bách, mềm mịn và thông thoáng tuyệt đối.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần âu ống suông cạp cao và thắt lưng da mảnh sang trọng.
- Phong cách trẻ trung / Dạo phố: Kết hợp chân váy denim ngắn hoặc quần jogger thể thao năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở nhiệt độ bình thường với đồ có màu tương tự.
- Không dùng hóa chất tẩy.
- Ủi mặt trái ở nhiệt độ thích hợp.', 'Vải Thun Gân Tăm Cotton: 92% Cotton, 8% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'IN_HINH', 'upper_body', 'short_sleeved_shirt', '[[{"name": "đen", "hex": "#331E1F", "share": 1.0}], [{"name": "xanh navy", "hex": "#24283B", "share": 0.462}, {"name": "đen", "hex": "#101323", "share": 0.438}, {"name": "kem", "hex": "#DCDBD7", "share": 0.099}], [{"name": "trắng", "hex": "#EEEBE2", "share": 0.527}, {"name": "kem", "hex": "#DED9CC", "share": 0.385}, {"name": "xám", "hex": "#657587", "share": 0.088}], [{"name": "trắng", "hex": "#FAE6DC", "share": 0.347}, {"name": "kem", "hex": "#EFD2C5", "share": 0.327}, {"name": "be", "hex": "#E1BFB2", "share": 0.179}, {"name": "xám", "hex": "#626F7F", "share": 0.147}]]', 'catalog-processing/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000028', 'DM000024', 'ÁO THUN MINI BABY TEE', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Thun Baby Tee Nữ
- Phom dáng (Fit): Form Slimfit / Mini Cropped (Dáng lửng ôm nhẹ)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo thun mini mang đậm phong cách Y2K trẻ trung, năng động với chiều dài lửng vừa chạm cạp quần và phom dáng ôm nhẹ nhàng. Thiết kế tối giản nhưng cực kỳ thời thượng, là item được các bạn trẻ săn đón cho những bản phối đường phố đầy phong cách.

- Thiết kế cổ & tay: Cổ tròn dệt bo chắc chắn không bai dão; tay ngắn cộc năng động.
- Chi tiết phụ liệu & điểm nhấn: Đường viền may 2 kim bền bỉ; gấu áo cắt may phẳng phiu ôm sát hông.
- Điểm nổi bật: Thiết kế baby tee tôn eo nhỏ nhắn, chất liệu cotton mềm mát, dễ phối đồ mọi hoàn cảnh.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Bông Tự Nhiên (Compact Cotton)
- Đặc tính: Sợi bông chải kỹ mềm mịn, thấm hút mồ hôi nhanh chóng, không xù lông và cực kỳ nhẹ mát.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Khoác ngoài áo cardigan mỏng phối cùng quần tây ống rộng cạp cao.
- Phong cách trẻ trung / Dạo phố: Mix cùng quần jeans ống rộng phong cách đường phố hoặc chân váy xếp ly ngắn.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh, lộn mặt trái khi giặt.
- Tránh sấy khô ở nhiệt độ cao để áo không bị rút sợi.
- Phơi nơi râm mát.', '100% Bông Tự Nhiên (Compact Cotton)', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_CROPTOP', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "be", "hex": "#C6C6C8", "share": 0.809}, {"name": "xanh mint", "hex": "#AFAEB2", "share": 0.191}], [{"name": "đỏ đô", "hex": "#6C2A34", "share": 1.0}], [{"name": "xanh dương", "hex": "#3C63B2", "share": 1.0}], [{"name": "xanh navy", "hex": "#293145", "share": 1.0}], [{"name": "đen", "hex": "#222222", "share": 1.0}], [{"name": "trắng", "hex": "#EFEEEE", "share": 1.0}], [{"name": "kem", "hex": "#EBE8BB", "share": 1.0}], [{"name": "hồng", "hex": "#F78B9A", "share": 1.0}], [{"name": "kem", "hex": "#F9D7D0", "share": 1.0}], [{"name": "be", "hex": "#CE9F6A", "share": 0.627}, {"name": "xanh olive", "hex": "#C29462", "share": 0.373}], [{"name": "nâu", "hex": "#4E3433", "share": 1.0}]]', 'catalog-processing/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000029', 'DM000024', 'ÁO THUN COTTON DÁNG SUÔNG', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Thun Basic Nữ
- Phom dáng (Fit): Form Regular / Dáng suông thoải mái
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 2 chiều nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc áo thun basic kinh điển với phom dáng suông rộng rãi, mang lại cảm giác thoải mái tuyệt đối cho mọi hoạt động trong ngày. Thiết kế tối giản với đường cắt may chuẩn xác tạo nên vẻ ngoài thanh lịch, phóng khoáng, dễ dàng kết hợp cùng mọi món đồ trong tủ quần áo.

- Thiết kế cổ & tay: Cổ tròn bo thun dày dặn; tay ngắn suông rộng thoải mái cho bắp tay.
- Chi tiết phụ liệu & điểm nhấn: Đường may vai thả nhẹ trẻ trung; gấu áo xẻ tà nhẹ tạo độ rủ tự nhiên.
- Điểm nổi bật: Thiết kế basic bất hủ, phom dáng suông giấu dáng tốt, chất cotton mát lịm ngày hè.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Cotton Chải Kỹ Tự Nhiên
- Đặc tính: Mềm mại, thoáng khí vượt trội, thấm hút mồ hôi tối đa và giữ màu sắc tươi mới sau nhiều lần giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin vạt trước với quần âu ống rộng và giày cao gót cho vẻ ngoài năng động chốn văn phòng.
- Phong cách trẻ trung / Dạo phố: Thả suông cùng quần short lửng, quần jeans ống rộng và giày thể thao năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở nhiệt độ bình thường với đồ có màu tương tự.
- Không dùng chất tẩy Clo.
- Lột mặt trái khi phơi để giữ màu áo luôn mới.', '100% Cotton Chải Kỹ Tự Nhiên', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "đen", "hex": "#232323", "share": 1.0}], [{"name": "be", "hex": "#F1CBC0", "share": 1.0}], [{"name": "kem", "hex": "#DED4C5", "share": 0.721}, {"name": "be", "hex": "#D6C8B8", "share": 0.279}], [{"name": "kem", "hex": "#F6ECA0", "share": 1.0}], [{"name": "xanh mint", "hex": "#A0B2A6", "share": 1.0}], [{"name": "xanh navy", "hex": "#2C4640", "share": 0.616}, {"name": "đen", "hex": "#223A35", "share": 0.384}], [{"name": "xám", "hex": "#567095", "share": 0.665}, {"name": "xanh dương", "hex": "#4B6489", "share": 0.335}], [{"name": "xám", "hex": "#777776", "share": 0.818}, {"name": "nâu", "hex": "#5F5F5F", "share": 0.182}], [{"name": "nâu", "hex": "#4C372E", "share": 0.748}, {"name": "đen", "hex": "#432F24", "share": 0.252}]]', 'catalog-processing/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000030', 'DM000029', 'ÁO DÀI NGỌC TÂM SUÔNG 2 TÀ TAY LỠ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Dài Cách Tân Nữ
- Phom dáng (Fit): Form Loose / Dáng suông 2 tà bay bổng
- Độ xuyên thấu: Không xuyên thấu (có lót ngực/thân kín đáo)
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo dài cách tân ''Ngọc Tâm'' là tuyệt tác kết hợp giữa vẻ đẹp truyền thống kiêu kỳ và phong cách thời trang đương đại. Thiết kế phom suông 2 tà mềm mại mang lại cảm giác thoải mái tối đa cho người mặc, khéo léo che khuyết điểm vòng eo mà vẫn toát lên vẻ thướt tha, đoan trang trong từng bước chuyển động.

- Thiết kế cổ & tay: Cổ tròn truyền thống đính cúc ngọc trai tinh xảo; tay lỡ dài chạm khuỷu tay thanh thoát trẻ trung.
- Chi tiết phụ liệu & điểm nhấn: Cúc ngọc trai đính kết thủ công tỉ mỉ ở cổ và vai áo; tà áo may cuộn biên chuẩn mực thời trang cao cấp; khóa kéo giọt lệ sau lưng tiện lợi.
- Điểm nổi bật: Dáng suông 2 tà giấu dáng cực đỉnh, tay lỡ gọn gàng hiện đại, chất lụa ngọc trai rủ tà mềm mại sang trọng.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Lụa Gấm Tơ Tằm Thượng Hạng: 85% Lụa Tự Nhiên, 15% Polyester
- Đặc tính: Mặt vải óng ánh tự nhiên dưới ánh sáng, độ rủ bay bổng, thoáng khí mát mẻ và nâng niu làn da phụ nữ.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần lụa ống rộng màu trắng ngà hoặc cùng tông, giày cao gót nhọn và túi cầm tay thanh lịch cho sự kiện trang trọng.
- Phong cách trẻ trung / Dạo phố: Diện cùng quần lụa cách tân dạo phố chụp ảnh Tết, đi lễ chùa đầu năm hoặc dự tiệc cưới hỏi ấm cúng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Ưu tiên giặt tay nước lạnh với dầu gội hoặc nước giặt lụa chuyên dụng.
- Tuyệt đối không vắt xoắn tà áo; phơi phẳng trong bóng râm thoáng mát.
- Ủi mặt trái bằng bàn là hơi nước ở nhiệt độ dành cho vải lụa.', 'Lụa Gấm Tơ Tằm Thượng Hạng: 85% Lụa Tự Nhiên, 15% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'DAI_CHAM_GOT', 'VAI_TRON', 'dress', 'long_sleeved_dress', '[[{"name": "kem", "hex": "#ECD7C4", "share": 0.522}, {"name": "be", "hex": "#DDBFA4", "share": 0.478}], [{"name": "be", "hex": "#ECC8C5", "share": 0.406}, {"name": "trắng", "hex": "#FAE1E0", "share": 0.327}, {"name": "kem", "hex": "#F5D6D2", "share": 0.266}], [{"name": "đỏ", "hex": "#BA2C46", "share": 0.663}, {"name": "đỏ đô", "hex": "#98132B", "share": 0.337}]]', 'catalog-processing/products/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000031', 'DM000029', 'ÁO DÀI HOA VŨ SUÔNG 2 TÀ PHỐI TƠ ĐÍNH HOA NƠ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Dài Cách Tân Cao Cấp
- Phom dáng (Fit): Form Loose / Dáng suông thanh thoát
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế ''Hoa Vũ'' tựa như khúc vũ điệu hoa xuân đầy mê hoặc với phần ngực và tay áo phối chất liệu tơ mỏng nhẹ bay bổng. Chi tiết đính kết hoa 3D thủ công cùng nơ điệu đà biến tà áo dài thành tác phẩm nghệ thuật, mang đến vẻ đẹp thuần khiết, ngọt ngào cho nàng trong những dịp trọng đại.

- Thiết kế cổ & tay: Cổ tròn đính viền ngọc trai; tay áo may phối tơ bồng lãng mạn.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết hoa 3D và nơ lụa đính kết thủ công trước ngực; 2 tà áo suông nhẹ nhàng xẻ tà duyên dáng.
- Điểm nổi bật: Điểm nhấn hoa 3D đính thủ công độc quyền YoFaSo, phối tơ tạo hiệu ứng bồng bềnh thanh tao.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Lụa Tơ Tằm phối Tơ Organza Cao Cấp: 80% Silk, 20% Polyester
- Đặc tính: Mềm mịn óng ả, không nhăn nhàu, vải tơ bồng bềnh tạo hiệu ứng thị giác sang trọng tuyệt đối.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần lụa ống suông và hoa tai ngọc trai dự các sự kiện văn hóa, lễ kỷ niệm công ty.
- Phong cách trẻ trung / Dạo phố: Kết hợp với mấn đội đầu tơ cùng màu và giày búp bê gót nhọn trong các buổi chụp hình nghệ thuật.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay thật nhẹ nhàng, không vò trực tiếp lên vị trí đính hoa thủ công.
- Không vắt, treo ráo nước tự nhiên trên móc đệm.
- Là ủi bằng bàn là hơi nước đứng cách bề mặt hoa 3D.', 'Vải Lụa Tơ Tằm phối Tơ Organza Cao Cấp: 80% Silk, 20% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'DAI_CHAM_GOT', 'HOA_TIET_LON', 'dress', 'long_sleeved_dress', '[[{"name": "be", "hex": "#C3CA87", "share": 0.85}, {"name": "kem", "hex": "#D8DFA3", "share": 0.15}], [{"name": "be", "hex": "#EBC9C9", "share": 0.403}, {"name": "kem", "hex": "#F1D4D5", "share": 0.371}, {"name": "trắng", "hex": "#F7DFDF", "share": 0.226}]]', 'catalog-processing/products/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000032', 'DM000029', 'ÁO DÀI LỤC KHUÊ ÔM TAY A CHẤT LỤA', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Dài Nữ Cách Tân
- Phom dáng (Fit): Form Slimfit (Dáng ôm tôn đường cong)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ tạo sự thoải mái

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo dài ''Lục Khuê'' mang tinh thần đài các và kiêu sa với phom dáng ôm sát tôn vinh trọn vẹn những đường cong quyến rũ của người phụ nữ Việt Nam. Thiết kế tay áo xòe nhẹ chữ A tạo nét thanh mảnh cho bờ vai và chuyển động uyển chuyển, quý phái trong từng cử chỉ.

- Thiết kế cổ & tay: Cổ đứng 2cm truyền thống thanh lịch; thiết kế tay loe chữ A xòe nhẹ điệu đà.
- Chi tiết phụ liệu & điểm nhấn: Đường may chiết eo và ben ngực chuẩn xác ôm trọn vóc dáng; khóa kéo may giọt lệ tinh tế sau lưng.
- Điểm nổi bật: Tôn vinh trọn vẹn ba vòng quyến rũ, thiết kế tay A xòe điệu đà che khuyết điểm bắp tay trên khéo léo.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Lụa Ngọc Trai Thượng Hạng: 90% Lụa, 10% Spandex
- Đặc tính: Bề mặt lụa ánh ngọc trai sang trọng, co giãn nhẹ nhàng giúp cử động dễ chịu không bị gò bó.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Kết hợp cùng quần lụa trắng hoặc xanh ngọc, kiềng bạc hoặc vòng cổ ngọc trai cho các dịp đại lễ.
- Phong cách trẻ trung / Dạo phố: Diện cùng giày cao gót quai mảnh thanh lịch và clutch cầm tay đính đá dự tiệc cưới.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt khô chuyên nghiệp hoặc giặt tay nước mát với xà phòng trung tính.
- Tránh tiếp xúc với nước hoa hoặc mỹ phẩm trực tiếp lên bề mặt lụa.
- Ủi mặt trái ở nhiệt độ thấp nhất.', 'Vải Lụa Ngọc Trai Thượng Hạng: 90% Lụa, 10% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'DAI_CHAM_GOT', 'VAI_TRON', 'dress', 'long_sleeved_dress', '[[{"name": "kem", "hex": "#E6E2BC", "share": 0.678}, {"name": "be", "hex": "#CFC99E", "share": 0.322}], [{"name": "trắng", "hex": "#EBE9E6", "share": 0.763}, {"name": "kem", "hex": "#DBD7D1", "share": 0.237}]]', 'catalog-processing/products/w-ao-dai-Luc-Khue-om-tay-A-chat-lua/w-ao-dai-Luc-Khue-om-tay-A-chat-lua--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000033', 'DM000029', 'ÁO DÀI NỮ CÁCH TÂN HOẠ TIẾT IN TAY LỞ CỔ ĐÍNH NGỌC BAN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Dài Cách Tân In Hoa
- Phom dáng (Fit): Form Regular / Dáng suông ôm nhẹ
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo dài cách tân trẻ trung mang họa tiết hoa ban rực rỡ tượng trưng cho vẻ đẹp tinh khôi và may mắn. Cổ áo được đính kết hàng ngọc trai sang trọng kết hợp tà lửng năng động, đem lại hơi thở tươi mới tràn đầy sức sống cho tà áo truyền thống.

- Thiết kế cổ & tay: Cổ trụ 2.5cm viền ngọc trai tinh xảo; tay lỡ dài chạm khuỷu tiện dụng trong sinh hoạt.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết hoa ban in công nghệ 3D kỹ thuật số sắc nét không phai màu; tà áo ngắn trên mắt cá chân hiện đại.
- Điểm nổi bật: Họa tiết in độc quyền sống động, tà lửng trẻ trung dễ di chuyển, cổ đính ngọc trai quý phái.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Lụa Mango Cao Cấp: 92% Polyester, 8% Spandex
- Đặc tính: Chất lụa dệt chéo dày dặn vừa phải, không lộ nội y, chống nhăn tối ưu, mềm mại rủ tà đẹp mắt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Diện trong các dịp lễ hội trường lớp, ngày hội văn hóa cơ quan đầy tự hào.
- Phong cách trẻ trung / Dạo phố: Phối cùng quần lụa lửng hoặc chân váy xòe bồng bên trong cho bộ ảnh kỷ niệm thanh xuân.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở chế độ giặt lụa nhẹ nhàng với túi giặt.
- Không ngâm chung với quần áo màu sắc đậm khác.
- Ủi hơi nước mặt trái áo.', 'Vải Lụa Mango Cao Cấp: 92% Polyester, 8% Spandex', 'SUONG_VUA', 'KHONG_AP_DUNG', 'DAI_CHAM_GOT', 'HOA_TIET_LON', 'dress', 'long_sleeved_dress', '[[{"name": "be", "hex": "#D9B3C5", "share": 0.739}, {"name": "kem", "hex": "#EDD0DF", "share": 0.178}, {"name": "hồng", "hex": "#BD8FA5", "share": 0.083}], [{"name": "xanh cyan", "hex": "#869FC9", "share": 0.628}, {"name": "xanh mint", "hex": "#A5BFE7", "share": 0.372}], [{"name": "be", "hex": "#C4C7C9", "share": 0.434}, {"name": "kem", "hex": "#D5D8D9", "share": 0.22}, {"name": "xanh mint", "hex": "#B2B5B5", "share": 0.2}, {"name": "trắng", "hex": "#E6E9EA", "share": 0.145}], [{"name": "đỏ đô", "hex": "#9C112B", "share": 0.586}, {"name": "đỏ", "hex": "#C52846", "share": 0.414}]]', 'catalog-processing/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000034', 'DM000029', 'ÁO DÀI MỊ SẮC CỔ TÀU ĐÍNH NƠ, TAY XẺ NƠ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Áo Dài Thiết Kế Độc Quyền
- Phom dáng (Fit): Form Fitted (Dáng ôm thanh mảnh)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo dài thiết kế ''Mị Sắc'' tạo dấu ấn khác biệt với phần cổ tàu cách điệu đính nơ ngọt ngào và chi tiết tay xẻ gắn nơ độc đáo. Sự kết hợp giữa nét cổ điển Á Đông và phong cách tiểu thư đương đại giúp nàng tỏa sáng kiêu kỳ trong mọi góc nhìn.

- Thiết kế cổ & tay: Cổ tàu khoét giọt lệ đính nơ xinh xắn; tay áo xẻ dọc cánh tay điểm xuyết nơ nhỏ đính đá.
- Chi tiết phụ liệu & điểm nhấn: Chi tiết tay xẻ nơ tạo khoảng hở lấp ló quyến rũ; đường tà may viền tỉ mỉ chuẩn từng đường kim mũi chỉ.
- Điểm nổi bật: Thiết kế tay xẻ nơ độc đáo dẫn đầu xu hướng thời trang áo dài thiết kế, tôn vinh nét duyên dáng cuốn hút.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tơ Gấm Lụa Dệt Hoa Chìm: 85% Silk, 15% Polyester
- Đặc tính: Bề mặt vải dệt hoa văn chìm tinh xảo, chất vải đứng tà nhưng mềm mại, chống nhăn nhàu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần lụa cạp cao đồng tông màu và giày cao gót satin dự tiệc công ty sang trọng.
- Phong cách trẻ trung / Dạo phố: Kết hợp hoa tai ngọc trai và túi cói đan tay cho outfit dạo phố ngày xuân.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay nhẹ nhàng trong nước mát.
- Lộn mặt trái khi giặt và phơi để giữ chi tiết nơ không bị tuột xơ.
- Là ủi ở nhiệt độ trung bình.', 'Vải Tơ Gấm Lụa Dệt Hoa Chìm: 85% Silk, 15% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'DAI_CHAM_GOT', 'VAI_TRON', 'dress', 'long_sleeved_dress', '[[{"name": "kem", "hex": "#F5DAD9", "share": 0.533}, {"name": "trắng", "hex": "#FBE6E4", "share": 0.301}, {"name": "be", "hex": "#EDCCC8", "share": 0.166}], [{"name": "be", "hex": "#C0C9C6", "share": 0.742}, {"name": "kem", "hex": "#D7DDDC", "share": 0.148}, {"name": "xanh mint", "hex": "#A3ADA8", "share": 0.11}], [{"name": "đỏ", "hex": "#B92B47", "share": 0.575}, {"name": "đỏ đô", "hex": "#90132C", "share": 0.425}]]', 'catalog-processing/products/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000035', 'DM000030', 'VÁY DENIM NỮ XẾP LY A-LINE', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Chân Váy Denim / Chữ A
- Phom dáng (Fit): Form A-Line (Phom váy mở dần từ hông xuống)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chân váy denim xếp ly mang phong cách hiện đại và cá tính, kết hợp hoàn hảo giữa chất liệu denim trẻ trung và đường xếp ly cổ điển. Thiết kế đứng form giúp tôn vòng eo thon và tạo độ xòe tự nhiên, mang lại diện mạo năng động đầy tự tin cho mọi cô gái.

- Thiết kế cổ & tay: Thiết kế cạp cao ôm trọn vòng eo; chiều dài ngang đùi trẻ trung.
- Chi tiết phụ liệu & điểm nhấn: Đường xếp ly bản to dập nhiệt sắc nét; cạp quần may đai luồn thắt lưng; khóa kéo đồng bền chắc.
- Điểm nổi bật: Chất denim đứng phom chuẩn mực, xếp ly không bị bung sau khi giặt, hack dáng và tôn chân dài miên man.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Denim Cotton Cao Cấp: 100% Cotton
- Đặc tính: Dày dặn, thoáng khí, bề mặt wash màu tự nhiên bền đẹp, không bai dão hay xù lông.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi trắng đóng thùng và blazer oversize cho phong cách smart casual cá tính.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun baby tee hoặc áo croptop và giày sneaker cho set đồ dạo phố năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt bằng nước lạnh, giặt riêng sản phẩm trong những lần giặt đầu để tránh lem màu denim.
- Lộn mặt trái khi giặt và phơi trong bóng râm.
- Ủi mặt trái ở nhiệt độ thích hợp cho cotton.', 'Vải Denim Cotton Cao Cấp: 100% Cotton', 'SUONG_VUA', 'CAP_CAO', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'skirt', '[[{"name": "xanh navy", "hex": "#2B374F", "share": 0.578}, {"name": "đen", "hex": "#131C2C", "share": 0.422}]]', 'catalog-processing/products/w-Vay-denim-nu-xep-ly-Aline/w-Vay-denim-nu-xep-ly-Aline--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000036', 'DM000030', 'CHÂN VÁY XẾP LY VẢI NYLON', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Chân Váy Xếp Ly Thể Thao
- Phom dáng (Fit): Form A-Line (Xòe nhẹ thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn cạp thun linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu chân váy xếp ly thể thao từ chất liệu nylon cao cấp với đặc tính siêu nhẹ, chống thấm nước nhẹ và hạn chế bám bẩn. Thiết kế xếp ly tỉ mỉ cùng chuyển động bồng bềnh mang lại nét đẹp khỏe khoắn, tươi mới cho phong cách athleisure năng động.

- Thiết kế cổ & tay: Cạp thun co giãn êm ái vừa vặn mọi vòng eo; chiều dài trên gối trẻ trung.
- Chi tiết phụ liệu & điểm nhấn: Tích hợp lớp quần bảo hộ thun co giãn an toàn bên trong; nếp xếp ly công nghệ ép nhiệt bền bỉ.
- Điểm nổi bật: Chất vải nylon mỏng nhẹ trượt nước, có quần bảo hộ bên trong giúp nàng tự tin vận động tối đa.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nylon Dệt Thể Thao: 90% Nylon, 10% Spandex
- Đặc tính: Siêu nhẹ, khô cực nhanh, cản gió nhẹ và chống bám dính bụi bẩn hiệu quả.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo polo kiểu và giày bệt cho những ngày làm việc tự do.
- Phong cách trẻ trung / Dạo phố: Kết hợp áo croptop thể thao, áo nỉ hoodie và sneaker cho những buổi chơi thể thao, tennis hay dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt nhanh.
- Không sử dụng máy sấy nhiệt cao để bảo vệ nếp dập ly nylon.
- Phơi nơi thoáng gió tự nhiên.', 'Vải Nylon Dệt Thể Thao: 90% Nylon, 10% Spandex', 'SUONG_VUA', 'CAP_CAO', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'skirt', '[[{"name": "xanh navy", "hex": "#363D5D", "share": 0.647}, {"name": "xanh dương", "hex": "#434D70", "share": 0.242}, {"name": "đen", "hex": "#0D0E17", "share": 0.111}], [{"name": "nâu", "hex": "#484849", "share": 0.658}, {"name": "đen", "hex": "#181818", "share": 0.191}, {"name": "xanh navy", "hex": "#383839", "share": 0.151}], [{"name": "trắng", "hex": "#EFEFEF", "share": 1.0}], [{"name": "xám", "hex": "#90927B", "share": 1.0}]]', 'catalog-processing/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000037', 'DM000030', 'CHÂN VÁY NGẮN NỮ XẾP LY A-LINE', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Chân Váy Ngắn Xếp Ly
- Phom dáng (Fit): Form A-Line (Dáng chữ A xòe nhẹ)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế chân váy ngắn xếp ly chữ A là món đồ thời trang biểu tượng của nét thanh xuân tươi trẻ. Từng đường xếp ly được xếp đều tăm tắp tạo độ bay bổng trong mỗi bước đi, mang lại vẻ ngoài ngọt ngào chuẩn phong cách nữ sinh thanh lịch.

- Thiết kế cổ & tay: Cạp cao ôm vừa vặn eo; chiều dài váy trên gối tôn dáng chân thon thả.
- Chi tiết phụ liệu & điểm nhấn: Khóa kéo hông giọt lệ kín đáo; may lót quần bảo hộ co giãn an toàn bên trong.
- Điểm nổi bật: Nếp ly giữ form chuẩn, tôn dáng chân dài, ứng dụng cực kỳ đa dạng trong phối đồ quanh năm.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Tuyết Mưa: 78% Polyester, 18% Rayon, 4% Spandex
- Đặc tính: Vải dày dặn vừa phải, đứng dáng, chống nhăn hiệu quả và mặt vải mịn màng không xù.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi tay bồng và giày Mary Jane cho diện mạo quý cô công sở trẻ trung.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo len cardigan cài cúc hoặc áo hoodie rộng cho những ngày dạo phố se lạnh.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Nên dùng túi giặt để giữ nếp xếp ly luôn sắc nét.
- Phơi kẹp cạp váy nơi râm mát.
- Ủi nhẹ nhàng theo chiều dọc nếp ly.', 'Vải Tuytxi Tuyết Mưa: 78% Polyester, 18% Rayon, 4% Spandex', 'SUONG_VUA', 'CAP_CAO', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'skirt', '[[{"name": "be", "hex": "#B7B4BF", "share": 0.619}, {"name": "xám", "hex": "#98949D", "share": 0.381}]]', 'catalog-processing/products/w-chan-vay-ngan-nu-xep-ly-A-line/w-chan-vay-ngan-nu-xep-ly-A-line--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000038', 'DM000030', 'CHÂN VÁY XẾP LY ĐÈ DÂY CẠP', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Chân Váy Xếp Ly Thời Trang
- Phom dáng (Fit): Form A-Line (Dáng chữ A tôn eo)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu chân váy độc đáo tạo điểm nhấn ấn tượng với chi tiết đai dây cạp chờm vắt chéo đè lên phần cạp váy, mang phong cách Y2K và preppy thời thượng. Thiết kế giúp vòng hai trông thon nhỏ hơn rõ rệt và tạo phong cách thời trang khác biệt, cuốn hút cho người mặc.

- Thiết kế cổ & tay: Cạp cao bản to định hình eo; thiết kế đai vắt chéo đè dây thời trang.
- Chi tiết phụ liệu & điểm nhấn: Đai cạp có khóa gài kim loại điều chỉnh độ ôm; may kèm lớp quần bảo hộ tiện lợi bên trong.
- Điểm nổi bật: Chi tiết đè dây cạp thon eo độc đáo, xếp ly sắc nét, chất vải đứng phom cao cấp.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Kaki Tuytxi Cao Cấp: 75% Polyester, 22% Cotton, 3% Spandex
- Đặc tính: Độ đanh chắc hoàn hảo, giữ nếp ly chuẩn form, không nhăn nhàu khi ngồi nhiều.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi ôm gọn sơ vin và giày loafer công sở sành điệu.
- Phong cách trẻ trung / Dạo phố: Kết hợp áo sơ mi croptop hoặc áo thun ôm body cùng bốt cổ ngắn cá tính dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở chế độ nhẹ với túi giặt.
- Tránh vắt xoắn làm nhăn cạp váy.
- Ủi nếp ly từ trên cạp xuống gấu ở nhiệt độ vừa.', 'Vải Kaki Tuytxi Cao Cấp: 75% Polyester, 22% Cotton, 3% Spandex', 'SUONG_VUA', 'CAP_CAO', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'skirt', '[[{"name": "xám", "hex": "#5180B9", "share": 0.577}, {"name": "xanh dương", "hex": "#4571AE", "share": 0.423}], [{"name": "xanh navy", "hex": "#202840", "share": 1.0}], [{"name": "xám", "hex": "#83878A", "share": 0.749}, {"name": "xanh mint", "hex": "#A5A9AD", "share": 0.164}, {"name": "nâu", "hex": "#585C5F", "share": 0.087}], [{"name": "be", "hex": "#D8BEBA", "share": 1.0}]]', 'catalog-processing/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000039', 'DM000030', 'CHÂN VÁY NỮ LƯNG THUN HAI LỚP A-LINE', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Chân Váy Nữ Dáng Xòe
- Phom dáng (Fit): Form A-Line (Dáng xòe chữ A bay bổng)
- Độ xuyên thấu: Không xuyên thấu (cấu trúc 2 lớp kín đáo)
- Độ co giãn: Cạp thun co giãn thoải mái

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc chân váy lưng thun 2 lớp mang lại sự tiện lợi, thoải mái tuyệt đối trong mọi sinh hoạt hằng ngày. Thiết kế 2 lớp vải tinh tế tạo độ phồng nhẹ tự nhiên, mang đến diện mạo nữ tính, dịu dàng và thanh thoát cho phái đẹp.

- Thiết kế cổ & tay: Cạp thun co giãn mềm mại không hằn bụng; chiều dài midi qua gối thanh lịch.
- Chi tiết phụ liệu & điểm nhấn: Cấu trúc may 2 lớp: lớp ngoài bay bổng, lớp trong lót lụa mềm mượt; đường may viền tỉ mỉ.
- Điểm nổi bật: Cạp thun co giãn không kén dáng người, độ xòe che khuyết điểm đùi và bắp chân hoàn hảo.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Voan Cát phối Lót Lụa: 85% Polyester, 15% Rayon
- Đặc tính: Mềm rủ, bay bổng nhẹ nhàng, thoáng khí mát mẻ, không gây bết dính mồ hôi.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi cổ đức hoặc áo kiểu blouse sơ vin gọn gàng.
- Phong cách trẻ trung / Dạo phố: Kết hợp áo thun basic và giày slip-on hoặc sandal quai mảnh đi chơi, dạo phố, du lịch.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nước mát, không ngâm lâu trong bột giặt có tính tẩy mạnh.
- Phơi nơi râm mát thoáng gió.
- Là ở nhiệt độ thấp mặt vải lót.', 'Vải Voan Cát phối Lót Lụa: 85% Polyester, 15% Rayon', 'SUONG_VUA', 'CAP_CAO', 'MIDI_QUA_GOI', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "nâu", "hex": "#554C4B", "share": 0.478}, {"name": "đen", "hex": "#2B2424", "share": 0.27}, {"name": "xám", "hex": "#736968", "share": 0.253}], [{"name": "đen", "hex": "#151516", "share": 0.663}, {"name": "đen", "hex": "#2F2E31", "share": 0.235}, {"name": "xanh navy", "hex": "#3B393F", "share": 0.102}], [{"name": "trắng", "hex": "#EFEEE9", "share": 1.0}]]', 'catalog-processing/products/w-chan-vay-nu-lung-thun-hai-lop-A-line/w-chan-vay-nu-lung-thun-hai-lop-A-line--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000040', 'DM000030', 'CHÂN VÁY HỌA TIẾT XẾP LY 2 TẦNG', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Chân Váy Xòe Tầng / Xếp Ly
- Phom dáng (Fit): Form A-Line Flared (Dáng xòe bồng 2 tầng)
- Độ xuyên thấu: Không xuyên thấu (có lớp lót trong an toàn)
- Độ co giãn: Cạp chun co giãn thoải mái

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu chân váy tầng xếp ly họa tiết mang vẻ đẹp thơ mộng tựa như những cánh hoa bung nở. Thiết kế 2 tầng xếp ly bồng bềnh chuyển động theo từng nhịp bước, mang lại vẻ ngoài ngọt ngào, bay bổng cho những buổi hẹn hò lãng mạn hay chuyến du lịch rực rỡ nắng vàng.

- Thiết kế cổ & tay: Cạp chun co giãn co giãn êm ái; chiều dài qua gối nữ tính thướt tha.
- Chi tiết phụ liệu & điểm nhấn: 2 tầng xếp ly so le tạo độ phồng tự nhiên; họa tiết hoa nhí độc quyền YoFaSo Shop in sắc nét.
- Điểm nổi bật: Thiết kế 2 tầng hack dáng bồng bềnh, họa tiết trẻ trung hack tuổi, cạp chun êm ái cả ngày.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Voan Tơ Hoa Nhí phối Lót Mềm: 100% Polyester
- Đặc tính: Vải siêu nhẹ, bay tà bồng bềnh, bề mặt mát mịn không nhăn và giữ màu sắc luôn tươi sáng.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi trắng đơn sắc và áo khoác cardigan nhẹ nhàng.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo hai dây ôm, mũ cói và sandal dây cho outfit du lịch biển hoàn hảo.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay nhẹ nhàng trong nước lạnh.
- Tránh phơi dưới ánh nắng gắt trực tiếp.
- Ủi hơi nước ở nhiệt độ thấp.', 'Vải Voan Tơ Hoa Nhí phối Lót Mềm: 100% Polyester', 'SUONG_VUA', 'CAP_CAO', 'MIDI_QUA_GOI', 'HOA_TIET_NHO', 'lower_body', 'skirt', '[[{"name": "trắng", "hex": "#F1F1F1", "share": 1.0}], [{"name": "be", "hex": "#CEC4BB", "share": 1.0}], [{"name": "xám", "hex": "#706E7D", "share": 0.81}, {"name": "nâu", "hex": "#555462", "share": 0.19}], [{"name": "kem", "hex": "#E0D9D6", "share": 0.568}, {"name": "be", "hex": "#D2C8C5", "share": 0.432}]]', 'catalog-processing/products/w-chan-vay-hoa-tiet-xep-ly-hai-tang/w-chan-vay-hoa-tiet-xep-ly-hai-tang--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000041', 'DM000031', 'ĐẦM XUÂN HÈ DÁNG A NƠ CỔ 2 TÚI ỐP', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Đầm Liền / Váy Công Sở
- Phom dáng (Fit): Form A-Line (Dáng chữ A xòe nhẹ)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế đầm liền Xuân Hè mang phong cách thanh lịch Pháp với phom chữ A duyên dáng và chi tiết nơ cổ thắt điệu đà. Sự kết hợp giữa nét dịu dàng của nơ cổ và nét trẻ trung hiện đại từ hai chiếc túi ốp phía trước tạo nên tổng thể trang phục vừa chỉn chu chốn công sở vừa cuốn hút trong những buổi tiệc nhẹ.

- Thiết kế cổ & tay: Cổ thắt nơ mềm mại nữ tính; cộc tay viền nẹp tinh tế che bờ vai.
- Chi tiết phụ liệu & điểm nhấn: 2 túi ốp trang trí trước ngực/hông đính cúc kim loại sang trọng; đường may giấu chỉ cao cấp.
- Điểm nổi bật: Phom chữ A che vòng 2 và hông khéo léo, chi tiết nơ cổ tôn nét thanh tú của gương mặt.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Đũi Lụa Cao Cấp: 70% Tencel, 25% Rayon, 5% Spandex
- Đặc tính: Mặt vải có vân dệt tự nhiên sang trọng, mềm mát, thấm hút mồ hôi tốt và ít nhăn gãy.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Diện cùng giày cao gót màu nude và túi xách da công sở trang nhã.
- Phong cách trẻ trung / Dạo phố: Kết hợp với giày búp bê gắn nơ và kính râm sành điệu dạo phố cuối tuần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay hoặc giặt máy chu trình nhẹ nước mát.
- Lộn mặt trái khi phơi trong bóng râm.
- Là ủi ở nhiệt độ trung bình.', 'Vải Đũi Lụa Cao Cấp: 70% Tencel, 25% Rayon, 5% Spandex', 'SUONG_VUA', 'KHONG_AP_DUNG', 'MIDI_QUA_GOI', 'VAI_TRON', 'dress', 'short_sleeved_dress', '[[{"name": "be", "hex": "#DAB4AF", "share": 1.0}], [{"name": "kem", "hex": "#E3E0D0", "share": 0.614}, {"name": "trắng", "hex": "#F0EDDF", "share": 0.386}]]', 'catalog-processing/products/w-dam-Xuan-He-dang-A-no-co-hai-tui-op/w-dam-Xuan-He-dang-A-no-co-hai-tui-op--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000042', 'DM000031', 'ĐẦM THUN SLIMME NỮ RAGLAN XẺ TÀ TRƯỚC NHÚN EO', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Đầm Thun Ôm Body
- Phom dáng (Fit): Form Slimfit (Dáng ôm body quyến rũ)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều vượt trội

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu đầm thun Slimme là biểu tượng của vẻ đẹp quyến rũ và năng động đương đại. Chi tiết nhún eo xếp nếp khéo léo giúp giấu nhẹm mọi khuyết điểm vòng hai, kết hợp cùng đường xẻ tà trước tinh tế khoe đôi chân thon dài miên man, giúp nàng thu hút trọn vẹn mọi ánh nhìn.

- Thiết kế cổ & tay: Cổ tròn ôm sát thanh thoát; tay ngắn may raglan thể thao tôn bờ vai thon.
- Chi tiết phụ liệu & điểm nhấn: Đường nhún eo xếp nếp tạo hiệu ứng thị giác thon gọn; xẻ tà trước cao vừa phải tôn chân quyến rũ.
- Điểm nổi bật: Co giãn 4 chiều ôm trọn đường cong cơ thể mà không lộ ngấn, chi tiết nhún eo hack dáng đỉnh cao.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Thun Tăm Gân Cao Cấp: 92% Cotton, 8% Spandex
- Đặc tính: Độ dày dặn hoàn hảo không lộ nội y, mềm mịn, co giãn đàn hồi cao và thấm mồ hôi tối ưu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Khoác thêm áo blazer oversize bên ngoài cùng giày gót nhọn sang chảnh.
- Phong cách trẻ trung / Dạo phố: Diện cùng giày sneaker trắng và túi đeo chéo cá tính cho phong cách street style sành điệu.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình thông thường.
- Không vắt xoắn quá kiệt để giữ form nhún eo.
- Phơi ngang trên mắc áo nơi thoáng gió.', 'Thun Tăm Gân Cao Cấp: 92% Cotton, 8% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'NGAN_TREN_GOI', 'VAI_TRON', 'dress', 'short_sleeved_dress', '[[{"name": "đen", "hex": "#141414", "share": 1.0}], [{"name": "be", "hex": "#CABEBA", "share": 0.665}, {"name": "xám", "hex": "#A79893", "share": 0.335}]]', 'catalog-processing/products/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000043', 'DM000031', 'ĐẦM NGẮN TAY CHÂN A PHỐI BÈO', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Đầm Liền Chữ A Nữ
- Phom dáng (Fit): Form A-Line (Dáng chữ A trẻ trung)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc đầm ngắn tay mang lại sự tươi mới và nét duyên dáng đầy nữ tính cho quý cô hiện đại. Thiết kế chân váy chữ A xòe nhẹ được điểm xuyết đường bèo uốn lượn mềm mại ở chân váy hoặc vạt áo, tạo cảm giác nhẹ nhàng, bay bổng trong mỗi bước chân.

- Thiết kế cổ & tay: Cổ tròn thanh lịch; cộc tay ngắn bo viền nhẹ nhàng thoáng mát.
- Chi tiết phụ liệu & điểm nhấn: Đường may chiết eo nhẹ nhàng; chân váy phối viền bèo nhún xếp nếp tỉ mỉ; khóa kéo lưng giọt lệ.
- Điểm nổi bật: Thiết kế bèo nhún duyên dáng, phom chữ A tôn chiều cao, chất liệu vải mềm mát thấm mồ hôi.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thô Cotton Dệt Tổ Ong: 80% Cotton, 20% Polyester
- Đặc tính: Bề mặt vải thoáng khí, đanh chắc giữ form tốt, mềm mại và không gây kích ứng da.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng giày cao gót mũi tròn và túi xách thanh lịch chốn công sở.
- Phong cách trẻ trung / Dạo phố: Kết hợp với mũ rộng vành và sandal đế xuồng đi dạo biển hoặc picnic cuối tuần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nước mát, không ngâm lâu trong hóa chất tẩy mạnh.
- Phơi trong bóng râm thoáng mát.
- Ủi bàn là hơi nước ở nhiệt độ thích hợp cho cotton.', 'Vải Thô Cotton Dệt Tổ Ong: 80% Cotton, 20% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'NGAN_TREN_GOI', 'VAI_TRON', 'dress', 'short_sleeved_dress', '[[{"name": "trắng", "hex": "#EFE6DA", "share": 0.82}, {"name": "kem", "hex": "#E4DBCF", "share": 0.18}], [{"name": "trắng", "hex": "#F5DEE0", "share": 0.625}, {"name": "kem", "hex": "#ECD2D5", "share": 0.375}]]', 'catalog-processing/products/w-dam-ngan-tay-chan-A-phoi-beo/w-dam-ngan-tay-chan-A-phoi-beo--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000044', 'DM000031', 'ĐẦM XUÂN HÈ CỔ ĐỨC 2 LỚP, CHÂN XẾP LY CHỤM', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Đầm Liền Công Sở Cao Cấp
- Phom dáng (Fit): Form Fitted & Flare (Ôm eo xòe chân)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu đầm liền cao cấp hội tụ đầy đủ chuẩn mực của thời trang công sở quý phái: cổ Đức chỉn chu, thân áo may 2 lớp đứng dáng và phần chân váy xếp ly chụm tinh tế bung xòe tự nhiên khi chuyển động. Đây là thiết kế hoàn hảo giúp quý cô khẳng định vị thế và gu thẩm mỹ đẳng cấp.

- Thiết kế cổ & tay: Cổ sơ mi Đức sắc nét; tay cộc hoặc lỡ có viền măng séc cài khuy thanh lịch.
- Chi tiết phụ liệu & điểm nhấn: Chân váy xếp ly chụm kỹ thuật cao bung xòe mềm mại; may 2 lớp cao cấp đứng dáng phẳng phiu.
- Điểm nổi bật: Cấu trúc xếp ly chụm tinh xảo tạo độ bồng bềnh sang trọng, tôn vòng eo thon gọn và che khuyết điểm hông hoàn hảo.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Tuyết Mưa phối Lụa Cao Cấp: 75% Polyester, 20% Rayon, 5% Spandex
- Đặc tính: Độ đanh và dày dặn chuẩn mực, chống nhăn tuyệt đối, giữ nếp ly sắc bén sau nhiều lần giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng giày cao gót cổ điển và đồng hồ kim loại thanh lịch cho ngày làm việc quan trọng.
- Phong cách trẻ trung / Dạo phố: Diện đi dự tiệc chiêu đãi nhẹ, hội thảo hoặc gặp gỡ đối tác trang trọng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Khuyến khích giặt khô hoặc giặt nhẹ bằng túi giặt.
- Treo móc áo gỗ để giữ nếp xếp ly chụm không bị biến dạng.
- Ủi hơi nước dọc theo chiều nếp ly.', 'Vải Tuytxi Tuyết Mưa phối Lụa Cao Cấp: 75% Polyester, 20% Rayon, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'MIDI_QUA_GOI', 'VAI_TRON', 'dress', 'short_sleeved_dress', '[[{"name": "xanh navy", "hex": "#1D263B", "share": 0.638}, {"name": "đen", "hex": "#131B32", "share": 0.362}], [{"name": "be", "hex": "#D5C9BB", "share": 0.75}, {"name": "kem", "hex": "#E8DDCE", "share": 0.25}]]', 'catalog-processing/products/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000045', 'DM000031', 'ĐẦM CỔ U NHỎ PHỐI SƠ MI, CHÂN XẾP LY', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Đầm Liền Công Sở / Dạo Phố Thiết Kế
- Phom dáng (Fit): Phom ôm eo xòe nhẹ tôn dáng (Fit & Flare)
- Độ xuyên thấu: Không xuyên thấu (Có lớp lót trong mềm mại)
- Độ co giãn: Co giãn nhẹ, giữ nếp ly bền đẹp

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế đầm liền độc đáo và thanh lịch mang hơi thở phong cách Preppy học đường kết hợp nét chỉn chu, hiện đại của thời trang công sở cao cấp. Điểm nhấn thị giác ấn tượng là sự phối hợp layer giả hai lớp tinh tế giữa phần cổ chữ U nhỏ khoét nhẹ cùng cổ áo sơ mi trắng bẻ ve chỉn chu kèm cà vạt thanh mảnh cùng tông màu.

- Thiết kế cổ & tay: Cổ khoét chữ U nhỏ trang nhã phối viền cổ sơ mi trắng thanh lịch kèm cà vạt nhỏ cùng tông màu tạo điểm nhấn cá tính; tay áo cộc tay gọn gàng, năng động.
- Thân áo & Chi tiết điểm nhấn: Thân trên may ôm chiết eo tôn vinh đường cong tự nhiên; hàng cúc bọc vải cùng màu chạy dọc thân trước sang trọng; hai bên hông phối nắp túi cơi giả tinh tế; phần hạ eo có đỉa cài thắt lưng thời trang.
- Chân váy xếp ly: Phần chân váy dập ly bản vừa xòe bồng bềnh, che khéo léo khuyết điểm vùng hông đùi và tạo hiệu ứng uyển chuyển, duyên dáng trong từng bước chuyển động.
- Điểm nổi bật: Sự kết hợp hoàn hảo giữa nét trẻ trung, năng động và phong thái thanh lịch, nữ tính; phù hợp diện đi làm, đi học, hẹn hò hay dạo phố cuối tuần.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi cao cấp phối Cotton Poplin: 70% Polyester, 25% Rayon, 5% Spandex (Lớp lót: 100% Polyester mềm mát)
- Đặc tính: Chất vải tuytxi dày dặn vừa phải, đứng phom chuẩn mực, bề mặt mịn màng không xù lông; giữ nếp dập ly sắc nét lâu bền sau nhiều lần giặt; có khả năng chống nhăn tối ưu và co giãn nhẹ tạo sự thoải mái suốt ngày dài.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách Preppy học đường / Năng động: Phối cùng tất lửng/tất đùi trắng, giày búp bê Mary Jane hoặc giày loafer da bóng, kết hợp túi xách mini tạo vẻ ngoài xinh xắn, ngọt ngào.
- Phong cách Công sở hiện đại: Phối cùng giày cao gót mũi nhọn thanh mảnh, túi tote công sở và trang sức tối giản để có diện mạo chỉn chu, chuyên nghiệp.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Nên giặt tay hoặc giặt máy với túi giặt ở chế độ nhẹ nhàng để bảo vệ nếp xếp ly.
- Không sử dụng chất tẩy mạnh; không vắt xoắn mạnh làm mất nếp ly.
- Phơi trong bóng râm thoáng gió, tránh ánh nắng trực tiếp gay gắt.
- Là ủi ở nhiệt độ thấp hoặc sử dụng bàn là hơi nước dọc theo nếp gấp ly.', 'Vải Tuytxi cao cấp phối Cotton Poplin: 70% Polyester, 25% Rayon, 5% Spandex (Lớp lót mềm mát)', 'OM_SAT', 'KHONG_AP_DUNG', 'NGAN_TREN_GOI', 'VAI_TRON', 'dress', 'short_sleeved_dress', '[[{"name": "be", "hex": "#BDAA80", "share": 1.0}], [{"name": "xanh dương", "hex": "#3E659E", "share": 1.0}], [{"name": "đen", "hex": "#202330", "share": 1.0}]]', 'catalog-processing/products/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000046', 'DM000025', 'QUẦN JEAN ỐNG LOE 2 TÚI', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Jeans Ống Loe (Bootcut Jeans)
- Phom dáng (Fit): Form Bootcut / Flared (Ôm đùi xòe nhẹ từ đầu gối)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt êm ái

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần jeans ống loe mang đậm phong cách thời trang retro thập niên 70 được tái hiện với tinh thần hiện đại, sắc sảo tại YoFaSo Shop. Thiết kế ôm trọn vòng hông và đùi rồi xòe nhẹ dần từ đầu gối xuống gấu quần, tạo hiệu ứng thị giác ''kéo dài đôi chân'' siêu việt, biến hóa vóc dáng nàng trở nên thon thả và cuốn hút bất ngờ.

- Thiết kế cổ & tay: Cạp cao qua rốn định hình eo thon; chiều dài ống quần phủ gót chân tôn dáng tối đa.
- Chi tiết phụ liệu & điểm nhấn: 2 túi ốp vát chéo phía trước độc đáo; đai cạp may chuẩn mực luồn thắt lưng; khuy kim loại dập nổi logo YoFaSo sắc nét.
- Điểm nổi bật: Khả năng hack chiều cao đỉnh cao, tôn vòng 3 đầy đặn, chất denim co giãn không bai đầu gối sau nhiều lần mặc.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Denim Cao Cấp: 98% Cotton, 2% Spandex
- Đặc tính: Dày dặn, mềm mại, độ co giãn đàn hồi cao, công nghệ wash màu bền bỉ giữ trọn sắc xanh thời thượng.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi trắng đóng thùng, thắt lưng da mảnh và giày cao gót mũi nhọn cho set đồ công sở quyền lực.
- Phong cách trẻ trung / Dạo phố: Kết hợp với áo croptop hoặc áo thun baby tee và giày platform/boots cao gót đi chơi, cà phê.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình thông thường.
- Lộn mặt trái khi giặt và phơi để giữ màu denim bền đẹp.
- Không sử dụng hóa chất tẩy rửa có chứa Clo.', 'Vải Denim Cao Cấp: 98% Cotton, 2% Spandex', 'OM_SAT', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "đen", "hex": "#171717", "share": 1.0}], [{"name": "trắng", "hex": "#F1EADE", "share": 1.0}], [{"name": "trắng", "hex": "#EDEBEA", "share": 1.0}]]', 'catalog-processing/products/w-quan-jean-ong-loe-hai-tui/w-quan-jean-ong-loe-hai-tui--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000047', 'DM000025', 'QUẦN DENIM NỮ RELAX', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Jeans Ống Suông Rộng
- Phom dáng (Fit): Form Relax (Phom suông rộng thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Quần denim nữ Relax mang đến sự kết hợp hoàn hảo giữa phong cách Sporty Chic hiện đại và cảm giác thoải mái phóng khoáng. Thiết kế phom suông rộng rãi từ hông xuống gấu quần giúp che khuyết điểm đôi chân hoàn hảo, mang lại phong thái tự tin, phóng khoáng trong từng nhịp bước.

- Thiết kế cổ & tay: Cạp cao ôm vừa vặn thắt lưng; ống suông thẳng đứng rộng rãi.
- Chi tiết phụ liệu & điểm nhấn: 5 túi tiêu chuẩn phong cách denim cổ điển; đường chỉ may may viền màu hổ phách bền chắc.
- Điểm nổi bật: Che khuyết điểm chân cong hoặc bắp chân to tuyệt đối, chất denim đứng dáng nguyên bản đầy cá tính.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Cotton Denim Tự Nhiên
- Đặc tính: Đanh dày chuẩn form, thông thoáng khí, thấm hút mồ hôi tốt, độ bền bỉ thách thức thời gian.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng áo sơ mi dáng ôm hoặc áo blouse lụa tạo sự tương phản phom dáng thanh lịch.
- Phong cách trẻ trung / Dạo phố: Phối cùng áo thun oversize hoặc áo hai dây lửng và sneaker cho diện mạo đường phố năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Nên giặt riêng trong 1-2 lần giặt đầu.
- Phơi nơi bóng râm thoáng gió, lộn mặt trái khi phơi.
- Ủi mặt trái ở nhiệt độ thích hợp cho cotton.', '100% Cotton Denim Tự Nhiên', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "đen", "hex": "#191C2A", "share": 1.0}], [{"name": "xanh cyan", "hex": "#9CA5B0", "share": 0.428}, {"name": "xanh mint", "hex": "#B2BAC4", "share": 0.339}, {"name": "xám", "hex": "#828C98", "share": 0.133}, {"name": "kem", "hex": "#D5D8D9", "share": 0.1}]]', 'catalog-processing/products/w-quan-denim-nu-Relax/w-quan-denim-nu-Relax--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000048', 'DM000025', 'QUẦN JEANS NỮ FORM COCOON ĐƯỜNG MAY DỌC NỔI BẬT', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Jeans Phom Kén Thời Trang
- Phom dáng (Fit): Form Cocoon (Dáng kén phồng nhẹ ở đùi và thon gọn gấu)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần jeans thời thượng mang cấu trúc phom dáng Cocoon (hình kén) độc đáo, nổi bật với đường chỉ may gân dọc chạy dài từ cạp xuống gấu quần. Đường may dọc này không chỉ tạo điểm nhấn thị giác sắc nét mà còn giúp đôi chân trông thẳng tắp và dài hơn rõ rệt.

- Thiết kế cổ & tay: Cạp cao ôm trọn vòng eo; ống quần cong nhẹ tạo độ phồng thoải mái quanh đùi.
- Chi tiết phụ liệu & điểm nhấn: Đường gân may nổi chính giữa thân trước; túi chéo sâu tiện dụng phía trước và túi ốp sau mông.
- Điểm nổi bật: Phom Cocoon dẫn đầu xu hướng thời trang châu Á, tôn dáng eo nhỏ hông nở, đường may dọc kéo dài chân.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Premium Cotton Denim
- Đặc tính: Chất vải denim dệt chéo dày dặn đứng phom, giữ nguyên cấu trúc phồng kén chuẩn mực sau khi giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin áo sơ mi cổ tàu và khoác blazer ngắn gọn gàng.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun croptop ôm sát hoặc áo dệt kim mỏng và giày loafer đế bánh mì.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh ở chu trình thường.
- Không vắt sấy nhiệt độ cao để giữ form kén đứng dáng.
- Là ủi dọc theo đường gân may nổi.', '100% Premium Cotton Denim', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "trắng", "hex": "#F0E8DD", "share": 0.819}, {"name": "kem", "hex": "#E3D9CC", "share": 0.098}, {"name": "nâu", "hex": "#48515C", "share": 0.083}], [{"name": "kem", "hex": "#E9DDD2", "share": 0.906}, {"name": "be", "hex": "#D6C7B9", "share": 0.094}]]', 'catalog-processing/products/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000049', 'DM000025', 'QUẦN JEAN DÁNG RỘNG ỐNG SUÔNG', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Jeans Ống Rộng (Wide Leg Jeans)
- Phom dáng (Fit): Form Wide Leg (Dáng ống rộng suông thẳng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Quần jean ống rộng là món đồ không thể thiếu trong tủ đồ của những cô nàng mê phong cách thời trang phóng khoáng. Thiết kế cạp cao kết hợp ống suông rộng thẳng tắp từ hông xuống gấu giúp đôi chân trông dài miên man, đồng thời mang lại sự dễ chịu tuyệt đối suốt ngày dài năng động.

- Thiết kế cổ & tay: Cạp cao tôn eo; ống quần suông rộng thời thượng chạm mu bàn chân.
- Chi tiết phụ liệu & điểm nhấn: Đường chỉ may tỉ mỉ, đinh tán kim loại gia cố các góc túi; gấu quần may lai phẳng phiu.
- Điểm nổi bật: Che khuyết điểm toàn diện cho đôi chân, hack chiều cao vượt trội khi kết hợp giày gót hoặc sneaker.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Cotton Denim Chải Kỹ
- Đặc tính: Dày dặn, bền chắc, thoáng khí và có độ rủ tự nhiên rất đẹp mắt khi di chuyển.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng sơ mi kẻ sọc đóng thùng và thắt lưng da thanh lịch.
- Phong cách trẻ trung / Dạo phố: Kết hợp với áo hai dây, áo thun baby tee hoặc hoodie lửng dạo phố cuối tuần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh, lộn mặt trái khi giặt.
- Hạn chế sử dụng máy sấy, phơi khô tự nhiên nơi thoáng mát.
- Ủi nhiệt độ trung bình.', '100% Cotton Denim Chải Kỹ', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xám", "hex": "#7B8C94", "share": 0.548}, {"name": "xanh cyan", "hex": "#8F9FA6", "share": 0.3}, {"name": "xanh mint", "hex": "#A4B3B8", "share": 0.152}], [{"name": "đen", "hex": "#161B29", "share": 1.0}]]', 'catalog-processing/products/w-quan-Jean-dang-rong/w-quan-Jean-dang-rong--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000050', 'DM000025', 'QUẦN JEANS BAGGY ỐNG CONG BARREL', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Jeans Ống Thùng (Barrel Jeans)
- Phom dáng (Fit): Form Barrel Leg (Ống cong hình thùng thời thượng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần jeans Barrel đang ''làm mưa làm gió'' trên các sàn diễn quốc tế với đường cong uốn lượn đặc trưng ở hai bên sườn ống quần. Thiết kế cạp cao thắt gọn vòng eo, mở rộng nhẹ quanh đùi và thu hẹp tinh tế ở gấu quần, mang đến phong cách thời trang mang đậm tinh thần avant-garde đầy ấn tượng.

- Thiết kế cổ & tay: Cạp cao thắt chặt eo; ống quần cắt cúp uốn cong tạo hình thùng độc đáo.
- Chi tiết phụ liệu & điểm nhấn: Đường may rã rập hai bên sườn tạo độ cong hoàn hảo; túi mổ sâu phía trước tiện dụng.
- Điểm nổi bật: Thiết kế ống cong Barrel cực kỳ cá tính, che khuyết điểm chân, nâng tầm gu ăn mặc của người mặc.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Denim Cotton Cao Cấp: 100% Cotton
- Đặc tính: Chất vải đanh mịn, giữ nếp uốn cong của ống quần chuẩn xác sau nhiều chu kỳ giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin áo sơ mi cổ đức trắng và khoác thêm blazer mỏng.
- Phong cách trẻ trung / Dạo phố: Phối cùng áo dệt kim ôm body, giày mules hoặc bốt gót vuông sành điệu.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt bằng nước mát với chu trình nhẹ.
- Treo móc kẹp hai bên cạp quần để giữ phom dáng cong nguyên bản.
- Là ủi mặt trái ở nhiệt độ thích hợp cho cotton.', 'Vải Denim Cotton Cao Cấp: 100% Cotton', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xám", "hex": "#5D768C", "share": 0.526}, {"name": "xanh dương", "hex": "#3D566D", "share": 0.275}, {"name": "xanh cyan", "hex": "#8CA1B0", "share": 0.199}], [{"name": "xanh navy", "hex": "#2E3E52", "share": 0.415}, {"name": "xanh dương", "hex": "#48596C", "share": 0.243}, {"name": "đen", "hex": "#1B2637", "share": 0.175}, {"name": "xám", "hex": "#687785", "share": 0.167}], [{"name": "xám", "hex": "#7A7A7C", "share": 0.758}, {"name": "xanh mint", "hex": "#ACACAC", "share": 0.163}, {"name": "nâu", "hex": "#474749", "share": 0.079}], [{"name": "be", "hex": "#C6B9A3", "share": 0.682}, {"name": "kem", "hex": "#E0D6C4", "share": 0.318}], [{"name": "nâu", "hex": "#635340", "share": 0.6}, {"name": "xám", "hex": "#95846D", "share": 0.4}]]', 'catalog-processing/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000051', 'DM000025', 'QUẦN JEANS EZY DÁNG RỘNG ỐNG SUÔNG', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Jeans Lưng Thun EZY
- Phom dáng (Fit): Form Relaxed Straight (Dáng suông thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn linh hoạt cạp thun và chất vải

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Dòng quần jeans EZY trứ danh với thiết kế cạp thun co giãn thông minh giấu kín bên trong mang lại cảm giác dễ chịu hệt như mặc quần thể thao nhưng vẫn giữ trọn vẻ ngoài chỉn chu của quần jeans cao cấp. Đây là người bạn đồng hành hoàn hảo cho những ngày dài di chuyển nhiều hay ngồi làm việc văn phòng liên tục.

- Thiết kế cổ & tay: Cạp lưng thun co giãn êm ái tích hợp dây rút ẩn bên trong; ống suông rộng vừa phải.
- Chi tiết phụ liệu & điểm nhấn: Mặt trước thiết kế cúc cài và khóa kéo như quần jeans truyền thống, mặt sau là cạp chun co giãn êm ái.
- Điểm nổi bật: Sự thoải mái tối đa nhờ công nghệ cạp EZY, chất vải denim mềm mại không gây tức bụng khi ngồi lâu.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Denim EZY Đàn Hồi: 88% Cotton, 10% Polyester, 2% Spandex
- Đặc tính: Bề mặt vải mềm mại như nhung, co giãn đàn hồi cao, thoáng khí và thấm hút mồ hôi tối ưu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi lụa hoặc áo thun polo có cổ thanh lịch.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun basic và giày slip-on nhẹ nhàng dạo phố, du lịch đường dài.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt nhẹ.
- Không dùng chất tẩy Clo để bảo vệ sợi co giãn Spandex.
- Phơi trong bóng mát.', 'Vải Denim EZY Đàn Hồi: 88% Cotton, 10% Polyester, 2% Spandex', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xanh dương", "hex": "#496583", "share": 0.486}, {"name": "xanh navy", "hex": "#354F6A", "share": 0.258}, {"name": "xám", "hex": "#5E7A95", "share": 0.256}], [{"name": "xanh cyan", "hex": "#7C9ABC", "share": 0.802}, {"name": "xám", "hex": "#5E7B9F", "share": 0.198}], [{"name": "nâu", "hex": "#414140", "share": 0.554}, {"name": "đen", "hex": "#2F2F2F", "share": 0.446}], [{"name": "xanh navy", "hex": "#2F364A", "share": 1.0}]]', 'catalog-processing/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000052', 'DM000026', 'QUẦN DÀI BO GẤU NỈ CẠP CHUN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Jogger Nỉ Nữ
- Phom dáng (Fit): Form Jogger (Dáng ôm vừa bo gấu)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần jogger nỉ ấm áp với thiết kế bo gấu gọn gàng mang lại phong cách thể thao khỏe khoắn và năng động. Cạp chun co giãn kèm dây rút tiện lợi giúp nàng dễ dàng tùy chỉnh độ vừa vặn, rất thích hợp cho những buổi tập luyện, chạy bộ hay mặc giữ ấm tại nhà trong mùa thu đông.

- Thiết kế cổ & tay: Cạp chun co giãn bản to êm ái luồn dây rút; gấu quần bo thun gân ôm cổ chân gọn gàng.
- Chi tiết phụ liệu & điểm nhấn: 2 túi chéo sâu bên hông đựng điện thoại tiện lợi; logo YoFaSo Shop thêu nổi sắc sảo bên hông đùi.
- Điểm nổi bật: Chất nỉ mềm mại giữ ấm tốt, cạp chun êm không hằn da, gấu bo tôn vóc dáng chân thon gọn.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ Da Cá Cao Cấp: 70% Cotton, 30% Polyester
- Đặc tính: Mặt ngoài mịn đanh không xù lông, mặt trong dệt vòng da cá thoáng khí, giữ nhiệt tối ưu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo blazer khoác ngoài và áo thun trơn ôm theo phong cách athleisure hiện đại.
- Phong cách trẻ trung / Dạo phố: Kết hợp với áo hoodie nỉ hoặc áo sweater đồng bộ và giày sneaker thể thao.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh, lộn mặt trái khi giặt.
- Không giặt chung với quần áo có móc kim loại sắc nhọn.
- Phơi nơi râm mát thoáng gió.', 'Vải Nỉ Da Cá Cao Cấp: 70% Cotton, 30% Polyester', 'SUONG_VUA', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "đen", "hex": "#1F2028", "share": 1.0}], [{"name": "nâu", "hex": "#365348", "share": 0.423}, {"name": "xanh lá", "hex": "#43675B", "share": 0.358}, {"name": "xám", "hex": "#4D776C", "share": 0.219}], [{"name": "nâu", "hex": "#7C5145", "share": 0.836}, {"name": "xám", "hex": "#946859", "share": 0.164}]]', 'catalog-processing/products/w-quan-dai-bo-gau-ni-cap-chun/w-quan-dai-bo-gau-ni-cap-chun--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000053', 'DM000026', 'QUẦN ỐNG SUÔNG NỈ CẠP CHUN LUỒN DÂY', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Nỉ Ống Suông (Wide Leg Sweatpants)
- Phom dáng (Fit): Form Wide Leg / Dáng suông rộng
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Xu hướng quần nỉ ống suông rộng đang dẫn đầu trào lưu thời trang đường phố đương đại. Phom quần buông thẳng đứng từ hông xuống chạm gót chân kết hợp chất nỉ có độ rủ mềm mại tạo cảm giác đôi chân dài miên man, vừa thời thượng vừa thoải mái tuyệt đối.

- Thiết kế cổ & tay: Cạp chun co giãn có dây rút luồn tinh tế; ống quần suông rộng thả tự nhiên.
- Chi tiết phụ liệu & điểm nhấn: Túi mổ sâu hai bên hông; đường may sườn thẳng tắp tạo hiệu ứng chân thẳng dài.
- Điểm nổi bật: Ống suông rủ mềm mại hack chiều cao cực đỉnh, dễ dàng biến tấu từ phong cách năng động sang sang chảnh.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ Cotton Mịn Cao Cấp: 65% Cotton, 35% Polyester
- Đặc tính: Dày dặn, giữ ấm êm ái, bề mặt nhẵn mịn không bám bụi và hạn chế bai xù tối đa.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo len dệt kim mỏng ôm sát và giày bốt cao gót mũi nhọn.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo croptop nỉ, mũ lưỡi trai và giày chunky sneakers chuẩn phong cách thần tượng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình nhẹ.
- Lộn mặt trái khi phơi, tránh ánh nắng mặt trời gắt chiếu trực tiếp.
- Là ủi hơi nước ở nhiệt độ vừa.', 'Vải Nỉ Cotton Mịn Cao Cấp: 65% Cotton, 35% Polyester', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'IN_HINH', 'lower_body', 'trousers', '[[{"name": "xanh olive", "hex": "#7E774D", "share": 1.0}]]', 'catalog-processing/products/w-quan-ong-suong-ni-cap-chun-luon-day/w-quan-ong-suong-ni-cap-chun-luon-day--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000054', 'DM000026', 'QUẦN NỈ LÓT LÔNG DÁNG RỘNG', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Nỉ Giữ Nhiệt Lót Lông
- Phom dáng (Fit): Form Relaxed / Dáng rộng thoải mái
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Giải pháp giữ ấm hoàn hảo cho những ngày đông buốt giá với lớp lót lông tuyết mềm mại, êm ái bên trong. Thiết kế phom dáng rộng rãi hiện đại giúp nàng thoải mái vận động mà không hề có cảm giác nặng nề hay bí bách, giữ cho cơ thể luôn ấm áp suốt cả ngày.

- Thiết kế cổ & tay: Cạp chun co giãn êm ái; ống quần suông rộng rãi không bó sát.
- Chi tiết phụ liệu & điểm nhấn: Lớp lông nhung lót mặt trong siêu êm mượt; túi hai bên sườn lót nỉ ấm áp giữ ấm bàn tay.
- Điểm nổi bật: Khả năng khóa nhiệt giữ ấm vượt trội, mặt lông tuyết êm dịu nâng niu làn da, phom rộng thời trang.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ 2 Lớp: Mặt ngoài 65% Cotton, 35% Poly / Mặt trong lót lông nhung 100% Micro Polyester
- Đặc tính: Dày dặn, cản gió lạnh tối ưu, lông tuyết bền chặt không bị rụng hay bết dính sau khi giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc trong những ngày làm việc trời rét đậm kết hợp cùng áo len cổ lọ và áo phao dáng dài.
- Phong cách trẻ trung / Dạo phố: Diện cùng áo hoodie nỉ ấm áp và giày boots bông dạo phố mùa đông ấm cúng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở chế độ nước lạnh nhẹ nhàng.
- Không vắt ở tốc độ quá cao.
- Phơi nơi thoáng gió tự nhiên, tránh sấy nhiệt độ cao.', 'Vải Nỉ 2 Lớp: Mặt ngoài 65% Cotton, 35% Poly / Mặt trong lót lông nhung 100% Micro Polyester', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "nâu", "hex": "#615151", "share": 1.0}], [{"name": "be", "hex": "#CCCCCF", "share": 0.68}, {"name": "trắng", "hex": "#DDDEE0", "share": 0.32}], [{"name": "nâu", "hex": "#464645", "share": 0.455}, {"name": "xanh navy", "hex": "#3C3C3C", "share": 0.404}, {"name": "đen", "hex": "#323232", "share": 0.141}], [{"name": "xanh navy", "hex": "#313C5E", "share": 0.566}, {"name": "xanh dương", "hex": "#3F4970", "share": 0.434}]]', 'catalog-processing/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000055', 'DM000027', 'QUẦN SHORT NỮ ỐNG RỘNG FORM LOOSE', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Short Nữ Ống Rộng
- Phom dáng (Fit): Form Loose (Ống rộng thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Quần short nữ ống rộng phom loose mang lại cảm giác thoải mái tối đa và nét phóng khoáng trẻ trung trong những ngày hè oi ả. Thiết kế ống rộng xòe nhẹ giúp che khuyết điểm bắp đùi to hiệu quả, tạo hiệu ứng đôi chân trông thon thả và dài hơn.

- Thiết kế cổ & tay: Cạp cao tôn eo; ống quần xòe rộng nhẹ nhàng mang lại sự kín đáo, dễ chịu.
- Chi tiết phụ liệu & điểm nhấn: Khóa kéo đồng và cúc cài kim loại chắc chắn; túi chéo sâu hai bên hông tiện lợi.
- Điểm nổi bật: Ống rộng giấu dáng đùi to cực đỉnh, cạp cao tôn vòng 2 thon gọn, thoáng mát năng động.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Kaki Cotton Mềm: 98% Cotton, 2% Spandex
- Đặc tính: Mặt vải đanh mịn, thấm mồ hôi tốt, độ co giãn nhẹ nhàng mang lại cảm giác linh hoạt khi di chuyển.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi lanh cộc tay hoặc blazer lửng mùa hè cho môi trường sáng tạo.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun in hình hoặc áo polo kiểu và giày thể thao năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình thông thường.
- Lộn mặt trái khi giặt và phơi trong bóng râm.
- Ủi mặt trái ở nhiệt độ thích hợp cho cotton.', 'Vải Kaki Cotton Mềm: 98% Cotton, 2% Spandex', 'RONG_OVERSIZE', 'CAP_CAO', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "đen", "hex": "#1F1F22", "share": 1.0}], [{"name": "be", "hex": "#D3BCAC", "share": 1.0}]]', 'catalog-processing/products/w-quan-short-nu-ong-rong-form-loose/w-quan-short-nu-ong-rong-form-loose--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000056', 'DM000027', 'QUẦN SHORT NỮ COTTON DẬP NỔI LƯNG THUN FORM LOOSE', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Short Dập Nổi Thời Trang
- Phom dáng (Fit): Form Loose (Dáng rộng lưng thun thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn cạp thun linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần short độc đáo với bề mặt vải cotton dập nổi họa tiết gân vân tinh xảo mang lại hiệu ứng thị giác sang trọng và mới lạ. Thiết kế cạp thun co giãn êm ái kết hợp ống rộng phóng khoáng là lựa chọn hoàn hảo cho những chuyến du lịch nghỉ dưỡng hay dạo phố mùa hè.

- Thiết kế cổ & tay: Cạp lưng thun co giãn mềm mại tích hợp dây rút điều chỉnh độ ôm; ống quần suông rộng thoáng.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết dập nổi 3D chìm nổi tinh tế trên nền vải; túi mổ hai bên sườn sâu tiện ích.
- Điểm nổi bật: Bề mặt vải dập nổi cao cấp độc quyền YoFaSo Shop, cạp thun êm ái không gây hằn bụng, mát mẻ ngày hè.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Cotton Jacquard Dập Nổi: 90% Cotton, 10% Polyester
- Đặc tính: Thoáng khí, thấm hút mồ hôi tối đa, cấu trúc dập nổi bền bỉ không bị xẹp nếp sau khi giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi trắng dáng rộng khoác ngoài áo hai dây bên trong.
- Phong cách trẻ trung / Dạo phố: Kết hợp áo croptop đồng chất liệu hoặc áo thun baby tee và sandal dây đi dạo biển.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nhẹ bằng nước mát với túi giặt.
- Không ủi trực tiếp lên bề mặt dập nổi ở nhiệt độ cao.
- Phơi nơi râm mát thoáng gió.', 'Vải Cotton Jacquard Dập Nổi: 90% Cotton, 10% Polyester', 'RONG_OVERSIZE', 'CAP_CAO', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "be", "hex": "#BABB96", "share": 0.607}, {"name": "xanh olive", "hex": "#8E9067", "share": 0.186}, {"name": "kem", "hex": "#D9D9C7", "share": 0.131}, {"name": "xanh lá", "hex": "#5F613D", "share": 0.075}], [{"name": "be", "hex": "#EAC1C0", "share": 0.623}, {"name": "kem", "hex": "#F6D8D7", "share": 0.377}]]', 'catalog-processing/products/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000057', 'DM000027', 'QUẦN SHORT DENIM NỮ RELAX', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Short Bò Nữ
- Phom dáng (Fit): Form Relax (Phom suông vừa vặn thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc quần short denim kinh điển mang tinh thần trẻ trung, bụi bặm và năng động. Thiết kế phom Relax vừa vặn, không quá ôm sát tạo cảm giác thoải mái khi ngồi hay vận động, là mảnh ghép hoàn hảo cho mọi set đồ đậm chất mùa hè rực rỡ.

- Thiết kế cổ & tay: Cạp cao ôm vừa vặn eo; gấu quần may gấp lai hoặc tua rua nhẹ cá tính.
- Chi tiết phụ liệu & điểm nhấn: 5 túi thời trang phong cách denim truyền thống; wash màu sáng loang tự nhiên mang hơi thở vintage.
- Điểm nổi bật: Chất denim đứng dáng, màu wash thời thượng không lỗi mốt, hack chân thon dài năng động.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Cotton Denim Cao Cấp
- Đặc tính: Dày dặn, độ bền bỉ cao, bề mặt vải mộc mạc thoáng mát, bền màu theo năm tháng.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi lụa oversize sơ vin nửa vạt cho phong cách thời thượng cuối tuần.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun trơn, áo croptop ôm hoặc bikini đi biển kết hợp sneaker năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt riêng trong những lần giặt đầu để tránh phai màu denim.
- Lộn trái khi giặt và phơi trong bóng râm.
- Ủi mặt trái ở nhiệt độ vừa.', '100% Cotton Denim Cao Cấp', 'RONG_OVERSIZE', 'CAP_CAO', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "nâu", "hex": "#405768", "share": 0.271}, {"name": "xanh navy", "hex": "#263744", "share": 0.233}, {"name": "xám", "hex": "#5E798D", "share": 0.223}, {"name": "kem", "hex": "#D6D6D3", "share": 0.147}, {"name": "xanh cyan", "hex": "#89A0B1", "share": 0.127}], [{"name": "xanh cyan", "hex": "#879AA9", "share": 0.255}, {"name": "xanh mint", "hex": "#A7B8C6", "share": 0.24}, {"name": "kem", "hex": "#D1D7DC", "share": 0.217}, {"name": "xám", "hex": "#657887", "share": 0.191}, {"name": "nâu", "hex": "#40505D", "share": 0.097}]]', 'catalog-processing/products/w-quan-short-denim-nu-Relax/w-quan-short-denim-nu-Relax--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000058', 'DM000027', 'QUẦN SHORT VẢI TUYTXI DÂY LƯNG RỜI', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Short Tây Công Sở
- Phom dáng (Fit): Form Regular A-Line (Dáng chữ A đứng phom)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần short tây cao cấp được may từ chất liệu tuytxi sang trọng đi kèm dây đai lưng da hoặc vải rời tinh xảo. Thiết kế dung hòa giữa vẻ lịch sự của quần âu và sự năng động của quần short, rất thích hợp cho những môi trường công sở hiện đại, trẻ trung.

- Thiết kế cổ & tay: Cạp cao bản to định hình thắt lưng; ống quần chữ A xếp ly đứng dáng.
- Chi tiết phụ liệu & điểm nhấn: Đai lưng rời phối khóa kim loại sang trọng; đường ly trước dập nhiệt sắc nét; túi xẻ sâu hai bên.
- Điểm nổi bật: Đi kèm dây lưng rời cao cấp, nếp ly đứng form tôn dáng chân dài và vẻ thanh lịch quý phái.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Tuyết Mưa: 75% Polyester, 20% Rayon, 5% Spandex
- Đặc tính: Bề mặt vải mịn đanh, chống nhăn tuyệt đối, giữ nếp ly phẳng phiu suốt cả ngày làm việc.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi cổ đức hoặc áo gile vest đồng chất liệu và giày cao gót sang chảnh.
- Phong cách trẻ trung / Dạo phố: Kết hợp cùng áo thun ôm body và giày loafer hoặc bốt da cổ ngắn dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Tháo dây lưng trước khi giặt.
- Giặt máy ở chế độ nhẹ với túi giặt nước mát.
- Ủi nhẹ theo chiều dọc nếp ly.', 'Vải Tuytxi Tuyết Mưa: 75% Polyester, 20% Rayon, 5% Spandex', 'SUONG_VUA', 'CAP_CAO', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "đen", "hex": "#441F21", "share": 1.0}], [{"name": "xanh dương", "hex": "#525F7F", "share": 0.698}, {"name": "xanh navy", "hex": "#3D4765", "share": 0.174}, {"name": "xám", "hex": "#6A7798", "share": 0.129}]]', 'catalog-processing/products/w-quan-short-vai-tuytxi-day-lung-roi/w-quan-short-vai-tuytxi-day-lung-roi--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000059', 'DM000027', 'QUẦN SHORTS ĐŨI DÁNG ỐNG SUÔNG, TÚI GIẢ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Short Đũi Tự Nhiên
- Phom dáng (Fit): Form Regular Straight (Dáng ống suông thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc quần short đũi tự nhiên mang vẻ đẹp mộc mạc, thuần khiết và thanh lịch. Với chất liệu đũi thoáng mát tột bậc cùng thiết kế ống suông phẳng phiu điểm xuyết túi mổ giả phía sau, chiếc quần mang đến cảm giác thư thái, nhẹ tênh trong những ngày hè oi ả.

- Thiết kế cổ & tay: Cạp cao thanh lịch tôn eo; ống quần suông thẳng rộng rãi.
- Chi tiết phụ liệu & điểm nhấn: Khóa kéo phía trước kèm khuy cài chìm; chi tiết túi mổ giả sau hông tạo điểm nhấn vòng 3 cao ráo.
- Điểm nổi bật: Chất đũi lanh mát lịm, thấm hút mồ hôi tối đa, mộc mạc tự nhiên nhưng vẫn giữ nét thanh lịch.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Đũi Tự Nhiên Cao Cấp: 85% Linen/Rayon, 15% Cotton
- Đặc tính: Sợi vải dệt tự nhiên có vân xước nhẹ sang trọng, siêu nhẹ, cực kỳ thoáng khí và nhanh khô.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi đũi hoặc áo kiểu tơ lụa màu trung tính cho phong cách tối giản thanh lịch.
- Phong cách trẻ trung / Dạo phố: Kết hợp áo hai dây bản to, nón cói và dép sandal bệt cho chuyến du lịch nghỉ dưỡng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay hoặc giặt máy chế độ nhẹ nước lạnh.
- Không vắt xoắn mạnh để tránh làm gãy sợi đũi.
- Ủi bằng bàn là hơi nước khi vải còn hơi ẩm.', 'Vải Đũi Tự Nhiên Cao Cấp: 85% Linen/Rayon, 15% Cotton', 'SUONG_VUA', 'CAP_CAO', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "be", "hex": "#CAC2B8", "share": 1.0}]]', 'catalog-processing/products/w-quan-shorts-dui-dang-ong-suong-tui-gia/w-quan-shorts-dui-dang-ong-suong-tui-gia--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000060', 'DM000027', 'QUẦN SHORT VẢI TUYTXI THÊU TRANG TRÍ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Short Thiết Kế Thêu
- Phom dáng (Fit): Form Fitted & Flare (Ôm eo xòe nhẹ)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần short thiết kế cao cấp với chi tiết thêu hoa văn nghệ thuật tinh tế tại gấu hoặc sườn quần, mang lại vẻ đẹp tiểu thư đài các và duyên dáng. Phom dáng cắt may ôm vừa vặn eo và xòe nhẹ tôn lên đôi chân thon thả, thích hợp cho những buổi tiệc trà hay dạo phố sang chảnh.

- Thiết kế cổ & tay: Cạp cao tôn vóc dáng eo thon; ống quần xòe nhẹ che khuyết điểm bắp đùi.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết thêu chỉ tinh xảo hoa văn độc quyền YoFaSo; khuy cài kim loại sáng bóng cao cấp.
- Điểm nổi bật: Họa tiết thêu thủ công tinh tế tạo nét chấm phá sang trọng, chất vải tuytxi đứng dáng phẳng phiu.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Biên Dệt Cao Cấp: 78% Polyester, 18% Rayon, 4% Spandex
- Đặc tính: Độ đanh chắc hoàn hảo, không nhăn nhàu, mặt vải mịn mượt không xù lông.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi tay bồng hoặc áo kiểu cổ nơ cho phong cách công sở trẻ trung kiêu sa.
- Phong cách trẻ trung / Dạo phố: Kết hợp với áo trễ vai hoặc áo croptop ren và giày búp bê gắn nơ điệu đà.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Lộn mặt trái khi giặt để bảo vệ họa tiết thêu.
- Không chà bàn chải trực tiếp lên đường thêu.
- Là ủi mặt trái ở nhiệt độ vừa phải.', 'Vải Tuytxi Biên Dệt Cao Cấp: 78% Polyester, 18% Rayon, 4% Spandex', 'OM_SAT', 'CAP_CAO', 'NGAN_TREN_GOI', 'IN_HINH', 'lower_body', 'shorts', '[[{"name": "be", "hex": "#E49680", "share": 0.562}, {"name": "hồng", "hex": "#D88874", "share": 0.33}, {"name": "xám", "hex": "#BF715D", "share": 0.108}]]', 'catalog-processing/products/w-quan-short-vai-tuytxi-theu-trang-tri/w-quan-short-vai-tuytxi-theu-trang-tri--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000061', 'DM000027', 'QUẦN SHORT NỮ COTTON LƯNG CHUN TÚI SAU RELAX', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Short Cotton Lưng Chun
- Phom dáng (Fit): Form Relax (Dáng suông rộng lưng chun)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn cạp chun và vải mềm

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần short cotton lưng thun là món đồ thiết yếu mang lại cảm giác dễ chịu tuyệt đối cho mọi sinh hoạt thường nhật. Thiết kế cạp thun co giãn êm ái, ống rộng thoải mái và túi sau tiện ích giúp nàng luôn tự tin, năng động trong từng bước chuyển động.

- Thiết kế cổ & tay: Cạp chun co giãn êm mềm bản to; ống quần suông rộng không gò bó.
- Chi tiết phụ liệu & điểm nhấn: Túi ốp sau mông tiện lợi may trần chỉ nổi khỏe khoắn; hai túi xẻ sâu bên sườn đựng vật dụng cá nhân.
- Điểm nổi bật: Chất cotton tự nhiên thấm hút mồ hôi tốt, cạp chun êm không gây vết hằn đỏ trên da, dễ giặt nhanh khô.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Bông Tự Nhiên (Heavy Cotton)
- Đặc tính: Dày dặn dệt chắc chắn, thấm hút mồ hôi tối đa, thoáng khí và mềm mại với làn da.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi trắng buộc vạt eo cá tính.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun oversize, áo ba lỗ tanktop và giày thể thao cho ngày cuối tuần thư giãn.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở nhiệt độ bình thường với đồ có màu tương tự.
- Không sử dụng hóa chất tẩy rửa mạnh.
- Phơi trong bóng râm thoáng gió.', '100% Bông Tự Nhiên (Heavy Cotton)', 'RONG_OVERSIZE', 'CAP_CAO', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "trắng", "hex": "#F1EDE9", "share": 0.464}, {"name": "kem", "hex": "#E6E0D9", "share": 0.327}, {"name": "be", "hex": "#DAD0C6", "share": 0.21}], [{"name": "be", "hex": "#C2C3A4", "share": 0.683}, {"name": "kem", "hex": "#DDDECA", "share": 0.177}, {"name": "xanh mint", "hex": "#A1A27B", "share": 0.14}]]', 'catalog-processing/products/w-quan-short-nu-cotton-lung-chun-tui-sau-relax/w-quan-short-nu-cotton-lung-chun-tui-sau-relax--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000062', 'DM000028', 'QUẦN ỐNG SUÔNG TUYTXI CẠP RỜI QUAI NHÊ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Tây Âu Công Sở Nữ
- Phom dáng (Fit): Form Straight Wide (Ống suông rộng thẳng tắp)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Quần tây âu công sở cao cấp với thiết kế cạp rời phối quai nhê cài kim loại chuyên nghiệp, mang đậm phong cách thời trang may đo chuẩn mực của quý cô văn phòng hiện đại. Phom ống suông dài buông thẳng chạm mu bàn chân tạo hiệu ứng đôi chân dài miên man và phong thái tự tin, bản lĩnh.

- Thiết kế cổ & tay: Cạp cao ôm sát thắt lưng; chi tiết quai nhê cài khuy kim loại điều chỉnh độ vừa vặn eo tinh tế.
- Chi tiết phụ liệu & điểm nhấn: Đường ly ủi dập nhiệt sắc nét dọc thân trước; hai túi xéo sâu phía trước và hai túi mổ cúc giả sau mông.
- Điểm nổi bật: Cạp quai nhê định hình eo thon chuyên nghiệp, đường ly thẳng tắp tôn dáng chân dài, vải chống nhăn tuyệt đối.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Cao Cấp Dệt Chéo: 75% Polyester, 20% Rayon, 5% Spandex
- Đặc tính: Đanh dày dặn, đứng dáng hoàn hảo, co giãn nhẹ không gây tức bụng khi ngồi làm việc liên tục.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng áo sơ mi lụa, khoác thêm blazer đồng bộ và giày cao gót mũi nhọn chuẩn phong cách nữ quyền.
- Phong cách trẻ trung / Dạo phố: Phối cùng áo thun ôm body và giày sneaker trắng cho phong cách smart casual thời thượng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy chế độ nhẹ với túi giặt hoặc ưu tiên giặt hấp.
- Treo kẹp gấu quần trên móc chuyên dụng để giữ thẳng nếp ly.
- Ủi dọc theo đường ly ở nhiệt độ trung bình.', 'Vải Tuytxi Cao Cấp Dệt Chéo: 75% Polyester, 20% Rayon, 5% Spandex', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "đen", "hex": "#1D1D22", "share": 1.0}], [{"name": "xanh navy", "hex": "#202E4B", "share": 1.0}], [{"name": "nâu", "hex": "#464343", "share": 0.664}, {"name": "đen", "hex": "#333130", "share": 0.336}], [{"name": "trắng", "hex": "#EAEAE8", "share": 1.0}]]', 'catalog-processing/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000063', 'DM000028', 'QUẦN ÂU NỮ VẢI TUYTXI ỐNG SUÔNG DÀI', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Âu Công Sở Nữ
- Phom dáng (Fit): Form Wide Leg Straight (Ống suông dài tôn dáng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần âu ống suông dài phủ gót là ''vũ khí bí mật'' giúp phái đẹp sở hữu vóc dáng cao ráo thanh thoát. Thiết kế tối giản mang tính ứng dụng cao kết hợp cùng chất liệu tuytxi cao cấp mang lại vẻ ngoài trang nhã, sang trọng cho nàng trong mọi môi trường làm việc chuyên nghiệp.

- Thiết kế cổ & tay: Cạp cao qua rốn ôm trọn vòng eo; ống quần suông thẳng rộng rãi buông rủ dài.
- Chi tiết phụ liệu & điểm nhấn: Khóa kéo YKK mượt mà kèm móc cài kim loại ẩn tinh tế; đường may nẹp phẳng phiu không cộm.
- Điểm nổi bật: Khả năng hack chiều cao tối ưu khi mang cùng giày cao gót, độ rủ tự nhiên sang trọng, không bám bụi.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Tuyết Mưa Cao Cấp: 78% Polyester, 18% Rayon, 4% Spandex
- Đặc tính: Mặt vải mịn mượt, độ dày dặn đứng form chuẩn mực, chống nhăn nhàu hiệu quả khi ngồi lâu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng sơ mi cổ đức hoặc áo kiểu blouse sơ vin và thắt lưng da mảnh sang trọng.
- Phong cách trẻ trung / Dạo phố: Kết hợp với áo croptop sát nách hoặc áo dệt kim mỏng dạo phố thời thượng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nước mát, không ngâm lâu trong hóa chất tẩy mạnh.
- Phơi nơi bóng mát thoáng gió.
- Là ủi nhiệt độ trung bình, ủi hơi nước để vải luôn mềm mượt.', 'Vải Tuytxi Tuyết Mưa Cao Cấp: 78% Polyester, 18% Rayon, 4% Spandex', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "đen", "hex": "#181822", "share": 1.0}], [{"name": "trắng", "hex": "#F1EAE5", "share": 1.0}]]', 'catalog-processing/products/w-quan-au-nu-vai-tuytxi-ong-suong-dai/w-quan-au-nu-vai-tuytxi-ong-suong-dai--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000064', 'DM000028', 'QUẦN DÀI NỮ LƯNG THUN LY GÂN GIỮA FORM STRAIGHT', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Tây Ống Đứng Lưng Thun
- Phom dáng (Fit): Form Straight (Ống đứng thẳng gọn gàng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế quần tây lưng thun thông minh với đường may ly gân nổi vĩnh viễn ở chính giữa thân trước, giúp ống quần luôn giữ được vẻ thẳng thớm, sắc nét mà không cần tốn công là ủi mỗi ngày. Phom straight ống đứng vừa vặn mang lại diện mạo thanh lịch, gọn gàng cho quý cô công sở.

- Thiết kế cổ & tay: Cạp lưng thun co giãn êm ái giấu kín mặt trong; ống đứng suông gọn gàng chạm mắt cá chân.
- Chi tiết phụ liệu & điểm nhấn: Đường ly gân may nổi chạy dọc ống quần không lo mất nếp; túi chéo sâu hai bên tiện dụng.
- Điểm nổi bật: Ly gân giữa may cố định bền mãi theo thời gian, lưng thun co giãn thoải mái tuyệt đối, tôn chân thẳng tắp.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Co Giãn Cao Cấp: 72% Polyester, 23% Rayon, 5% Spandex
- Đặc tính: Độ đàn hồi cực tốt, mềm mại, thoáng khí, chống nhăn tối đa và giữ màu sắc tươi mới sau nhiều lần giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi dáng ôm và áo khoác cardigan nhẹ nhàng.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun polo hoặc áo dệt kim ngắn tay và giày búp bê thanh lịch.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy thoải mái ở nhiệt độ thường.
- Không cần là ủi nhiều nhờ đường ly gân may nổi cố định.
- Phơi trong bóng râm.', 'Vải Tuytxi Co Giãn Cao Cấp: 72% Polyester, 23% Rayon, 5% Spandex', 'SUONG_VUA', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xanh navy", "hex": "#403F42", "share": 0.428}, {"name": "nâu", "hex": "#49494E", "share": 0.372}, {"name": "đen", "hex": "#302F33", "share": 0.128}, {"name": "kem", "hex": "#D9D7D4", "share": 0.072}]]', 'catalog-processing/products/w-quan-Dai-Nu-Lung-Thun-Ly-Gan-Giua-Form-Straight/w-quan-Dai-Nu-Lung-Thun-Ly-Gan-Giua-Form-Straight--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000065', 'DM000028', 'QUẦN SMART PANTS DÁNG RỘNG ỐNG SUÔNG', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Smart Pants Cao Cấp
- Phom dáng (Fit): Form Relaxed Straight (Dáng suông rộng thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 2 chiều thoải mái

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Dòng quần Smart Pants cao cấp tại YoFaSo Shop là sự hội tụ tinh hoa của công nghệ may mặc hiện đại: phom dáng âu phục thanh lịch kết hợp cùng cạp chun co giãn thông minh không lộ ngấn. Thiết kế ống suông rộng mang lại vẻ ngoài thời thượng, trẻ trung và sự thoải mái vô song cho ngày làm việc năng động.

- Thiết kế cổ & tay: Cạp cao tích hợp chun co giãn mềm mại phía sau; ống suông buông rủ dài thanh thoát.
- Chi tiết phụ liệu & điểm nhấn: Mặt trước thiết kế cúc cài và đỉa quần chỉn chu; đường ly ủi sắc nét; chất vải rủ nhẹ tự nhiên.
- Điểm nổi bật: Công nghệ cạp thun Smart Pants ẩn bên trong, chống nhăn hiệu quả sau khi ngồi nhiều, phom suông hack dáng.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Dệt Smart Pants Cao Cấp: 68% Polyester, 28% Rayon, 4% Spandex
- Đặc tính: Vải mềm mượt mát mịn, có độ co giãn 2 chiều, hạn chế tối đa độ nhăn nhàu và giữ nếp ly bền lâu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi lụa công sở và giày gót nhọn cổ điển thanh lịch.
- Phong cách trẻ trung / Dạo phố: Kết hợp với áo thun trơn basic và giày sneaker cho set đồ smart-casual trẻ trung.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt êm dịu.
- Không sấy ở nhiệt độ cao.
- Treo móc kẹp để nếp ly quần luôn thẳng tắp.', 'Vải Dệt Smart Pants Cao Cấp: 68% Polyester, 28% Rayon, 4% Spandex', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xanh navy", "hex": "#3B3F40", "share": 0.74}, {"name": "đen", "hex": "#2F3133", "share": 0.26}], [{"name": "đen", "hex": "#2C2C2B", "share": 1.0}], [{"name": "trắng", "hex": "#F1F0EA", "share": 1.0}], [{"name": "xanh mint", "hex": "#ACADAF", "share": 0.801}, {"name": "xám", "hex": "#969799", "share": 0.199}]]', 'catalog-processing/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000066', 'DM000028', 'QUẦN DÀI XẾP LY ỐNG CONG BARREL', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nữ
- Dòng sản phẩm: Quần Tây Ống Cong Barrel
- Phom dáng (Fit): Form Barrel Leg (Ống cong hình thùng xếp ly)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần tây phá cách đầy ấn tượng với cấu trúc xếp ly sâu ở cạp quần kết hợp đường cắt uốn cong hình thùng (Barrel) dọc hai bên sườn. Sự kết hợp giữa kỹ thuật may đo âu phục đỉnh cao và phong cách thời trang đương đại mang đến vẻ ngoài cá tính, quyền lực cho quý cô hiện đại.

- Thiết kế cổ & tay: Cạp cao thắt eo; hai bên cạp xếp nếp ly sâu tạo độ phồng cấu trúc quanh hông.
- Chi tiết phụ liệu & điểm nhấn: Đường may rã rập uốn cong ôm gọn dần về gấu quần; túi xéo sâu và đỉa thắt lưng bản to cá tính.
- Điểm nổi bật: Phom dáng Barrel độc đáo che giấu mọi khuyết điểm chân, tôn eo thon hông nở, đường nét thời trang cao cấp.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Dày Dặn Đứng Phom: 76% Polyester, 20% Rayon, 4% Spandex
- Đặc tính: Mặt vải đanh chắc, giữ nguyên form dáng cong Barrel chuẩn mực sau nhiều lần mặc và giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng áo sơ mi dáng ôm hoặc áo blouse cổ nơ và giày gót nhọn sang trọng.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo croptop ôm sát hoặc áo thun len tăm và bốt cao cổ sành điệu.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở chế độ nhẹ, ưu tiên dùng túi giặt.
- Treo kẹp cạp quần để giữ phom dáng xếp ly sâu.
- Là ủi ở nhiệt độ trung bình.', 'Vải Tuytxi Dày Dặn Đứng Phom: 76% Polyester, 20% Rayon, 4% Spandex', 'RONG_OVERSIZE', 'CAP_CAO', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "nâu", "hex": "#54433D", "share": 0.807}, {"name": "đen", "hex": "#281E1B", "share": 0.193}], [{"name": "đen", "hex": "#222223", "share": 0.721}, {"name": "xanh navy", "hex": "#353435", "share": 0.279}]]', 'catalog-processing/products/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000067', 'DM000008', 'ÁO VEST NAM KẺ Ô FITTED', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Vest / Blazer Nam
- Phom dáng (Fit): Form Fitted (Dáng ôm vừa vặn tôn bờ vai)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo vest nam cao cấp với họa tiết kẻ ô Windowpane cổ điển mang lại vẻ ngoài lịch lãm, quyền lực và đậm chất quý ông. Thiết kế phom Fitted ôm vừa vặn bờ vai và tôn vòng ngực vạm vỡ, là lựa chọn chuẩn mực cho những sự kiện quan trọng, buổi ký kết hợp đồng hay môi trường công sở chuyên nghiệp.

- Thiết kế cổ & tay: Cổ hai ve nhọn (Peak Lapel) sắc nét quyền lực; tay dài có 4 khuy đính măng séc tinh xảo.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết kẻ ô dệt chỉ chìm tinh tế; 2 cúc cài kim loại bọc sang trọng; hai túi nắp phẳng phiu hai bên hông.
- Điểm nổi bật: Cấu trúc đệm vai êm ái định hình phom vest chuẩn châu Âu, lớp lót lụa cao cấp thoáng khí, chống nhăn tối ưu.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Wool Pha Cao Cấp: 65% Polyester, 30% Rayon, 5% Spandex
- Đặc tính: Độ đanh chắc hoàn hảo, bề mặt vải mịn mượt, giữ phom đứng dáng suốt cả ngày làm việc.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi trắng, cà vạt lụa và quần âu đồng bộ cho diện mạo doanh nhân thành đạt.
- Phong cách trẻ trung / Dạo phố: Kết hợp áo thun cổ tròn bên trong cùng quần jeans tối màu và giày tây Chelsea boots lịch lãm.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Khuyến khích giặt khô chuyên nghiệp để giữ cấu trúc dựng form vai.
- Treo bằng móc vest có bản vai dày bằng gỗ.
- Ủi bằng bàn là hơi nước đứng.', 'Vải Tuytxi Wool Pha Cao Cấp: 65% Polyester, 30% Rayon, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'KE_CARO', 'upper_body', 'long_sleeved_shirt', '[[{"name": "nâu", "hex": "#565354", "share": 0.336}, {"name": "xanh navy", "hex": "#423F40", "share": 0.303}, {"name": "xám", "hex": "#6E6A6D", "share": 0.184}, {"name": "đen", "hex": "#2D2C2D", "share": 0.178}]]', 'catalog-processing/products/m-ao-vest-nam-ke-o-Fitted/m-ao-vest-nam-ke-o-Fitted--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000068', 'DM000008', 'ÁO VEST NAM CAO CẤP FORM FITTED', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Vest Nam Doanh Nhân
- Phom dáng (Fit): Form Fitted (Dáng ôm vừa vặn)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc áo vest cao cấp tôn vinh phong thái đỉnh đạc và sự tự tin của phái mạnh. Đường cắt may thủ công tỉ mỉ ôm sát đường nét cơ thể nam giới, kết hợp ve áo cổ điển mang đến vẻ ngoài sang trọng, chỉn chu trong mọi hoàn cảnh xuất hiện.

- Thiết kế cổ & tay: Cổ ve chữ K (Notch Lapel) thanh lịch; tay dài với hàng khuy măng séc xếp chồng tinh tế.
- Chi tiết phụ liệu & điểm nhấn: Cúc cài đơn 2 nút; túi ngực mổ cơi cài khăn vuông pocket square; túi hông có nắp tiện dụng.
- Điểm nổi bật: Thiết kế phom ôm tôn dáng ngực nở eo thon, lót trong bằng lụa satin êm mát, không gây bức bí.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Cao Cấp: 70% Polyester, 27% Rayon, 3% Spandex
- Đặc tính: Dày dặn, chống nhăn nhàu vượt trội, giữ nguyên phom dáng chuẩn mực sau nhiều lần sử dụng.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc cùng sơ mi xanh nhạt, quần tây âu đen và giày Oxford da bóng.
- Phong cách trẻ trung / Dạo phố: Khoác ngoài áo polo dệt kim và quần kaki chinos ống đứng cho buổi gặp gỡ đối tác thân mật.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt khô chuyên dụng, không giặt nước thông thường.
- Tránh gấp nếp làm hỏng mùng ép ngực áo.
- Bảo quản trong túi bọc vest chuyên dụng.', 'Vải Tuytxi Cao Cấp: 70% Polyester, 27% Rayon, 3% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "đen", "hex": "#23212C", "share": 1.0}], [{"name": "be", "hex": "#C3C0C1", "share": 0.829}, {"name": "xanh mint", "hex": "#A7A4A6", "share": 0.097}, {"name": "xám", "hex": "#88828C", "share": 0.075}], [{"name": "đen", "hex": "#181818", "share": 1.0}], [{"name": "be", "hex": "#D6CAC5", "share": 0.537}, {"name": "kem", "hex": "#E6DCD8", "share": 0.463}]]', 'catalog-processing/products/m-ao-Vest-Nam-Cao-Cap-Form-Fitted/m-ao-Vest-Nam-Cao-Cap-Form-Fitted--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000069', 'DM000008', 'ÁO VEST BLAZER DENIM NAM DARK NAVY FORM REGULAR', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Blazer Denim Nam
- Phom dáng (Fit): Form Regular (Phom suông vừa hiện đại)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Sự phá cách đầy lôi cuốn giữa phong cách âu phục lịch lãm và chất liệu denim bụi bặm, phóng khoáng. Tông màu xanh dark navy trầm ấm mang lại diện mạo nam tính, trẻ trung và mới lạ, thích hợp cho những chàng trai yêu thích sự sáng tạo và phong cách smart-casual hiện đại.

- Thiết kế cổ & tay: Cổ hai ve kinh điển; tay dài cài cúc đồng mạ xước mang hơi hướng vintage.
- Chi tiết phụ liệu & điểm nhấn: Đường chỉ may may trần màu vàng đồng đặc trưng của denim; túi ốp ngoài phong cách blazer đương đại.
- Điểm nổi bật: Chất liệu denim dệt tinh xảo đứng phom, màu xanh navy sang trọng, tạo phong cách khác biệt nổi bật.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Cotton Denim Cao Cấp
- Đặc tính: Dày dặn, thoáng khí, bề mặt wash màu tự nhiên bền đẹp, càng mặc lâu chất vải càng mềm mượt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Khoác ngoài áo sơ mi trắng, thắt cà vạt knit và quần kaki màu be thanh lịch.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun trắng cổ tròn, quần jeans đen và giày da derby hoặc sneaker trắng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay hoặc giặt máy chế độ nhẹ nước lạnh.
- Lộn mặt trái khi giặt để giữ màu xanh dark navy bền lâu.
- Ủi mặt trái ở nhiệt độ thích hợp cho cotton.', '100% Cotton Denim Cao Cấp', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_outwear', '[[{"name": "đen", "hex": "#21222D", "share": 1.0}]]', 'catalog-processing/products/m-ao-Vest-Blazer-Denim-Nam-Dark-Navy-Form-Regular/m-ao-Vest-Blazer-Denim-Nam-Dark-Navy-Form-Regular--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000070', 'DM000008', 'ÁO BLAZER NAM KNITTING FORM REGULAR', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Blazer Dệt Kim Co Giãn
- Phom dáng (Fit): Form Regular (Dáng suông vừa vặn tự nhiên)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Dòng blazer dệt kim (Knitted Blazer) là giải pháp hoàn hảo cho quý ông hiện đại: giữ trọn vẻ lịch lãm của áo vest nhưng đem lại cảm giác thoải mái, co giãn linh hoạt hệt như một chiếc áo dệt kim mỏng nhẹ. Bạn có thể thoải mái lái xe, di chuyển máy bay hay ngồi làm việc suốt 8 tiếng mà không hề có cảm giác gò bó.

- Thiết kế cổ & tay: Cổ ve mềm mại không đệm cứng; tay dài dệt ôm vừa vặn cử động linh hoạt.
- Chi tiết phụ liệu & điểm nhấn: Cấu trúc dệt kim không mùng ép cứng nhắc; 2 túi ốp tiện dụng phía trước; cúc cài sừng tự nhiên.
- Điểm nổi bật: Co giãn 4 chiều tuyệt đối, chống nhăn nhàu tự nhiên gấp gọn vào vali không lo mất nếp, thoáng khí vượt trội.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Dệt Kim Knitting Cao Cấp: 60% Viscose, 35% Polyamide, 5% Spandex
- Đặc tính: Mềm mượt, mặt dệt đanh mịn không xù lông, đàn hồi vượt trội và thấm hút mồ hôi tốt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi không nhăn và quần tây âu cho những chuyến công tác dài ngày.
- Phong cách trẻ trung / Dạo phố: Mặc cùng áo thun cổ lọ mỏng hoặc áo thun trơn và quần chinos xắn gấu năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở chế độ giặt nhẹ nước lạnh với túi giặt.
- Không vắt xoắn mạnh, phơi phẳng trên mặt phẳng hoặc móc áo đệm.
- Ủi bằng bàn là hơi nước ở nhiệt độ vừa.', 'Vải Dệt Kim Knitting Cao Cấp: 60% Viscose, 35% Polyamide, 5% Spandex', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_outwear', '[[{"name": "kem", "hex": "#EAD7C5", "share": 0.525}, {"name": "be", "hex": "#E1CAB9", "share": 0.475}]]', 'catalog-processing/products/m-ao-blazer-nam-knitting-form-regular/m-ao-blazer-nam-knitting-form-regular--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000071', 'DM000008', 'ÁO BLAZER NAM DỆT JACQUARD ĐỘT CHỈ FORM FITTED', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Blazer Cao Cấp
- Phom dáng (Fit): Form Fitted (Phom ôm vóc dáng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Đỉnh cao của nghệ thuật may đo trang phục nam với chất vải dệt Jacquard họa tiết hoa văn chìm sang trọng kết hợp đường đột chỉ thủ công tinh xảo viền quanh ve áo. Từng chi tiết nhỏ đều toát lên đẳng cấp quý tộc và sự tỉ mỉ, giúp phái mạnh luôn nổi bật trong các buổi tiệc dạ hội trang trọng.

- Thiết kế cổ & tay: Ve áo cổ điển viền đường đột chỉ Pick Stitching thủ công sắc sảo; tay dài đính 4 khuy sang trọng.
- Chi tiết phụ liệu & điểm nhấn: Hoa văn dệt Jacquard ánh chìm huyền bí; túi mổ có nắp chỉn chu; xẻ tà đôi phía sau tôn dáng mông.
- Điểm nổi bật: Chi tiết đột chỉ thủ công đắt giá, hoa văn Jacquard tinh tế, tôn vinh khí chất lịch lãm của quý ông thượng lưu.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Dệt Jacquard Thượng Hạng: 72% Polyester, 25% Rayon, 3% Spandex
- Đặc tính: Dày dặn, độ bóng nhẹ sang trọng dưới ánh đèn tiệc, không bai dão và chống nhăn tối ưu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi măng séc đúp (French cuff), quần âu đen và giày tây da bóng.
- Phong cách trẻ trung / Dạo phố: Kết hợp với quần âu trắng/be và giày loafer da lộn cho buổi tiệc tối lãng mạn.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Khuyến khích giặt khô chuyên nghiệp.
- Không để vật nhọn cọ xát làm xước sợi dệt Jacquard.
- Bảo quản bằng móc treo vest chuyên dụng.', 'Vải Dệt Jacquard Thượng Hạng: 72% Polyester, 25% Rayon, 3% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "xanh navy", "hex": "#2C303F", "share": 0.891}, {"name": "đen", "hex": "#191F2A", "share": 0.109}], [{"name": "be", "hex": "#B9B9B9", "share": 0.632}, {"name": "xanh mint", "hex": "#A9A9A9", "share": 0.285}, {"name": "xám", "hex": "#888789", "share": 0.083}], [{"name": "kem", "hex": "#DDD3CD", "share": 0.568}, {"name": "be", "hex": "#D1C7BF", "share": 0.432}], [{"name": "đen", "hex": "#131313", "share": 1.0}]]', 'catalog-processing/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000072', 'DM000009', 'ÁO LEN CỔ BẺ TAY DÀI', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Len Nam Cổ Bẻ Polo
- Phom dáng (Fit): Form Regular (Phom suông vừa nam tính)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn đàn hồi tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo len cổ bẻ polo mang đến sự kết hợp hoàn hảo giữa nét đứng đắn lịch thiệp và vẻ trẻ trung, phóng khoáng của nam giới. Chất len dệt êm ái giữ ấm nhẹ nhàng, là món đồ đa năng lý tưởng cho tiết trời se lạnh mùa thu đông.

- Thiết kế cổ & tay: Cổ bẻ dệt bo tinh tế cài nút; tay dài có cổ tay bo thun gân ôm vừa vặn.
- Chi tiết phụ liệu & điểm nhấn: Trụ cổ đính 3 cúc cài sang trọng; gấu áo bo dệt đàn hồi giữ phom gọn gàng.
- Điểm nổi bật: Chất len dệt mềm mại không gây ngứa dặm cổ, giữ nhiệt tốt, phom áo chuẩn mực tôn vóc dáng nam tính.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Sợi Len Dệt Cotton Blend: 60% Cotton, 40% Acrylic
- Đặc tính: Thấm hút mồ hôi thoáng khí, không xù lông hay bai dão sau nhiều lần giặt, giữ ấm nhẹ nhàng.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần âu ủi ly và giày da derby cho ngày làm việc mùa thu đông ấm áp.
- Phong cách trẻ trung / Dạo phố: Mặc cùng quần jeans ống đứng và áo khoác da hoặc măng tô bên ngoài.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay nước mát với nước giặt len dịu nhẹ.
- Không vắt xoắn, ép ráo nước bằng khăn và phơi phẳng.
- Gấp gọn gàng khi cất trong tủ đồ.', 'Sợi Len Dệt Cotton Blend: 60% Cotton, 40% Acrylic', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "xám", "hex": "#72757F", "share": 0.768}, {"name": "nâu", "hex": "#595D66", "share": 0.232}], [{"name": "be", "hex": "#CDC8BC", "share": 1.0}]]', 'catalog-processing/products/m-ao-len-co-be-tay-dai/m-ao-len-co-be-tay-dai--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000073', 'DM000009', 'ÁO POLO LEN BASIC THÊU LOGO NGỰC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Polo Len Dệt Kim Nam
- Phom dáng (Fit): Form Regular (Vừa vặn thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo Polo len basic được pha sợi cellulose tự nhiên hòa quyện giữa cảm giác thoải mái tuyệt đối và vẻ đẹp chuẩn mực của thời trang nam. Chi tiết thêu logo YoFaSo sắc nét trước ngực áo tạo điểm nhấn tinh tế khẳng định phong cách thời trang chỉn chu của người mặc.

- Thiết kế cổ & tay: Cổ polo dệt bo chắc chắn; cộc tay hoặc tay dài bo nhẹ nam tính.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết thêu logo YoFaSo sắc sảo trên ngực trái; hàng khuy cài cổ đồng màu áo tỉ mỉ.
- Điểm nổi bật: Sợi cellulose tự nhiên mát dịu, bề mặt len đanh mịn sang trọng, không xù lông và kháng khuẩn tốt.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Sợi Dệt Tự Nhiên Cao Cấp: 55% Cotton, 35% Cellulose Rayon, 10% Spandex
- Đặc tính: Mềm mượt, thoáng khí vượt trội, thấm hút mồ hôi và có độ đàn hồi tự nhiên rất êm ái.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần tây âu ống suông hoặc quần kaki chinos và giày loafer da.
- Phong cách trẻ trung / Dạo phố: Kết hợp cùng quần short kaki hoặc quần jeans ống đứng dạo phố năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở chế độ giặt nhẹ nước lạnh với túi giặt.
- Lộn mặt trái khi phơi, tránh ánh nắng trực tiếp gay gắt.
- Ủi mặt trái ở nhiệt độ vừa.', 'Sợi Dệt Tự Nhiên Cao Cấp: 55% Cotton, 35% Cellulose Rayon, 10% Spandex', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'IN_HINH', 'upper_body', 'short_sleeved_shirt', '[[{"name": "đen", "hex": "#181C29", "share": 1.0}], [{"name": "be", "hex": "#DDCBBB", "share": 0.607}, {"name": "kem", "hex": "#EEDFCE", "share": 0.393}]]', 'catalog-processing/products/m-ao-Polo-len-basic-theu-logo-nguc/m-ao-Polo-len-basic-theu-logo-nguc--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000074', 'DM000009', 'ÁO DỆT KIM TAY NGẮN NAM CỔ TRÒN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Thun Dệt Kim Nam
- Phom dáng (Fit): Form Fitted (Dáng ôm vừa vặn tôn cơ bắp)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo dệt kim tay ngắn là xu hướng thời trang nam mùa hè thu được yêu thích nhất hiện nay. Thay thế chiếc áo thun cotton đơn điệu bằng chất liệu dệt kim tinh xảo giúp diện mạo chàng trở nên sang trọng, đĩnh đạc và cuốn hút hơn gấp bội phần.

- Thiết kế cổ & tay: Cổ tròn dệt bo gân dày dặn; cộc tay ngắn ôm nhẹ bắp tay vạm vỡ.
- Chi tiết phụ liệu & điểm nhấn: Đường dệt họa tiết tăm mịn đều đặn; gấu áo bo thun nhẹ ôm hông gọn gàng.
- Điểm nổi bật: Tôn bờ vai và cơ bắp nam tính, bề mặt dệt kim sang trọng, thoáng mát mẻ suốt cả ngày.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Dệt Kim Sợi Viscose: 70% Viscose, 30% Polyamide
- Đặc tính: Mềm mượt, mát lạnh khi chạm vào da, thấm hút mồ hôi tốt và có độ đàn hồi co giãn cực cao.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc trong áo blazer hoặc vest công sở mang lại phong thái smart-casual trẻ trung.
- Phong cách trẻ trung / Dạo phố: Phối cùng quần tây trắng hoặc quần kaki màu olive và giày sneaker tối giản.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nước mát, không ngâm lâu trong hóa chất tẩy mạnh.
- Phơi ngang giá phơi trong bóng râm.
- Là ủi ở nhiệt độ thấp.', 'Vải Dệt Kim Sợi Viscose: 70% Viscose, 30% Polyamide', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "be", "hex": "#DDCAB6", "share": 0.545}, {"name": "kem", "hex": "#ECE0D1", "share": 0.323}, {"name": "đỏ đô", "hex": "#7C161D", "share": 0.132}]]', 'catalog-processing/products/m-ao-det-kim-tay-ngan-nam-co-tron/m-ao-det-kim-tay-ngan-nam-co-tron--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000075', 'DM000009', 'ÁO LEN MERINO CỔ TRÒN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Len Lông Cừu Merino Thượng Hạng
- Phom dáng (Fit): Form Regular (Phom suông vừa vặn chuẩn mực)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tự nhiên tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Được dệt từ 100% sợi len lông cừu Merino tự nhiên siêu mảnh, chiếc áo len mang đến độ mềm mại tột bậc và khả năng điều hòa thân nhiệt thông minh: ấm áp khi trời lạnh và thoáng mát khi nhiệt độ tăng. Đây là món đồ đầu tư xứng tầm cho tủ đồ của quý ông sành điệu.

- Thiết kế cổ & tay: Cổ tròn dệt bo kinh điển; tay dài bo thun giữ ấm cổ tay.
- Chi tiết phụ liệu & điểm nhấn: Đường may vai phẳng êm ái không cọ xát; logo YoFaSo đính kim loại tinh tế ở gấu áo.
- Điểm nổi bật: 100% Extra Fine Merino Wool siêu mịn màng, không gây châm chích ngứa ngáy, khử mùi tự nhiên vượt trội.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Len Lông Cừu Merino Tự Nhiên (Extra Fine Merino Wool)
- Đặc tính: Sợi len siêu mảnh chỉ 19.5 micron, siêu êm dịu, giữ nhiệt ấm áp gấp nhiều lần len thường mà nhẹ tênh.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc bên ngoài áo sơ mi có cổ để lộ ve cổ áo sơ mi kết hợp cùng quần âu ủi ly.
- Phong cách trẻ trung / Dạo phố: Mặc độc lập cùng quần jeans tối màu và áo khoác bomber ấm áp dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay bằng nước lạnh với dầu gội hoặc nước giặt đồ len chuyên biệt.
- Không vắt xoắn, thấm ráo nước bằng khăn bông và phơi phẳng.
- Có thể giặt máy ở chu trình giặt len riêng biệt với túi giặt.', '100% Len Lông Cừu Merino Tự Nhiên (Extra Fine Merino Wool)', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_DANG_DAI', 'IN_HINH', 'upper_body', 'long_sleeved_shirt', '[[{"name": "nâu", "hex": "#625251", "share": 1.0}], [{"name": "nâu", "hex": "#4D564D", "share": 0.759}, {"name": "xám", "hex": "#5E675E", "share": 0.241}], [{"name": "nâu", "hex": "#58595F", "share": 1.0}], [{"name": "đỏ", "hex": "#B1313E", "share": 1.0}], [{"name": "xanh dương", "hex": "#4A5B74", "share": 1.0}]]', 'catalog-processing/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000076', 'DM000009', 'ÁO CARDIGAN CỔ SƠ MI VẢI MERINO PHA ACRYLIC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Cardigan Nam Có Cổ
- Phom dáng (Fit): Form Regular (Vừa vặn thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc áo cardigan kết hợp cổ sơ mi độc đáo mang phong cách thời trang châu Âu thanh lịch và cổ điển. Thiết kế hàng cúc cài phía trước kết hợp chất len Merino pha Acrylic mềm ấm giúp chàng dễ dàng mặc đơn lẻ hoặc khoác ngoài áo thun, đem lại vẻ ngoài đầy lãng tử.

- Thiết kế cổ & tay: Cổ áo bẻ kiểu sơ mi dệt bo cứng cáp; tay dài bo gân gọn gàng.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc cài giả sừng cổ điển sang trọng; hai túi mổ nhỏ tiện dụng phía trước.
- Điểm nổi bật: Thiết kế cổ sơ mi kết hợp cardigan mới lạ, chất liệu len pha bền bỉ không bai dão hay xù lông.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Len Merino Pha Acrylic: 50% Merino Wool, 50% Acrylic
- Đặc tính: Ấm áp, dày dặn vừa phải, không bai dão sau nhiều lần giặt, mềm mịn và dễ bảo quản hơn len nguyên chất.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Đóng cúc phối cùng quần tây âu và giày tây oxford cho ngày làm việc mùa đông.
- Phong cách trẻ trung / Dạo phố: Mở cúc khoác ngoài áo thun trắng, phối cùng quần jeans và giày bốt da phong trần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước mát chế độ nhẹ nhàng.
- Tránh sấy khô ở nhiệt độ cao.
- Phơi trên mặt phẳng nơi thoáng mát.', 'Vải Len Merino Pha Acrylic: 50% Merino Wool, 50% Acrylic', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "xanh navy", "hex": "#353C49", "share": 0.686}, {"name": "nâu", "hex": "#484F5B", "share": 0.2}, {"name": "đen", "hex": "#222836", "share": 0.114}], [{"name": "nâu", "hex": "#47463A", "share": 0.565}, {"name": "đen", "hex": "#333329", "share": 0.435}], [{"name": "xanh navy", "hex": "#3B3C3E", "share": 0.71}, {"name": "nâu", "hex": "#4D4F50", "share": 0.182}, {"name": "đen", "hex": "#28292B", "share": 0.108}]]', 'catalog-processing/products/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000077', 'DM000010', 'ÁO NỈ TRƠN BASIC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Sweatshirt / Nỉ Cổ Tròn
- Phom dáng (Fit): Form Regular / Slimfit (Vừa vặn tôn dáng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo nỉ nam dài tay trơn basic là món đồ quốc dân không thể thiếu trong mùa thu đông. Chất nỉ cao cấp đanh mịn, không bai xù mang lại cảm giác ấm áp và phong cách trẻ trung, năng động, dễ dàng phối cùng mọi trang phục thường ngày.

- Thiết kế cổ & tay: Cổ tròn dệt bo gân dày dặn; tay dài bo thun ôm cổ tay cản gió lạnh.
- Chi tiết phụ liệu & điểm nhấn: Đường may trần chỉ kép bền bỉ; gấu áo bo thun giữ phom áo luôn gọn gàng.
- Điểm nổi bật: Chất nỉ dày dặn ấm áp, không bai dão, không xù lông sau khi giặt, màu sắc cơ bản dễ phối đồ.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ Da Cá Cao Cấp: 65% Cotton, 35% Polyester
- Đặc tính: Mặt ngoài mịn đanh, mặt trong dệt vòng chân cua thoáng khí và giữ ấm cơ thể hiệu quả.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc trong áo vest dạ cùng quần âu tối màu cho phong cách mùa đông năng động.
- Phong cách trẻ trung / Dạo phố: Kết hợp quần jeans ống suông hoặc quần jogger nỉ và giày thể thao cho ngày dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình thông thường.
- Lộn mặt trái khi giặt và phơi để giữ màu áo luôn mới.
- Không dùng thuốc tẩy mạnh.', 'Vải Nỉ Da Cá Cao Cấp: 65% Cotton, 35% Polyester', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "trắng", "hex": "#EFEAE4", "share": 0.416}, {"name": "kem", "hex": "#E2DBD5", "share": 0.322}, {"name": "be", "hex": "#D7D1C9", "share": 0.262}], [{"name": "xanh navy", "hex": "#363B42", "share": 0.408}, {"name": "đen", "hex": "#23292D", "share": 0.287}, {"name": "nâu", "hex": "#4A4F55", "share": 0.219}, {"name": "xám", "hex": "#686E74", "share": 0.087}], [{"name": "đen", "hex": "#181C2C", "share": 1.0}], [{"name": "đen", "hex": "#151515", "share": 1.0}]]', 'catalog-processing/products/m-ao-ni-tron-basic/m-ao-ni-tron-basic--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000078', 'DM000010', 'ÁO NỈ CAN PHỐI TAY', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Nỉ Thể Thao Nam
- Phom dáng (Fit): Form Regular (Phom dáng khỏe khoắn)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo nỉ thể thao tạo điểm nhấn với các đường can phối mảng màu tương phản chạy dọc hai cánh tay, mang lại phong thái khỏe khoắn và năng động đầy cuốn hút. Chất nỉ đẹp không bai xù giữ ấm cơ thể tối ưu trong những buổi tập luyện hay dạo phố ngày lạnh.

- Thiết kế cổ & tay: Cổ tròn bo thun thể thao; tay dài phối mảng màu can sườn sắc nét.
- Chi tiết phụ liệu & điểm nhấn: Đường may can phối phẳng êm ái không cọ xát da; bo cổ tay và gấu áo dày dặn.
- Điểm nổi bật: Thiết kế can phối tay đậm chất thể thao, chất nỉ dày ấm, giữ phom áo bền bỉ theo thời gian.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ Thể Thao Cao Cấp: 70% Cotton, 30% Polyester
- Đặc tính: Độ bền cao, hạn chế bám bụi, giữ nhiệt tốt và co giãn thoải mái khi vận động mạnh.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo khoác gile phao bên ngoài và quần kaki ống đứng.
- Phong cách trẻ trung / Dạo phố: Kết hợp cùng quần jogger thể thao và giày chạy bộ cho set đồ workout đầy năng lượng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh, không ngâm lâu trong xà phòng tẩy.
- Phơi nơi thoáng gió tự nhiên.
- Ủi mặt trái ở nhiệt độ vừa.', 'Vải Nỉ Thể Thao Cao Cấp: 70% Cotton, 30% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "đen", "hex": "#0E111E", "share": 0.774}, {"name": "xanh navy", "hex": "#282B39", "share": 0.226}], [{"name": "nâu", "hex": "#5D504A", "share": 0.33}, {"name": "xám", "hex": "#81736E", "share": 0.251}, {"name": "đen", "hex": "#2B1F1A", "share": 0.185}, {"name": "xám", "hex": "#A99D97", "share": 0.152}, {"name": "be", "hex": "#DCD1CC", "share": 0.081}], [{"name": "xám", "hex": "#8C8B88", "share": 0.272}, {"name": "nâu", "hex": "#63625F", "share": 0.231}, {"name": "be", "hex": "#B7B6B3", "share": 0.186}, {"name": "trắng", "hex": "#EBEAE8", "share": 0.164}, {"name": "đen", "hex": "#2B2A28", "share": 0.147}], [{"name": "đen", "hex": "#2C2E34", "share": 0.363}, {"name": "đen", "hex": "#0A0B0F", "share": 0.321}, {"name": "nâu", "hex": "#515358", "share": 0.22}, {"name": "xám", "hex": "#7E8085", "share": 0.095}], [{"name": "trắng", "hex": "#F2EDE9", "share": 0.534}, {"name": "be", "hex": "#CAC3BF", "share": 0.466}]]', 'catalog-processing/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000079', 'DM000010', 'ÁO NỈ HỌA TIẾT THÊU LOGO TINH TẾ', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Nỉ Nam Thời Trang
- Phom dáng (Fit): Form Regular Fit (Thoải mái trẻ trung)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo nỉ họa tiết thêu logo nghệ thuật với hình thêu tinh xảo kết hợp phom Regular Fit thoải mái và trẻ trung. Không chỉ có khả năng giữ ấm cơ thể trong những ngày gió mùa, chiếc áo còn là tuyên ngôn phong cách thời trang lịch lãm, hiện đại của phái mạnh.

- Thiết kế cổ & tay: Cổ tròn dệt bo cổ điển; tay dài bo chun gọn gàng giữ ấm cổ tay.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết thêu logo nghệ thuật độc quyền YoFaSo sắc nét trước ngực; may viền tỉ mỉ từng đường chỉ.
- Điểm nổi bật: Chi tiết thêu nổi bật sang trọng, chất nỉ êm ái không xù, phom áo chuẩn mực tôn vóc dáng.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ Cotton Chân Cua: 65% Cotton, 35% Polyester
- Đặc tính: Vải mềm mại, thấm hút tốt, không bí bách và giữ nhiệt ấm áp trong tiết trời thu đông.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi trắng bên trong để lộ ve cổ áo sơ mi lịch sự cùng quần âu.
- Phong cách trẻ trung / Dạo phố: Mix cùng quần jeans rách nhẹ hoặc quần short nỉ và giày sneaker dạo phố cuối tuần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay hoặc giặt máy nhẹ nhàng với nước mát.
- Không chà bàn chải lên vị trí hình thêu.
- Ủi mặt trái áo ở nhiệt độ thấp.', 'Vải Nỉ Cotton Chân Cua: 65% Cotton, 35% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'IN_HINH', 'upper_body', 'long_sleeved_shirt', '[[{"name": "kem", "hex": "#E8E0D2", "share": 0.731}, {"name": "trắng", "hex": "#EFE8DC", "share": 0.269}]]', 'catalog-processing/products/m-ao-ni-hoa-tiet-theu-logo-ngua/m-ao-ni-hoa-tiet-theu-logo-ngua--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000080', 'DM000010', 'ÁO SWEATSHIRT NAM TAY DÀI VẢI NỈ FORM FITTED', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Sweatshirt Nam Cao Cấp
- Phom dáng (Fit): Form Fitted (Dáng ôm vừa vặn tôn body)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Áo sweatshirt nam phom Fitted ôm vừa vặn giúp tôn lên bờ vai rộng và vóc dáng vạm vỡ của phái mạnh. Thiết kế tối giản nhưng sắc sảo trong từng đường cắt rã rập, mang lại vẻ ngoài hiện đại, nam tính và tràn đầy sức sống.

- Thiết kế cổ & tay: Cổ tròn dệt bo gân chắc chắn; tay dài ôm nhẹ bắp tay nam tính.
- Chi tiết phụ liệu & điểm nhấn: Đường may rã rập vai chuẩn xác; bo gấu ôm vừa hông giúp tôn dáng lưng chữ V.
- Điểm nổi bật: Phom Fitted tôn dáng cơ bắp, chất nỉ mềm êm ái, co giãn thoải mái cho mọi cử động.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ Da Cá Cotton Cao Cấp: 75% Cotton, 20% Polyester, 5% Spandex
- Đặc tính: Mặt vải đanh mịn không xù lông, co giãn 4 chiều thoải mái và giữ ấm cơ thể tối ưu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Khoác ngoài áo sơ mi kết hợp cùng quần âu ống đứng cho outfit đi làm mùa thu đông.
- Phong cách trẻ trung / Dạo phố: Phối cùng quần jeans đen và giày boots Chelsea da cho diện mạo nam tính cool ngầu.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước mát với đồ cùng tông màu.
- Lộn mặt trái khi giặt và phơi.
- Ủi nhiệt độ trung bình.', 'Vải Nỉ Da Cá Cotton Cao Cấp: 75% Cotton, 20% Polyester, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "trắng", "hex": "#EFE3D7", "share": 0.413}, {"name": "kem", "hex": "#E6D8CA", "share": 0.29}, {"name": "be", "hex": "#D4C3B3", "share": 0.211}, {"name": "be", "hex": "#B7A390", "share": 0.085}], [{"name": "đen", "hex": "#27272B", "share": 1.0}]]', 'catalog-processing/products/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000081', 'DM000010', 'ÁO HOODIE NAM VẢI NỈ CHÂN CUA FORM BOXY', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Hoodie Có Mũ Nam
- Phom dáng (Fit): Form Boxy (Phom rộng vai rơi phóng khoáng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo hoodie nỉ chân cua form Boxy thời thượng mang đậm tinh thần thời trang đường phố (streetwear). Thiết kế vai rơi rộng rãi kết hợp mũ trùm đầu 2 lớp dày dặn đứng phom mang lại vẻ ngoài cực kỳ cá tính, ấm áp và phong cách cho các chàng trai hiện đại.

- Thiết kế cổ & tay: Mũ trùm 2 lớp có dây rút dệt kim loại cao cấp; tay dài phom thụng rộng rãi bo cổ tay gọn gàng.
- Chi tiết phụ liệu & điểm nhấn: Túi kangaroo lớn trước bụng giữ ấm tay và đựng đồ tiện lợi; gấu áo bo thun dày dặn giữ phom Boxy chuẩn xác.
- Điểm nổi bật: Phom Boxy xu hướng quốc tế, mũ trùm 2 lớp đứng form không bị xẹp, chất nỉ chân cua 100% cotton dày ấm.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ Chân Cua 100% Heavy Cotton Cao Cấp
- Đặc tính: Định lượng vải dày dặn 380gsm, cản gió giữ ấm vượt trội, mặt trong dệt vòng cotton êm ái thấm hút mồ hôi.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Khoác áo khoác dạ măng tô dài bên ngoài phối quần âu cho phong cách Hàn Quốc thời thượng.
- Phong cách trẻ trung / Dạo phố: Kết hợp cùng quần jeans ống rộng, quần túi hộp cargo và giày sneaker hầm hố dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt thường.
- Không sấy khô nhiệt độ cao để tránh làm co rút sợi cotton.
- Phơi trên móc áo bản to nơi thoáng gió.', 'Vải Nỉ Chân Cua 100% Heavy Cotton Cao Cấp', 'RONG_OVERSIZE', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "be", "hex": "#D0C2B0", "share": 0.358}, {"name": "kem", "hex": "#E3D8C9", "share": 0.355}, {"name": "trắng", "hex": "#EDE5D6", "share": 0.288}]]', 'catalog-processing/products/m-ao-Hoodie-Nam-Vai-Ni-Chan-Cua-Fom-Boxy/m-ao-Hoodie-Nam-Vai-Ni-Chan-Cua-Fom-Boxy--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000082', 'DM000011', 'ÁO POLO NAM TRƠN BO KẺ SILK TOUCH CO GIÃN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Polo Nam Công Nghệ Silk Touch
- Phom dáng (Fit): Form Slimfit / Regular (Dáng ôm vừa vặn tôn dáng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều Easy Stretch vượt trội

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc áo polo công nghệ Silk Touch cao cấp tại YoFaSo Shop là giải pháp hoàn mỹ cho quý ông công sở hiện đại: bề mặt vải xử lý công nghệ chống nhăn No-Wrinkle Surface mướt mịn như lụa, độ co giãn Easy Stretch cực đại và chi tiết bo kẻ Color Rib Trim sắc nét, mang lại phong thái đỉnh đạc, sang trọng suốt cả ngày dài.

- Thiết kế cổ & tay: Cổ dệt bo kẻ Color Rib Trim tinh xảo chống quăn mép; tay ngắn cộc tay ôm vừa bắp tay nam tính.
- Chi tiết phụ liệu & điểm nhấn: Nẹp cổ 3 cúc khắc laser cao cấp; gấu áo xẻ tà nhẹ tạo độ rủ tự nhiên; logo YoFaSo đính kim loại trang trọng.
- Điểm nổi bật: Bề mặt vải công nghệ Silk Touch mịn màng chống nhăn tuyệt đối, co giãn 4 chiều linh hoạt, thoáng khí thấm mồ hôi cực nhanh.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Silk Touch Cao Cấp: 93.2% Polyester, 6.8% Spandex
- Đặc tính: Bề mặt vải láng mịn như lụa, không bao giờ nhăn nhàu, giữ form áo phẳng phiu hoàn hảo sau nhiều lần giặt mà không cần là ủi.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng quần âu ủi ly và giày da Oxford lịch lãm chốn văn phòng.
- Phong cách trẻ trung / Dạo phố: Mặc buông thả tự nhiên cùng quần short kaki hoặc quần jeans ống đứng dạo phố, đánh golf hay gặp gỡ bạn bè.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở nhiệt độ bình thường với đồ có màu tương tự.
- Không sử dụng hóa chất tẩy rửa mạnh.
- Phơi nơi thoáng mát, khô cực nhanh mà không cần ủi lại.', 'Vải Silk Touch Cao Cấp: 93.2% Polyester, 6.8% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'KE_SOC', 'upper_body', 'short_sleeved_shirt', '[[{"name": "đen", "hex": "#1B1D1F", "share": 1.0}], [{"name": "xanh navy", "hex": "#28344E", "share": 0.579}, {"name": "đen", "hex": "#141C2E", "share": 0.421}], [{"name": "trắng", "hex": "#E8E7ED", "share": 0.712}, {"name": "be", "hex": "#CDCCD3", "share": 0.194}, {"name": "đen", "hex": "#232935", "share": 0.093}], [{"name": "xám", "hex": "#736E76", "share": 0.767}, {"name": "nâu", "hex": "#524C53", "share": 0.233}], [{"name": "be", "hex": "#BFBEC2", "share": 0.617}, {"name": "xanh mint", "hex": "#A5A5A9", "share": 0.259}, {"name": "xám", "hex": "#8A898E", "share": 0.124}], [{"name": "đen", "hex": "#32231E", "share": 1.0}], [{"name": "đỏ đô", "hex": "#642434", "share": 0.704}, {"name": "đen", "hex": "#42121D", "share": 0.296}]]', 'catalog-processing/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000083', 'DM000011', 'ÁO POLO KẺ BO TAY', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Polo Thể Thao Nam
- Phom dáng (Fit): Form Regular (Vừa vặn thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo polo nam mang đậm phong cách thể thao thanh lịch với điểm nhấn đường kẻ sọc tinh tế dệt nổi ở bo tay và ve cổ áo. Thiết kế mang lại cảm giác năng động, trẻ trung nhưng vẫn vẹn nguyên nét lịch sự, phù hợp cho mọi hoàn cảnh từ công sở đến sân golf hay dạo phố cuối tuần.

- Thiết kế cổ & tay: Cổ bẻ dệt bo sọc kẻ tương phản; cộc tay viền sọc bo gân ôm nhẹ cánh tay.
- Chi tiết phụ liệu & điểm nhấn: Hàng khuy cài cúc đồng màu áo; đường may trần vai chắc chắn; logo YoFaSo thêu sắc nét trước ngực.
- Điểm nổi bật: Chất vải cá sấu dệt mắt chim thoáng khí tột bậc, bo dệt kẻ sắc nét không quăn mép, phom áo đứng dáng nam tính.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Pique Cotton Cá Sấu Cao Cấp: 95% Cotton, 5% Spandex
- Đặc tính: Mắt dệt tổ ong thông thoáng khí, thấm hút mồ hôi tối đa, co giãn 4 chiều linh hoạt và không bai dão.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần tây âu cạp cao hoặc quần kaki ống suông thanh lịch.
- Phong cách trẻ trung / Dạo phố: Mix cùng quần short thể thao và giày sneaker trắng cho buổi chơi golf, tennis hay cà phê.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh, lộn mặt trái khi giặt.
- Không vắt ở tốc độ quá cao để bảo vệ cổ bo kẻ.
- Phơi trong bóng râm thoáng mát.', 'Vải Pique Cotton Cá Sấu Cao Cấp: 95% Cotton, 5% Spandex', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'KE_SOC', 'upper_body', 'short_sleeved_shirt', '[[{"name": "trắng", "hex": "#E9E9E9", "share": 0.816}, {"name": "be", "hex": "#CDCDCD", "share": 0.184}], [{"name": "xám", "hex": "#959899", "share": 0.607}, {"name": "be", "hex": "#B9BEBF", "share": 0.252}, {"name": "xám", "hex": "#666767", "share": 0.141}], [{"name": "xanh navy", "hex": "#262D3F", "share": 0.782}, {"name": "đen", "hex": "#131821", "share": 0.218}]]', 'catalog-processing/products/m-ao-polo-ke-bo-tay/m-ao-polo-ke-bo-tay--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000084', 'DM000011', 'ÁO POLO MONOGRAM IN TRÀN HỌA TIẾT', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Polo Thiết Kế Thời Trang
- Phom dáng (Fit): Form Slimfit (Dáng ôm nhẹ hiện đại)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Khẳng định gu thời trang đẳng cấp với mẫu áo polo in tràn họa tiết Monogram thời thượng. Thiết kế là sự pha trộn tinh tế giữa phong cách xa hoa hiện đại và kiểu dáng polo kinh điển, mang lại diện mạo cuốn hút, sang chảnh và đầy phong độ cho phái mạnh.

- Thiết kế cổ & tay: Cổ bẻ dệt màu trơn tương phản làm nổi bật nền họa tiết; tay ngắn bo viền trơn sắc nét.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết Monogram độc quyền in công nghệ kỹ thuật số sắc nét không bong tróc; cúc cài bóng bẩy sang trọng.
- Điểm nổi bật: Họa tiết Monogram in tràn thời thượng bắt mắt, phom dáng ôm nhẹ tôn vóc dáng, chất vải mượt mà sang trọng.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thun Lụa Cao Cấp: 88% Polyester, 12% Spandex
- Đặc tính: Mềm mượt, mát lạnh, chống nhăn tuyệt đối, kháng bụi bẩn và giữ màu sắc in luôn tươi mới rực rỡ.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần âu đen trơn và giày tây da bóng cho các buổi tiệc tùng, sự kiện gặp gỡ đối tác.
- Phong cách trẻ trung / Dạo phố: Kết hợp quần jeans trắng hoặc quần short tây đen và giày loafer sang chảnh dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở chu trình nhẹ với nước mát.
- Lộn mặt trái khi giặt và phơi để giữ họa tiết in luôn bền màu.
- Ủi mặt trái ở nhiệt độ thấp.', 'Vải Thun Lụa Cao Cấp: 88% Polyester, 12% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'IN_HINH', 'upper_body', 'short_sleeved_shirt', '[[{"name": "đen", "hex": "#1E212C", "share": 0.764}, {"name": "xanh navy", "hex": "#333A47", "share": 0.132}, {"name": "trắng", "hex": "#DEDEDE", "share": 0.104}], [{"name": "trắng", "hex": "#E8E8E8", "share": 0.379}, {"name": "kem", "hex": "#D9D9D8", "share": 0.344}, {"name": "be", "hex": "#C7C5C3", "share": 0.175}, {"name": "đen", "hex": "#1A1B23", "share": 0.102}]]', 'catalog-processing/products/m-ao-polo-monogram-in-tran-hoa-tiet/m-ao-polo-monogram-in-tran-hoa-tiet--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000085', 'DM000011', 'ÁO POLO TRƠN BO KẺ THÊU LOGO NGỰC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Polo Nam Tối Giản
- Phom dáng (Fit): Form Regular / Slimfit (Tôn dáng gọn gàng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc áo polo trơn thanh lịch với điểm nhấn tinh xảo là đường viền chỉ kẻ mảnh ở cổ áo và hình thêu logo YoFaSo sắc nét bên ngực trái. Thiết kế theo tinh thần ''Quiet Luxury'' - sang trọng trong sự khiêm nhường, đem lại phong thái đĩnh đạc và cuốn hút cho phái mạnh.

- Thiết kế cổ & tay: Cổ dệt bo viền chỉ màu tương phản tinh tế; cộc tay bo nhẹ vừa vặn.
- Chi tiết phụ liệu & điểm nhấn: Logo YoFaSo Shop thêu chỉ kim tuyến tinh xảo bên ngực trái; nẹp cổ may giấu chỉ phẳng phiu.
- Điểm nổi bật: Phong cách tối giản sang trọng, chất vải mềm mát nâng niu làn da, đường may hoàn thiện tỉ mỉ chuẩn xuất khẩu.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Cotton Pima Cao Cấp: 95% Pima Cotton, 5% Spandex
- Đặc tính: Sợi bông Pima thượng hạng mềm mịn gấp đôi bông thường, bền bỉ, thoáng khí và có độ đàn hồi tự nhiên rất êm ái.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin với quần tây âu màu xám hoặc đen cùng giày da buộc dây công sở.
- Phong cách trẻ trung / Dạo phố: Thả suông cùng quần kaki chinos màu be hoặc quần jeans xanh đen năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh, không dùng thuốc tẩy chứa Clo.
- Phơi nơi râm mát thoáng gió.
- Ủi ở nhiệt độ thích hợp cho cotton.', 'Vải Cotton Pima Cao Cấp: 95% Pima Cotton, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'KE_SOC', 'upper_body', 'short_sleeved_shirt', '[[{"name": "trắng", "hex": "#E9E9E9", "share": 0.869}, {"name": "be", "hex": "#C7C6C6", "share": 0.131}], [{"name": "trắng", "hex": "#F3EBE3", "share": 0.362}, {"name": "kem", "hex": "#DFD4CA", "share": 0.334}, {"name": "be", "hex": "#C4B7AC", "share": 0.222}, {"name": "xanh navy", "hex": "#2A2B37", "share": 0.081}], [{"name": "đen", "hex": "#1A1E2A", "share": 1.0}]]', 'catalog-processing/products/m-ao-polo-tron-bo-ke-theu-logo-nguc/m-ao-polo-tron-bo-ke-theu-logo-nguc--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000086', 'DM000011', 'ÁO POLO TRƠN VẢI LỤC GIÁC - LOGO NGỰC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Polo Thể Thao Cao Cấp
- Phom dáng (Fit): Form Regular Fit (Vừa vặn thoáng mát)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo polo sở hữu cấu trúc dệt vải tổ ong hình lục giác độc đáo, tối ưu hóa khả năng đối lưu không khí và thoát ẩm siêu tốc. Thiết kế trơn tối giản kết hợp logo thêu ngực tinh tế mang lại cảm giác nhẹ tênh, mát mẻ suốt cả ngày, lý tưởng cho những ngày hè năng động.

- Thiết kế cổ & tay: Cổ polo dệt bo chống gãy mép; cộc tay may viền 2 kim chắc chắn.
- Chi tiết phụ liệu & điểm nhấn: Cấu trúc dệt mắt lục giác thoáng khí toàn diện; logo YoFaSo thêu sắc sảo trước ngực; xẻ tà hông tiện lợi.
- Điểm nổi bật: Công nghệ dệt lục giác thoát mồ hôi siêu nhanh, nhẹ mát chống bí bách, không bai xù hay nhăn nhàu.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thể Thao Dệt Lục Giác: 90% Micro Polyester, 10% Spandex
- Đặc tính: Khô nhanh gấp 3 lần cotton, siêu nhẹ, co giãn đàn hồi cao và hạn chế bám dính mùi mồ hôi cơ thể.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần âu co giãn và giày lười da cho ngày làm việc thoải mái.
- Phong cách trẻ trung / Dạo phố: Kết hợp cùng quần short thể thao và sneaker cho các hoạt động thể thao ngoài trời, đánh golf, tennis.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy thoải mái ở nhiệt độ thường.
- Khô cực nhanh sau khi giặt, không cần là ủi nhiều.
- Phơi trong bóng mát.', 'Vải Thể Thao Dệt Lục Giác: 90% Micro Polyester, 10% Spandex', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "xanh cyan", "hex": "#789EB3", "share": 0.42}, {"name": "xám", "hex": "#5A7B8F", "share": 0.254}, {"name": "xanh dương", "hex": "#456275", "share": 0.252}, {"name": "xanh navy", "hex": "#293F4D", "share": 0.075}], [{"name": "be", "hex": "#D8B8BE", "share": 0.534}, {"name": "xám", "hex": "#AC898F", "share": 0.466}], [{"name": "be", "hex": "#D8B981", "share": 0.561}, {"name": "kem", "hex": "#F5DAA6", "share": 0.293}, {"name": "xanh olive", "hex": "#B4925D", "share": 0.146}], [{"name": "đen", "hex": "#161A27", "share": 1.0}], [{"name": "xám", "hex": "#869797", "share": 0.462}, {"name": "xanh mint", "hex": "#ABBDBE", "share": 0.277}, {"name": "kem", "hex": "#C7D8D9", "share": 0.262}], [{"name": "trắng", "hex": "#E8E8E8", "share": 0.731}, {"name": "be", "hex": "#CFCECD", "share": 0.269}], [{"name": "be", "hex": "#D0C1B4", "share": 0.569}, {"name": "trắng", "hex": "#EEE3D8", "share": 0.306}, {"name": "xám", "hex": "#AC9A8C", "share": 0.125}], [{"name": "đen", "hex": "#1B1A1B", "share": 1.0}]]', 'catalog-processing/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000087', 'DM000012', 'ÁO SƠ MI NGẮN TAY VẢI THUN KHÔNG ĐƯỜNG MAY DÁNG SUÔNG', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Sơ Mi Thun Không Đường May
- Phom dáng (Fit): Form Loose / Dáng suông rộng thoải mái
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tối đa

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc áo sơ mi công nghệ mới với kỹ thuật ép dán nhiệt không đường may (Seamless Technology) hiện đại, mang lại bề mặt phẳng phiu hoàn hảo và loại bỏ hoàn toàn cảm giác cọ xát của đường chỉ may. Thiết kế cộc tay dáng suông phóng khoáng mang lại sự nhẹ tênh và tự do tối đa cho quý ông trong ngày hè.

- Thiết kế cổ & tay: Cổ bẻ sơ mi ép nhiệt đứng dáng phẳng phiu; cộc tay ngắn gấu ép nhiệt gọn gàng.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc bấm chìm công nghệ cao; toàn bộ viền áo ép nhiệt phẳng mịn không gồ ghề đường chỉ may.
- Điểm nổi bật: Công nghệ không đường may đột phá, siêu nhẹ, co giãn 4 chiều, không bao giờ nhăn nhàu hay xù lông.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thun Lụa Seamless Cao Cấp: 85% Polyamide, 15% Spandex
- Đặc tính: Bề mặt mướt mịn như lụa, mát lạnh khi chạm vào da, chống bám bụi và kháng nhăn tuyệt đối.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng quần tây âu ống suông cho diện mạo tối giản, hiện đại chốn công sở.
- Phong cách trẻ trung / Dạo phố: Mặc buông thả ngoài áo ba lỗ bên trong cùng quần short lanh hoặc quần ống rộng dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước mát ở chế độ nhẹ dịu.
- Tuyệt đối không giặt nước nóng hoặc ủi nhiệt độ cao để bảo vệ mối ép nhiệt.
- Phơi khô tự nhiên nơi thoáng mát.', 'Vải Thun Lụa Seamless Cao Cấp: 85% Polyamide, 15% Spandex', 'RONG_OVERSIZE', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "kem", "hex": "#DCDCD9", "share": 0.367}, {"name": "trắng", "hex": "#E5E4E2", "share": 0.318}, {"name": "be", "hex": "#CECECC", "share": 0.315}], [{"name": "be", "hex": "#C2C2C0", "share": 1.0}], [{"name": "xanh navy", "hex": "#393D47", "share": 0.623}, {"name": "nâu", "hex": "#484D58", "share": 0.377}]]', 'catalog-processing/products/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000088', 'DM000012', 'SƠ MI DÀI TAY TRƠN NAM', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Sơ Mi Nam Kinh Điển
- Phom dáng (Fit): Form Slimfit / Regular (Chuẩn may đo thanh lịch)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo sơ mi dài tay trơn là biểu tượng bất hủ của phong thái quý ông lịch thiệp. Đường cắt may chuẩn mực ôm vừa vặn cơ thể, cổ áo sắc nét và chất vải đanh mịn giúp chàng luôn xuất hiện với diện mạo chỉn chu, đĩnh đạc nhất trong các cuộc họp, sự kiện hay ngày làm việc hằng ngày.

- Thiết kế cổ & tay: Cổ sơ mi Đức ép keo cao cấp sắc nét giữ phom; tay dài măng séc cài 2 nút tùy chỉnh độ ôm cổ tay.
- Chi tiết phụ liệu & điểm nhấn: Hàng cúc dập máy tỉ mỉ; nẹp áo may giấu chỉ phẳng phiu; gấu áo vạt tôm nhẹ nhàng dễ sơ vin.
- Điểm nổi bật: Chống nhăn công nghệ Non-Iron vượt trội, giữ nếp phẳng suốt ngày dài, chất vải thoáng khí thấm mồ hôi tối ưu.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Kate Silk Chống Nhăn: 70% Cotton, 27% Polyester, 3% Spandex
- Đặc tính: Mềm mịn, đanh chắc, thấm hút mồ hôi tốt, chống nhăn gãy tối ưu và cực kỳ dễ là ủi.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần tây âu đen, thắt cà vạt lụa và khoác áo vest cho bộ suit hoàn hảo.
- Phong cách trẻ trung / Dạo phố: Mở 1-2 cúc cổ áo, xắn nhẹ tay áo phối cùng quần jeans tối màu và giày loafer đi dạo phố, hẹn hò.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt sơ mi chống nhăn.
- Rũ phẳng áo trước khi phơi để hạn chế nếp nhăn.
- Ủi nhẹ nhàng ở nhiệt độ trung bình.', 'Vải Kate Silk Chống Nhăn: 70% Cotton, 27% Polyester, 3% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "đen", "hex": "#15161F", "share": 0.576}, {"name": "xanh navy", "hex": "#2C2D3F", "share": 0.424}], [{"name": "be", "hex": "#C7CCDD", "share": 0.395}, {"name": "trắng", "hex": "#DEE2F1", "share": 0.366}, {"name": "xanh mint", "hex": "#B1B4C6", "share": 0.239}], [{"name": "trắng", "hex": "#C3D5F1", "share": 0.354}, {"name": "xanh mint", "hex": "#A5BADD", "share": 0.321}, {"name": "xanh cyan", "hex": "#849BC0", "share": 0.254}, {"name": "xám", "hex": "#5B739B", "share": 0.071}], [{"name": "trắng", "hex": "#EAE9EB", "share": 0.433}, {"name": "kem", "hex": "#D6D6D9", "share": 0.374}, {"name": "be", "hex": "#BEBCC2", "share": 0.193}]]', 'catalog-processing/products/m-So-mi-dai-tay-tron/m-So-mi-dai-tay-tron--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000089', 'DM000012', 'SƠ MI DÀI TAY TRƠN DỆT KIM', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Sơ Mi Dệt Kim Nam (Knit Shirt)
- Phom dáng (Fit): Form Regular / Slimfit (Vừa vặn thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tự nhiên

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Sự kết hợp đột phá giữa vẻ ngoài lịch lãm của áo sơ mi công sở và sự co giãn êm ái, thoáng mát của chất liệu dệt kim. Chiếc sơ mi dệt kim dài tay mang lại trải nghiệm mặc nhẹ nhàng tựa như một chiếc áo thun, xua tan mọi cảm giác gò bó khi phải mặc sơ mi suốt ngày dài.

- Thiết kế cổ & tay: Cổ sơ mi dệt kim mềm mại không gãy nếp; tay dài bo măng séc co giãn linh hoạt.
- Chi tiết phụ liệu & điểm nhấn: Đường may co giãn đàn hồi theo từng cử động; cúc cài xà cừ sang trọng; vạt bầu thanh lịch.
- Điểm nổi bật: Co giãn 4 chiều đàn hồi tự do, không bao giờ nhăn nhàu, thoáng khí gấp nhiều lần vải sơ mi truyền thống.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Sơ Mi Dệt Kim Cao Cấp: 60% Cotton, 35% Polyester, 5% Spandex
- Đặc tính: Cấu trúc dệt knit co giãn mềm mại, mướt mịn khi chạm vào da, thấm hút mồ hôi và nhanh khô.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng quần âu công sở và giày da buộc dây.
- Phong cách trẻ trung / Dạo phố: Thả suông cùng quần kaki chinos hoặc quần jeans ống đứng cho ngày làm việc tự do.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy chế độ nhẹ nhàng nước mát.
- Không vắt ở tốc độ quá cao.
- Phơi trên móc áo có đệm vai nơi bóng râm.', 'Vải Sơ Mi Dệt Kim Cao Cấp: 60% Cotton, 35% Polyester, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "be", "hex": "#C1B8AE", "share": 0.832}, {"name": "xám", "hex": "#96897E", "share": 0.168}], [{"name": "trắng", "hex": "#EAE8EB", "share": 0.435}, {"name": "kem", "hex": "#D7D7DA", "share": 0.356}, {"name": "be", "hex": "#C1BFC5", "share": 0.209}], [{"name": "xám", "hex": "#8992A2", "share": 0.526}, {"name": "xanh mint", "hex": "#A2ACBC", "share": 0.342}, {"name": "xám", "hex": "#626976", "share": 0.132}]]', 'catalog-processing/products/m-So-mi-dai-tay-tron-det-kim/m-So-mi-dai-tay-tron-det-kim--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000090', 'DM000012', 'ÁO SƠ MI KNITTED FABRIC CO GIÃN CỔ ĐỨC', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Sơ Mi Co Giãn Đàn Hồi
- Phom dáng (Fit): Form Fitted (Dáng ôm gọn gàng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều vượt trội

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế sơ mi knitted cao cấp với cổ áo kiểu Đức đứng dáng sắc sảo, kết hợp chất liệu vải dệt kim co giãn bốn chiều. Áo ôm gọn cơ thể tôn lên bờ vai vạm vỡ và thân hình săn chắc của phái mạnh mà vẫn đảm bảo sự thoải mái tuyệt đối khi vận động.

- Thiết kế cổ & tay: Cổ Đức cổ điển đứng phom; tay dài may măng séc cài cúc chuẩn mực.
- Chi tiết phụ liệu & điểm nhấn: Đường chỉ may may co giãn chuyên dụng bền chắc; nẹp áo may chìm sang trọng; cúc cài cao cấp.
- Điểm nổi bật: Cổ Đức đứng phom cứng cáp nhưng thân áo co giãn êm ái, không nhăn nhàu sau khi ngồi làm việc lâu.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Knitted Fabric Cao Cấp: 65% Cotton, 30% Polyamide, 5% Spandex
- Đặc tính: Mặt vải mịn đanh, độ đàn hồi cực cao, thoáng khí, kháng nhăn và không phai màu theo thời gian.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng quần tây âu xếp ly và giày Oxford hoặc Monk strap cho diện mạo quý ông chuẩn mực.
- Phong cách trẻ trung / Dạo phố: Mix cùng quần chinos màu rêu/xám và giày lười da lộn thanh lịch.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước mát với túi giặt.
- Lộn mặt trái khi giặt và phơi.
- Ủi bằng bàn là hơi nước ở nhiệt độ vừa.', 'Vải Knitted Fabric Cao Cấp: 65% Cotton, 30% Polyamide, 5% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'KE_SOC', 'upper_body', 'long_sleeved_shirt', '[[{"name": "xanh mint", "hex": "#ACC6DE", "share": 1.0}], [{"name": "đen", "hex": "#1A1D2B", "share": 1.0}]]', 'catalog-processing/products/m-ao-so-mi-knitted-fabric-co-gian-co-duc/m-ao-so-mi-knitted-fabric-co-gian-co-duc--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000091', 'DM000012', 'ÁO SƠ MI NAM SMART SHIRT TAY DÀI CỔ GÀI NÚT FITTED', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Sơ Mi Smart Shirt Button-Down
- Phom dáng (Fit): Form Fitted (Dáng ôm vừa vặn tôn body)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Dòng sơ mi thông minh Smart Shirt với thiết kế cổ gài nút (Button-Down) trứ danh giữ cho ve cổ luôn đứng thẳng tắp ngay cả khi không thắt cà vạt. Phom dáng Fitted ôm gọn gàng kết hợp công nghệ hoàn thiện vải chống nhăn Non-Iron giúp quý ông luôn tự tin, lịch lãm từ sáng sớm đến tối muộn.

- Thiết kế cổ & tay: Cổ sơ mi gài nút (Button-Down) cố định sắc nét; tay dài với đường may xếp ly ở măng séc tinh xảo.
- Chi tiết phụ liệu & điểm nhấn: Cúc gài giữ cổ áo luôn đứng form hoàn hảo; túi ngực mổ cơi tiện ích; đường may cuốn sườn tỉ mỉ.
- Điểm nổi bật: Cổ áo button-down không bao giờ bị xòe gãy, công nghệ chống nhăn Non-Iron tiện lợi không cần là ủi nhiều.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Smart Cotton Non-Iron: 80% Cotton Cao Cấp, 17% Polyester, 3% Spandex
- Đặc tính: Bề mặt vải đanh chắc, mềm mại tự nhiên, thấm hút mồ hôi tối ưu và giữ nếp áo phẳng phiu hoàn mỹ.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng cà vạt lụa bản vừa và quần âu ủi ly cho những cuộc họp cấp cao.
- Phong cách trẻ trung / Dạo phố: Mặc mở cúc cổ phối cùng áo len chui đầu bên ngoài hoặc khoác blazer dạo phố cuối tuần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt sơ mi chống nhăn.
- Treo móc ngay sau khi giặt để áo tự phẳng khi khô.
- Là ủi nhanh ở nhiệt độ trung bình nếu cần thiết.', 'Vải Smart Cotton Non-Iron: 80% Cotton Cao Cấp, 17% Polyester, 3% Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "xanh mint", "hex": "#A9C3D3", "share": 0.519}, {"name": "trắng", "hex": "#C4DDEB", "share": 0.481}], [{"name": "trắng", "hex": "#F0E3E9", "share": 0.411}, {"name": "kem", "hex": "#E3D6D9", "share": 0.321}, {"name": "be", "hex": "#D1BCBD", "share": 0.268}], [{"name": "trắng", "hex": "#EDE4E5", "share": 0.696}, {"name": "be", "hex": "#D6C9C7", "share": 0.304}], [{"name": "xanh navy", "hex": "#253049", "share": 0.616}, {"name": "đen", "hex": "#0C1124", "share": 0.384}], [{"name": "xanh mint", "hex": "#A7BBB3", "share": 0.555}, {"name": "be", "hex": "#C0CFC8", "share": 0.244}, {"name": "kem", "hex": "#D3DEDA", "share": 0.2}], [{"name": "trắng", "hex": "#EBEBEB", "share": 0.514}, {"name": "kem", "hex": "#DCDCDC", "share": 0.274}, {"name": "be", "hex": "#D1D1D1", "share": 0.212}], [{"name": "be", "hex": "#C7C6CB", "share": 0.774}, {"name": "trắng", "hex": "#E1E1E2", "share": 0.226}]]', 'catalog-processing/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000092', 'DM000013', 'ÁO THUN NAM BABY COTTON FRESH SPANDEX', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Thun Nam Cổ Tròn Cao Cấp
- Phom dáng (Fit): Form Regular / Slimfit (Tôn vóc dáng nam tính)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều Fresh Spandex

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc áo thun nam cao cấp được dệt từ sợi Baby Cotton tơ mịn thượng hạng kết hợp công nghệ sợi Fresh Spandex kháng khuẩn khử mùi. Áo mang lại cảm giác mềm mại như làn da em bé, thoáng mát và co giãn đàn hồi vượt trội, đồng hành cùng chàng trong mọi hoạt động cả ngày dài.

- Thiết kế cổ & tay: Cổ tròn dệt bo gân 2 kim chống dão cổ; cộc tay ngắn ôm nhẹ bắp tay.
- Chi tiết phụ liệu & điểm nhấn: Đường may trần đè vai êm ái chống cọ xát; logo YoFaSo in phản quang chìm tinh xảo ở gấu áo.
- Điểm nổi bật: Chất liệu Baby Cotton siêu mềm mịn, công nghệ Fresh Spandex khử mùi kháng khuẩn và co giãn 4 chiều tuyệt đối.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Baby Cotton Fresh: 95% Baby Cotton, 5% Fresh Spandex
- Đặc tính: Sợi bông tuyển chọn siêu mềm, thấm hút mồ hôi nhanh chóng, ngăn ngừa mùi cơ thể và giữ phom áo bền bỉ.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc trong áo blazer hoặc vest công sở mang lại diện mạo trẻ trung, hiện đại.
- Phong cách trẻ trung / Dạo phố: Phối cùng quần jeans ống suông hoặc quần short kaki và sneaker cho ngày nghỉ năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở nhiệt độ bình thường với đồ có màu tương tự.
- Không dùng chất tẩy Clo.
- Lột mặt trái khi phơi để giữ màu áo luôn tươi mới.', 'Vải Baby Cotton Fresh: 95% Baby Cotton, 5% Fresh Spandex', 'OM_SAT', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "xám", "hex": "#998778", "share": 1.0}], [{"name": "nâu", "hex": "#49403B", "share": 0.818}, {"name": "đen", "hex": "#39312D", "share": 0.182}], [{"name": "đen", "hex": "#121213", "share": 1.0}], [{"name": "nâu", "hex": "#4C4B39", "share": 0.546}, {"name": "đen", "hex": "#343224", "share": 0.454}], [{"name": "be", "hex": "#C6CCCD", "share": 0.65}, {"name": "trắng", "hex": "#E0E4E7", "share": 0.35}], [{"name": "trắng", "hex": "#EAE9EA", "share": 0.752}, {"name": "kem", "hex": "#D9D9D9", "share": 0.173}, {"name": "be", "hex": "#C8C7C8", "share": 0.076}], [{"name": "be", "hex": "#D0C4BB", "share": 1.0}], [{"name": "nâu", "hex": "#6A3633", "share": 0.594}, {"name": "đen", "hex": "#401A1A", "share": 0.406}], [{"name": "đen", "hex": "#171B2A", "share": 0.796}, {"name": "xanh navy", "hex": "#262B3F", "share": 0.204}], [{"name": "xanh navy", "hex": "#373536", "share": 0.507}, {"name": "đen", "hex": "#2B2929", "share": 0.493}], [{"name": "nâu", "hex": "#465164", "share": 0.527}, {"name": "xanh navy", "hex": "#384254", "share": 0.274}, {"name": "xanh dương", "hex": "#56647D", "share": 0.199}], [{"name": "xanh navy", "hex": "#37404C", "share": 0.662}, {"name": "nâu", "hex": "#475160", "share": 0.338}], [{"name": "xanh navy", "hex": "#383637", "share": 0.703}, {"name": "đen", "hex": "#2B292A", "share": 0.297}], [{"name": "xanh dương", "hex": "#49556D", "share": 0.762}, {"name": "xanh navy", "hex": "#353E51", "share": 0.238}]]', 'catalog-processing/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000093', 'DM000013', 'ÁO THUN DỆT LIỀN DÁNG SUÔNG', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Thun Dệt Liền Không Đường May Sườn
- Phom dáng (Fit): Form Regular / Dáng suông thoải mái
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tự nhiên tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo thun dệt ống tròn liền mạch (Tubular Knit) hoàn toàn không có đường may ở hai bên sườn, mang lại cảm giác êm ái tuyệt đối và không hề gây cọ xát vào da khi vận động. Phom dáng suông rộng rãi phóng khoáng, mang đậm tinh thần thời trang tối giản thanh lịch.

- Thiết kế cổ & tay: Cổ tròn dệt bo chắc chắn không bai dão; tay ngắn may viền phẳng phiu.
- Chi tiết phụ liệu & điểm nhấn: Thân áo dệt ống nguyên khối không đường may hai bên sườn; may trần đè vai và cổ chắc chắn.
- Điểm nổi bật: Cấu trúc dệt liền mạch êm ái tối đa, không lo bị xoắn vặn thân áo sau khi giặt, độ bền bỉ vượt thời gian.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Bông Tự Nhiên Chải Kỹ (Heavyweight Cotton)
- Đặc tính: Định lượng vải dày dặn đứng phom, thấm hút mồ hôi tối đa, thoáng mát và mềm mại tự nhiên.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin với quần tây âu xếp ly và giày loafer cho phong cách minimal hiện đại.
- Phong cách trẻ trung / Dạo phố: Thả suông cùng quần short kaki túi hộp hoặc quần jeans baggy và giày sneaker thể thao.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh, lộn mặt trái khi giặt.
- Không sử dụng máy sấy ở nhiệt độ cao.
- Phơi nơi râm mát thoáng gió.', '100% Bông Tự Nhiên Chải Kỹ (Heavyweight Cotton)', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'short_sleeved_shirt', '[[{"name": "đen", "hex": "#1A1A26", "share": 1.0}], [{"name": "nâu", "hex": "#625857", "share": 0.758}, {"name": "xám", "hex": "#786B6B", "share": 0.242}]]', 'catalog-processing/products/m-ao-thun-det-lien-dang-suong/m-ao-thun-det-lien-dang-suong--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000094', 'DM000013', 'AIRISM COTTON ÁO THUN KHÔNG TAY', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Thun Sát Nách Làm Mát Nam
- Phom dáng (Fit): Form Regular (Vừa vặn thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Sự kết tinh hoàn hảo giữa công nghệ sợi làm mát thông minh AIRism và sợi bông cotton tự nhiên. Chiếc áo sát nách mang vẻ ngoài thẩm mỹ của vải cotton cao cấp nhưng sở hữu mặt trong trơn láng làm mát, thấm hút mồ hôi siêu tốc, giữ cho cơ thể chàng luôn khô thoáng, sảng khoái suốt ngày hè oi ả.

- Thiết kế cổ & tay: Cổ tròn bo thun mỏng nhẹ; thiết kế sát nách khoét nách vừa vặn không lộ hở sườn.
- Chi tiết phụ liệu & điểm nhấn: Cấu trúc dệt sợi 2 mặt độc quyền: mặt ngoài cotton tự nhiên, mặt trong sợi micro AIRism làm mát; đường may phẳng.
- Điểm nổi bật: Công nghệ làm mát tức thì, thoát ẩm khô nhanh vượt trội, ngăn ngừa bết dính mồ hôi và vi khuẩn gây mùi.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Công Nghệ AIRism Cotton: 71% Cotton, 25% Polyester, 4% Spandex
- Đặc tính: Mặt ngoài mịn đanh sang trọng, mặt trong mượt mà làm mát da, co giãn đàn hồi cao và siêu nhẹ.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc lót bên trong áo sơ mi trắng công sở để thấm hút mồ hôi và chống lộ nội y tuyệt đối.
- Phong cách trẻ trung / Dạo phố: Mặc độc lập cùng quần short gió hoặc quần jogger thể thao khi tập gym, chạy bộ, du lịch biển.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình thông thường.
- Khô cực kỳ nhanh sau khi giặt.
- Không sử dụng thuốc tẩy hoặc nước xả vải làm giảm tính năng làm mát.', 'Vải Công Nghệ AIRism Cotton: 71% Cotton, 25% Polyester, 4% Spandex', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'vest', '[[{"name": "xám", "hex": "#868968", "share": 0.523}, {"name": "xanh olive", "hex": "#787A5A", "share": 0.477}], [{"name": "xanh navy", "hex": "#293447", "share": 1.0}], [{"name": "xám", "hex": "#7C7A85", "share": 1.0}], [{"name": "be", "hex": "#E7B2B4", "share": 1.0}], [{"name": "trắng", "hex": "#F3F2F4", "share": 1.0}], [{"name": "nâu", "hex": "#4D4E52", "share": 1.0}], [{"name": "đỏ đô", "hex": "#74292A", "share": 1.0}], [{"name": "xanh mint", "hex": "#AAB0A2", "share": 0.516}, {"name": "be", "hex": "#B6BBAF", "share": 0.382}, {"name": "trắng", "hex": "#EAECEA", "share": 0.101}]]', 'catalog-processing/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000095', 'DM000013', 'ÁO THUN VẢI WAFFLE CỔ HENLEY', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Thun Cổ Henley Tổ Ong
- Phom dáng (Fit): Form Regular (Phom dáng khỏe khoắn)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn đàn hồi tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu áo thun cổ Henley mang đậm phong cách phong trần, nam tính của phái mạnh phương Tây. Bề mặt vải dệt tổ ong (Waffle) xốp nhẹ tạo các túi khí cách nhiệt tự nhiên, kết hợp hàng cúc cổ Henley giúp chàng dễ dàng điều chỉnh độ thoáng mát và khoe khéo bờ ngực vạm vỡ.

- Thiết kế cổ & tay: Cổ Henley trụ tròn đính 3 cúc cài nam tính; tay dài hoặc cộc tay bo nhẹ gọn gàng.
- Chi tiết phụ liệu & điểm nhấn: Bề mặt dệt tổ ong Waffle nổi vân 3D ấn tượng; cúc cài sừng phong cách cổ điển; gấu áo xẻ tà nhẹ.
- Điểm nổi bật: Vải dệt tổ ong Waffle độc đáo xốp nhẹ giữ ấm nhẹ nhàng, cổ Henley phong trần nam tính đầy cuốn hút.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Waffle Cotton Cao Cấp: 60% Cotton, 40% Polyester
- Đặc tính: Cấu trúc xốp mềm, thoáng khí tuyệt đối, giữ nhiệt nhẹ trong mùa se lạnh và không bao giờ bám dính da.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo khoác cardigan len mỏng và quần kaki chinos ống đứng.
- Phong cách trẻ trung / Dạo phố: Mix cùng quần jeans bụi bặm, áo khoác denim và giày boots da phong cách bụi bặm.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước mát với chu trình nhẹ.
- Không giặt chung với quần áo có khóa kéo sắc nhọn để tránh móc xước vải tổ ong.
- Phơi ngang giá phơi nơi bóng mát.', 'Vải Waffle Cotton Cao Cấp: 60% Cotton, 40% Polyester', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "trắng", "hex": "#F2F0EC", "share": 1.0}], [{"name": "đen", "hex": "#292929", "share": 0.711}, {"name": "xanh navy", "hex": "#353534", "share": 0.289}], [{"name": "xanh dương", "hex": "#405B8A", "share": 1.0}], [{"name": "be", "hex": "#CAB9A4", "share": 1.0}], [{"name": "nâu", "hex": "#515256", "share": 0.49}, {"name": "xám", "hex": "#5F6063", "share": 0.362}, {"name": "xanh navy", "hex": "#3D3D42", "share": 0.147}], [{"name": "xám", "hex": "#747462", "share": 1.0}]]', 'catalog-processing/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000096', 'DM000013', 'AIRISM COTTON ÁO THUN DÀI TAY', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Áo Thun Dài Tay Công Nghệ Làm Mát
- Phom dáng (Fit): Form Regular (Vừa vặn thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc áo thun dài tay công nghệ AIRism Cotton là sự lựa chọn hoàn hảo cho phong cách thời trang chuyển mùa. Mặt ngoài là sợi cotton tự nhiên sang trọng, đứng phom, trong khi mặt trong là công nghệ sợi làm mát AIRism mượt mà, giúp giữ ấm cơ thể nhẹ nhàng mà không hề gây bí bách hay đổ mồ hôi.

- Thiết kế cổ & tay: Cổ tròn bo thun chắc chắn không quăn mép; tay dài bo thun nhẹ ở cổ tay giữ ấm.
- Chi tiết phụ liệu & điểm nhấn: Cấu trúc dệt sợi kép 2 mặt thông minh; đường may vai và sườn áo phẳng phiu êm ái.
- Điểm nổi bật: Công nghệ AIRism Cotton điều hòa thân nhiệt, thoáng khí, chống tia UV nhẹ khi đi nắng và không bao giờ xù lông.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải AIRism Cotton Kép: 70% Cotton, 26% Polyester, 4% Spandex
- Đặc tính: Mềm mượt vượt trội, thấm mồ hôi và khô nhanh, co giãn 4 chiều linh hoạt nâng niu cơ thể.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối bên trong áo vest hoặc áo khoác măng tô cùng quần âu cho ngày thu đông lịch lãm.
- Phong cách trẻ trung / Dạo phố: Mặc cùng quần jeans ống suông hoặc quần jogger và sneaker cho diện mạo tối giản thời thượng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình thông thường.
- Lộn mặt trái khi giặt và phơi trong bóng râm.
- Ủi mặt trái ở nhiệt độ thích hợp.', 'Vải AIRism Cotton Kép: 70% Cotton, 26% Polyester, 4% Spandex', 'SUONG_VUA', 'KHONG_AP_DUNG', 'AO_TIEU_CHUAN', 'VAI_TRON', 'upper_body', 'long_sleeved_shirt', '[[{"name": "be", "hex": "#E7C3BD", "share": 1.0}], [{"name": "kem", "hex": "#DCDAD2", "share": 0.497}, {"name": "trắng", "hex": "#E4E4DB", "share": 0.384}, {"name": "be", "hex": "#CCCBBF", "share": 0.118}], [{"name": "xám", "hex": "#75768A", "share": 1.0}], [{"name": "đỏ đô", "hex": "#7B2E37", "share": 1.0}], [{"name": "nâu", "hex": "#52463C", "share": 1.0}], [{"name": "xanh navy", "hex": "#333B4A", "share": 1.0}], [{"name": "xám", "hex": "#6D6F82", "share": 1.0}], [{"name": "kem", "hex": "#DCD7CB", "share": 0.532}, {"name": "be", "hex": "#CFCBBD", "share": 0.468}], [{"name": "xanh navy", "hex": "#373839", "share": 0.698}, {"name": "đen", "hex": "#222224", "share": 0.302}]]', 'catalog-processing/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000097', 'DM000014', 'QUẦN JEANS DENIM NAM LOOSE', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Jeans Nam Ống Rộng
- Phom dáng (Fit): Form Loose (Dáng suông rộng phóng khoáng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần jeans nam phom Loose mang đậm tinh thần thời trang đường phố (streetwear) phóng khoáng và cá tính. Thiết kế ống rộng rãi từ hông xuống gấu quần giúp che khuyết điểm chân, mang lại cảm giác thoải mái tối đa trong mọi chuyển động của các chàng trai trẻ trung, hiện đại.

- Thiết kế cổ & tay: Cạp trung vừa vặn thắt lưng; ống quần suông rộng thời thượng buông rủ qua mu bàn chân.
- Chi tiết phụ liệu & điểm nhấn: 5 túi thời trang phong cách denim truyền thống; cúc kim loại dập nổi thương hiệu YoFaSo; đinh tán đồng gia cố góc túi bền chắc.
- Điểm nổi bật: Chất denim đanh dày dặn đứng form chuẩn mực, phom Loose giấu dáng cực tốt, độ bền cao thách thức thời gian.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Bông Tự Nhiên (Heavyweight Denim Cotton)
- Đặc tính: Vải dày dặn, bền chắc, thoáng khí và có độ rủ tự nhiên rất đẹp mắt khi di chuyển.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi dáng rộng và giày loafer da cho phong cách smart-casual cá tính.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun oversize, áo hoodie và giày chunky sneakers chuẩn phong cách đường phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt riêng trong 1-2 lần giặt đầu.
- Lộn mặt trái khi giặt và phơi nơi râm mát.
- Ủi mặt trái ở nhiệt độ thích hợp cho cotton.', '100% Bông Tự Nhiên (Heavyweight Denim Cotton)', 'RONG_OVERSIZE', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xanh mint", "hex": "#A7B1B8", "share": 0.548}, {"name": "xám", "hex": "#808D98", "share": 0.452}]]', 'catalog-processing/products/m-quan-jeans-denim-nam-Loose/m-quan-jeans-denim-nam-Loose--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000098', 'DM000014', 'QUẦN JEANS DENIM NAM STRAIGHT', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Jeans Nam Ống Đứng
- Phom dáng (Fit): Form Straight (Ống đứng kinh điển)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Quần jeans ống đứng (Straight Fit) là mẫu quần không bao giờ lỗi mốt trong lịch sử thời trang phái mạnh. Thiết kế ống đứng buông thẳng tắp từ đùi xuống gấu giúp đôi chân trông thẳng và cân đối hơn, mang lại phong thái đĩnh đạc, nam tính và đáng tin cậy.

- Thiết kế cổ & tay: Cạp vừa tiêu chuẩn; ống quần buông thẳng tạo dáng chân thon gọn.
- Chi tiết phụ liệu & điểm nhấn: Đường chỉ may may trần màu hổ phách bền bỉ; khóa kéo kim loại YKK trơn tru; túi mổ sâu tiện ích.
- Điểm nổi bật: Thiết kế bất hủ tôn dáng chân thẳng tắp, chất vải denim nguyên bản không bai dão, đa năng trong mọi hoàn cảnh.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Cotton Denim Cao Cấp
- Đặc tính: Dày dặn, đanh mịn, thấm hút mồ hôi tốt, độ bền màu cao sau nhiều chu kỳ giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng áo sơ mi trắng và khoác áo blazer xanh navy lịch lãm.
- Phong cách trẻ trung / Dạo phố: Kết hợp với áo polo hoặc áo thun basic và giày tây hoặc sneaker trắng năng động.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình thông thường.
- Lộn trái quần khi phơi trong bóng râm.
- Ủi nhiệt độ trung bình.', '100% Cotton Denim Cao Cấp', 'SUONG_VUA', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xanh mint", "hex": "#A4B6C1", "share": 0.457}, {"name": "xám", "hex": "#6B8497", "share": 0.441}, {"name": "xanh dương", "hex": "#3F576C", "share": 0.102}], [{"name": "xanh mint", "hex": "#AAB8BF", "share": 0.657}, {"name": "be", "hex": "#CBD6DB", "share": 0.232}, {"name": "xám", "hex": "#83939C", "share": 0.111}]]', 'catalog-processing/products/m-quan-jeans-denim-nam-Straight/m-quan-jeans-denim-nam-Straight--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000099', 'DM000014', 'QUẦN JEANS DENIM NAM BARREL', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Jeans Ống Thùng Nam
- Phom dáng (Fit): Form Barrel Leg (Ống cong hình thùng độc đáo)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Dẫn đầu xu hướng thời trang quốc tế với mẫu quần jeans phom Barrel mang đường cong uốn lượn đặc trưng ở hai bên sườn ống quần. Thiết kế mở rộng quanh đùi và thu gọn tinh tế ở gấu quần, mang đến phong cách thời trang avant-garde đầy ấn tượng và phá cách cho những chàng trai có gu thẩm mỹ độc đáo.

- Thiết kế cổ & tay: Cạp vừa ôm gọn eo; ống quần cắt cúp uốn cong tạo độ phồng cấu trúc quanh bắp chân.
- Chi tiết phụ liệu & điểm nhấn: Đường may rã rập hai bên sườn sắc sảo tạo phom cong nguyên bản; túi ốp sâu hai bên tiện dụng.
- Điểm nổi bật: Phom dáng Barrel thời thượng phá cách, che khuyết điểm chân vòng kiềng, tôn phong thái thời trang cao cấp.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Premium Cotton Denim
- Đặc tính: Vải dày dặn đứng phom tuyệt đối, bề mặt wash màu xước nhẹ tinh tế, bền chắc sau nhiều lần giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi cổ tàu và áo khoác bomber tối giản.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun dệt kim ôm nhẹ, áo khoác da và giày boots da hầm hố dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nước mát, không ngâm lâu trong hóa chất tẩy mạnh.
- Treo kẹp cạp quần để giữ phom dáng cong nguyên bản.
- Là ủi ở nhiệt độ thích hợp cho cotton.', '100% Premium Cotton Denim', 'RONG_OVERSIZE', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "trắng", "hex": "#EBE8DE", "share": 1.0}], [{"name": "nâu", "hex": "#56422C", "share": 1.0}]]', 'catalog-processing/products/m-quan-jeans-denim-nam-Barrel/m-quan-jeans-denim-nam-Barrel--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000100', 'DM000014', 'QUẦN JEANS DENIM NAM WIDE LEG', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Jeans Ống Suông Rộng Nam
- Phom dáng (Fit): Form Wide Leg (Ống rộng phủ gót)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần jeans ống rộng mang đậm hơi thở thời trang retro thập niên 90 với độ rộng ống quần phóng khoáng buông phủ mu bàn chân. Thiết kế đem lại sự thoải mái tuyệt đối, thoáng mát và phong thái tự do, là món đồ yêu thích của các tín đồ thời trang trẻ trung năng động.

- Thiết kế cổ & tay: Cạp cao vừa phải; ống quần suông rộng từ hông xuống gấu tạo độ bay nhẹ khi bước đi.
- Chi tiết phụ liệu & điểm nhấn: Đường may kép gia cố đũng quần chắc chắn; đỉa thắt lưng bản to luồn vừa các loại thắt lưng da cá tính.
- Điểm nổi bật: Ống rộng phóng khoáng hack chiều cao cực đỉnh khi phối giày platform hoặc sneaker hầm hố, thoáng mát ngày hè.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Denim 100% Cotton Mềm
- Đặc tính: Mặt vải được xử lý wash mềm mại, không gây cảm giác thô ráp, thấm hút mồ hôi tốt và bền bỉ.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi dáng rộng và áo gile len mỏng bên ngoài.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun graphic, áo khoác bóng chày varsity jacket và giày sneaker thời thượng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình thông thường.
- Lộn mặt trái khi giặt và phơi.
- Ủi mặt trái ở nhiệt độ vừa.', 'Vải Denim 100% Cotton Mềm', 'RONG_OVERSIZE', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "nâu", "hex": "#444549", "share": 0.537}, {"name": "xanh navy", "hex": "#37393A", "share": 0.463}]]', 'catalog-processing/products/m-quan-jeans-denim-nam-Wide-leg/m-quan-jeans-denim-nam-Wide-leg--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000101', 'DM000014', 'QUẦN JEANS BAGGY NAM', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Jeans Baggy Thời Trang
- Phom dáng (Fit): Form Baggy (Thụng hông và đùi, thu nhẹ ở gấu)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ êm ái

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Quần jeans Baggy nam mang lại sự cân bằng hoàn hảo giữa độ rộng rãi thoải mái quanh đùi và sự gọn gàng ở gấu quần. Thiết kế giúp các chàng trai dễ dàng di chuyển, vận động hay ngồi xổm mà không lo gò bó, mang lại diện mạo trẻ trung, khỏe khoắn.

- Thiết kế cổ & tay: Cạp vừa thoải mái; đùi thụng rộng rãi và ôm thon dần về phía cổ chân.
- Chi tiết phụ liệu & điểm nhấn: Khóa kéo mượt mà kèm cúc đồng đúc chắc chắn; túi chéo sâu phía trước đựng vừa ví và điện thoại lớn.
- Điểm nổi bật: Dáng Baggy trẻ trung che khuyết điểm đùi to, chất denim pha co giãn nhẹ linh hoạt vận động.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Denim Đàn Hồi: 98% Cotton, 2% Spandex
- Đặc tính: Độ đanh chắc kết hợp đàn hồi co giãn nhẹ, giữ form quần chuẩn không bị chảy dão.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo polo trơn có cổ và giày lười da cho phong cách năng động đi làm.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo sweater nỉ chui đầu hoặc áo thun tay lỡ và giày thể thao dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với đồ cùng tông màu.
- Phơi trong bóng râm, tránh ánh nắng trực tiếp gay gắt.
- Ủi nhiệt độ trung bình.', 'Vải Denim Đàn Hồi: 98% Cotton, 2% Spandex', 'RONG_OVERSIZE', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "trắng", "hex": "#EDEDE7", "share": 1.0}], [{"name": "xanh cyan", "hex": "#809EBC", "share": 0.39}, {"name": "xám", "hex": "#587CA3", "share": 0.296}, {"name": "xanh dương", "hex": "#426691", "share": 0.237}, {"name": "xanh navy", "hex": "#2B4A70", "share": 0.078}], [{"name": "xanh mint", "hex": "#A0BBD5", "share": 0.58}, {"name": "xanh cyan", "hex": "#7D9FC3", "share": 0.311}, {"name": "xám", "hex": "#6084AC", "share": 0.109}], [{"name": "nâu", "hex": "#515150", "share": 0.626}, {"name": "xanh navy", "hex": "#363536", "share": 0.241}, {"name": "xám", "hex": "#757573", "share": 0.133}]]', 'catalog-processing/products/m-quan-jeans-baggy/m-quan-jeans-baggy--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000102', 'DM000015', 'QUẦN GIÓ BỘ CAN PHỐI MŨ LIỀN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Gió Thể Thao Nam
- Phom dáng (Fit): Form Jogger (Dáng thể thao bo gấu gọn gàng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ cạp thun linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Quần gió thể thao cao cấp nằm trong bộ trang phục gió can phối mũ liền chuyên dụng, mang lại khả năng cản gió, trượt nước nhẹ và giữ ấm cơ thể tối ưu trong những ngày thời tiết mưa phùn se lạnh. Thiết kế bo gấu thể thao khỏe khoắn giúp chàng luôn linh hoạt, tự tin trong mọi hoạt động tập luyện hay di chuyển ngoài trời.

- Thiết kế cổ & tay: Cạp chun co giãn bản to êm ái có dây rút điều chỉnh bên trong; gấu quần bo thun gân ôm cổ chân cản gió.
- Chi tiết phụ liệu & điểm nhấn: Đường can phối mảng màu thể thao dọc hai bên ống quần; 2 túi kéo khóa chống nước tiện lợi không rơi đồ; lót lưới thoáng khí.
- Điểm nổi bật: Chất vải dù gió siêu nhẹ, cản gió và chống nước nhẹ, lớp lót lưới khử ẩm không gây dính da khi toát mồ hôi.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Gió Dù 2 Lớp: Mặt ngoài 100% Polyester trượt nước / Mặt trong lót lưới 100% Breathable Mesh
- Đặc tính: Siêu nhẹ, cản gió tuyệt đối, trượt nước nhanh chóng, khô tức thì và chống bám bụi bẩn hiệu quả.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo khoác gió đồng bộ hoặc áo polo dài tay cho ngày làm việc năng động ngoài trời.
- Phong cách trẻ trung / Dạo phố: Kết hợp áo thun thể thao ôm sát, áo khoác gió có mũ và giày chạy bộ chuyên dụng.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt nhanh.
- Không sử dụng máy sấy nhiệt cao để bảo vệ màng chống thấm.
- Phơi nơi thoáng gió tự nhiên.', 'Vải Gió Dù 2 Lớp: Mặt ngoài 100% Polyester trượt nước / Mặt trong lót lưới 100% Breathable Mesh', 'SUONG_VUA', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xanh navy", "hex": "#343543", "share": 1.0}], [{"name": "be", "hex": "#BDBDBD", "share": 0.717}, {"name": "xanh mint", "hex": "#AAAAAA", "share": 0.283}], [{"name": "đen", "hex": "#2C2A2E", "share": 0.774}, {"name": "xanh navy", "hex": "#353438", "share": 0.226}]]', 'catalog-processing/products/m-quan-gio-bo-can-phoi-mu-lien/m-quan-gio-bo-can-phoi-mu-lien--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000103', 'DM000015', 'QUẦN GIÓ BỘ CAN PHỐI MÀU', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Gió Thể Thao Can Sọc
- Phom dáng (Fit): Form Regular Straight / Jogger (Thể thao khỏe khoắn)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần gió thể thao nổi bật với các đường can phối mảng màu hình học sắc sảo chạy dài dọc thân quần, đem lại diện mạo đầy năng lượng và khí chất thể thao mạnh mẽ. Chất liệu vải gió công nghệ mới mềm mại, nhẹ tênh và cản gió xuất sắc, đồng hành cùng phái mạnh trên mọi cung đường rèn luyện sức khỏe.

- Thiết kế cổ & tay: Cạp chun co giãn luồn dây rút thể thao chắc chắn; gấu quần có khóa kéo hoặc chun bo tiện lợi.
- Chi tiết phụ liệu & điểm nhấn: Các đường can phối màu tương phản may trần tinh xảo; túi kéo khóa an toàn hai bên hông đựng điện thoại; logo YoFaSo Sport in phản quang sắc nét.
- Điểm nổi bật: Thiết kế can phối màu thể thao bắt mắt, lớp lót trong mềm mại thoáng khí, cản gió và giữ ấm hiệu quả mùa đông.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Gió Thể Thao Cao Cấp: 100% Micro Polyester
- Đặc tính: Độ bền cao, chống rách, cản gió lạnh tối ưu, bề mặt vải êm ái không tạo tiếng sột soạt lớn khi bước đi.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc cùng áo thun cổ bẻ polo dài tay cho phong cách thể thao chỉn chu.
- Phong cách trẻ trung / Dạo phố: Phối cùng áo hoodie nỉ hoặc áo khoác gió đồng màu và giày thể thao cho những chuyến phượt hay chạy bộ sáng sớm.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước mát, kéo khóa túi trước khi giặt.
- Không dùng chất tẩy mạnh có Clo.
- Phơi trong bóng râm, khô cực nhanh.', 'Vải Gió Thể Thao Cao Cấp: 100% Micro Polyester', 'SUONG_VUA', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "đen", "hex": "#222223", "share": 1.0}], [{"name": "xám", "hex": "#8D8E93", "share": 1.0}], [{"name": "xanh navy", "hex": "#272F43", "share": 0.686}, {"name": "đen", "hex": "#1B2336", "share": 0.314}]]', 'catalog-processing/products/m-quan-gio-bo-can-phoi-mau/m-quan-gio-bo-can-phoi-mau--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000104', 'DM000015', 'QUẦN JOGGER GIẢ LÔNG CỪU', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Jogger Giữ Nhiệt Lót Lông
- Phom dáng (Fit): Form Jogger (Dáng ôm vừa bo gấu)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc quần jogger siêu ấm áp với mặt trong lót lớp lông cừu tuyết nhân tạo siêu mềm mịn, có khả năng khóa nhiệt giữ ấm cơ thể ngay tức thì. Đây là ''vũ khí chống rét'' hoàn hảo cho phái mạnh trong những đợt rét đậm mùa đông mà vẫn đảm bảo vẻ ngoài gọn gàng, khỏe khoắn.

- Thiết kế cổ & tay: Cạp chun bản to êm ái luồn dây rút chắc chắn; gấu quần bo thun gân dày cản gió lùa.
- Chi tiết phụ liệu & điểm nhấn: Mặt trong lót lông tuyết mềm mượt; 2 túi chéo có khóa kéo tiện dụng; may trần chỉ kép bền bỉ.
- Điểm nổi bật: Khả năng giữ ấm siêu việt trong nhiệt độ lạnh sâu, lớp lông cừu mềm mại không rụng lông, phom jogger thể thao tôn dáng.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Nỉ 2 Lớp: Thân ngoài 65% Cotton, 35% Poly / Lớp lót trong 100% Faux Sherpa Fleece (Lông cừu nhân tạo)
- Đặc tính: Dày dặn, giữ ấm tối ưu, cản gió lạnh cực tốt, êm dịu tuyệt đối với làn da không gây châm chích.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc trong những ngày làm việc rét buốt cùng áo len cổ lọ và áo măng tô.
- Phong cách trẻ trung / Dạo phố: Phối cùng áo hoodie nỉ dày và giày boots thể thao ấm áp dạo phố mùa đông.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở chu trình nhẹ với nước lạnh.
- Không vắt ở tốc độ quá cao.
- Phơi nơi thoáng gió tự nhiên, tránh sấy nhiệt độ cao.', 'Vải Nỉ 2 Lớp: Thân ngoài 65% Cotton, 35% Poly / Lót 100% Lông cừu nhân tạo', 'OM_SAT', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "đen", "hex": "#242424", "share": 1.0}], [{"name": "xanh lá", "hex": "#11532D", "share": 0.689}, {"name": "đen", "hex": "#094020", "share": 0.311}], [{"name": "kem", "hex": "#DDDBBE", "share": 0.81}, {"name": "be", "hex": "#CCC8AC", "share": 0.19}], [{"name": "đỏ đô", "hex": "#59262E", "share": 0.635}, {"name": "đen", "hex": "#4B1B23", "share": 0.28}, {"name": "nâu", "hex": "#71373F", "share": 0.085}], [{"name": "nâu", "hex": "#4C5359", "share": 0.53}, {"name": "xanh navy", "hex": "#373D43", "share": 0.287}, {"name": "xám", "hex": "#61686F", "share": 0.183}]]', 'catalog-processing/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000105', 'DM000015', 'QUẦN JOGGER THỂ THAO SIÊU CO GIÃN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Jogger Ultra Stretch
- Phom dáng (Fit): Form Tapered Jogger (Thon gọn cơ bắp)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều Ultra Stretch cực đại

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Được mệnh danh là chiếc quần jogger của tương lai với công nghệ Ultra Stretch siêu co giãn 4 chiều, mang lại sự tự do không giới hạn cho mọi chuyển động. Dù là squat nặng, chạy nước rút hay ngồi làm việc, chiếc quần luôn co giãn linh hoạt và phục hồi nguyên vẹn phom dáng ban đầu.

- Thiết kế cổ & tay: Cạp thun co giãn thông minh không hằn bụng; gấu quần bo dệt thể thao ôm vừa cổ chân.
- Chi tiết phụ liệu & điểm nhấn: Túi kéo khóa ẩn thẩm mỹ hai bên sườn; đường cắt may rã rập đáy quần hình tam giác giúp vận động không cọ xát.
- Điểm nổi bật: Độ co giãn 360 độ siêu việt, thấm hút mồ hôi và khô cực nhanh, trọng lượng siêu nhẹ mang lại cảm giác ''mặc như không mặc''.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thể Thao Ultra Stretch: 88% Polyamide, 12% Spandex
- Đặc tính: Siêu bền, đàn hồi tối đa, bề mặt vải láng mịn mát mẻ, chống bám bụi và kháng khuẩn khử mùi hôi cơ thể.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo polo công nghệ và giày sneaker tối giản cho ngày làm việc linh hoạt.
- Phong cách trẻ trung / Dạo phố: Kết hợp áo thun tập gym ba lỗ hoặc áo khoác nỉ thể thao cho các buổi tập luyện cường độ cao.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy thoải mái ở nhiệt độ thường.
- Khô cực nhanh sau khi giặt.
- Không dùng nước xả vải làm giảm độ thoáng khí của sợi co giãn.', 'Vải Thể Thao Ultra Stretch: 88% Polyamide, 12% Spandex', 'SUONG_VUA', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xanh navy", "hex": "#2B3746", "share": 1.0}], [{"name": "nâu", "hex": "#50504F", "share": 1.0}], [{"name": "xám", "hex": "#969798", "share": 0.468}, {"name": "xanh mint", "hex": "#AFB0B1", "share": 0.336}, {"name": "be", "hex": "#C0C1C1", "share": 0.195}], [{"name": "đen", "hex": "#262627", "share": 1.0}], [{"name": "be", "hex": "#B8B6A8", "share": 0.627}, {"name": "xanh mint", "hex": "#A7A697", "share": 0.373}]]', 'catalog-processing/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000106', 'DM000015', 'QUẦN DÀI THỂ THAO ỐNG ÔM DẦN SIÊU CO GIÃN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Dài Thể Thao Tapered Fit
- Phom dáng (Fit): Form Tapered (Ống ôm thon dần về gấu)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần dài thể thao phom Tapered với thiết kế thon dần từ đùi xuống mắt cá chân giúp tôn lên đôi chân săn chắc, khỏe khoắn của phái mạnh. Chất vải thun lạnh thể thao siêu co giãn mang lại cảm giác mát mẻ, dễ chịu, phù hợp cho cả đi tập gym, chạy bộ lẫn mặc thường nhật giàu phong cách.

- Thiết kế cổ & tay: Cạp chun co giãn có dây rút tinh tế; ống quần cắt cúp ôm thon dần không bo chun tạo vẻ chỉn chu.
- Chi tiết phụ liệu & điểm nhấn: Gấu quần may phẳng hiện đại; túi kéo khóa YKK bền bỉ hai bên; logo YoFaSo in chuyển nhiệt sắc nét.
- Điểm nổi bật: Phom Tapered thon gọn kéo dài chân, chất thun lạnh mát rượi ngày hè, ứng dụng linh hoạt từ phòng tập ra phố.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Thun Lạnh Thể Thao Cao Cấp: 85% Polyester, 15% Spandex
- Đặc tính: Mềm mướt, thoáng khí tột bậc, thoát ẩm siêu nhanh, chống tia UV và không bai xù hay nhăn nhàu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi ngắn tay co giãn cho phong cách sporty-office trẻ trung.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun cổ tròn và giày thể thao chạy bộ dạo phố cuối tuần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình thông thường.
- Không sử dụng hóa chất tẩy rửa mạnh.
- Phơi trong bóng râm thoáng gió.', 'Vải Thun Lạnh Thể Thao Cao Cấp: 85% Polyester, 15% Spandex', 'SUONG_VUA', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xanh navy", "hex": "#313946", "share": 1.0}], [{"name": "xám", "hex": "#707071", "share": 1.0}], [{"name": "đen", "hex": "#313130", "share": 1.0}], [{"name": "be", "hex": "#C2AC8F", "share": 1.0}], [{"name": "xám", "hex": "#65665E", "share": 0.501}, {"name": "nâu", "hex": "#595953", "share": 0.499}]]', 'catalog-processing/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000107', 'DM000016', 'QUẦN KAKI NAM PREMIUM COTTON POLY SLIMCROP', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Kaki Chinos Nam
- Phom dáng (Fit): Form Slimcrop (Ống thon lửng trên mắt cá chân)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Quần kaki nam Premium Cotton Poly phom Slimcrop là item thời trang công sở trẻ trung dẫn đầu xu hướng. Chiều dài ống lửng vừa chạm mắt cá chân kết hợp đường cắt may thon gọn tôn lên vóc dáng cao ráo và nét hiện đại, sành điệu của các quý ông văn phòng thế hệ mới.

- Thiết kế cổ & tay: Cạp vừa ôm gọn eo; ống thon gọn lửng trên mắt cá chân khoe trọn giày tây hoặc sneaker đẹp.
- Chi tiết phụ liệu & điểm nhấn: Đường ly may chỉn chu; khóa kéo YKK và cúc cài sừng sang trọng; hai túi mổ sau mông có khuy cài lịch sự.
- Điểm nổi bật: Chất vải Kaki Premium đanh chắc chống nhăn tối đa, phom Slimcrop tôn chiều cao, độ co giãn nhẹ tạo sự thoải mái.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Kaki Premium: 65% Cotton, 32% Polyester, 3% Spandex
- Đặc tính: Độ dày dặn hoàn hảo, bề mặt vải mịn màng, chống bám bụi bẩn, giữ form đứng dáng phẳng phiu cả ngày.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng áo sơ mi dài tay, thắt lưng da và giày tây Loafer hoặc Derby.
- Phong cách trẻ trung / Dạo phố: Phối cùng áo polo dệt kim và giày sneaker trắng cho buổi cà phê thanh lịch.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở nhiệt độ bình thường với đồ có màu tương tự.
- Lộn mặt trái khi giặt và phơi để giữ màu kaki luôn tươi sáng.
- Ủi ở nhiệt độ trung bình thích hợp cho cotton.', 'Vải Kaki Premium: 65% Cotton, 32% Polyester, 3% Spandex', 'OM_SAT', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "be", "hex": "#B7B2A3", "share": 0.842}, {"name": "xám", "hex": "#A7A193", "share": 0.158}], [{"name": "be", "hex": "#CCA27D", "share": 1.0}], [{"name": "đen", "hex": "#1A1A1A", "share": 1.0}], [{"name": "kem", "hex": "#E5DBD0", "share": 0.601}, {"name": "trắng", "hex": "#ECE4DA", "share": 0.202}, {"name": "be", "hex": "#DBD3C9", "share": 0.197}]]', 'catalog-processing/products/m-quan-kaki-nam-premium-cotton-poly-slimcrop/m-quan-kaki-nam-premium-cotton-poly-slimcrop--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000108', 'DM000016', 'QUẦN CHINO DÁNG ÔM', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Kaki Chinos Ôm Nam
- Phom dáng (Fit): Form Slimfit (Dáng ôm vừa vặn nam tính)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn tốt êm ái

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc quần chinos phom dáng Slimfit ôm vừa vặn đôi chân là lựa chọn nền tảng cho phong cách Smart-Casual lịch lãm. Chất liệu kaki chino cotton co giãn nhẹ nhàng mang lại sự tự do trong từng bước đi, giúp phái mạnh luôn giữ vững phong độ đĩnh đạc và cuốn hút.

- Thiết kế cổ & tay: Cạp vừa tiêu chuẩn; ống quần ôm vừa vặn từ đùi xuống gấu.
- Chi tiết phụ liệu & điểm nhấn: Túi xéo sâu phía trước tiện dụng; nẹp cạp may gia cố chắc chắn; đường chỉ may may viền tỉ mỉ.
- Điểm nổi bật: Phom ôm tôn vóc dáng chân thon dài, chất vải chino cao cấp mềm mịn không thô ráp, màu sắc trang nhã.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Chino Cotton Cao Cấp: 97% Cotton, 3% Spandex
- Đặc tính: Vải dệt chéo đanh chắc, mềm mại tự nhiên, thoáng khí thấm mồ hôi và có độ đàn hồi co giãn nhẹ êm ái.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi kẻ sọc và áo vest blazer mỏng nhẹ.
- Phong cách trẻ trung / Dạo phố: Xắn nhẹ gấu quần 1 gấu kết hợp áo thun basic và giày thuyền Boat shoes dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước mát với chu trình thường.
- Tránh phơi dưới ánh nắng gắt trực tiếp.
- Ủi mặt trái ở nhiệt độ vừa.', 'Vải Chino Cotton Cao Cấp: 97% Cotton, 3% Spandex', 'OM_SAT', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "nâu", "hex": "#54553C", "share": 0.699}, {"name": "xanh olive", "hex": "#63654A", "share": 0.301}], [{"name": "đen", "hex": "#313130", "share": 0.589}, {"name": "xanh navy", "hex": "#3D3D3C", "share": 0.411}], [{"name": "xanh navy", "hex": "#373D4D", "share": 1.0}], [{"name": "nâu", "hex": "#874B3E", "share": 1.0}], [{"name": "be", "hex": "#C1B7A1", "share": 1.0}]]', 'catalog-processing/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000109', 'DM000016', 'QUẦN DÀI KAKI NAM NHÃN KIM LOẠI TAPERED', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Kaki Tapered Nam
- Phom dáng (Fit): Form Tapered (Rộng rãi ở đùi, thon dần về gấu)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần dài kaki cao cấp với điểm nhấn nhãn kim loại dập nổi logo YoFaSo sang trọng ở cạp hoặc túi sau. Phom dáng Tapered thông minh tạo độ thoải mái tối đa quanh vòng hông và đùi, sau đó thon dần xuống cổ chân, mang lại vẻ ngoài gọn gàng, nam tính và đầy tự tin.

- Thiết kế cổ & tay: Cạp vừa ôm khít thắt lưng; ống thon dần về gấu tôn dáng người mặc.
- Chi tiết phụ liệu & điểm nhấn: Nhãn kim loại mạ crom cao cấp dập nổi thương hiệu YoFaSo ở túi sau; túi chéo sâu phía trước; khuy cài kim loại bền chắc.
- Điểm nổi bật: Điểm nhấn nhãn kim loại sang trọng, phom Tapered cực kỳ dễ mặc cho mọi vóc dáng, chất kaki đứng phom phẳng phiu.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Kaki Chinos Cao Cấp: 70% Cotton, 27% Polyester, 3% Spandex
- Đặc tính: Dày dặn, mặt vải đanh mịn, không bai dão hay xù lông, chống nhăn tốt và bền màu theo năm tháng.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi công sở đóng thùng và giày tây buộc dây thanh lịch.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun polo có cổ và giày lười da lộn dạo phố.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước mát, lộn mặt trái khi giặt để bảo vệ nhãn kim loại.
- Không dùng chất tẩy mạnh có chứa Clo.
- Phơi nơi râm mát thoáng gió.', 'Vải Kaki Chinos Cao Cấp: 70% Cotton, 27% Polyester, 3% Spandex', 'SUONG_VUA', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "kem", "hex": "#E3DED3", "share": 0.455}, {"name": "trắng", "hex": "#EBE7DF", "share": 0.379}, {"name": "be", "hex": "#D8D1C5", "share": 0.165}], [{"name": "đen", "hex": "#202020", "share": 1.0}], [{"name": "kem", "hex": "#E0DACC", "share": 0.764}, {"name": "be", "hex": "#CFC8B7", "share": 0.236}]]', 'catalog-processing/products/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000110', 'DM000016', 'QUẦN CHINO DÁNG BARREL', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Chino Ống Cong Barrel
- Phom dáng (Fit): Form Barrel Leg (Ống cong hình thùng thời thượng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Thiết kế quần chino phá cách với đường cong ống thùng Barrel độc đáo, mở rộng ở đầu gối và thu nhỏ nhẹ ở gấu quần. Sự kết hợp giữa phong cách may đo âu phục cổ điển và cấu trúc phom dáng thời trang đương đại mang lại vẻ ngoài cá tính, nổi bật cho phái mạnh.

- Thiết kế cổ & tay: Cạp cao vừa phải; ống quần cắt cúp uốn cong hai bên sườn tạo độ phồng cấu trúc.
- Chi tiết phụ liệu & điểm nhấn: Đường rã rập hai bên sườn sắc sảo; túi xéo sâu phía trước và hai túi mổ có nắp cài sau mông.
- Điểm nổi bật: Phom Barrel thời thượng che khuyết điểm chân, chất liệu chino đanh chắc giữ nếp cong hoàn hảo.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Chino Heavy Cotton: 100% Cotton Dệt Chéo
- Đặc tính: Định lượng vải dày dặn, đứng form chuẩn mực, bề mặt mộc mạc thoáng mát và bền bỉ vượt trội.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng áo sơ mi trắng dáng rộng và giày da Oxford cá tính.
- Phong cách trẻ trung / Dạo phố: Kết hợp với áo len dệt kim mỏng hoặc áo thun oversize và giày bốt da phong trần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt bằng nước mát với chu trình nhẹ.
- Treo kẹp cạp quần để giữ phom dáng cong nguyên bản.
- Là ủi ở nhiệt độ thích hợp cho cotton.', 'Vải Chino Heavy Cotton: 100% Cotton Dệt Chéo', 'RONG_OVERSIZE', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "đen", "hex": "#323232", "share": 0.484}, {"name": "xanh navy", "hex": "#3C3C3C", "share": 0.272}, {"name": "nâu", "hex": "#464646", "share": 0.244}], [{"name": "nâu", "hex": "#5F5346", "share": 0.562}, {"name": "xám", "hex": "#7C7061", "share": 0.438}], [{"name": "nâu", "hex": "#4C4D4F", "share": 1.0}]]', 'catalog-processing/products/m-quan-Chino-Dang-Barrel/m-quan-Chino-Dang-Barrel--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000111', 'DM000016', 'QUẦN DÀI KAKI NAM THÊU LOOSE CROPPED', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Kaki Thêu Họa Tiết
- Phom dáng (Fit): Form Loose Cropped (Dáng rộng lửng trên mắt cá chân)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần dài kaki lửng thời thượng mang đậm dấu ấn nghệ thuật với họa tiết thêu chỉ tinh xảo ở túi sau hoặc gấu quần. Phom dáng Loose Cropped rộng rãi phóng khoáng với độ dài lửng trên mắt cá chân mang lại diện mạo sành điệu, tươi mới cho các chàng trai năng động.

- Thiết kế cổ & tay: Cạp vừa thoải mái; chiều dài ống quần lửng trên mắt cá chân tạo nét thanh thoát.
- Chi tiết phụ liệu & điểm nhấn: Họa tiết thêu logo nghệ thuật độc quyền YoFaSo Shop sắc nét; túi mổ sâu tiện ích; khuy cài kim loại dập nổi.
- Điểm nổi bật: Chi tiết thêu thủ công tinh tế tạo nét chấm phá riêng biệt, phom Loose Cropped hack dáng trẻ trung năng động.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Kaki Cotton Mềm: 98% Cotton, 2% Spandex
- Đặc tính: Đanh mịn, thoáng khí, thấm hút mồ hôi tối ưu, mềm mại thân thiện với da và ít nhăn.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi cộc tay dệt kim hoặc blazer mỏng không độn vai.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun basic đóng thùng vạt trước và giày sneaker cổ thấp dạo phố cuối tuần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Lộn mặt trái khi giặt để bảo vệ họa tiết thêu.
- Không giặt chung với quần áo có màu phai.
- Là ủi mặt trái ở nhiệt độ vừa.', 'Vải Kaki Cotton Mềm: 98% Cotton, 2% Spandex', 'RONG_OVERSIZE', 'CAP_VUA', 'DAI_CHAM_GOT', 'IN_HINH', 'lower_body', 'trousers', '[[{"name": "đen", "hex": "#111111", "share": 1.0}], [{"name": "be", "hex": "#C6B189", "share": 0.851}, {"name": "xanh olive", "hex": "#A28A5D", "share": 0.149}]]', 'catalog-processing/products/m-quan-dai-kaki-nam-theu-Loose-cropped/m-quan-dai-kaki-nam-theu-Loose-cropped--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000112', 'DM000017', 'QUẦN SHORT DENIM NAM LOOSE', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Short Bò Nam Ống Rộng
- Phom dáng (Fit): Form Loose (Dáng suông rộng ngang gối)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Không co giãn

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc quần short denim nam phom Loose mang đậm phong cách đường phố bụi bặm và năng động. Thiết kế ống rộng rãi chạm gối kết hợp chất liệu denim cotton mộc mạc đem lại cảm giác tự do, phóng khoáng tuyệt đối cho những chuyến dã ngoại hay dạo phố ngày hè.

- Thiết kế cổ & tay: Cạp vừa tiêu chuẩn; ống quần suông rộng thoải mái ngang đầu gối.
- Chi tiết phụ liệu & điểm nhấn: 5 túi tiêu chuẩn phong cách denim cổ điển; wash màu xước nhẹ tự nhiên; cúc kim loại đồng mạ xước.
- Điểm nổi bật: Chất denim đanh dày dặn đứng phom, màu wash thời thượng bền bỉ, phong cách nam tính phong trần.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: 100% Cotton Denim Cao Cấp
- Đặc tính: Dày dặn, độ bền cao, bề mặt vải mộc mạc thoáng mát, càng mặc càng mềm mại dễ chịu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi lanh cộc tay mở cúc cho buổi gặp gỡ bạn bè cuối tuần.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun oversize hoặc áo ba lỗ tanktop và giày sneaker thể thao cá tính.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt riêng trong những lần giặt đầu để tránh lem màu denim.
- Lộn mặt trái khi giặt và phơi trong bóng râm.
- Ủi mặt trái ở nhiệt độ vừa.', '100% Cotton Denim Cao Cấp', 'RONG_OVERSIZE', 'CAP_VUA', 'LUNG_NGANG_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "xanh cyan", "hex": "#8EA3B3", "share": 0.307}, {"name": "xanh mint", "hex": "#A8BCCB", "share": 0.303}, {"name": "trắng", "hex": "#C8D8E4", "share": 0.203}, {"name": "xám", "hex": "#6F8698", "share": 0.186}]]', 'catalog-processing/products/m-quan-short-denim-nam-Loose/m-quan-short-denim-nam-Loose--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000113', 'DM000017', 'QUẦN SHORT NAM LƯNG THUN LOOSE', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Short Nam Lưng Thun
- Phom dáng (Fit): Form Loose (Dáng rộng lưng thun thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn cạp chun linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần short nam lưng thun là món đồ thiết yếu mang lại sự tiện lợi và cảm giác thư giãn tột bậc trong mùa hè. Thiết kế cạp thun co giãn êm ái tích hợp dây rút điều chỉnh kết hợp phom ống rộng rãi giúp chàng luôn thoải mái tối đa khi ở nhà, dạo phố hay du lịch biển.

- Thiết kế cổ & tay: Cạp chun co giãn bản to êm ái luồn dây rút; ống quần suông rộng thoáng mát.
- Chi tiết phụ liệu & điểm nhấn: 2 túi xéo sâu bên hông và túi ốp tiện ích sau mông; đường may trần chỉ đôi chắc chắn.
- Điểm nổi bật: Cạp thun co giãn không gây lằn bụng, chất vải thoáng mát thấm mồ hôi, dễ mặc dễ phối đồ quanh năm.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Kaki Cotton Mềm: 100% Cotton
- Đặc tính: Thoáng khí, thấm hút mồ hôi tối đa, mềm mại tự nhiên và cực kỳ dễ giặt nhanh khô.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo polo có cổ sơ vin vạt trước cho diện mạo smart-casual mùa hè.
- Phong cách trẻ trung / Dạo phố: Kết hợp cùng áo thun trơn basic, dép quai ngang hoặc giày sneaker dạo phố, đi biển.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở nhiệt độ bình thường với đồ có màu tương tự.
- Không sử dụng hóa chất tẩy rửa mạnh.
- Phơi trong bóng râm thoáng gió.', 'Vải Kaki Cotton Mềm: 100% Cotton', 'RONG_OVERSIZE', 'CAP_VUA', 'LUNG_NGANG_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "be", "hex": "#D2C2AD", "share": 0.587}, {"name": "kem", "hex": "#E4D6C5", "share": 0.413}], [{"name": "đen", "hex": "#161618", "share": 1.0}]]', 'catalog-processing/products/m-quan-short-nam-lung-thun-Loose/m-quan-short-nam-lung-thun-Loose--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000114', 'DM000017', 'QUẦN SHORT NAM GIÓ THỂ THAO ĐỤC LỖ SƯỜN WIND LIGHT', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Short Gió Thể Thao Siêu Nhẹ
- Phom dáng (Fit): Form Regular Sport (Dáng thể thao năng động)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều nhẹ nhàng

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Dòng quần short thể thao siêu nhẹ công nghệ Wind Light mang tính đột phá với dải lỗ đục laser thông minh dọc hai bên sườn, hỗ trợ thoát nhiệt và lưu thông không khí tối đa khi vận động cường độ cao. Trọng lượng siêu nhẹ kết hợp khả năng kháng nước nhẹ biến chiếc quần thành người bạn đồng hành hoàn hảo cho các hoạt động chạy bộ, gym hay thể thao ngoài trời.

- Thiết kế cổ & tay: Cạp thun co giãn thể thao êm ái có dây rút ẩn; chiều dài trên gối giúp sải bước linh hoạt.
- Chi tiết phụ liệu & điểm nhấn: Dải đục lỗ laser tinh xảo hai bên sườn thoát nhiệt tối ưu; 2 túi bên kéo khóa chống rơi chìa khóa, điện thoại; logo YoFaSo Sport in phản quang phát sáng trong đêm.
- Điểm nổi bật: Công nghệ siêu nhẹ Wind Light, chi tiết đục lỗ laser tản nhiệt siêu tốc, túi kéo khóa an toàn, trượt nước và nhanh khô tức thì.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Gió Thể Thao Wind Light Cao Cấp: 90% Micro Polyester, 10% Spandex
- Đặc tính: Siêu nhẹ, cản gió nhẹ, kháng nước, co giãn 4 chiều linh hoạt và không bao giờ bết dính mồ hôi vào da.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Mặc trong các ngày hội thể thao cơ quan hoặc hoạt động dã ngoại ngoài trời.
- Phong cách trẻ trung / Dạo phố: Phối cùng áo thun thể thao sát nách hoặc áo thun phản quang và giày chạy bộ chuyên nghiệp.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt nhanh.
- Khô cực nhanh sau khi phơi trong bóng râm.
- Không là ủi ở nhiệt độ cao để bảo vệ màng vải gió và dải đục lỗ laser.', 'Vải Gió Thể Thao Wind Light Cao Cấp: 90% Micro Polyester, 10% Spandex', 'SUONG_VUA', 'CAP_VUA', 'NGAN_TREN_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "đen", "hex": "#282828", "share": 0.682}, {"name": "xanh navy", "hex": "#363636", "share": 0.318}], [{"name": "xanh navy", "hex": "#313A4E", "share": 1.0}], [{"name": "xám", "hex": "#6B7680", "share": 0.647}, {"name": "nâu", "hex": "#535C65", "share": 0.275}, {"name": "xanh navy", "hex": "#2A323A", "share": 0.078}], [{"name": "xanh dương", "hex": "#366296", "share": 1.0}], [{"name": "nâu", "hex": "#475662", "share": 0.807}, {"name": "xanh navy", "hex": "#2F3C45", "share": 0.193}], [{"name": "be", "hex": "#BEC0C0", "share": 0.778}, {"name": "xanh mint", "hex": "#A6A7A8", "share": 0.222}], [{"name": "xám", "hex": "#777777", "share": 1.0}]]', 'catalog-processing/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000115', 'DM000017', 'QUẦN SHORT NAM ĐŨI CẠP CHUN ORGANIC LINEN', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Short Đũi Lanh Tự Nhiên
- Phom dáng (Fit): Form Regular Straight (Dáng suông vừa vặn thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Cạp thun co giãn êm ái

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc quần short được dệt từ sợi lanh đũi tự nhiên Organic Linen mang vẻ đẹp thuần khiết, mộc mạc và thanh lịch. Với đặc tính siêu nhẹ, thông thoáng tột đỉnh và cảm giác mát lạnh tức thì khi chạm vào da, đây là món đồ hoàn hảo nhất cho những chuyến nghỉ dưỡng tại resort hay dạo biển mùa hè.

- Thiết kế cổ & tay: Cạp chun co giãn kết hợp dây thừng luồn mộc mạc phong cách biển; ống suông buông tự nhiên.
- Chi tiết phụ liệu & điểm nhấn: Chất liệu đũi lanh có vân xước tự nhiên sang trọng; túi mổ sâu tiện ích; đường may cuốn biên chắc chắn.
- Điểm nổi bật: 100% sợi tự nhiên mát lịm, thấm hút mồ hôi tối đa, mộc mạc thanh lịch chuẩn phong cách nghỉ dưỡng cao cấp.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Đũi Lanh Tự Nhiên (Organic Linen Blend): 75% Linen, 25% Cotton
- Đặc tính: Siêu nhẹ, cực kỳ thoáng khí, nhanh khô và mang lại cảm giác dễ chịu tuyệt đối dưới ánh nắng hè.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi lanh đũi cộc tay cho phong cách dã ngoại cuối tuần.
- Phong cách trẻ trung / Dạo phố: Kết hợp với áo thun trắng, kính râm và dép sandal quai da đi biển hoặc cà phê ngoài trời.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt tay hoặc giặt máy chu trình nhẹ nhàng nước mát.
- Không vắt xoắn mạnh làm gãy sợi lanh tự nhiên.
- Là ủi bằng bàn là hơi nước khi vải còn ẩm nhẹ.', 'Vải Đũi Lanh Tự Nhiên (Organic Linen Blend): 75% Linen, 25% Cotton', 'SUONG_VUA', 'CAP_VUA', 'LUNG_NGANG_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "xám", "hex": "#8F8E90", "share": 1.0}], [{"name": "be", "hex": "#C3C1C3", "share": 0.745}, {"name": "kem", "hex": "#D9D6D7", "share": 0.149}, {"name": "xanh mint", "hex": "#A7A5A6", "share": 0.106}], [{"name": "xám", "hex": "#6C6F5E", "share": 0.728}, {"name": "nâu", "hex": "#565848", "share": 0.272}], [{"name": "xanh navy", "hex": "#253148", "share": 0.592}, {"name": "đen", "hex": "#192435", "share": 0.408}], [{"name": "đen", "hex": "#252324", "share": 1.0}], [{"name": "trắng", "hex": "#E8E9EA", "share": 0.632}, {"name": "kem", "hex": "#D9DBDC", "share": 0.214}, {"name": "be", "hex": "#D1D1D1", "share": 0.154}]]', 'catalog-processing/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000116', 'DM000017', 'QUẦN SHORTS GEARED DÃ NGOẠI', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Short Tiện Ích Dã Ngoại (Utility Shorts)
- Phom dáng (Fit): Form Loose (Dáng rộng đa năng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Lấy cảm hứng từ trang phục dã ngoại và thám hiểm ngoài trời (Gorpcore/Outdoor), quần shorts Geared tích hợp hệ thống nhiều túi hộp tiện dụng cùng đai thắt lưng Webbing Belt tháo mở nhanh. Thiết kế bền bỉ, phong trần, sẵn sàng đồng hành cùng phái mạnh trong mọi chuyến leo núi, cắm trại hay dạo phố cá tính.

- Thiết kế cổ & tay: Cạp thun co giãn tích hợp đai thắt lưng vải dệt khóa gài nam châm tiện lợi; ống rộng thoải mái.
- Chi tiết phụ liệu & điểm nhấn: Hệ thống đa túi hộp có nắp đậy và khóa kéo tiện dụng; móc khóa D-ring cài chìa khóa chuyên dụng.
- Điểm nổi bật: Thiết kế tiện ích đa ngăn túi sức chứa lớn, tích hợp đai thắt lưng chuyên nghiệp, chất vải dù gai chống trầy xước.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Dù Ripstop Chống Xước: 88% Nylon, 12% Spandex
- Đặc tính: Cấu trúc dệt ô vuông Ripstop chống xé rách, trượt nước nhẹ, siêu bền bỉ và khô nhanh.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo polo tối giản và giày thể thao cho ngày làm việc năng động ngoài trời.
- Phong cách trẻ trung / Dạo phố: Mix cùng áo thun cổ tròn, áo khoác gió gorpcore và giày leo núi hiking dã ngoại.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy thoải mái ở nhiệt độ thường.
- Cài gọn khóa đai trước khi cho vào máy giặt.
- Phơi trong bóng mát.', 'Vải Dù Ripstop Chống Xước: 88% Nylon, 12% Spandex', 'RONG_OVERSIZE', 'CAP_VUA', 'LUNG_NGANG_GOI', 'VAI_TRON', 'lower_body', 'shorts', '[[{"name": "xám", "hex": "#5F6A70", "share": 0.762}, {"name": "nâu", "hex": "#515C62", "share": 0.238}], [{"name": "nâu", "hex": "#4A4E51", "share": 0.826}, {"name": "xanh navy", "hex": "#3C4041", "share": 0.174}], [{"name": "kem", "hex": "#DCD8C7", "share": 0.641}, {"name": "be", "hex": "#CDC8B6", "share": 0.359}], [{"name": "xám", "hex": "#517389", "share": 0.813}, {"name": "xanh dương", "hex": "#426479", "share": 0.187}], [{"name": "xanh olive", "hex": "#AA895F", "share": 1.0}], [{"name": "xanh olive", "hex": "#636C57", "share": 0.414}, {"name": "xám", "hex": "#6B755F", "share": 0.313}, {"name": "xanh lá", "hex": "#5A624F", "share": 0.273}]]', 'catalog-processing/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000117', 'DM000018', 'QUẦN TÂY NAM ỦI LY BỀN FORM NÚT ẨN SLIM CROPPED', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Tây Âu Nam Công Sở
- Phom dáng (Fit): Form Slim Cropped (Ống thon lửng chạm mắt cá chân)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 2 chiều thoải mái

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Mẫu quần tây âu nam cao cấp sở hữu công nghệ ép ly vĩnh viễn (Permanent Crease) giúp đường ly luôn thẳng tắp, sắc nét qua hàng chục lần giặt mà không lo mất nếp. Thiết kế nút cài nẹp ẩn tinh tế kết hợp phom Slim Cropped hiện đại mang lại diện mạo đĩnh đạc, chỉn chu tuyệt đối cho quý ông chốn công sở.

- Thiết kế cổ & tay: Cạp cao vừa phải định hình thắt lưng; ống thon gọn lửng chạm mắt cá chân khoe trọn giày tây đẹp.
- Chi tiết phụ liệu & điểm nhấn: Nẹp cúc cài ẩn phẳng phiu thẩm mỹ; đường ly ủi ép nhiệt thẳng tắp; hai túi sau có khuy cài lịch sự.
- Điểm nổi bật: Đường ly ủi bền phom vĩnh viễn không mất nếp, nẹp cúc cài ẩn sang trọng, chất vải chống nhăn nhàu vượt trội.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Công Sở Cao Cấp: 70% Polyester, 27% Rayon, 3% Spandex
- Đặc tính: Độ đanh chắc hoàn hảo, bề mặt vải mịn màng không xù lông, co giãn 2 chiều êm ái khi đứng lên ngồi xuống.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng áo sơ mi trắng, thắt cà vạt và mang giày tây da bóng cho các cuộc họp quan trọng.
- Phong cách trẻ trung / Dạo phố: Phối cùng áo polo len dệt kim và giày loafer cho phong cách công sở trẻ trung hiện đại.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở chế độ nhẹ với túi giặt hoặc giặt hấp chuyên nghiệp.
- Treo kẹp gấu quần trên móc chuyên dụng để giữ thẳng nếp ly.
- Ủi nhẹ nhàng theo chiều dọc nếp ly.', 'Vải Tuytxi Công Sở Cao Cấp: 70% Polyester, 27% Rayon, 3% Spandex', 'OM_SAT', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "be", "hex": "#CCCCCC", "share": 0.831}, {"name": "trắng", "hex": "#DFDEDF", "share": 0.169}], [{"name": "be", "hex": "#D2C6BC", "share": 0.57}, {"name": "kem", "hex": "#DFD7CC", "share": 0.43}], [{"name": "đen", "hex": "#232323", "share": 1.0}]]', 'catalog-processing/products/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000118', 'DM000018', 'QUẦN ÂU VẢI COTTON DÁNG SUÔNG CẠP CHUN SAU', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Âu Nam Lưng Thun Sau
- Phom dáng (Fit): Form Regular Straight (Dáng suông vừa vặn thoải mái)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn linh hoạt cạp chun sau

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc quần âu hoàn hảo cho người đàn ông bận rộn: mặt trước giữ trọn vẻ chỉn chu, phẳng phiu của quần âu truyền thống, mặt sau cạp quần được may thun co giãn giấu kín thông minh, mang lại cảm giác thoải mái tuyệt đối khi ngồi làm việc hay lái xe suốt ngày dài.

- Thiết kế cổ & tay: Cạp sau co giãn êm ái không lộ ngấn; ống suông thẳng đứng chuẩn mực tôn dáng chân.
- Chi tiết phụ liệu & điểm nhấn: Mặt trước khóa kéo và đỉa thắt lưng chỉn chu; hai túi xéo sâu và túi mổ sau cúc cài tiện ích.
- Điểm nổi bật: Cạp chun sau ẩn thông minh không gây tức bụng sau bữa trưa, chất cotton đanh chắc đứng dáng.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Cotton Tuytxi Cao Cấp: 75% Cotton, 22% Polyester, 3% Spandex
- Đặc tính: Mặt vải đanh mịn, thoáng khí, thấm mồ hôi tốt, chống nhăn tối đa và giữ phom áo phẳng phiu.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi dài tay đóng thùng gọn gàng và giày tây Derby.
- Phong cách trẻ trung / Dạo phố: Mặc cùng áo thun polo có cổ và giày lười da dạo phố cuối tuần.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước mát với đồ cùng tông màu.
- Lộn mặt trái khi giặt và phơi.
- Là ủi ở nhiệt độ trung bình.', 'Vải Cotton Tuytxi Cao Cấp: 75% Cotton, 22% Polyester, 3% Spandex', 'SUONG_VUA', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xám", "hex": "#7D7E6F", "share": 1.0}], [{"name": "đen", "hex": "#28272C", "share": 0.751}, {"name": "xanh navy", "hex": "#363638", "share": 0.249}]]', 'catalog-processing/products/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000119', 'DM000018', 'QUẦN ÂU VẢI KAKI DÁNG SUÔNG', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Âu Kaki Nam Đứng Form
- Phom dáng (Fit): Form Straight Leg (Ống suông thẳng đứng chuẩn mực)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn nhẹ

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Sự kết hợp tinh tế giữa phom dáng quần âu thanh lịch và chất liệu vải kaki đanh chắc, dày dặn. Thiết kế ống suông thẳng tắp mang lại phong thái đĩnh đạc, trưởng thành và vững chãi cho phái mạnh, là món đồ bền bỉ đồng hành suốt nhiều năm tháng.

- Thiết kế cổ & tay: Cạp cao vừa vặn; ống quần buông thẳng đứng từ hông xuống mu bàn chân.
- Chi tiết phụ liệu & điểm nhấn: Đường may kép chắc chắn; túi chéo sâu tiện lợi đựng điện thoại; khuy sừng cổ điển sang trọng.
- Điểm nổi bật: Chất vải kaki dày dặn đứng phom tuyệt đối, không lo nhăn nhàu khi ngồi nhiều, phom suông nam tính.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Kaki Dệt Chéo Cao Cấp: 70% Cotton, 30% Polyester
- Đặc tính: Dày dặn, độ bền bỉ cao, bề mặt vải đanh mịn, không bám bụi và giữ nếp âu phục chuẩn xác.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi Oxford và áo khoác blazer hoặc áo len gile cổ tim.
- Phong cách trẻ trung / Dạo phố: Kết hợp áo thun basic và giày tây cổ lửng hoặc bốt da nam tính.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy ở nhiệt độ bình thường với đồ có màu tương tự.
- Lộn mặt trái khi giặt và phơi trong bóng râm.
- Ủi nhiệt độ trung bình thích hợp cho vải kaki.', 'Vải Kaki Dệt Chéo Cao Cấp: 70% Cotton, 30% Polyester', 'SUONG_VUA', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "xám", "hex": "#6A6C6F", "share": 0.515}, {"name": "nâu", "hex": "#535354", "share": 0.485}], [{"name": "đen", "hex": "#252525", "share": 1.0}]]', 'catalog-processing/products/m-quan-Au-vai-kaki-dang-suong/m-quan-Au-vai-kaki-dang-suong--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000120', 'DM000018', 'QUẦN TÂY NAM DÀI COTTON LƯNG CHUN ẨN FORM SLIM', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Tây Lưng Chun Ẩn Nam
- Phom dáng (Fit): Form Slim (Dáng ôm vừa vặn tôn vóc dáng)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 4 chiều linh hoạt

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Quần tây âu phom Slim ôm vừa vặn tôn lên đôi chân săn chắc và chiều cao của quý ông hiện đại. Thiết kế lưng chun ẩn co giãn 360 độ khéo léo bên trong cạp quần giúp chàng luôn tự tin, thoải mái tuyệt đối trong mọi tư thế vận động mà không hề để lộ vết chun ra ngoài.

- Thiết kế cổ & tay: Cạp thun co giãn ẩn kín bên trong; ống thon gọn vừa vặn chạm mắt cá chân.
- Chi tiết phụ liệu & điểm nhấn: Đường ly dập nhiệt sắc nét; cúc cài và khóa kéo mượt mà; túi mổ sâu lót vải lụa êm ái.
- Điểm nổi bật: Công nghệ lưng chun ẩn thông minh, phom Slim tôn dáng thon gọn, chất vải co giãn 4 chiều chống nhăn vượt trội.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Cotton Poly Spandex Cao Cấp: 68% Cotton, 28% Polyester, 4% Spandex
- Đặc tính: Độ đàn hồi cực cao, mềm mượt mát mịn, chống nhăn tuyệt đối và giữ màu sắc luôn tươi mới sau nhiều lần giặt.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Sơ vin cùng áo sơ mi dáng ôm và giày tây Oxford cho ngày làm việc năng động.
- Phong cách trẻ trung / Dạo phố: Phối cùng áo thun cổ tròn và giày sneaker trắng cho phong cách dạo phố trẻ trung.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt máy nước lạnh với chu trình giặt nhẹ.
- Không sử dụng máy sấy nhiệt cao để bảo vệ sợi thun ẩn.
- Treo kẹp cạp quần nơi thoáng gió.', 'Vải Cotton Poly Spandex Cao Cấp: 68% Cotton, 28% Polyester, 4% Spandex', 'OM_SAT', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "kem", "hex": "#E6DBCF", "share": 0.677}, {"name": "be", "hex": "#DBD2C7", "share": 0.323}], [{"name": "đen", "hex": "#1D1C1C", "share": 1.0}], [{"name": "be", "hex": "#D2CFD0", "share": 0.775}, {"name": "kem", "hex": "#DDDBDD", "share": 0.225}]]', 'catalog-processing/products/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00'),
('SP00000121', 'DM000018', 'QUẦN ÂU DÁNG SUÔNG VỪA', '📌 THÔNG TIN SẢN PHẨM
- Thương hiệu: YoFaSo Shop
- Giới tính: Nam
- Dòng sản phẩm: Quần Âu Nam Công Sở Chuẩn Mực
- Phom dáng (Fit): Form Regular Straight (Phom suông vừa vặn thanh lịch)
- Độ xuyên thấu: Không xuyên thấu
- Độ co giãn: Co giãn 2 chiều êm ái

✨ MÔ TẢ THIẾT KẾ & ĐIỂM NỔI BẬT
Chiếc quần âu công sở chuẩn mực mang phong thái quý ông thanh lịch và nhã nhặn. Phom dáng suông vừa vặn không quá rộng cũng không quá ôm sát, kết hợp cùng đường ly ủi sắc nét dọc ống quần tạo nên tổng thể trang nhã, hoàn hảo cho mọi ngày làm việc chốn văn phòng.

- Thiết kế cổ & tay: Cạp vừa tiêu chuẩn ôm sát thắt lưng; ống quần suông thẳng buông rủ thanh thoát.
- Chi tiết phụ liệu & điểm nhấn: Đường ly may ủi chuẩn xác; móc khóa cài kim loại ẩn chắc chắn; túi sau may mổ cơi kèm khuy cài sang trọng.
- Điểm nổi bật: Thiết kế chuẩn mực dễ mặc với mọi độ tuổi và vóc dáng, chất vải tuytxi mát mịn chống nhăn nhàu cả ngày.

🧵 CHẤT LIỆU & ĐẶC TÍNH VẢI
- Thành phần: Vải Tuytxi Tuyết Mưa Cao Cấp: 72% Polyester, 25% Rayon, 3% Spandex
- Đặc tính: Đanh dày vừa phải, không bai xù, chống bám bụi bẩn, giữ nếp ly phẳng phiu sau nhiều giờ ngồi làm việc.

💡 GỢI Ý PHỐI ĐỒ (MIX & MATCH)
- Phong cách thanh lịch / Công sở: Phối cùng áo sơ mi xanh nhạt, thắt lưng da bò cao cấp và giày da buộc dây.
- Phong cách trẻ trung / Dạo phố: Kết hợp với áo polo dệt kim cộc tay và giày lười da cho buổi gặp gỡ bạn bè.

🧺 HƯỚNG DẪN SỬ DỤNG & BẢO QUẢN
- Giặt nước mát, không ngâm lâu trong hóa chất tẩy mạnh.
- Treo móc kẹp gấu quần để nếp ly luôn thẳng đẹp.
- Là ủi ở nhiệt độ trung bình.', 'Vải Tuytxi Tuyết Mưa Cao Cấp: 72% Polyester, 25% Rayon, 3% Spandex', 'SUONG_VUA', 'CAP_VUA', 'DAI_CHAM_GOT', 'VAI_TRON', 'lower_body', 'trousers', '[[{"name": "đen", "hex": "#202130", "share": 0.578}, {"name": "xanh navy", "hex": "#272D3D", "share": 0.422}], [{"name": "xám", "hex": "#676767", "share": 0.552}, {"name": "nâu", "hex": "#545454", "share": 0.448}], [{"name": "be", "hex": "#CECBCA", "share": 1.0}]]', 'catalog-processing/products/m-quan-au-dang-suong-vua/m-quan-au-dang-suong-vua--img01--v01--mask.png', 'DANG_KINH_DOANH', '2026-10-15 00:00:00');

-- -------------------------------------------------------------------------------------
-- BẢNG 7: BienTheSanPham (279 SKU biến thể kích cỡ, màu sắc, tồn kho Single Pool)
-- -------------------------------------------------------------------------------------
INSERT INTO BienTheSanPham (MaBienThe, MaSanPham, MaQuanLyHangHoa, KichCo, TenMau, MaMauSac, GiaNiemYet, GiaKhuyenMai, SoLuongTonKho, ViTriGiaKe, TrangThai) VALUES
('BT00000001', 'SP00000001', 'YFS-W-AGC-001-DEN-S', 'S', 'đen', '#1A1919', 350000.00, NULL, 32, 'KE-F02', 'DANG_BAN'),
('BT00000002', 'SP00000002', 'YFS-W-AGC-002-TRANG-S', 'S', 'trắng', '#EEEEEC', 350000.00, NULL, 39, 'KE-F03', 'DANG_BAN'),
('BT00000003', 'SP00000003', 'YFS-W-AGC-003-KEM-S', 'S', 'kem', '#CAD8D4,#BBC9C6,#F1EBDF', 350000.00, 310000.00, 46, 'KE-F04', 'DANG_BAN'),
('BT00000004', 'SP00000003', 'YFS-W-AGC-003-BE-S', 'S', 'be', '#CABEB2', 370000.00, 330000.00, 59, 'KE-F04', 'DANG_BAN'),
('BT00000005', 'SP00000003', 'YFS-W-AGC-003-BE-M', 'M', 'be', '#D5C3C3,#E7E5E5,#E0D8D8', 390000.00, 350000.00, 27, 'KE-F04', 'DANG_BAN'),
('BT00000006', 'SP00000004', 'YFS-W-AGC-004-TRANG-S', 'S', 'trắng', '#EBEAEC', 350000.00, NULL, 53, 'KE-F05', 'DANG_BAN'),
('BT00000007', 'SP00000004', 'YFS-W-AGC-004-XANHNAVY-S', 'S', 'xanh navy', '#203454', 370000.00, NULL, 66, 'KE-F05', 'DANG_BAN'),
('BT00000008', 'SP00000005', 'YFS-W-AGC-005-BE-S', 'S', 'be', '#CEAF87,#B5936B', 350000.00, NULL, 60, 'KE-F06', 'DANG_BAN'),
('BT00000009', 'SP00000005', 'YFS-W-AGC-005-BE-M', 'M', 'be', '#C6B8A8', 370000.00, NULL, 28, 'KE-F06', 'DANG_BAN'),
('BT00000010', 'SP00000005', 'YFS-W-AGC-005-XAM-S', 'S', 'xám', '#9F9890,#B9B4AB', 390000.00, NULL, 41, 'KE-F06', 'DANG_BAN'),
('BT00000011', 'SP00000006', 'YFS-W-AKB-006-TRANG-S', 'S', 'trắng', '#F0EBE2,#DFD7C7,#CEC8BE', 350000.00, 310000.00, 67, 'KE-F07', 'DANG_BAN'),
('BT00000012', 'SP00000006', 'YFS-W-AKB-006-DEN-S', 'S', 'đen', '#1C2837,#2B3846,#E8E9EC,#C3C4CB', 370000.00, 330000.00, 35, 'KE-F07', 'DANG_BAN'),
('BT00000013', 'SP00000007', 'YFS-W-AKB-007-XAM-S', 'S', 'xám', '#A38873,#EEECE2,#CBC1BA,#725844', 350000.00, NULL, 29, 'KE-F08', 'DANG_BAN'),
('BT00000014', 'SP00000007', 'YFS-W-AKB-007-DEN-S', 'S', 'đen', '#111F33,#EBEAE7,#C1C2C3,#3E4655', 370000.00, NULL, 42, 'KE-F08', 'DANG_BAN'),
('BT00000015', 'SP00000007', 'YFS-W-AKB-007-TRANG-S', 'S', 'trắng', '#EBE7DD,#121C28,#C8C5BF,#313841', 390000.00, NULL, 55, 'KE-F08', 'DANG_BAN'),
('BT00000016', 'SP00000008', 'YFS-W-AKB-008-DEN-S', 'S', 'đen', '#181818', 350000.00, NULL, 36, 'KE-F09', 'DANG_BAN'),
('BT00000017', 'SP00000008', 'YFS-W-AKB-008-TRANG-S', 'S', 'trắng', '#D9E4EF,#C1B3A6,#B9C7D8', 370000.00, NULL, 49, 'KE-F09', 'DANG_BAN'),
('BT00000018', 'SP00000008', 'YFS-W-AKB-008-TRANG-M', 'M', 'trắng', '#EFEEED', 390000.00, NULL, 62, 'KE-F09', 'DANG_BAN'),
('BT00000019', 'SP00000009', 'YFS-W-AKB-009-KEM-S', 'S', 'kem', '#E4D8CD,#C5B5A5,#F2E8DB', 350000.00, 310000.00, 43, 'KE-F10', 'DANG_BAN'),
('BT00000020', 'SP00000009', 'YFS-W-AKB-009-TRANG-S', 'S', 'trắng', '#CED6E3,#242E3B,#C1C8D8', 370000.00, 330000.00, 56, 'KE-F10', 'DANG_BAN'),
('BT00000021', 'SP00000010', 'YFS-W-AKB-010-TRANG-S', 'S', 'trắng', '#F1EBDF,#E4DDD1,#DAD1C4', 350000.00, NULL, 50, 'KE-F11', 'DANG_BAN'),
('BT00000022', 'SP00000011', 'YFS-W-ALC-011-DEN-S', 'S', 'đen', '#0C0C0C', 350000.00, NULL, 57, 'KE-F12', 'DANG_BAN'),
('BT00000023', 'SP00000011', 'YFS-W-ALC-011-TRANG-S', 'S', 'trắng', '#EDE8E1,#E3DCD6,#D9D1C8', 370000.00, NULL, 25, 'KE-F12', 'DANG_BAN'),
('BT00000024', 'SP00000012', 'YFS-W-ALC-012-DEN-S', 'S', 'đen', '#25262A', 350000.00, 310000.00, 64, 'KE-F13', 'DANG_BAN'),
('BT00000025', 'SP00000012', 'YFS-W-ALC-012-BE-S', 'S', 'be', '#C39F7A,#A5825F,#E5E4DF', 370000.00, 330000.00, 32, 'KE-F13', 'DANG_BAN'),
('BT00000026', 'SP00000013', 'YFS-W-ALC-013-TRANG-S', 'S', 'trắng', '#F7E0DB,#EFD1CC,#BBCBD3', 350000.00, NULL, 26, 'KE-F14', 'DANG_BAN'),
('BT00000027', 'SP00000013', 'YFS-W-ALC-013-TRANG-M', 'M', 'trắng', '#EDEEE9', 370000.00, NULL, 39, 'KE-F14', 'DANG_BAN'),
('BT00000028', 'SP00000014', 'YFS-W-ALC-014-XAM-S', 'S', 'xám', '#8F7E81,#B2A1A5,#4E4040,#D8CECE', 350000.00, NULL, 33, 'KE-F15', 'DANG_BAN'),
('BT00000029', 'SP00000014', 'YFS-W-ALC-014-BE-S', 'S', 'be', '#DFC6C7,#F3D7D5', 370000.00, NULL, 46, 'KE-F15', 'DANG_BAN'),
('BT00000030', 'SP00000014', 'YFS-W-ALC-014-DEN-S', 'S', 'đen', '#131213', 390000.00, NULL, 59, 'KE-F15', 'DANG_BAN'),
('BT00000031', 'SP00000015', 'YFS-W-ALC-015-KEM-S', 'S', 'kem', '#EBE9BC', 350000.00, 310000.00, 40, 'KE-F16', 'DANG_BAN'),
('BT00000032', 'SP00000015', 'YFS-W-ALC-015-XANHNAVY-S', 'S', 'xanh navy', '#2A324A', 370000.00, 330000.00, 53, 'KE-F16', 'DANG_BAN'),
('BT00000033', 'SP00000015', 'YFS-W-ALC-015-TRANG-S', 'S', 'trắng', '#F8F2E2', 390000.00, 350000.00, 66, 'KE-F16', 'DANG_BAN'),
('BT00000034', 'SP00000016', 'YFS-W-AN-016-DODO-S', 'S', 'đỏ đô', '#652B32,#73373F,#4A1D23', 350000.00, NULL, 47, 'KE-F17', 'DANG_BAN'),
('BT00000035', 'SP00000016', 'YFS-W-AN-016-BE-S', 'S', 'be', '#BFC1C0,#A3A4A4', 370000.00, NULL, 60, 'KE-F17', 'DANG_BAN'),
('BT00000036', 'SP00000016', 'YFS-W-AN-016-DEN-S', 'S', 'đen', '#1D1D1C', 390000.00, NULL, 28, 'KE-F17', 'DANG_BAN'),
('BT00000037', 'SP00000017', 'YFS-W-AN-017-DODO-S', 'S', 'đỏ đô', '#66293A,#36111B', 350000.00, NULL, 54, 'KE-F18', 'DANG_BAN'),
('BT00000038', 'SP00000017', 'YFS-W-AN-017-NAU-S', 'S', 'nâu', '#3A4F43,#475F50,#121B15', 370000.00, NULL, 67, 'KE-F18', 'DANG_BAN'),
('BT00000039', 'SP00000018', 'YFS-W-AN-018-XANHOLIVE-S', 'S', 'xanh olive', '#958D5D,#B7B487,#6D6237', 350000.00, 310000.00, 61, 'KE-F19', 'DANG_BAN'),
('BT00000040', 'SP00000019', 'YFS-W-ASM-019-TRANG-S', 'S', 'trắng', '#F2EEEA,#E4DDD6,#CFC6BF', 390000.00, NULL, 68, 'KE-F20', 'DANG_BAN'),
('BT00000041', 'SP00000020', 'YFS-W-ASM-020-TRANG-S', 'S', 'trắng', '#EEEDEB', 390000.00, NULL, 30, 'KE-F01', 'DANG_BAN'),
('BT00000042', 'SP00000020', 'YFS-W-ASM-020-BE-S', 'S', 'be', '#E8B8B5,#F7D0CE,#FCDFDD', 410000.00, NULL, 43, 'KE-F01', 'DANG_BAN'),
('BT00000043', 'SP00000021', 'YFS-W-ASM-021-BE-S', 'S', 'be', '#CFC3B3,#E7E0D3', 390000.00, 350000.00, 37, 'KE-F02', 'DANG_BAN'),
('BT00000044', 'SP00000021', 'YFS-W-ASM-021-XAM-S', 'S', 'xám', '#B37D6F,#D39C90,#FCFCFB', 410000.00, 370000.00, 50, 'KE-F02', 'DANG_BAN'),
('BT00000045', 'SP00000022', 'YFS-W-ASM-022-BE-S', 'S', 'be', '#D4B7BE,#AC909A,#EFD2D6', 390000.00, NULL, 44, 'KE-F03', 'DANG_BAN'),
('BT00000046', 'SP00000022', 'YFS-W-ASM-022-KEM-S', 'S', 'kem', '#D3D8D0,#F0ECDF,#B4BCB4', 410000.00, NULL, 57, 'KE-F03', 'DANG_BAN'),
('BT00000047', 'SP00000023', 'YFS-W-ASM-023-TRANG-S', 'S', 'trắng', '#E9EAEB,#DADADC', 390000.00, NULL, 51, 'KE-F04', 'DANG_BAN'),
('BT00000048', 'SP00000024', 'YFS-W-ASM-024-XAM-S', 'S', 'xám', '#7B84A3,#929BB6,#F7F7F8', 390000.00, 350000.00, 58, 'KE-F05', 'DANG_BAN'),
('BT00000049', 'SP00000025', 'YFS-W-ATP-025-DEN-S', 'S', 'đen', '#171E2C,#2A3240,#EEE8E3', 390000.00, NULL, 65, 'KE-F06', 'DANG_BAN'),
('BT00000050', 'SP00000025', 'YFS-W-ATP-025-TRANG-S', 'S', 'trắng', '#F4EFE8,#E2DDD2', 410000.00, NULL, 33, 'KE-F06', 'DANG_BAN'),
('BT00000051', 'SP00000026', 'YFS-W-ATP-026-TRANG-S', 'S', 'trắng', '#EDECE8', 390000.00, NULL, 27, 'KE-F07', 'DANG_BAN'),
('BT00000052', 'SP00000026', 'YFS-W-ATP-026-KEM-S', 'S', 'kem', '#EFD9D3,#FBE8E4,#444240', 410000.00, NULL, 40, 'KE-F07', 'DANG_BAN'),
('BT00000053', 'SP00000027', 'YFS-W-ATP-027-DEN-S', 'S', 'đen', '#331E1F', 390000.00, 350000.00, 34, 'KE-F08', 'DANG_BAN'),
('BT00000054', 'SP00000027', 'YFS-W-ATP-027-XANHNAVY-S', 'S', 'xanh navy', '#24283B,#101323,#DCDBD7', 410000.00, 370000.00, 47, 'KE-F08', 'DANG_BAN'),
('BT00000055', 'SP00000027', 'YFS-W-ATP-027-TRANG-S', 'S', 'trắng', '#EEEBE2,#DED9CC,#657587', 430000.00, 390000.00, 60, 'KE-F08', 'DANG_BAN'),
('BT00000056', 'SP00000028', 'YFS-W-ATP-028-BE-S', 'S', 'be', '#C6C6C8,#AFAEB2', 390000.00, NULL, 41, 'KE-F09', 'DANG_BAN'),
('BT00000057', 'SP00000028', 'YFS-W-ATP-028-DODO-S', 'S', 'đỏ đô', '#6C2A34', 410000.00, NULL, 54, 'KE-F09', 'DANG_BAN'),
('BT00000058', 'SP00000028', 'YFS-W-ATP-028-XANHDUONG-S', 'S', 'xanh dương', '#3C63B2', 430000.00, NULL, 67, 'KE-F09', 'DANG_BAN'),
('BT00000059', 'SP00000029', 'YFS-W-ATP-029-DEN-S', 'S', 'đen', '#232323', 390000.00, NULL, 48, 'KE-F10', 'DANG_BAN'),
('BT00000060', 'SP00000029', 'YFS-W-ATP-029-BE-S', 'S', 'be', '#F1CBC0', 410000.00, NULL, 61, 'KE-F10', 'DANG_BAN'),
('BT00000061', 'SP00000029', 'YFS-W-ATP-029-KEM-S', 'S', 'kem', '#DED4C5,#D6C8B8', 430000.00, NULL, 29, 'KE-F10', 'DANG_BAN'),
('BT00000062', 'SP00000030', 'YFS-W-ADTTCT-030-KEM-S', 'S', 'kem', '#ECD7C4,#DDBFA4', 690000.00, 650000.00, 55, 'KE-F11', 'DANG_BAN'),
('BT00000063', 'SP00000030', 'YFS-W-ADTTCT-030-BE-S', 'S', 'be', '#ECC8C5,#FAE1E0,#F5D6D2', 710000.00, 670000.00, 68, 'KE-F11', 'DANG_BAN'),
('BT00000064', 'SP00000030', 'YFS-W-ADTTCT-030-DO-S', 'S', 'đỏ', '#BA2C46,#98132B', 730000.00, 690000.00, 36, 'KE-F11', 'DANG_BAN'),
('BT00000065', 'SP00000031', 'YFS-W-ADTTCT-031-BE-S', 'S', 'be', '#C3CA87,#D8DFA3', 690000.00, NULL, 62, 'KE-F12', 'DANG_BAN'),
('BT00000066', 'SP00000031', 'YFS-W-ADTTCT-031-BE-M', 'M', 'be', '#EBC9C9,#F1D4D5,#F7DFDF', 710000.00, NULL, 30, 'KE-F12', 'DANG_BAN'),
('BT00000067', 'SP00000032', 'YFS-W-ADTTCT-032-KEM-S', 'S', 'kem', '#E6E2BC,#CFC99E', 690000.00, NULL, 69, 'KE-F13', 'DANG_BAN'),
('BT00000068', 'SP00000032', 'YFS-W-ADTTCT-032-TRANG-S', 'S', 'trắng', '#EBE9E6,#DBD7D1', 710000.00, NULL, 37, 'KE-F13', 'DANG_BAN'),
('BT00000069', 'SP00000033', 'YFS-W-ADTTCT-033-BE-S', 'S', 'be', '#D9B3C5,#EDD0DF,#BD8FA5', 690000.00, 650000.00, 31, 'KE-F14', 'DANG_BAN'),
('BT00000070', 'SP00000033', 'YFS-W-ADTTCT-033-XANHCYAN-S', 'S', 'xanh cyan', '#869FC9,#A5BFE7', 710000.00, 670000.00, 44, 'KE-F14', 'DANG_BAN'),
('BT00000071', 'SP00000033', 'YFS-W-ADTTCT-033-BE-M', 'M', 'be', '#C4C7C9,#D5D8D9,#B2B5B5,#E6E9EA', 730000.00, 690000.00, 57, 'KE-F14', 'DANG_BAN'),
('BT00000072', 'SP00000034', 'YFS-W-ADTTCT-034-KEM-S', 'S', 'kem', '#F5DAD9,#FBE6E4,#EDCCC8', 690000.00, NULL, 38, 'KE-F15', 'DANG_BAN'),
('BT00000073', 'SP00000034', 'YFS-W-ADTTCT-034-BE-S', 'S', 'be', '#C0C9C6,#D7DDDC,#A3ADA8', 710000.00, NULL, 51, 'KE-F15', 'DANG_BAN'),
('BT00000074', 'SP00000034', 'YFS-W-ADTTCT-034-DO-S', 'S', 'đỏ', '#B92B47,#90132C', 730000.00, NULL, 64, 'KE-F15', 'DANG_BAN'),
('BT00000075', 'SP00000035', 'YFS-W-CV-035-XANHNAVY-S', 'S', 'xanh navy', '#2B374F,#131C2C', 690000.00, NULL, 45, 'KE-F16', 'DANG_BAN'),
('BT00000076', 'SP00000036', 'YFS-W-CV-036-XANHNAVY-S', 'S', 'xanh navy', '#363D5D,#434D70,#0D0E17', 690000.00, 650000.00, 52, 'KE-F17', 'DANG_BAN'),
('BT00000077', 'SP00000036', 'YFS-W-CV-036-NAU-S', 'S', 'nâu', '#484849,#181818,#383839', 710000.00, 670000.00, 65, 'KE-F17', 'DANG_BAN'),
('BT00000078', 'SP00000036', 'YFS-W-CV-036-TRANG-S', 'S', 'trắng', '#EFEFEF', 730000.00, 690000.00, 33, 'KE-F17', 'DANG_BAN'),
('BT00000079', 'SP00000037', 'YFS-W-CV-037-BE-S', 'S', 'be', '#B7B4BF,#98949D', 690000.00, NULL, 59, 'KE-F18', 'DANG_BAN'),
('BT00000080', 'SP00000038', 'YFS-W-CV-038-XAM-S', 'S', 'xám', '#5180B9,#4571AE', 690000.00, NULL, 66, 'KE-F19', 'DANG_BAN'),
('BT00000081', 'SP00000038', 'YFS-W-CV-038-XANHNAVY-S', 'S', 'xanh navy', '#202840', 710000.00, NULL, 34, 'KE-F19', 'DANG_BAN'),
('BT00000082', 'SP00000038', 'YFS-W-CV-038-XAM-M', 'M', 'xám', '#83878A,#A5A9AD,#585C5F', 730000.00, NULL, 47, 'KE-F19', 'DANG_BAN'),
('BT00000083', 'SP00000039', 'YFS-W-CV-039-NAU-S', 'S', 'nâu', '#554C4B,#2B2424,#736968', 690000.00, 650000.00, 28, 'KE-F20', 'DANG_BAN'),
('BT00000084', 'SP00000039', 'YFS-W-CV-039-DEN-S', 'S', 'đen', '#151516,#2F2E31,#3B393F', 710000.00, 670000.00, 41, 'KE-F20', 'DANG_BAN'),
('BT00000085', 'SP00000039', 'YFS-W-CV-039-TRANG-S', 'S', 'trắng', '#EFEEE9', 730000.00, 690000.00, 54, 'KE-F20', 'DANG_BAN'),
('BT00000086', 'SP00000040', 'YFS-W-CV-040-TRANG-S', 'S', 'trắng', '#F1F1F1', 690000.00, NULL, 35, 'KE-F01', 'DANG_BAN'),
('BT00000087', 'SP00000040', 'YFS-W-CV-040-BE-S', 'S', 'be', '#CEC4BB', 710000.00, NULL, 48, 'KE-F01', 'DANG_BAN'),
('BT00000088', 'SP00000040', 'YFS-W-CV-040-XAM-S', 'S', 'xám', '#706E7D,#555462', 730000.00, NULL, 61, 'KE-F01', 'DANG_BAN'),
('BT00000089', 'SP00000041', 'YFS-W-DLT-041-BE-S', 'S', 'be', '#DAB4AF', 690000.00, NULL, 42, 'KE-F02', 'DANG_BAN'),
('BT00000090', 'SP00000041', 'YFS-W-DLT-041-KEM-S', 'S', 'kem', '#E3E0D0,#F0EDDF', 710000.00, NULL, 55, 'KE-F02', 'DANG_BAN'),
('BT00000091', 'SP00000042', 'YFS-W-DLT-042-DEN-S', 'S', 'đen', '#141414', 690000.00, 650000.00, 49, 'KE-F03', 'DANG_BAN'),
('BT00000092', 'SP00000042', 'YFS-W-DLT-042-BE-S', 'S', 'be', '#CABEBA,#A79893', 710000.00, 670000.00, 62, 'KE-F03', 'DANG_BAN'),
('BT00000093', 'SP00000043', 'YFS-W-DLT-043-TRANG-S', 'S', 'trắng', '#EFE6DA,#E4DBCF', 690000.00, NULL, 56, 'KE-F04', 'DANG_BAN'),
('BT00000094', 'SP00000043', 'YFS-W-DLT-043-TRANG-M', 'M', 'trắng', '#F5DEE0,#ECD2D5', 710000.00, NULL, 69, 'KE-F04', 'DANG_BAN'),
('BT00000095', 'SP00000044', 'YFS-W-DLT-044-XANHNAVY-S', 'S', 'xanh navy', '#1D263B,#131B32', 690000.00, NULL, 63, 'KE-F05', 'DANG_BAN'),
('BT00000096', 'SP00000044', 'YFS-W-DLT-044-BE-S', 'S', 'be', '#D5C9BB,#E8DDCE', 710000.00, NULL, 31, 'KE-F05', 'DANG_BAN'),
('BT00000097', 'SP00000045', 'YFS-W-DLT-045-BE-S', 'S', 'be', '#BDAA80', 690000.00, 650000.00, 25, 'KE-F06', 'DANG_BAN'),
('BT00000098', 'SP00000045', 'YFS-W-DLT-045-XANHDUONG-S', 'S', 'xanh dương', '#3E659E', 710000.00, 670000.00, 38, 'KE-F06', 'DANG_BAN'),
('BT00000099', 'SP00000045', 'YFS-W-DLT-045-DEN-S', 'S', 'đen', '#202330', 730000.00, 690000.00, 51, 'KE-F06', 'DANG_BAN'),
('BT00000100', 'SP00000046', 'YFS-W-QJ-046-DEN-S', 'S', 'đen', '#171717', 450000.00, NULL, 32, 'KE-F07', 'DANG_BAN'),
('BT00000101', 'SP00000046', 'YFS-W-QJ-046-TRANG-S', 'S', 'trắng', '#F1EADE', 470000.00, NULL, 45, 'KE-F07', 'DANG_BAN'),
('BT00000102', 'SP00000046', 'YFS-W-QJ-046-TRANG-M', 'M', 'trắng', '#EDEBEA', 490000.00, NULL, 58, 'KE-F07', 'DANG_BAN'),
('BT00000103', 'SP00000047', 'YFS-W-QJ-047-DEN-S', 'S', 'đen', '#191C2A', 450000.00, NULL, 39, 'KE-F08', 'DANG_BAN'),
('BT00000104', 'SP00000047', 'YFS-W-QJ-047-XANHCYAN-S', 'S', 'xanh cyan', '#9CA5B0,#B2BAC4,#828C98,#D5D8D9', 470000.00, NULL, 52, 'KE-F08', 'DANG_BAN'),
('BT00000105', 'SP00000048', 'YFS-W-QJ-048-TRANG-S', 'S', 'trắng', '#F0E8DD,#E3D9CC,#48515C', 450000.00, 410000.00, 46, 'KE-F09', 'DANG_BAN'),
('BT00000106', 'SP00000048', 'YFS-W-QJ-048-KEM-S', 'S', 'kem', '#E9DDD2,#D6C7B9', 470000.00, 430000.00, 59, 'KE-F09', 'DANG_BAN'),
('BT00000107', 'SP00000049', 'YFS-W-QJ-049-XAM-S', 'S', 'xám', '#7B8C94,#8F9FA6,#A4B3B8', 450000.00, NULL, 53, 'KE-F10', 'DANG_BAN'),
('BT00000108', 'SP00000049', 'YFS-W-QJ-049-DEN-S', 'S', 'đen', '#161B29', 470000.00, NULL, 66, 'KE-F10', 'DANG_BAN'),
('BT00000109', 'SP00000050', 'YFS-W-QJ-050-XAM-S', 'S', 'xám', '#5D768C,#3D566D,#8CA1B0', 450000.00, NULL, 60, 'KE-F11', 'DANG_BAN'),
('BT00000110', 'SP00000050', 'YFS-W-QJ-050-XANHNAVY-S', 'S', 'xanh navy', '#2E3E52,#48596C,#1B2637,#687785', 470000.00, NULL, 28, 'KE-F11', 'DANG_BAN'),
('BT00000111', 'SP00000050', 'YFS-W-QJ-050-XAM-M', 'M', 'xám', '#7A7A7C,#ACACAC,#474749', 490000.00, NULL, 41, 'KE-F11', 'DANG_BAN'),
('BT00000112', 'SP00000051', 'YFS-W-QJ-051-XANHDUONG-S', 'S', 'xanh dương', '#496583,#354F6A,#5E7A95', 450000.00, 410000.00, 67, 'KE-F12', 'DANG_BAN'),
('BT00000113', 'SP00000051', 'YFS-W-QJ-051-XANHCYAN-S', 'S', 'xanh cyan', '#7C9ABC,#5E7B9F', 470000.00, 430000.00, 35, 'KE-F12', 'DANG_BAN'),
('BT00000114', 'SP00000051', 'YFS-W-QJ-051-NAU-S', 'S', 'nâu', '#414140,#2F2F2F', 490000.00, 450000.00, 48, 'KE-F12', 'DANG_BAN'),
('BT00000115', 'SP00000052', 'YFS-W-QN-052-DEN-S', 'S', 'đen', '#1F2028', 350000.00, NULL, 29, 'KE-F13', 'DANG_BAN'),
('BT00000116', 'SP00000052', 'YFS-W-QN-052-NAU-S', 'S', 'nâu', '#365348,#43675B,#4D776C', 370000.00, NULL, 42, 'KE-F13', 'DANG_BAN'),
('BT00000117', 'SP00000052', 'YFS-W-QN-052-NAU-M', 'M', 'nâu', '#7C5145,#946859', 390000.00, NULL, 55, 'KE-F13', 'DANG_BAN'),
('BT00000118', 'SP00000053', 'YFS-W-QN-053-XANHOLIVE-S', 'S', 'xanh olive', '#7E774D', 350000.00, NULL, 36, 'KE-F14', 'DANG_BAN'),
('BT00000119', 'SP00000054', 'YFS-W-QN-054-NAU-S', 'S', 'nâu', '#615151', 350000.00, 310000.00, 43, 'KE-F15', 'DANG_BAN'),
('BT00000120', 'SP00000054', 'YFS-W-QN-054-BE-S', 'S', 'be', '#CCCCCF,#DDDEE0', 370000.00, 330000.00, 56, 'KE-F15', 'DANG_BAN'),
('BT00000121', 'SP00000054', 'YFS-W-QN-054-NAU-M', 'M', 'nâu', '#464645,#3C3C3C,#323232', 390000.00, 350000.00, 69, 'KE-F15', 'DANG_BAN'),
('BT00000122', 'SP00000055', 'YFS-W-QS-055-DEN-S', 'S', 'đen', '#1F1F22', 250000.00, NULL, 50, 'KE-F16', 'DANG_BAN'),
('BT00000123', 'SP00000055', 'YFS-W-QS-055-BE-S', 'S', 'be', '#D3BCAC', 270000.00, NULL, 63, 'KE-F16', 'DANG_BAN'),
('BT00000124', 'SP00000056', 'YFS-W-QS-056-BE-S', 'S', 'be', '#BABB96,#8E9067,#D9D9C7,#5F613D', 250000.00, NULL, 57, 'KE-F17', 'DANG_BAN'),
('BT00000125', 'SP00000056', 'YFS-W-QS-056-BE-M', 'M', 'be', '#EAC1C0,#F6D8D7', 270000.00, NULL, 25, 'KE-F17', 'DANG_BAN'),
('BT00000126', 'SP00000057', 'YFS-W-QS-057-NAU-S', 'S', 'nâu', '#405768,#263744,#5E798D,#D6D6D3,#89A0B1', 250000.00, 210000.00, 64, 'KE-F18', 'DANG_BAN'),
('BT00000127', 'SP00000057', 'YFS-W-QS-057-XANHCYAN-S', 'S', 'xanh cyan', '#879AA9,#A7B8C6,#D1D7DC,#657887,#40505D', 270000.00, 230000.00, 32, 'KE-F18', 'DANG_BAN'),
('BT00000128', 'SP00000058', 'YFS-W-QS-058-DEN-S', 'S', 'đen', '#441F21', 250000.00, NULL, 26, 'KE-F19', 'DANG_BAN'),
('BT00000129', 'SP00000058', 'YFS-W-QS-058-XANHDUONG-S', 'S', 'xanh dương', '#525F7F,#3D4765,#6A7798', 270000.00, NULL, 39, 'KE-F19', 'DANG_BAN'),
('BT00000130', 'SP00000059', 'YFS-W-QS-059-BE-S', 'S', 'be', '#CAC2B8', 250000.00, NULL, 33, 'KE-F20', 'DANG_BAN'),
('BT00000131', 'SP00000060', 'YFS-W-QS-060-BE-S', 'S', 'be', '#E49680,#D88874,#BF715D', 250000.00, 210000.00, 40, 'KE-F01', 'DANG_BAN'),
('BT00000132', 'SP00000061', 'YFS-W-QS-061-TRANG-S', 'S', 'trắng', '#F1EDE9,#E6E0D9,#DAD0C6', 250000.00, NULL, 47, 'KE-F02', 'DANG_BAN'),
('BT00000133', 'SP00000061', 'YFS-W-QS-061-BE-S', 'S', 'be', '#C2C3A4,#DDDECA,#A1A27B', 270000.00, NULL, 60, 'KE-F02', 'DANG_BAN'),
('BT00000134', 'SP00000062', 'YFS-W-QTCS-062-DEN-S', 'S', 'đen', '#1D1D22', 450000.00, NULL, 54, 'KE-F03', 'DANG_BAN'),
('BT00000135', 'SP00000062', 'YFS-W-QTCS-062-XANHNAVY-S', 'S', 'xanh navy', '#202E4B', 470000.00, NULL, 67, 'KE-F03', 'DANG_BAN'),
('BT00000136', 'SP00000062', 'YFS-W-QTCS-062-NAU-S', 'S', 'nâu', '#464343,#333130', 490000.00, NULL, 35, 'KE-F03', 'DANG_BAN'),
('BT00000137', 'SP00000063', 'YFS-W-QTCS-063-DEN-S', 'S', 'đen', '#181822', 450000.00, 410000.00, 61, 'KE-F04', 'DANG_BAN'),
('BT00000138', 'SP00000063', 'YFS-W-QTCS-063-TRANG-S', 'S', 'trắng', '#F1EAE5', 470000.00, 430000.00, 29, 'KE-F04', 'DANG_BAN'),
('BT00000139', 'SP00000064', 'YFS-W-QTCS-064-XANHNAVY-S', 'S', 'xanh navy', '#403F42,#49494E,#302F33,#D9D7D4', 450000.00, NULL, 68, 'KE-F05', 'DANG_BAN'),
('BT00000140', 'SP00000065', 'YFS-W-QTCS-065-XANHNAVY-S', 'S', 'xanh navy', '#3B3F40,#2F3133', 450000.00, NULL, 30, 'KE-F06', 'DANG_BAN'),
('BT00000141', 'SP00000065', 'YFS-W-QTCS-065-DEN-S', 'S', 'đen', '#2C2C2B', 470000.00, NULL, 43, 'KE-F06', 'DANG_BAN'),
('BT00000142', 'SP00000065', 'YFS-W-QTCS-065-TRANG-S', 'S', 'trắng', '#F1F0EA', 490000.00, NULL, 56, 'KE-F06', 'DANG_BAN'),
('BT00000143', 'SP00000066', 'YFS-W-QTCS-066-NAU-S', 'S', 'nâu', '#54433D,#281E1B', 450000.00, 410000.00, 37, 'KE-F07', 'DANG_BAN'),
('BT00000144', 'SP00000066', 'YFS-W-QTCS-066-DEN-S', 'S', 'đen', '#222223,#353435', 470000.00, 430000.00, 50, 'KE-F07', 'DANG_BAN'),
('BT00000145', 'SP00000067', 'YFS-M-AGV-067-NAU-S', 'S', 'nâu', '#565354,#423F40,#6E6A6D,#2D2C2D', 690000.00, NULL, 44, 'KE-M08', 'DANG_BAN'),
('BT00000146', 'SP00000068', 'YFS-M-AGV-068-DEN-S', 'S', 'đen', '#23212C', 690000.00, NULL, 51, 'KE-M09', 'DANG_BAN'),
('BT00000147', 'SP00000068', 'YFS-M-AGV-068-BE-S', 'S', 'be', '#C3C0C1,#A7A4A6,#88828C', 710000.00, NULL, 64, 'KE-M09', 'DANG_BAN'),
('BT00000148', 'SP00000068', 'YFS-M-AGV-068-DEN-M', 'M', 'đen', '#181818', 730000.00, NULL, 32, 'KE-M09', 'DANG_BAN'),
('BT00000149', 'SP00000069', 'YFS-M-AGV-069-DEN-S', 'S', 'đen', '#21222D', 690000.00, 650000.00, 58, 'KE-M10', 'DANG_BAN'),
('BT00000150', 'SP00000070', 'YFS-M-AGV-070-KEM-S', 'S', 'kem', '#EAD7C5,#E1CAB9', 690000.00, NULL, 65, 'KE-M11', 'DANG_BAN'),
('BT00000151', 'SP00000071', 'YFS-M-AGV-071-XANHNAVY-S', 'S', 'xanh navy', '#2C303F,#191F2A', 690000.00, NULL, 27, 'KE-M12', 'DANG_BAN'),
('BT00000152', 'SP00000071', 'YFS-M-AGV-071-BE-S', 'S', 'be', '#B9B9B9,#A9A9A9,#888789', 710000.00, NULL, 40, 'KE-M12', 'DANG_BAN'),
('BT00000153', 'SP00000071', 'YFS-M-AGV-071-KEM-S', 'S', 'kem', '#DDD3CD,#D1C7BF', 730000.00, NULL, 53, 'KE-M12', 'DANG_BAN'),
('BT00000154', 'SP00000072', 'YFS-M-ALC-072-XAM-S', 'S', 'xám', '#72757F,#595D66', 350000.00, 310000.00, 34, 'KE-M13', 'DANG_BAN'),
('BT00000155', 'SP00000072', 'YFS-M-ALC-072-BE-S', 'S', 'be', '#CDC8BC', 370000.00, 330000.00, 47, 'KE-M13', 'DANG_BAN'),
('BT00000156', 'SP00000073', 'YFS-M-ALC-073-DEN-S', 'S', 'đen', '#181C29', 350000.00, NULL, 41, 'KE-M14', 'DANG_BAN'),
('BT00000157', 'SP00000073', 'YFS-M-ALC-073-BE-S', 'S', 'be', '#DDCBBB,#EEDFCE', 370000.00, NULL, 54, 'KE-M14', 'DANG_BAN'),
('BT00000158', 'SP00000074', 'YFS-M-ALC-074-BE-S', 'S', 'be', '#DDCAB6,#ECE0D1,#7C161D', 350000.00, NULL, 48, 'KE-M15', 'DANG_BAN'),
('BT00000159', 'SP00000075', 'YFS-M-ALC-075-NAU-S', 'S', 'nâu', '#625251', 350000.00, 310000.00, 55, 'KE-M16', 'DANG_BAN'),
('BT00000160', 'SP00000075', 'YFS-M-ALC-075-NAU-M', 'M', 'nâu', '#4D564D,#5E675E', 370000.00, 330000.00, 68, 'KE-M16', 'DANG_BAN'),
('BT00000161', 'SP00000075', 'YFS-M-ALC-075-NAU-L', 'L', 'nâu', '#58595F', 390000.00, 350000.00, 36, 'KE-M16', 'DANG_BAN'),
('BT00000162', 'SP00000076', 'YFS-M-ALC-076-XANHNAVY-S', 'S', 'xanh navy', '#353C49,#484F5B,#222836', 350000.00, NULL, 62, 'KE-M17', 'DANG_BAN'),
('BT00000163', 'SP00000076', 'YFS-M-ALC-076-NAU-S', 'S', 'nâu', '#47463A,#333329', 370000.00, NULL, 30, 'KE-M17', 'DANG_BAN'),
('BT00000164', 'SP00000076', 'YFS-M-ALC-076-XANHNAVY-M', 'M', 'xanh navy', '#3B3C3E,#4D4F50,#28292B', 390000.00, NULL, 43, 'KE-M17', 'DANG_BAN'),
('BT00000165', 'SP00000077', 'YFS-M-ANH-077-TRANG-S', 'S', 'trắng', '#EFEAE4,#E2DBD5,#D7D1C9', 350000.00, NULL, 69, 'KE-M18', 'DANG_BAN'),
('BT00000166', 'SP00000077', 'YFS-M-ANH-077-XANHNAVY-S', 'S', 'xanh navy', '#363B42,#23292D,#4A4F55,#686E74', 370000.00, NULL, 37, 'KE-M18', 'DANG_BAN'),
('BT00000167', 'SP00000077', 'YFS-M-ANH-077-DEN-S', 'S', 'đen', '#181C2C', 390000.00, NULL, 50, 'KE-M18', 'DANG_BAN'),
('BT00000168', 'SP00000078', 'YFS-M-ANH-078-DEN-S', 'S', 'đen', '#0E111E,#282B39', 350000.00, 310000.00, 31, 'KE-M19', 'DANG_BAN'),
('BT00000169', 'SP00000078', 'YFS-M-ANH-078-NAU-S', 'S', 'nâu', '#5D504A,#81736E,#2B1F1A,#A99D97,#DCD1CC', 370000.00, 330000.00, 44, 'KE-M19', 'DANG_BAN'),
('BT00000170', 'SP00000078', 'YFS-M-ANH-078-XAM-S', 'S', 'xám', '#8C8B88,#63625F,#B7B6B3,#EBEAE8,#2B2A28', 390000.00, 350000.00, 57, 'KE-M19', 'DANG_BAN'),
('BT00000171', 'SP00000079', 'YFS-M-ANH-079-KEM-S', 'S', 'kem', '#E8E0D2,#EFE8DC', 350000.00, NULL, 38, 'KE-M20', 'DANG_BAN'),
('BT00000172', 'SP00000080', 'YFS-M-ANH-080-TRANG-S', 'S', 'trắng', '#EFE3D7,#E6D8CA,#D4C3B3,#B7A390', 350000.00, NULL, 45, 'KE-M01', 'DANG_BAN'),
('BT00000173', 'SP00000080', 'YFS-M-ANH-080-DEN-S', 'S', 'đen', '#27272B', 370000.00, NULL, 58, 'KE-M01', 'DANG_BAN'),
('BT00000174', 'SP00000081', 'YFS-M-ANH-081-BE-S', 'S', 'be', '#D0C2B0,#E3D8C9,#EDE5D6', 350000.00, 310000.00, 52, 'KE-M02', 'DANG_BAN'),
('BT00000175', 'SP00000082', 'YFS-M-AP-082-DEN-S', 'S', 'đen', '#1B1D1F', 390000.00, NULL, 59, 'KE-M03', 'DANG_BAN'),
('BT00000176', 'SP00000082', 'YFS-M-AP-082-XANHNAVY-S', 'S', 'xanh navy', '#28344E,#141C2E', 410000.00, NULL, 27, 'KE-M03', 'DANG_BAN'),
('BT00000177', 'SP00000082', 'YFS-M-AP-082-TRANG-S', 'S', 'trắng', '#E8E7ED,#CDCCD3,#232935', 430000.00, NULL, 40, 'KE-M03', 'DANG_BAN'),
('BT00000178', 'SP00000083', 'YFS-M-AP-083-TRANG-S', 'S', 'trắng', '#E9E9E9,#CDCDCD', 390000.00, NULL, 66, 'KE-M04', 'DANG_BAN'),
('BT00000179', 'SP00000083', 'YFS-M-AP-083-XAM-S', 'S', 'xám', '#959899,#B9BEBF,#666767', 410000.00, NULL, 34, 'KE-M04', 'DANG_BAN'),
('BT00000180', 'SP00000083', 'YFS-M-AP-083-XANHNAVY-S', 'S', 'xanh navy', '#262D3F,#131821', 430000.00, NULL, 47, 'KE-M04', 'DANG_BAN'),
('BT00000181', 'SP00000084', 'YFS-M-AP-084-DEN-S', 'S', 'đen', '#1E212C,#333A47,#DEDEDE', 390000.00, 350000.00, 28, 'KE-M05', 'DANG_BAN'),
('BT00000182', 'SP00000084', 'YFS-M-AP-084-TRANG-S', 'S', 'trắng', '#E8E8E8,#D9D9D8,#C7C5C3,#1A1B23', 410000.00, 370000.00, 41, 'KE-M05', 'DANG_BAN'),
('BT00000183', 'SP00000085', 'YFS-M-AP-085-TRANG-S', 'S', 'trắng', '#E9E9E9,#C7C6C6', 390000.00, NULL, 35, 'KE-M06', 'DANG_BAN'),
('BT00000184', 'SP00000085', 'YFS-M-AP-085-TRANG-M', 'M', 'trắng', '#F3EBE3,#DFD4CA,#C4B7AC,#2A2B37', 410000.00, NULL, 48, 'KE-M06', 'DANG_BAN'),
('BT00000185', 'SP00000085', 'YFS-M-AP-085-DEN-S', 'S', 'đen', '#1A1E2A', 430000.00, NULL, 61, 'KE-M06', 'DANG_BAN'),
('BT00000186', 'SP00000086', 'YFS-M-AP-086-XANHCYAN-S', 'S', 'xanh cyan', '#789EB3,#5A7B8F,#456275,#293F4D', 390000.00, NULL, 42, 'KE-M07', 'DANG_BAN'),
('BT00000187', 'SP00000086', 'YFS-M-AP-086-BE-S', 'S', 'be', '#D8B8BE,#AC898F', 410000.00, NULL, 55, 'KE-M07', 'DANG_BAN'),
('BT00000188', 'SP00000086', 'YFS-M-AP-086-BE-M', 'M', 'be', '#D8B981,#F5DAA6,#B4925D', 430000.00, NULL, 68, 'KE-M07', 'DANG_BAN'),
('BT00000189', 'SP00000087', 'YFS-M-ASM-087-KEM-S', 'S', 'kem', '#DCDCD9,#E5E4E2,#CECECC', 390000.00, 350000.00, 49, 'KE-M08', 'DANG_BAN'),
('BT00000190', 'SP00000087', 'YFS-M-ASM-087-BE-S', 'S', 'be', '#C2C2C0', 410000.00, 370000.00, 62, 'KE-M08', 'DANG_BAN'),
('BT00000191', 'SP00000087', 'YFS-M-ASM-087-XANHNAVY-S', 'S', 'xanh navy', '#393D47,#484D58', 430000.00, 390000.00, 30, 'KE-M08', 'DANG_BAN'),
('BT00000192', 'SP00000088', 'YFS-M-ASM-088-DEN-S', 'S', 'đen', '#15161F,#2C2D3F', 390000.00, NULL, 56, 'KE-M09', 'DANG_BAN'),
('BT00000193', 'SP00000088', 'YFS-M-ASM-088-BE-S', 'S', 'be', '#C7CCDD,#DEE2F1,#B1B4C6', 410000.00, NULL, 69, 'KE-M09', 'DANG_BAN'),
('BT00000194', 'SP00000088', 'YFS-M-ASM-088-TRANG-S', 'S', 'trắng', '#C3D5F1,#A5BADD,#849BC0,#5B739B', 430000.00, NULL, 37, 'KE-M09', 'DANG_BAN'),
('BT00000195', 'SP00000089', 'YFS-M-ASM-089-BE-S', 'S', 'be', '#C1B8AE,#96897E', 390000.00, NULL, 63, 'KE-M10', 'DANG_BAN'),
('BT00000196', 'SP00000089', 'YFS-M-ASM-089-TRANG-S', 'S', 'trắng', '#EAE8EB,#D7D7DA,#C1BFC5', 410000.00, NULL, 31, 'KE-M10', 'DANG_BAN'),
('BT00000197', 'SP00000089', 'YFS-M-ASM-089-XAM-S', 'S', 'xám', '#8992A2,#A2ACBC,#626976', 430000.00, NULL, 44, 'KE-M10', 'DANG_BAN'),
('BT00000198', 'SP00000090', 'YFS-M-ASM-090-XANHMINT-S', 'S', 'xanh mint', '#ACC6DE', 390000.00, 350000.00, 25, 'KE-M11', 'DANG_BAN'),
('BT00000199', 'SP00000090', 'YFS-M-ASM-090-DEN-S', 'S', 'đen', '#1A1D2B', 410000.00, 370000.00, 38, 'KE-M11', 'DANG_BAN'),
('BT00000200', 'SP00000091', 'YFS-M-ASM-091-XANHMINT-S', 'S', 'xanh mint', '#A9C3D3,#C4DDEB', 390000.00, NULL, 32, 'KE-M12', 'DANG_BAN'),
('BT00000201', 'SP00000091', 'YFS-M-ASM-091-TRANG-S', 'S', 'trắng', '#F0E3E9,#E3D6D9,#D1BCBD', 410000.00, NULL, 45, 'KE-M12', 'DANG_BAN'),
('BT00000202', 'SP00000091', 'YFS-M-ASM-091-TRANG-M', 'M', 'trắng', '#EDE4E5,#D6C9C7', 430000.00, NULL, 58, 'KE-M12', 'DANG_BAN'),
('BT00000203', 'SP00000092', 'YFS-M-AT-092-XAM-S', 'S', 'xám', '#998778', 250000.00, NULL, 39, 'KE-M13', 'DANG_BAN'),
('BT00000204', 'SP00000092', 'YFS-M-AT-092-NAU-S', 'S', 'nâu', '#49403B,#39312D', 270000.00, NULL, 52, 'KE-M13', 'DANG_BAN'),
('BT00000205', 'SP00000092', 'YFS-M-AT-092-DEN-S', 'S', 'đen', '#121213', 290000.00, NULL, 65, 'KE-M13', 'DANG_BAN'),
('BT00000206', 'SP00000093', 'YFS-M-AT-093-DEN-S', 'S', 'đen', '#1A1A26', 250000.00, 210000.00, 46, 'KE-M14', 'DANG_BAN'),
('BT00000207', 'SP00000093', 'YFS-M-AT-093-NAU-S', 'S', 'nâu', '#625857,#786B6B', 270000.00, 230000.00, 59, 'KE-M14', 'DANG_BAN'),
('BT00000208', 'SP00000094', 'YFS-M-AT-094-XAM-S', 'S', 'xám', '#868968,#787A5A', 250000.00, NULL, 53, 'KE-M15', 'DANG_BAN'),
('BT00000209', 'SP00000094', 'YFS-M-AT-094-XANHNAVY-S', 'S', 'xanh navy', '#293447', 270000.00, NULL, 66, 'KE-M15', 'DANG_BAN'),
('BT00000210', 'SP00000094', 'YFS-M-AT-094-XAM-M', 'M', 'xám', '#7C7A85', 290000.00, NULL, 34, 'KE-M15', 'DANG_BAN'),
('BT00000211', 'SP00000095', 'YFS-M-AT-095-TRANG-S', 'S', 'trắng', '#F2F0EC', 250000.00, NULL, 60, 'KE-M16', 'DANG_BAN'),
('BT00000212', 'SP00000095', 'YFS-M-AT-095-DEN-S', 'S', 'đen', '#292929,#353534', 270000.00, NULL, 28, 'KE-M16', 'DANG_BAN'),
('BT00000213', 'SP00000095', 'YFS-M-AT-095-XANHDUONG-S', 'S', 'xanh dương', '#405B8A', 290000.00, NULL, 41, 'KE-M16', 'DANG_BAN'),
('BT00000214', 'SP00000096', 'YFS-M-AT-096-BE-S', 'S', 'be', '#E7C3BD', 250000.00, 210000.00, 67, 'KE-M17', 'DANG_BAN'),
('BT00000215', 'SP00000096', 'YFS-M-AT-096-KEM-S', 'S', 'kem', '#DCDAD2,#E4E4DB,#CCCBBF', 270000.00, 230000.00, 35, 'KE-M17', 'DANG_BAN'),
('BT00000216', 'SP00000096', 'YFS-M-AT-096-XAM-S', 'S', 'xám', '#75768A', 290000.00, 250000.00, 48, 'KE-M17', 'DANG_BAN'),
('BT00000217', 'SP00000097', 'YFS-M-QJ-097-XANHMINT-S', 'S', 'xanh mint', '#A7B1B8,#808D98', 450000.00, NULL, 29, 'KE-M18', 'DANG_BAN'),
('BT00000218', 'SP00000098', 'YFS-M-QJ-098-XANHMINT-S', 'S', 'xanh mint', '#A4B6C1,#6B8497,#3F576C', 450000.00, NULL, 36, 'KE-M19', 'DANG_BAN'),
('BT00000219', 'SP00000098', 'YFS-M-QJ-098-XANHMINT-M', 'M', 'xanh mint', '#AAB8BF,#CBD6DB,#83939C', 470000.00, NULL, 49, 'KE-M19', 'DANG_BAN'),
('BT00000220', 'SP00000099', 'YFS-M-QJ-099-TRANG-S', 'S', 'trắng', '#EBE8DE', 450000.00, 410000.00, 43, 'KE-M20', 'DANG_BAN'),
('BT00000221', 'SP00000099', 'YFS-M-QJ-099-NAU-S', 'S', 'nâu', '#56422C', 470000.00, 430000.00, 56, 'KE-M20', 'DANG_BAN'),
('BT00000222', 'SP00000100', 'YFS-M-QJ-100-NAU-S', 'S', 'nâu', '#444549,#37393A', 450000.00, NULL, 50, 'KE-M01', 'DANG_BAN'),
('BT00000223', 'SP00000101', 'YFS-M-QJ-101-TRANG-S', 'S', 'trắng', '#EDEDE7', 450000.00, NULL, 57, 'KE-M02', 'DANG_BAN'),
('BT00000224', 'SP00000101', 'YFS-M-QJ-101-XANHCYAN-S', 'S', 'xanh cyan', '#809EBC,#587CA3,#426691,#2B4A70', 470000.00, NULL, 25, 'KE-M02', 'DANG_BAN'),
('BT00000225', 'SP00000101', 'YFS-M-QJ-101-XANHMINT-S', 'S', 'xanh mint', '#A0BBD5,#7D9FC3,#6084AC', 490000.00, NULL, 38, 'KE-M02', 'DANG_BAN'),
('BT00000226', 'SP00000102', 'YFS-M-QJTT-102-XANHNAVY-S', 'S', 'xanh navy', '#343543', 350000.00, 310000.00, 64, 'KE-M03', 'DANG_BAN'),
('BT00000227', 'SP00000102', 'YFS-M-QJTT-102-BE-S', 'S', 'be', '#BDBDBD,#AAAAAA', 370000.00, 330000.00, 32, 'KE-M03', 'DANG_BAN'),
('BT00000228', 'SP00000102', 'YFS-M-QJTT-102-DEN-S', 'S', 'đen', '#2C2A2E,#353438', 390000.00, 350000.00, 45, 'KE-M03', 'DANG_BAN'),
('BT00000229', 'SP00000103', 'YFS-M-QJTT-103-DEN-S', 'S', 'đen', '#222223', 350000.00, NULL, 26, 'KE-M04', 'DANG_BAN'),
('BT00000230', 'SP00000103', 'YFS-M-QJTT-103-XAM-S', 'S', 'xám', '#8D8E93', 370000.00, NULL, 39, 'KE-M04', 'DANG_BAN'),
('BT00000231', 'SP00000103', 'YFS-M-QJTT-103-XANHNAVY-S', 'S', 'xanh navy', '#272F43,#1B2336', 390000.00, NULL, 52, 'KE-M04', 'DANG_BAN'),
('BT00000232', 'SP00000104', 'YFS-M-QJTT-104-DEN-S', 'S', 'đen', '#242424', 350000.00, NULL, 33, 'KE-M05', 'DANG_BAN'),
('BT00000233', 'SP00000104', 'YFS-M-QJTT-104-XANHLA-S', 'S', 'xanh lá', '#11532D,#094020', 370000.00, NULL, 46, 'KE-M05', 'DANG_BAN'),
('BT00000234', 'SP00000104', 'YFS-M-QJTT-104-KEM-S', 'S', 'kem', '#DDDBBE,#CCC8AC', 390000.00, NULL, 59, 'KE-M05', 'DANG_BAN'),
('BT00000235', 'SP00000105', 'YFS-M-QJTT-105-XANHNAVY-S', 'S', 'xanh navy', '#2B3746', 350000.00, 310000.00, 40, 'KE-M06', 'DANG_BAN'),
('BT00000236', 'SP00000105', 'YFS-M-QJTT-105-NAU-S', 'S', 'nâu', '#50504F', 370000.00, 330000.00, 53, 'KE-M06', 'DANG_BAN'),
('BT00000237', 'SP00000105', 'YFS-M-QJTT-105-XAM-S', 'S', 'xám', '#969798,#AFB0B1,#C0C1C1', 390000.00, 350000.00, 66, 'KE-M06', 'DANG_BAN'),
('BT00000238', 'SP00000106', 'YFS-M-QJTT-106-XANHNAVY-S', 'S', 'xanh navy', '#313946', 350000.00, NULL, 47, 'KE-M07', 'DANG_BAN'),
('BT00000239', 'SP00000106', 'YFS-M-QJTT-106-XAM-S', 'S', 'xám', '#707071', 370000.00, NULL, 60, 'KE-M07', 'DANG_BAN'),
('BT00000240', 'SP00000106', 'YFS-M-QJTT-106-DEN-S', 'S', 'đen', '#313130', 390000.00, NULL, 28, 'KE-M07', 'DANG_BAN'),
('BT00000241', 'SP00000107', 'YFS-M-QKC-107-BE-S', 'S', 'be', '#B7B2A3,#A7A193', 350000.00, NULL, 54, 'KE-M08', 'DANG_BAN'),
('BT00000242', 'SP00000107', 'YFS-M-QKC-107-BE-M', 'M', 'be', '#CCA27D', 370000.00, NULL, 67, 'KE-M08', 'DANG_BAN'),
('BT00000243', 'SP00000107', 'YFS-M-QKC-107-DEN-S', 'S', 'đen', '#1A1A1A', 390000.00, NULL, 35, 'KE-M08', 'DANG_BAN'),
('BT00000244', 'SP00000108', 'YFS-M-QKC-108-NAU-S', 'S', 'nâu', '#54553C,#63654A', 350000.00, 310000.00, 61, 'KE-M09', 'DANG_BAN'),
('BT00000245', 'SP00000108', 'YFS-M-QKC-108-DEN-S', 'S', 'đen', '#313130,#3D3D3C', 370000.00, 330000.00, 29, 'KE-M09', 'DANG_BAN'),
('BT00000246', 'SP00000108', 'YFS-M-QKC-108-XANHNAVY-S', 'S', 'xanh navy', '#373D4D', 390000.00, 350000.00, 42, 'KE-M09', 'DANG_BAN'),
('BT00000247', 'SP00000109', 'YFS-M-QKC-109-KEM-S', 'S', 'kem', '#E3DED3,#EBE7DF,#D8D1C5', 350000.00, NULL, 68, 'KE-M10', 'DANG_BAN'),
('BT00000248', 'SP00000109', 'YFS-M-QKC-109-DEN-S', 'S', 'đen', '#202020', 370000.00, NULL, 36, 'KE-M10', 'DANG_BAN'),
('BT00000249', 'SP00000109', 'YFS-M-QKC-109-KEM-M', 'M', 'kem', '#E0DACC,#CFC8B7', 390000.00, NULL, 49, 'KE-M10', 'DANG_BAN'),
('BT00000250', 'SP00000110', 'YFS-M-QKC-110-DEN-S', 'S', 'đen', '#323232,#3C3C3C,#464646', 350000.00, NULL, 30, 'KE-M11', 'DANG_BAN'),
('BT00000251', 'SP00000110', 'YFS-M-QKC-110-NAU-S', 'S', 'nâu', '#5F5346,#7C7061', 370000.00, NULL, 43, 'KE-M11', 'DANG_BAN'),
('BT00000252', 'SP00000110', 'YFS-M-QKC-110-NAU-M', 'M', 'nâu', '#4C4D4F', 390000.00, NULL, 56, 'KE-M11', 'DANG_BAN'),
('BT00000253', 'SP00000111', 'YFS-M-QKC-111-DEN-S', 'S', 'đen', '#111111', 350000.00, 310000.00, 37, 'KE-M12', 'DANG_BAN'),
('BT00000254', 'SP00000111', 'YFS-M-QKC-111-BE-S', 'S', 'be', '#C6B189,#A28A5D', 370000.00, 330000.00, 50, 'KE-M12', 'DANG_BAN'),
('BT00000255', 'SP00000112', 'YFS-M-QS-112-XANHCYAN-S', 'S', 'xanh cyan', '#8EA3B3,#A8BCCB,#C8D8E4,#6F8698', 250000.00, NULL, 44, 'KE-M13', 'DANG_BAN'),
('BT00000256', 'SP00000113', 'YFS-M-QS-113-BE-S', 'S', 'be', '#D2C2AD,#E4D6C5', 250000.00, NULL, 51, 'KE-M14', 'DANG_BAN'),
('BT00000257', 'SP00000113', 'YFS-M-QS-113-DEN-S', 'S', 'đen', '#161618', 270000.00, NULL, 64, 'KE-M14', 'DANG_BAN'),
('BT00000258', 'SP00000114', 'YFS-M-QS-114-DEN-S', 'S', 'đen', '#282828,#363636', 250000.00, 210000.00, 58, 'KE-M15', 'DANG_BAN'),
('BT00000259', 'SP00000114', 'YFS-M-QS-114-XANHNAVY-S', 'S', 'xanh navy', '#313A4E', 270000.00, 230000.00, 26, 'KE-M15', 'DANG_BAN'),
('BT00000260', 'SP00000114', 'YFS-M-QS-114-XAM-S', 'S', 'xám', '#6B7680,#535C65,#2A323A', 290000.00, 250000.00, 39, 'KE-M15', 'DANG_BAN'),
('BT00000261', 'SP00000115', 'YFS-M-QS-115-XAM-S', 'S', 'xám', '#8F8E90', 250000.00, NULL, 65, 'KE-M16', 'DANG_BAN'),
('BT00000262', 'SP00000115', 'YFS-M-QS-115-BE-S', 'S', 'be', '#C3C1C3,#D9D6D7,#A7A5A6', 270000.00, NULL, 33, 'KE-M16', 'DANG_BAN'),
('BT00000263', 'SP00000115', 'YFS-M-QS-115-XAM-M', 'M', 'xám', '#6C6F5E,#565848', 290000.00, NULL, 46, 'KE-M16', 'DANG_BAN'),
('BT00000264', 'SP00000116', 'YFS-M-QS-116-XAM-S', 'S', 'xám', '#5F6A70,#515C62', 250000.00, NULL, 27, 'KE-M17', 'DANG_BAN'),
('BT00000265', 'SP00000116', 'YFS-M-QS-116-NAU-S', 'S', 'nâu', '#4A4E51,#3C4041', 270000.00, NULL, 40, 'KE-M17', 'DANG_BAN'),
('BT00000266', 'SP00000116', 'YFS-M-QS-116-KEM-S', 'S', 'kem', '#DCD8C7,#CDC8B6', 290000.00, NULL, 53, 'KE-M17', 'DANG_BAN'),
('BT00000267', 'SP00000117', 'YFS-M-QTA-117-BE-S', 'S', 'be', '#CCCCCC,#DFDEDF', 450000.00, 410000.00, 34, 'KE-M18', 'DANG_BAN'),
('BT00000268', 'SP00000117', 'YFS-M-QTA-117-BE-M', 'M', 'be', '#D2C6BC,#DFD7CC', 470000.00, 430000.00, 47, 'KE-M18', 'DANG_BAN'),
('BT00000269', 'SP00000117', 'YFS-M-QTA-117-DEN-S', 'S', 'đen', '#232323', 490000.00, 450000.00, 60, 'KE-M18', 'DANG_BAN'),
('BT00000270', 'SP00000118', 'YFS-M-QTA-118-XAM-S', 'S', 'xám', '#7D7E6F', 450000.00, NULL, 41, 'KE-M19', 'DANG_BAN'),
('BT00000271', 'SP00000118', 'YFS-M-QTA-118-DEN-S', 'S', 'đen', '#28272C,#363638', 470000.00, NULL, 54, 'KE-M19', 'DANG_BAN'),
('BT00000272', 'SP00000119', 'YFS-M-QTA-119-XAM-S', 'S', 'xám', '#6A6C6F,#535354', 450000.00, NULL, 48, 'KE-M20', 'DANG_BAN'),
('BT00000273', 'SP00000119', 'YFS-M-QTA-119-DEN-S', 'S', 'đen', '#252525', 470000.00, NULL, 61, 'KE-M20', 'DANG_BAN'),
('BT00000274', 'SP00000120', 'YFS-M-QTA-120-KEM-S', 'S', 'kem', '#E6DBCF,#DBD2C7', 450000.00, 410000.00, 55, 'KE-M01', 'DANG_BAN'),
('BT00000275', 'SP00000120', 'YFS-M-QTA-120-DEN-S', 'S', 'đen', '#1D1C1C', 470000.00, 430000.00, 68, 'KE-M01', 'DANG_BAN'),
('BT00000276', 'SP00000120', 'YFS-M-QTA-120-BE-S', 'S', 'be', '#D2CFD0,#DDDBDD', 490000.00, 450000.00, 36, 'KE-M01', 'DANG_BAN'),
('BT00000277', 'SP00000121', 'YFS-M-QTA-121-DEN-S', 'S', 'đen', '#202130,#272D3D', 450000.00, NULL, 62, 'KE-M02', 'DANG_BAN'),
('BT00000278', 'SP00000121', 'YFS-M-QTA-121-XAM-S', 'S', 'xám', '#676767,#545454', 470000.00, NULL, 30, 'KE-M02', 'DANG_BAN'),
('BT00000279', 'SP00000121', 'YFS-M-QTA-121-BE-S', 'S', 'be', '#CECBCA', 490000.00, NULL, 43, 'KE-M02', 'DANG_BAN');

INSERT INTO BienTheSanPham (MaBienThe, MaSanPham, MaQuanLyHangHoa, KichCo, TenMau, MaMauSac, GiaNiemYet, GiaKhuyenMai, SoLuongTonKho, ViTriGiaKe, TrangThai) VALUES
('BT00000280', 'SP00000015', 'YFS-W-ALC-015-HONG-S', 'S', 'hồng', '#FB4A7B', 350000.00, NULL, 45, 'KE-F16', 'DANG_BAN'),
('BT00000281', 'SP00000015', 'YFS-W-ALC-015-XANHNHAT-S', 'S', 'xanh nhạt', '#AFCFF1,#BFDCFB', 350000.00, NULL, 52, 'KE-F16', 'DANG_BAN'),
('BT00000282', 'SP00000015', 'YFS-W-ALC-015-XAMNHAT-S', 'S', 'xám nhạt', '#C4C4C2,#B1B0AF', 350000.00, NULL, 59, 'KE-F16', 'DANG_BAN'),
('BT00000283', 'SP00000015', 'YFS-W-ALC-015-DEN-S', 'S', 'đen', '#212121', 350000.00, NULL, 36, 'KE-F16', 'DANG_BAN'),
('BT00000284', 'SP00000015', 'YFS-W-ALC-015-DODO-S', 'S', 'đỏ đô', '#392826,#46352F', 350000.00, NULL, 43, 'KE-F16', 'DANG_BAN'),
('BT00000285', 'SP00000015', 'YFS-W-ALC-015-NAUTAY-S', 'S', 'nâu tây', '#C2B1A0', 350000.00, NULL, 50, 'KE-F16', 'DANG_BAN'),
('BT00000286', 'SP00000016', 'YFS-W-AN-016-XANHTHAN-S', 'S', 'xanh than', '#2E3953', 350000.00, NULL, 57, 'KE-F17', 'DANG_BAN'),
('BT00000287', 'SP00000016', 'YFS-W-AN-016-VANGKEM-S', 'S', 'vàng kem', '#EEEDE2,#DEDCCF', 350000.00, NULL, 64, 'KE-F17', 'DANG_BAN'),
('BT00000288', 'SP00000027', 'YFS-W-ATP-027-HONGPHAN-S', 'S', 'hồng phấn', '#FAE6DC,#EFD2C5,#E1BFB2,#626F7F', 390000.00, NULL, 41, 'KE-F08', 'DANG_BAN'),
('BT00000289', 'SP00000028', 'YFS-W-ATP-028-XANHTHAN-S', 'S', 'xanh than', '#293145', 390000.00, NULL, 48, 'KE-F09', 'DANG_BAN'),
('BT00000290', 'SP00000028', 'YFS-W-ATP-028-DEN-S', 'S', 'đen', '#222222', 390000.00, NULL, 55, 'KE-F09', 'DANG_BAN'),
('BT00000291', 'SP00000028', 'YFS-W-ATP-028-TRANG-S', 'S', 'trắng', '#EFEEEE', 390000.00, NULL, 62, 'KE-F09', 'DANG_BAN'),
('BT00000292', 'SP00000028', 'YFS-W-ATP-028-VANGKEM-S', 'S', 'vàng kem', '#EBE8BB', 390000.00, NULL, 39, 'KE-F09', 'DANG_BAN'),
('BT00000293', 'SP00000028', 'YFS-W-ATP-028-HONGPHAN-S', 'S', 'hồng phấn', '#F78B9A', 390000.00, NULL, 46, 'KE-F09', 'DANG_BAN'),
('BT00000294', 'SP00000028', 'YFS-W-ATP-028-HONGPASTEL-S', 'S', 'hồng pastel', '#F9D7D0', 390000.00, NULL, 53, 'KE-F09', 'DANG_BAN'),
('BT00000295', 'SP00000028', 'YFS-W-ATP-028-NAU-S', 'S', 'nâu', '#CE9F6A,#C29462', 390000.00, NULL, 60, 'KE-F09', 'DANG_BAN'),
('BT00000296', 'SP00000028', 'YFS-W-ATP-028-DOMAN-S', 'S', 'đỏ mận', '#4E3433', 390000.00, NULL, 37, 'KE-F09', 'DANG_BAN'),
('BT00000297', 'SP00000029', 'YFS-W-ATP-029-VANGKEM-S', 'S', 'vàng kem', '#F6ECA0', 390000.00, NULL, 44, 'KE-F10', 'DANG_BAN'),
('BT00000298', 'SP00000029', 'YFS-W-ATP-029-XAM-S', 'S', 'xám', '#A0B2A6', 390000.00, NULL, 51, 'KE-F10', 'DANG_BAN'),
('BT00000299', 'SP00000029', 'YFS-W-ATP-029-XANHCYAN-S', 'S', 'xanh cyan', '#2C4640,#223A35', 390000.00, NULL, 58, 'KE-F10', 'DANG_BAN'),
('BT00000300', 'SP00000029', 'YFS-W-ATP-029-XANHDUONG-S', 'S', 'xanh dương', '#567095,#4B6489', 390000.00, NULL, 35, 'KE-F10', 'DANG_BAN'),
('BT00000301', 'SP00000029', 'YFS-W-ATP-029-XAMKHOI-S', 'S', 'xám khói', '#777776,#5F5F5F', 390000.00, NULL, 42, 'KE-F10', 'DANG_BAN'),
('BT00000302', 'SP00000029', 'YFS-W-ATP-029-NAUDAM-S', 'S', 'nâu đậm', '#4C372E,#432F24', 390000.00, NULL, 49, 'KE-F10', 'DANG_BAN'),
('BT00000303', 'SP00000033', 'YFS-W-ADTTCT-033-DODO-S', 'S', 'đỏ đô', '#9C112B,#C52846', 690000.00, NULL, 56, 'KE-F14', 'DANG_BAN'),
('BT00000304', 'SP00000036', 'YFS-W-CV-036-XAM-S', 'S', 'xám', '#90927B', 690000.00, NULL, 63, 'KE-F17', 'DANG_BAN'),
('BT00000305', 'SP00000038', 'YFS-W-CV-038-HONGPHAN-S', 'S', 'hồng phấn', '#D8BEBA', 690000.00, NULL, 40, 'KE-F19', 'DANG_BAN'),
('BT00000306', 'SP00000040', 'YFS-W-CV-040-BESANG-S', 'S', 'be sáng', '#E0D9D6,#D2C8C5', 690000.00, NULL, 47, 'KE-F01', 'DANG_BAN'),
('BT00000307', 'SP00000050', 'YFS-W-QJ-050-NAUTAY-S', 'S', 'nâu tây', '#C6B9A3,#E0D6C4', 450000.00, NULL, 54, 'KE-F11', 'DANG_BAN'),
('BT00000308', 'SP00000050', 'YFS-W-QJ-050-NAUDAM-S', 'S', 'nâu đậm', '#635340,#95846D', 450000.00, NULL, 61, 'KE-F11', 'DANG_BAN'),
('BT00000309', 'SP00000051', 'YFS-W-QJ-051-XANHTHAN-S', 'S', 'xanh than', '#2F364A', 450000.00, NULL, 38, 'KE-F12', 'DANG_BAN'),
('BT00000310', 'SP00000054', 'YFS-W-QN-054-XANHNAVY-S', 'S', 'xanh navy', '#313C5E,#3F4970', 350000.00, NULL, 45, 'KE-F15', 'DANG_BAN'),
('BT00000311', 'SP00000062', 'YFS-W-QTCS-062-TRANG-S', 'S', 'trắng', '#EAEAE8', 450000.00, NULL, 52, 'KE-F03', 'DANG_BAN'),
('BT00000312', 'SP00000065', 'YFS-W-QTCS-065-XAM-S', 'S', 'xám', '#ACADAF,#969799', 450000.00, NULL, 59, 'KE-F06', 'DANG_BAN'),
('BT00000313', 'SP00000068', 'YFS-M-AGV-068-BESANG-S', 'S', 'be sáng', '#D6CAC5,#E6DCD8', 690000.00, NULL, 36, 'KE-M09', 'DANG_BAN'),
('BT00000314', 'SP00000071', 'YFS-M-AGV-071-DEN-S', 'S', 'đen', '#131313', 690000.00, NULL, 43, 'KE-M12', 'DANG_BAN'),
('BT00000315', 'SP00000075', 'YFS-M-ALC-075-DO-S', 'S', 'đỏ', '#B1313E', 350000.00, NULL, 50, 'KE-M16', 'DANG_BAN'),
('BT00000316', 'SP00000075', 'YFS-M-ALC-075-XANHNAVY-S', 'S', 'xanh navy', '#4A5B74', 350000.00, NULL, 57, 'KE-M16', 'DANG_BAN'),
('BT00000317', 'SP00000077', 'YFS-M-ANH-077-THANCHI-S', 'S', 'than chì', '#151515', 350000.00, NULL, 64, 'KE-M18', 'DANG_BAN'),
('BT00000318', 'SP00000078', 'YFS-M-ANH-078-XAMDAM-S', 'S', 'xám đậm', '#2C2E34,#0A0B0F,#515358,#7E8085', 350000.00, NULL, 41, 'KE-M19', 'DANG_BAN'),
('BT00000319', 'SP00000078', 'YFS-M-ANH-078-TRANG-S', 'S', 'trắng', '#F2EDE9,#CAC3BF', 350000.00, NULL, 48, 'KE-M19', 'DANG_BAN'),
('BT00000320', 'SP00000082', 'YFS-M-AP-082-XAM-S', 'S', 'xám', '#736E76,#524C53', 390000.00, NULL, 55, 'KE-M03', 'DANG_BAN'),
('BT00000321', 'SP00000082', 'YFS-M-AP-082-XAMNHAT-S', 'S', 'xám nhạt', '#BFBEC2,#A5A5A9,#8A898E', 390000.00, NULL, 62, 'KE-M03', 'DANG_BAN'),
('BT00000322', 'SP00000082', 'YFS-M-AP-082-NAUDAM-S', 'S', 'nâu đậm', '#32231E', 390000.00, NULL, 39, 'KE-M03', 'DANG_BAN'),
('BT00000323', 'SP00000082', 'YFS-M-AP-082-DODO-S', 'S', 'đỏ đô', '#642434,#42121D', 390000.00, NULL, 46, 'KE-M03', 'DANG_BAN'),
('BT00000324', 'SP00000086', 'YFS-M-AP-086-XANHTHAN-S', 'S', 'xanh than', '#161A27', 390000.00, NULL, 53, 'KE-M07', 'DANG_BAN'),
('BT00000325', 'SP00000086', 'YFS-M-AP-086-XAM-S', 'S', 'xám', '#869797,#ABBDBE,#C7D8D9', 390000.00, NULL, 60, 'KE-M07', 'DANG_BAN'),
('BT00000326', 'SP00000086', 'YFS-M-AP-086-TRANG-S', 'S', 'trắng', '#E8E8E8,#CFCECD', 390000.00, NULL, 37, 'KE-M07', 'DANG_BAN'),
('BT00000327', 'SP00000086', 'YFS-M-AP-086-BESANG-S', 'S', 'be sáng', '#D0C1B4,#EEE3D8,#AC9A8C', 390000.00, NULL, 44, 'KE-M07', 'DANG_BAN'),
('BT00000328', 'SP00000086', 'YFS-M-AP-086-DEN-S', 'S', 'đen', '#1B1A1B', 390000.00, NULL, 51, 'KE-M07', 'DANG_BAN'),
('BT00000329', 'SP00000088', 'YFS-M-ASM-088-TRANGKEM-S', 'S', 'trắng kem', '#EAE9EB,#D6D6D9,#BEBCC2', 390000.00, NULL, 58, 'KE-M09', 'DANG_BAN'),
('BT00000330', 'SP00000091', 'YFS-M-ASM-091-XANHTHAN-S', 'S', 'xanh than', '#253049,#0C1124', 390000.00, NULL, 35, 'KE-M12', 'DANG_BAN'),
('BT00000331', 'SP00000091', 'YFS-M-ASM-091-XANHREU-S', 'S', 'xanh rêu', '#A7BBB3,#C0CFC8,#D3DEDA', 390000.00, NULL, 42, 'KE-M12', 'DANG_BAN'),
('BT00000332', 'SP00000091', 'YFS-M-ASM-091-TRANGKEM-S', 'S', 'trắng kem', '#EBEBEB,#DCDCDC,#D1D1D1', 390000.00, NULL, 49, 'KE-M12', 'DANG_BAN'),
('BT00000333', 'SP00000091', 'YFS-M-ASM-091-XAMNHAT-S', 'S', 'xám nhạt', '#C7C6CB,#E1E1E2', 390000.00, NULL, 56, 'KE-M12', 'DANG_BAN'),
('BT00000334', 'SP00000092', 'YFS-M-AT-092-XAMDAM-S', 'S', 'xám đậm', '#4C4B39,#343224', 250000.00, NULL, 63, 'KE-M13', 'DANG_BAN'),
('BT00000335', 'SP00000092', 'YFS-M-AT-092-XAMNHAT-S', 'S', 'xám nhạt', '#C6CCCD,#E0E4E7', 250000.00, NULL, 40, 'KE-M13', 'DANG_BAN'),
('BT00000336', 'SP00000092', 'YFS-M-AT-092-TRANG-S', 'S', 'trắng', '#EAE9EA,#D9D9D9,#C8C7C8', 250000.00, NULL, 47, 'KE-M13', 'DANG_BAN'),
('BT00000337', 'SP00000092', 'YFS-M-AT-092-BE-S', 'S', 'be', '#D0C4BB', 250000.00, NULL, 54, 'KE-M13', 'DANG_BAN'),
('BT00000338', 'SP00000092', 'YFS-M-AT-092-DODO-S', 'S', 'đỏ đô', '#6A3633,#401A1A', 250000.00, NULL, 61, 'KE-M13', 'DANG_BAN'),
('BT00000339', 'SP00000092', 'YFS-M-AT-092-XANHTHAN-S', 'S', 'xanh than', '#171B2A,#262B3F', 250000.00, NULL, 38, 'KE-M13', 'DANG_BAN'),
('BT00000340', 'SP00000092', 'YFS-M-AT-092-XAMCHI-S', 'S', 'xám chì', '#373536,#2B2929', 250000.00, NULL, 45, 'KE-M13', 'DANG_BAN'),
('BT00000341', 'SP00000092', 'YFS-M-AT-092-XAMTHAN-S', 'S', 'xám than', '#465164,#384254,#56647D', 250000.00, NULL, 52, 'KE-M13', 'DANG_BAN'),
('BT00000342', 'SP00000092', 'YFS-M-AT-092-XAMTOI-S', 'S', 'xám tối', '#37404C,#475160', 250000.00, NULL, 59, 'KE-M13', 'DANG_BAN'),
('BT00000343', 'SP00000092', 'YFS-M-AT-092-XAMDEN-S', 'S', 'xám đen', '#383637,#2B292A', 250000.00, NULL, 36, 'KE-M13', 'DANG_BAN'),
('BT00000344', 'SP00000092', 'YFS-M-AT-092-XANHNAVY-S', 'S', 'xanh navy', '#49556D,#353E51', 250000.00, NULL, 43, 'KE-M13', 'DANG_BAN'),
('BT00000345', 'SP00000094', 'YFS-M-AT-094-HONGPHAN-S', 'S', 'hồng phấn', '#E7B2B4', 250000.00, NULL, 50, 'KE-M15', 'DANG_BAN'),
('BT00000346', 'SP00000094', 'YFS-M-AT-094-TRANG-S', 'S', 'trắng', '#F3F2F4', 250000.00, NULL, 57, 'KE-M15', 'DANG_BAN'),
('BT00000347', 'SP00000094', 'YFS-M-AT-094-XAMDAM-S', 'S', 'xám đậm', '#4D4E52', 250000.00, NULL, 64, 'KE-M15', 'DANG_BAN'),
('BT00000348', 'SP00000094', 'YFS-M-AT-094-DODO-S', 'S', 'đỏ đô', '#74292A', 250000.00, NULL, 41, 'KE-M15', 'DANG_BAN'),
('BT00000349', 'SP00000094', 'YFS-M-AT-094-XAMKHOI-S', 'S', 'xám khói', '#AAB0A2,#B6BBAF,#EAECEA', 250000.00, NULL, 48, 'KE-M15', 'DANG_BAN'),
('BT00000350', 'SP00000095', 'YFS-M-AT-095-NAUTAY-S', 'S', 'nâu tây', '#CAB9A4', 250000.00, NULL, 55, 'KE-M16', 'DANG_BAN'),
('BT00000351', 'SP00000095', 'YFS-M-AT-095-XAMDAM-S', 'S', 'xám đậm', '#515256,#5F6063,#3D3D42', 250000.00, NULL, 62, 'KE-M16', 'DANG_BAN'),
('BT00000352', 'SP00000095', 'YFS-M-AT-095-XAM-S', 'S', 'xám', '#747462', 250000.00, NULL, 39, 'KE-M16', 'DANG_BAN'),
('BT00000353', 'SP00000096', 'YFS-M-AT-096-DODO-S', 'S', 'đỏ đô', '#7B2E37', 250000.00, NULL, 46, 'KE-M17', 'DANG_BAN'),
('BT00000354', 'SP00000096', 'YFS-M-AT-096-XAMDAM-S', 'S', 'xám đậm', '#52463C', 250000.00, NULL, 53, 'KE-M17', 'DANG_BAN'),
('BT00000355', 'SP00000096', 'YFS-M-AT-096-XANHTHAN-S', 'S', 'xanh than', '#333B4A', 250000.00, NULL, 60, 'KE-M17', 'DANG_BAN'),
('BT00000356', 'SP00000096', 'YFS-M-AT-096-XAMKHOI-S', 'S', 'xám khói', '#6D6F82', 250000.00, NULL, 37, 'KE-M17', 'DANG_BAN'),
('BT00000357', 'SP00000096', 'YFS-M-AT-096-BESANG-S', 'S', 'be sáng', '#DCD7CB,#CFCBBD', 250000.00, NULL, 44, 'KE-M17', 'DANG_BAN'),
('BT00000358', 'SP00000096', 'YFS-M-AT-096-XAMCHI-S', 'S', 'xám chì', '#373839,#222224', 250000.00, NULL, 51, 'KE-M17', 'DANG_BAN'),
('BT00000359', 'SP00000101', 'YFS-M-QJ-101-XAMDAM-S', 'S', 'xám đậm', '#515150,#363536,#757573', 450000.00, NULL, 58, 'KE-M02', 'DANG_BAN'),
('BT00000360', 'SP00000104', 'YFS-M-QJTT-104-DODO-S', 'S', 'đỏ đô', '#59262E,#4B1B23,#71373F', 350000.00, NULL, 35, 'KE-M05', 'DANG_BAN'),
('BT00000361', 'SP00000104', 'YFS-M-QJTT-104-XAMDAM-S', 'S', 'xám đậm', '#4C5359,#373D43,#61686F', 350000.00, NULL, 42, 'KE-M05', 'DANG_BAN'),
('BT00000362', 'SP00000105', 'YFS-M-QJTT-105-DEN-S', 'S', 'đen', '#262627', 350000.00, NULL, 49, 'KE-M06', 'DANG_BAN'),
('BT00000363', 'SP00000105', 'YFS-M-QJTT-105-XAMKHOI-S', 'S', 'xám khói', '#B8B6A8,#A7A697', 350000.00, NULL, 56, 'KE-M06', 'DANG_BAN'),
('BT00000364', 'SP00000106', 'YFS-M-QJTT-106-NAUTAY-S', 'S', 'nâu tây', '#C2AC8F', 350000.00, NULL, 63, 'KE-M07', 'DANG_BAN'),
('BT00000365', 'SP00000106', 'YFS-M-QJTT-106-XAMKHOI-S', 'S', 'xám khói', '#65665E,#595953', 350000.00, NULL, 40, 'KE-M07', 'DANG_BAN'),
('BT00000366', 'SP00000107', 'YFS-M-QKC-107-BESANG-S', 'S', 'be sáng', '#E5DBD0,#ECE4DA,#DBD3C9', 350000.00, NULL, 47, 'KE-M08', 'DANG_BAN'),
('BT00000367', 'SP00000108', 'YFS-M-QKC-108-NAUCAFE-S', 'S', 'nâu cafe', '#874B3E', 350000.00, NULL, 54, 'KE-M09', 'DANG_BAN'),
('BT00000368', 'SP00000108', 'YFS-M-QKC-108-NAUTAY-S', 'S', 'nâu tây', '#C1B7A1', 350000.00, NULL, 61, 'KE-M09', 'DANG_BAN'),
('BT00000369', 'SP00000114', 'YFS-M-QS-114-XANHBIENSAU-S', 'S', 'xanh biển sâu', '#366296', 250000.00, NULL, 38, 'KE-M15', 'DANG_BAN'),
('BT00000370', 'SP00000114', 'YFS-M-QS-114-XAMDAM-S', 'S', 'xám đậm', '#475662,#2F3C45', 250000.00, NULL, 45, 'KE-M15', 'DANG_BAN'),
('BT00000371', 'SP00000114', 'YFS-M-QS-114-XAMNHAT-S', 'S', 'xám nhạt', '#BEC0C0,#A6A7A8', 250000.00, NULL, 52, 'KE-M15', 'DANG_BAN'),
('BT00000372', 'SP00000114', 'YFS-M-QS-114-XAMKHOI-S', 'S', 'xám khói', '#777777', 250000.00, NULL, 59, 'KE-M15', 'DANG_BAN'),
('BT00000373', 'SP00000115', 'YFS-M-QS-115-XANHTHAN-S', 'S', 'xanh than', '#253148,#192435', 250000.00, NULL, 36, 'KE-M16', 'DANG_BAN'),
('BT00000374', 'SP00000115', 'YFS-M-QS-115-DEN-S', 'S', 'đen', '#252324', 250000.00, NULL, 43, 'KE-M16', 'DANG_BAN'),
('BT00000375', 'SP00000115', 'YFS-M-QS-115-TRANG-S', 'S', 'trắng', '#E8E9EA,#D9DBDC,#D1D1D1', 250000.00, NULL, 50, 'KE-M16', 'DANG_BAN'),
('BT00000376', 'SP00000116', 'YFS-M-QS-116-XANHNAVY-S', 'S', 'xanh navy', '#517389,#426479', 250000.00, NULL, 57, 'KE-M17', 'DANG_BAN'),
('BT00000377', 'SP00000116', 'YFS-M-QS-116-NAUTAY-S', 'S', 'nâu tây', '#AA895F', 250000.00, NULL, 64, 'KE-M17', 'DANG_BAN'),
('BT00000378', 'SP00000116', 'YFS-M-QS-116-XAMKHOI-S', 'S', 'xám khói', '#636C57,#6B755F,#5A624F', 250000.00, NULL, 41, 'KE-M17', 'DANG_BAN');

INSERT INTO BienTheSanPham (MaBienThe, MaSanPham, MaQuanLyHangHoa, KichCo, TenMau, MaMauSac, GiaNiemYet, GiaKhuyenMai, SoLuongTonKho, ViTriGiaKe, TrangThai) VALUES
('BT00000379', 'SP00000001', 'YFS-W-AGC-001-DEN-XS', 'XS', 'đen', '#1A1919', 350000.00, NULL, 45, 'KE-F02', 'DANG_BAN'),
('BT00000380', 'SP00000002', 'YFS-W-AGC-002-TRANG-XS', 'XS', 'trắng', '#EEEEEC', 350000.00, NULL, 56, 'KE-F03', 'DANG_BAN'),
('BT00000381', 'SP00000003', 'YFS-W-AGC-003-KEM-XS', 'XS', 'kem', '#CAD8D4,#BBC9C6,#F1EBDF', 350000.00, 310000.00, 27, 'KE-F04', 'DANG_BAN'),
('BT00000382', 'SP00000004', 'YFS-W-AGC-004-TRANG-XS', 'XS', 'trắng', '#EBEAEC', 350000.00, NULL, 38, 'KE-F05', 'DANG_BAN'),
('BT00000383', 'SP00000005', 'YFS-W-AGC-005-BE-XS', 'XS', 'be', '#CEAF87,#B5936B', 350000.00, NULL, 49, 'KE-F06', 'DANG_BAN'),
('BT00000384', 'SP00000006', 'YFS-W-AKB-006-TRANG-XS', 'XS', 'trắng', '#F0EBE2,#DFD7C7,#CEC8BE', 350000.00, 310000.00, 60, 'KE-F07', 'DANG_BAN'),
('BT00000385', 'SP00000007', 'YFS-W-AKB-007-XAM-XS', 'XS', 'xám', '#A38873,#EEECE2,#CBC1BA,#725844', 350000.00, NULL, 31, 'KE-F08', 'DANG_BAN'),
('BT00000386', 'SP00000008', 'YFS-W-AKB-008-DEN-XS', 'XS', 'đen', '#181818', 350000.00, NULL, 42, 'KE-F09', 'DANG_BAN'),
('BT00000387', 'SP00000009', 'YFS-W-AKB-009-KEM-XS', 'XS', 'kem', '#E4D8CD,#C5B5A5,#F2E8DB', 350000.00, 310000.00, 53, 'KE-F10', 'DANG_BAN'),
('BT00000388', 'SP00000010', 'YFS-W-AKB-010-TRANG-XS', 'XS', 'trắng', '#F1EBDF,#E4DDD1,#DAD1C4', 350000.00, NULL, 64, 'KE-F11', 'DANG_BAN'),
('BT00000389', 'SP00000011', 'YFS-W-ALC-011-DEN-XS', 'XS', 'đen', '#0C0C0C', 350000.00, NULL, 35, 'KE-F12', 'DANG_BAN'),
('BT00000390', 'SP00000012', 'YFS-W-ALC-012-DEN-XS', 'XS', 'đen', '#25262A', 350000.00, 310000.00, 46, 'KE-F13', 'DANG_BAN'),
('BT00000391', 'SP00000013', 'YFS-W-ALC-013-TRANG-XS', 'XS', 'trắng', '#F7E0DB,#EFD1CC,#BBCBD3', 350000.00, NULL, 57, 'KE-F14', 'DANG_BAN'),
('BT00000392', 'SP00000014', 'YFS-W-ALC-014-XAM-XS', 'XS', 'xám', '#8F7E81,#B2A1A5,#4E4040,#D8CECE', 350000.00, NULL, 28, 'KE-F15', 'DANG_BAN'),
('BT00000393', 'SP00000015', 'YFS-W-ALC-015-KEM-XS', 'XS', 'kem', '#EBE9BC', 350000.00, 310000.00, 39, 'KE-F16', 'DANG_BAN'),
('BT00000394', 'SP00000016', 'YFS-W-AN-016-DODO-XS', 'XS', 'đỏ đô', '#652B32,#73373F,#4A1D23', 350000.00, NULL, 50, 'KE-F17', 'DANG_BAN'),
('BT00000395', 'SP00000017', 'YFS-W-AN-017-DODO-XS', 'XS', 'đỏ đô', '#66293A,#36111B', 350000.00, NULL, 61, 'KE-F18', 'DANG_BAN'),
('BT00000396', 'SP00000018', 'YFS-W-AN-018-XANHOLIVE-XS', 'XS', 'xanh olive', '#958D5D,#B7B487,#6D6237', 350000.00, 310000.00, 32, 'KE-F19', 'DANG_BAN'),
('BT00000397', 'SP00000019', 'YFS-W-ASM-019-TRANG-XS', 'XS', 'trắng', '#F2EEEA,#E4DDD6,#CFC6BF', 390000.00, NULL, 43, 'KE-F20', 'DANG_BAN'),
('BT00000398', 'SP00000020', 'YFS-W-ASM-020-TRANG-XS', 'XS', 'trắng', '#EEEDEB', 390000.00, NULL, 54, 'KE-F01', 'DANG_BAN'),
('BT00000399', 'SP00000021', 'YFS-W-ASM-021-BE-XS', 'XS', 'be', '#CFC3B3,#E7E0D3', 390000.00, 350000.00, 25, 'KE-F02', 'DANG_BAN'),
('BT00000400', 'SP00000022', 'YFS-W-ASM-022-BE-XS', 'XS', 'be', '#D4B7BE,#AC909A,#EFD2D6', 390000.00, NULL, 36, 'KE-F03', 'DANG_BAN'),
('BT00000401', 'SP00000023', 'YFS-W-ASM-023-TRANG-XS', 'XS', 'trắng', '#E9EAEB,#DADADC', 390000.00, NULL, 47, 'KE-F04', 'DANG_BAN'),
('BT00000402', 'SP00000024', 'YFS-W-ASM-024-XAM-XS', 'XS', 'xám', '#7B84A3,#929BB6,#F7F7F8', 390000.00, 350000.00, 58, 'KE-F05', 'DANG_BAN'),
('BT00000403', 'SP00000025', 'YFS-W-ATP-025-DEN-XS', 'XS', 'đen', '#171E2C,#2A3240,#EEE8E3', 390000.00, NULL, 29, 'KE-F06', 'DANG_BAN'),
('BT00000404', 'SP00000026', 'YFS-W-ATP-026-TRANG-XS', 'XS', 'trắng', '#EDECE8', 390000.00, NULL, 40, 'KE-F07', 'DANG_BAN'),
('BT00000405', 'SP00000027', 'YFS-W-ATP-027-DEN-XS', 'XS', 'đen', '#331E1F', 390000.00, 350000.00, 51, 'KE-F08', 'DANG_BAN'),
('BT00000406', 'SP00000028', 'YFS-W-ATP-028-BE-XS', 'XS', 'be', '#C6C6C8,#AFAEB2', 390000.00, NULL, 62, 'KE-F09', 'DANG_BAN'),
('BT00000407', 'SP00000029', 'YFS-W-ATP-029-DEN-XS', 'XS', 'đen', '#232323', 390000.00, NULL, 33, 'KE-F10', 'DANG_BAN'),
('BT00000408', 'SP00000030', 'YFS-W-ADTTCT-030-KEM-XS', 'XS', 'kem', '#ECD7C4,#DDBFA4', 690000.00, 650000.00, 44, 'KE-F11', 'DANG_BAN'),
('BT00000409', 'SP00000031', 'YFS-W-ADTTCT-031-BE-XS', 'XS', 'be', '#C3CA87,#D8DFA3', 690000.00, NULL, 55, 'KE-F12', 'DANG_BAN'),
('BT00000410', 'SP00000032', 'YFS-W-ADTTCT-032-KEM-XS', 'XS', 'kem', '#E6E2BC,#CFC99E', 690000.00, NULL, 26, 'KE-F13', 'DANG_BAN'),
('BT00000411', 'SP00000033', 'YFS-W-ADTTCT-033-BE-XS', 'XS', 'be', '#D9B3C5,#EDD0DF,#BD8FA5', 690000.00, 650000.00, 37, 'KE-F14', 'DANG_BAN'),
('BT00000412', 'SP00000034', 'YFS-W-ADTTCT-034-KEM-XS', 'XS', 'kem', '#F5DAD9,#FBE6E4,#EDCCC8', 690000.00, NULL, 48, 'KE-F15', 'DANG_BAN'),
('BT00000413', 'SP00000035', 'YFS-W-CV-035-XANHNAVY-XS', 'XS', 'xanh navy', '#2B374F,#131C2C', 690000.00, NULL, 59, 'KE-F16', 'DANG_BAN'),
('BT00000414', 'SP00000036', 'YFS-W-CV-036-XANHNAVY-XS', 'XS', 'xanh navy', '#363D5D,#434D70,#0D0E17', 690000.00, 650000.00, 30, 'KE-F17', 'DANG_BAN'),
('BT00000415', 'SP00000037', 'YFS-W-CV-037-BE-XS', 'XS', 'be', '#B7B4BF,#98949D', 690000.00, NULL, 41, 'KE-F18', 'DANG_BAN'),
('BT00000416', 'SP00000038', 'YFS-W-CV-038-XAM-XS', 'XS', 'xám', '#5180B9,#4571AE', 690000.00, NULL, 52, 'KE-F19', 'DANG_BAN'),
('BT00000417', 'SP00000039', 'YFS-W-CV-039-NAU-XS', 'XS', 'nâu', '#554C4B,#2B2424,#736968', 690000.00, 650000.00, 63, 'KE-F20', 'DANG_BAN'),
('BT00000418', 'SP00000040', 'YFS-W-CV-040-TRANG-XS', 'XS', 'trắng', '#F1F1F1', 690000.00, NULL, 34, 'KE-F01', 'DANG_BAN'),
('BT00000419', 'SP00000041', 'YFS-W-DLT-041-BE-XS', 'XS', 'be', '#DAB4AF', 690000.00, NULL, 45, 'KE-F02', 'DANG_BAN'),
('BT00000420', 'SP00000042', 'YFS-W-DLT-042-DEN-XS', 'XS', 'đen', '#141414', 690000.00, 650000.00, 56, 'KE-F03', 'DANG_BAN'),
('BT00000421', 'SP00000043', 'YFS-W-DLT-043-TRANG-XS', 'XS', 'trắng', '#EFE6DA,#E4DBCF', 690000.00, NULL, 27, 'KE-F04', 'DANG_BAN'),
('BT00000422', 'SP00000044', 'YFS-W-DLT-044-XANHNAVY-XS', 'XS', 'xanh navy', '#1D263B,#131B32', 690000.00, NULL, 38, 'KE-F05', 'DANG_BAN'),
('BT00000423', 'SP00000045', 'YFS-W-DLT-045-BE-XS', 'XS', 'be', '#BDAA80', 690000.00, 650000.00, 49, 'KE-F06', 'DANG_BAN'),
('BT00000424', 'SP00000046', 'YFS-W-QJ-046-DEN-XS', 'XS', 'đen', '#171717', 450000.00, NULL, 60, 'KE-F07', 'DANG_BAN'),
('BT00000425', 'SP00000047', 'YFS-W-QJ-047-DEN-XS', 'XS', 'đen', '#191C2A', 450000.00, NULL, 31, 'KE-F08', 'DANG_BAN'),
('BT00000426', 'SP00000048', 'YFS-W-QJ-048-TRANG-XS', 'XS', 'trắng', '#F0E8DD,#E3D9CC,#48515C', 450000.00, 410000.00, 42, 'KE-F09', 'DANG_BAN'),
('BT00000427', 'SP00000049', 'YFS-W-QJ-049-XAM-XS', 'XS', 'xám', '#7B8C94,#8F9FA6,#A4B3B8', 450000.00, NULL, 53, 'KE-F10', 'DANG_BAN'),
('BT00000428', 'SP00000050', 'YFS-W-QJ-050-XAM-XS', 'XS', 'xám', '#5D768C,#3D566D,#8CA1B0', 450000.00, NULL, 64, 'KE-F11', 'DANG_BAN'),
('BT00000429', 'SP00000051', 'YFS-W-QJ-051-XANHDUONG-XS', 'XS', 'xanh dương', '#496583,#354F6A,#5E7A95', 450000.00, 410000.00, 35, 'KE-F12', 'DANG_BAN'),
('BT00000430', 'SP00000052', 'YFS-W-QN-052-DEN-XS', 'XS', 'đen', '#1F2028', 350000.00, NULL, 46, 'KE-F13', 'DANG_BAN'),
('BT00000431', 'SP00000053', 'YFS-W-QN-053-XANHOLIVE-XS', 'XS', 'xanh olive', '#7E774D', 350000.00, NULL, 57, 'KE-F14', 'DANG_BAN'),
('BT00000432', 'SP00000054', 'YFS-W-QN-054-NAU-XS', 'XS', 'nâu', '#615151', 350000.00, 310000.00, 28, 'KE-F15', 'DANG_BAN'),
('BT00000433', 'SP00000055', 'YFS-W-QS-055-DEN-XS', 'XS', 'đen', '#1F1F22', 250000.00, NULL, 39, 'KE-F16', 'DANG_BAN'),
('BT00000434', 'SP00000056', 'YFS-W-QS-056-BE-XS', 'XS', 'be', '#BABB96,#8E9067,#D9D9C7,#5F613D', 250000.00, NULL, 50, 'KE-F17', 'DANG_BAN'),
('BT00000435', 'SP00000057', 'YFS-W-QS-057-NAU-XS', 'XS', 'nâu', '#405768,#263744,#5E798D,#D6D6D3,#89A0B1', 250000.00, 210000.00, 61, 'KE-F18', 'DANG_BAN'),
('BT00000436', 'SP00000058', 'YFS-W-QS-058-DEN-XS', 'XS', 'đen', '#441F21', 250000.00, NULL, 32, 'KE-F19', 'DANG_BAN'),
('BT00000437', 'SP00000059', 'YFS-W-QS-059-BE-XS', 'XS', 'be', '#CAC2B8', 250000.00, NULL, 43, 'KE-F20', 'DANG_BAN'),
('BT00000438', 'SP00000060', 'YFS-W-QS-060-BE-XS', 'XS', 'be', '#E49680,#D88874,#BF715D', 250000.00, 210000.00, 54, 'KE-F01', 'DANG_BAN'),
('BT00000439', 'SP00000061', 'YFS-W-QS-061-TRANG-XS', 'XS', 'trắng', '#F1EDE9,#E6E0D9,#DAD0C6', 250000.00, NULL, 25, 'KE-F02', 'DANG_BAN'),
('BT00000440', 'SP00000062', 'YFS-W-QTCS-062-DEN-XS', 'XS', 'đen', '#1D1D22', 450000.00, NULL, 36, 'KE-F03', 'DANG_BAN'),
('BT00000441', 'SP00000063', 'YFS-W-QTCS-063-DEN-XS', 'XS', 'đen', '#181822', 450000.00, 410000.00, 47, 'KE-F04', 'DANG_BAN'),
('BT00000442', 'SP00000064', 'YFS-W-QTCS-064-XANHNAVY-XS', 'XS', 'xanh navy', '#403F42,#49494E,#302F33,#D9D7D4', 450000.00, NULL, 58, 'KE-F05', 'DANG_BAN'),
('BT00000443', 'SP00000065', 'YFS-W-QTCS-065-XANHNAVY-XS', 'XS', 'xanh navy', '#3B3F40,#2F3133', 450000.00, NULL, 29, 'KE-F06', 'DANG_BAN'),
('BT00000444', 'SP00000066', 'YFS-W-QTCS-066-NAU-XS', 'XS', 'nâu', '#54433D,#281E1B', 450000.00, 410000.00, 40, 'KE-F07', 'DANG_BAN'),
('BT00000445', 'SP00000067', 'YFS-M-AGV-067-NAU-XXL', 'XXL', 'nâu', '#565354,#423F40,#6E6A6D,#2D2C2D', 690000.00, NULL, 51, 'KE-M08', 'DANG_BAN'),
('BT00000446', 'SP00000068', 'YFS-M-AGV-068-DEN-XXL', 'XXL', 'đen', '#23212C', 690000.00, NULL, 62, 'KE-M09', 'DANG_BAN'),
('BT00000447', 'SP00000069', 'YFS-M-AGV-069-DEN-XXL', 'XXL', 'đen', '#21222D', 690000.00, 650000.00, 33, 'KE-M10', 'DANG_BAN'),
('BT00000448', 'SP00000070', 'YFS-M-AGV-070-KEM-XXL', 'XXL', 'kem', '#EAD7C5,#E1CAB9', 690000.00, NULL, 44, 'KE-M11', 'DANG_BAN'),
('BT00000449', 'SP00000071', 'YFS-M-AGV-071-XANHNAVY-XXL', 'XXL', 'xanh navy', '#2C303F,#191F2A', 690000.00, NULL, 55, 'KE-M12', 'DANG_BAN'),
('BT00000450', 'SP00000072', 'YFS-M-ALC-072-XAM-XXL', 'XXL', 'xám', '#72757F,#595D66', 350000.00, 310000.00, 26, 'KE-M13', 'DANG_BAN'),
('BT00000451', 'SP00000073', 'YFS-M-ALC-073-DEN-XXL', 'XXL', 'đen', '#181C29', 350000.00, NULL, 37, 'KE-M14', 'DANG_BAN'),
('BT00000452', 'SP00000074', 'YFS-M-ALC-074-BE-XXL', 'XXL', 'be', '#DDCAB6,#ECE0D1,#7C161D', 350000.00, NULL, 48, 'KE-M15', 'DANG_BAN'),
('BT00000453', 'SP00000075', 'YFS-M-ALC-075-NAU-XXL', 'XXL', 'nâu', '#625251', 350000.00, 310000.00, 59, 'KE-M16', 'DANG_BAN'),
('BT00000454', 'SP00000076', 'YFS-M-ALC-076-XANHNAVY-XXL', 'XXL', 'xanh navy', '#353C49,#484F5B,#222836', 350000.00, NULL, 30, 'KE-M17', 'DANG_BAN'),
('BT00000455', 'SP00000077', 'YFS-M-ANH-077-TRANG-XXL', 'XXL', 'trắng', '#EFEAE4,#E2DBD5,#D7D1C9', 350000.00, NULL, 41, 'KE-M18', 'DANG_BAN'),
('BT00000456', 'SP00000078', 'YFS-M-ANH-078-DEN-XXL', 'XXL', 'đen', '#0E111E,#282B39', 350000.00, 310000.00, 52, 'KE-M19', 'DANG_BAN'),
('BT00000457', 'SP00000079', 'YFS-M-ANH-079-KEM-XXL', 'XXL', 'kem', '#E8E0D2,#EFE8DC', 350000.00, NULL, 63, 'KE-M20', 'DANG_BAN'),
('BT00000458', 'SP00000080', 'YFS-M-ANH-080-TRANG-XXL', 'XXL', 'trắng', '#EFE3D7,#E6D8CA,#D4C3B3,#B7A390', 350000.00, NULL, 34, 'KE-M01', 'DANG_BAN'),
('BT00000459', 'SP00000081', 'YFS-M-ANH-081-BE-XXL', 'XXL', 'be', '#D0C2B0,#E3D8C9,#EDE5D6', 350000.00, 310000.00, 45, 'KE-M02', 'DANG_BAN'),
('BT00000460', 'SP00000082', 'YFS-M-AP-082-DEN-XXL', 'XXL', 'đen', '#1B1D1F', 390000.00, NULL, 56, 'KE-M03', 'DANG_BAN'),
('BT00000461', 'SP00000083', 'YFS-M-AP-083-TRANG-XXL', 'XXL', 'trắng', '#E9E9E9,#CDCDCD', 390000.00, NULL, 27, 'KE-M04', 'DANG_BAN'),
('BT00000462', 'SP00000084', 'YFS-M-AP-084-DEN-XXL', 'XXL', 'đen', '#1E212C,#333A47,#DEDEDE', 390000.00, 350000.00, 38, 'KE-M05', 'DANG_BAN'),
('BT00000463', 'SP00000085', 'YFS-M-AP-085-TRANG-XXL', 'XXL', 'trắng', '#E9E9E9,#C7C6C6', 390000.00, NULL, 49, 'KE-M06', 'DANG_BAN'),
('BT00000464', 'SP00000086', 'YFS-M-AP-086-XANHCYAN-XXL', 'XXL', 'xanh cyan', '#789EB3,#5A7B8F,#456275,#293F4D', 390000.00, NULL, 60, 'KE-M07', 'DANG_BAN'),
('BT00000465', 'SP00000087', 'YFS-M-ASM-087-KEM-XXL', 'XXL', 'kem', '#DCDCD9,#E5E4E2,#CECECC', 390000.00, 350000.00, 31, 'KE-M08', 'DANG_BAN'),
('BT00000466', 'SP00000088', 'YFS-M-ASM-088-DEN-XXL', 'XXL', 'đen', '#15161F,#2C2D3F', 390000.00, NULL, 42, 'KE-M09', 'DANG_BAN'),
('BT00000467', 'SP00000089', 'YFS-M-ASM-089-BE-XXL', 'XXL', 'be', '#C1B8AE,#96897E', 390000.00, NULL, 53, 'KE-M10', 'DANG_BAN'),
('BT00000468', 'SP00000090', 'YFS-M-ASM-090-XANHMINT-XXL', 'XXL', 'xanh mint', '#ACC6DE', 390000.00, 350000.00, 64, 'KE-M11', 'DANG_BAN'),
('BT00000469', 'SP00000091', 'YFS-M-ASM-091-XANHMINT-XXL', 'XXL', 'xanh mint', '#A9C3D3,#C4DDEB', 390000.00, NULL, 35, 'KE-M12', 'DANG_BAN'),
('BT00000470', 'SP00000092', 'YFS-M-AT-092-XAM-XXL', 'XXL', 'xám', '#998778', 250000.00, NULL, 46, 'KE-M13', 'DANG_BAN'),
('BT00000471', 'SP00000093', 'YFS-M-AT-093-DEN-XXL', 'XXL', 'đen', '#1A1A26', 250000.00, 210000.00, 57, 'KE-M14', 'DANG_BAN'),
('BT00000472', 'SP00000094', 'YFS-M-AT-094-XAM-XXL', 'XXL', 'xám', '#868968,#787A5A', 250000.00, NULL, 28, 'KE-M15', 'DANG_BAN'),
('BT00000473', 'SP00000095', 'YFS-M-AT-095-TRANG-XXL', 'XXL', 'trắng', '#F2F0EC', 250000.00, NULL, 39, 'KE-M16', 'DANG_BAN'),
('BT00000474', 'SP00000096', 'YFS-M-AT-096-BE-XXL', 'XXL', 'be', '#E7C3BD', 250000.00, 210000.00, 50, 'KE-M17', 'DANG_BAN'),
('BT00000475', 'SP00000097', 'YFS-M-QJ-097-XANHMINT-XXL', 'XXL', 'xanh mint', '#A7B1B8,#808D98', 450000.00, NULL, 61, 'KE-M18', 'DANG_BAN'),
('BT00000476', 'SP00000098', 'YFS-M-QJ-098-XANHMINT-XXL', 'XXL', 'xanh mint', '#A4B6C1,#6B8497,#3F576C', 450000.00, NULL, 32, 'KE-M19', 'DANG_BAN'),
('BT00000477', 'SP00000099', 'YFS-M-QJ-099-TRANG-XXL', 'XXL', 'trắng', '#EBE8DE', 450000.00, 410000.00, 43, 'KE-M20', 'DANG_BAN'),
('BT00000478', 'SP00000100', 'YFS-M-QJ-100-NAU-XXL', 'XXL', 'nâu', '#444549,#37393A', 450000.00, NULL, 54, 'KE-M01', 'DANG_BAN'),
('BT00000479', 'SP00000101', 'YFS-M-QJ-101-TRANG-XXL', 'XXL', 'trắng', '#EDEDE7', 450000.00, NULL, 25, 'KE-M02', 'DANG_BAN'),
('BT00000480', 'SP00000102', 'YFS-M-QJTT-102-XANHNAVY-XXL', 'XXL', 'xanh navy', '#343543', 350000.00, 310000.00, 36, 'KE-M03', 'DANG_BAN'),
('BT00000481', 'SP00000103', 'YFS-M-QJTT-103-DEN-XXL', 'XXL', 'đen', '#222223', 350000.00, NULL, 47, 'KE-M04', 'DANG_BAN'),
('BT00000482', 'SP00000104', 'YFS-M-QJTT-104-DEN-XXL', 'XXL', 'đen', '#242424', 350000.00, NULL, 58, 'KE-M05', 'DANG_BAN'),
('BT00000483', 'SP00000105', 'YFS-M-QJTT-105-XANHNAVY-XXL', 'XXL', 'xanh navy', '#2B3746', 350000.00, 310000.00, 29, 'KE-M06', 'DANG_BAN'),
('BT00000484', 'SP00000106', 'YFS-M-QJTT-106-XANHNAVY-XXL', 'XXL', 'xanh navy', '#313946', 350000.00, NULL, 40, 'KE-M07', 'DANG_BAN'),
('BT00000485', 'SP00000107', 'YFS-M-QKC-107-BE-XXL', 'XXL', 'be', '#B7B2A3,#A7A193', 350000.00, NULL, 51, 'KE-M08', 'DANG_BAN'),
('BT00000486', 'SP00000108', 'YFS-M-QKC-108-NAU-XXL', 'XXL', 'nâu', '#54553C,#63654A', 350000.00, 310000.00, 62, 'KE-M09', 'DANG_BAN'),
('BT00000487', 'SP00000109', 'YFS-M-QKC-109-KEM-XXL', 'XXL', 'kem', '#E3DED3,#EBE7DF,#D8D1C5', 350000.00, NULL, 33, 'KE-M10', 'DANG_BAN'),
('BT00000488', 'SP00000110', 'YFS-M-QKC-110-DEN-XXL', 'XXL', 'đen', '#323232,#3C3C3C,#464646', 350000.00, NULL, 44, 'KE-M11', 'DANG_BAN'),
('BT00000489', 'SP00000111', 'YFS-M-QKC-111-DEN-XXL', 'XXL', 'đen', '#111111', 350000.00, 310000.00, 55, 'KE-M12', 'DANG_BAN'),
('BT00000490', 'SP00000112', 'YFS-M-QS-112-XANHCYAN-XXL', 'XXL', 'xanh cyan', '#8EA3B3,#A8BCCB,#C8D8E4,#6F8698', 250000.00, NULL, 26, 'KE-M13', 'DANG_BAN'),
('BT00000491', 'SP00000113', 'YFS-M-QS-113-BE-XXL', 'XXL', 'be', '#D2C2AD,#E4D6C5', 250000.00, NULL, 37, 'KE-M14', 'DANG_BAN'),
('BT00000492', 'SP00000114', 'YFS-M-QS-114-DEN-XXL', 'XXL', 'đen', '#282828,#363636', 250000.00, 210000.00, 48, 'KE-M15', 'DANG_BAN'),
('BT00000493', 'SP00000115', 'YFS-M-QS-115-XAM-XXL', 'XXL', 'xám', '#8F8E90', 250000.00, NULL, 59, 'KE-M16', 'DANG_BAN'),
('BT00000494', 'SP00000116', 'YFS-M-QS-116-XAM-XXL', 'XXL', 'xám', '#5F6A70,#515C62', 250000.00, NULL, 30, 'KE-M17', 'DANG_BAN'),
('BT00000495', 'SP00000117', 'YFS-M-QTA-117-BE-XXL', 'XXL', 'be', '#CCCCCC,#DFDEDF', 450000.00, 410000.00, 41, 'KE-M18', 'DANG_BAN'),
('BT00000496', 'SP00000118', 'YFS-M-QTA-118-XAM-XXL', 'XXL', 'xám', '#7D7E6F', 450000.00, NULL, 52, 'KE-M19', 'DANG_BAN'),
('BT00000497', 'SP00000119', 'YFS-M-QTA-119-XAM-XXL', 'XXL', 'xám', '#6A6C6F,#535354', 450000.00, NULL, 63, 'KE-M20', 'DANG_BAN'),
('BT00000498', 'SP00000120', 'YFS-M-QTA-120-KEM-XXL', 'XXL', 'kem', '#E6DBCF,#DBD2C7', 450000.00, 410000.00, 34, 'KE-M01', 'DANG_BAN'),
('BT00000499', 'SP00000121', 'YFS-M-QTA-121-DEN-XXL', 'XXL', 'đen', '#202130,#272D3D', 450000.00, NULL, 45, 'KE-M02', 'DANG_BAN'),
('BT00000500', 'SP00000001', 'YFS-W-AGC-001-DEN-M', 'M', 'đen', '#1A1919', 350000.00, NULL, 56, 'KE-F02', 'DANG_BAN'),
('BT00000501', 'SP00000002', 'YFS-W-AGC-002-TRANG-M', 'M', 'trắng', '#EEEEEC', 350000.00, NULL, 27, 'KE-F03', 'DANG_BAN'),
('BT00000502', 'SP00000003', 'YFS-W-AGC-003-KEM-M', 'M', 'kem', '#CAD8D4,#BBC9C6,#F1EBDF', 350000.00, 310000.00, 38, 'KE-F04', 'DANG_BAN'),
('BT00000503', 'SP00000004', 'YFS-W-AGC-004-TRANG-M', 'M', 'trắng', '#EBEAEC', 350000.00, NULL, 49, 'KE-F05', 'DANG_BAN'),
('BT00000504', 'SP00000006', 'YFS-W-AKB-006-TRANG-M', 'M', 'trắng', '#F0EBE2,#DFD7C7,#CEC8BE', 350000.00, 310000.00, 60, 'KE-F07', 'DANG_BAN'),
('BT00000505', 'SP00000007', 'YFS-W-AKB-007-XAM-M', 'M', 'xám', '#A38873,#EEECE2,#CBC1BA,#725844', 350000.00, NULL, 31, 'KE-F08', 'DANG_BAN'),
('BT00000506', 'SP00000008', 'YFS-W-AKB-008-DEN-M', 'M', 'đen', '#181818', 350000.00, NULL, 42, 'KE-F09', 'DANG_BAN'),
('BT00000507', 'SP00000009', 'YFS-W-AKB-009-KEM-M', 'M', 'kem', '#E4D8CD,#C5B5A5,#F2E8DB', 350000.00, 310000.00, 53, 'KE-F10', 'DANG_BAN'),
('BT00000508', 'SP00000010', 'YFS-W-AKB-010-TRANG-M', 'M', 'trắng', '#F1EBDF,#E4DDD1,#DAD1C4', 350000.00, NULL, 64, 'KE-F11', 'DANG_BAN'),
('BT00000509', 'SP00000011', 'YFS-W-ALC-011-DEN-M', 'M', 'đen', '#0C0C0C', 350000.00, NULL, 35, 'KE-F12', 'DANG_BAN'),
('BT00000510', 'SP00000012', 'YFS-W-ALC-012-DEN-M', 'M', 'đen', '#25262A', 350000.00, 310000.00, 46, 'KE-F13', 'DANG_BAN'),
('BT00000511', 'SP00000014', 'YFS-W-ALC-014-XAM-M', 'M', 'xám', '#8F7E81,#B2A1A5,#4E4040,#D8CECE', 350000.00, NULL, 57, 'KE-F15', 'DANG_BAN'),
('BT00000512', 'SP00000015', 'YFS-W-ALC-015-KEM-M', 'M', 'kem', '#EBE9BC', 350000.00, 310000.00, 28, 'KE-F16', 'DANG_BAN'),
('BT00000513', 'SP00000016', 'YFS-W-AN-016-DODO-M', 'M', 'đỏ đô', '#652B32,#73373F,#4A1D23', 350000.00, NULL, 39, 'KE-F17', 'DANG_BAN'),
('BT00000514', 'SP00000017', 'YFS-W-AN-017-DODO-M', 'M', 'đỏ đô', '#66293A,#36111B', 350000.00, NULL, 50, 'KE-F18', 'DANG_BAN'),
('BT00000515', 'SP00000018', 'YFS-W-AN-018-XANHOLIVE-M', 'M', 'xanh olive', '#958D5D,#B7B487,#6D6237', 350000.00, 310000.00, 61, 'KE-F19', 'DANG_BAN'),
('BT00000516', 'SP00000019', 'YFS-W-ASM-019-TRANG-M', 'M', 'trắng', '#F2EEEA,#E4DDD6,#CFC6BF', 390000.00, NULL, 32, 'KE-F20', 'DANG_BAN'),
('BT00000517', 'SP00000020', 'YFS-W-ASM-020-TRANG-M', 'M', 'trắng', '#EEEDEB', 390000.00, NULL, 43, 'KE-F01', 'DANG_BAN'),
('BT00000518', 'SP00000021', 'YFS-W-ASM-021-BE-M', 'M', 'be', '#CFC3B3,#E7E0D3', 390000.00, 350000.00, 54, 'KE-F02', 'DANG_BAN'),
('BT00000519', 'SP00000022', 'YFS-W-ASM-022-BE-M', 'M', 'be', '#D4B7BE,#AC909A,#EFD2D6', 390000.00, NULL, 25, 'KE-F03', 'DANG_BAN'),
('BT00000520', 'SP00000023', 'YFS-W-ASM-023-TRANG-M', 'M', 'trắng', '#E9EAEB,#DADADC', 390000.00, NULL, 36, 'KE-F04', 'DANG_BAN'),
('BT00000521', 'SP00000024', 'YFS-W-ASM-024-XAM-M', 'M', 'xám', '#7B84A3,#929BB6,#F7F7F8', 390000.00, 350000.00, 47, 'KE-F05', 'DANG_BAN'),
('BT00000522', 'SP00000025', 'YFS-W-ATP-025-DEN-M', 'M', 'đen', '#171E2C,#2A3240,#EEE8E3', 390000.00, NULL, 58, 'KE-F06', 'DANG_BAN'),
('BT00000523', 'SP00000026', 'YFS-W-ATP-026-TRANG-M', 'M', 'trắng', '#EDECE8', 390000.00, NULL, 29, 'KE-F07', 'DANG_BAN'),
('BT00000524', 'SP00000027', 'YFS-W-ATP-027-DEN-M', 'M', 'đen', '#331E1F', 390000.00, 350000.00, 40, 'KE-F08', 'DANG_BAN'),
('BT00000525', 'SP00000028', 'YFS-W-ATP-028-BE-M', 'M', 'be', '#C6C6C8,#AFAEB2', 390000.00, NULL, 51, 'KE-F09', 'DANG_BAN'),
('BT00000526', 'SP00000029', 'YFS-W-ATP-029-DEN-M', 'M', 'đen', '#232323', 390000.00, NULL, 62, 'KE-F10', 'DANG_BAN'),
('BT00000527', 'SP00000030', 'YFS-W-ADTTCT-030-KEM-M', 'M', 'kem', '#ECD7C4,#DDBFA4', 690000.00, 650000.00, 33, 'KE-F11', 'DANG_BAN'),
('BT00000528', 'SP00000032', 'YFS-W-ADTTCT-032-KEM-M', 'M', 'kem', '#E6E2BC,#CFC99E', 690000.00, NULL, 44, 'KE-F13', 'DANG_BAN'),
('BT00000529', 'SP00000034', 'YFS-W-ADTTCT-034-KEM-M', 'M', 'kem', '#F5DAD9,#FBE6E4,#EDCCC8', 690000.00, NULL, 55, 'KE-F15', 'DANG_BAN'),
('BT00000530', 'SP00000035', 'YFS-W-CV-035-XANHNAVY-M', 'M', 'xanh navy', '#2B374F,#131C2C', 690000.00, NULL, 26, 'KE-F16', 'DANG_BAN'),
('BT00000531', 'SP00000036', 'YFS-W-CV-036-XANHNAVY-M', 'M', 'xanh navy', '#363D5D,#434D70,#0D0E17', 690000.00, 650000.00, 37, 'KE-F17', 'DANG_BAN'),
('BT00000532', 'SP00000037', 'YFS-W-CV-037-BE-M', 'M', 'be', '#B7B4BF,#98949D', 690000.00, NULL, 48, 'KE-F18', 'DANG_BAN'),
('BT00000533', 'SP00000039', 'YFS-W-CV-039-NAU-M', 'M', 'nâu', '#554C4B,#2B2424,#736968', 690000.00, 650000.00, 59, 'KE-F20', 'DANG_BAN'),
('BT00000534', 'SP00000040', 'YFS-W-CV-040-TRANG-M', 'M', 'trắng', '#F1F1F1', 690000.00, NULL, 30, 'KE-F01', 'DANG_BAN'),
('BT00000535', 'SP00000041', 'YFS-W-DLT-041-BE-M', 'M', 'be', '#DAB4AF', 690000.00, NULL, 41, 'KE-F02', 'DANG_BAN'),
('BT00000536', 'SP00000042', 'YFS-W-DLT-042-DEN-M', 'M', 'đen', '#141414', 690000.00, 650000.00, 52, 'KE-F03', 'DANG_BAN'),
('BT00000537', 'SP00000044', 'YFS-W-DLT-044-XANHNAVY-M', 'M', 'xanh navy', '#1D263B,#131B32', 690000.00, NULL, 63, 'KE-F05', 'DANG_BAN'),
('BT00000538', 'SP00000045', 'YFS-W-DLT-045-BE-M', 'M', 'be', '#BDAA80', 690000.00, 650000.00, 34, 'KE-F06', 'DANG_BAN'),
('BT00000539', 'SP00000046', 'YFS-W-QJ-046-DEN-M', 'M', 'đen', '#171717', 450000.00, NULL, 45, 'KE-F07', 'DANG_BAN'),
('BT00000540', 'SP00000047', 'YFS-W-QJ-047-DEN-M', 'M', 'đen', '#191C2A', 450000.00, NULL, 56, 'KE-F08', 'DANG_BAN'),
('BT00000541', 'SP00000048', 'YFS-W-QJ-048-TRANG-M', 'M', 'trắng', '#F0E8DD,#E3D9CC,#48515C', 450000.00, 410000.00, 27, 'KE-F09', 'DANG_BAN'),
('BT00000542', 'SP00000049', 'YFS-W-QJ-049-XAM-M', 'M', 'xám', '#7B8C94,#8F9FA6,#A4B3B8', 450000.00, NULL, 38, 'KE-F10', 'DANG_BAN'),
('BT00000543', 'SP00000051', 'YFS-W-QJ-051-XANHDUONG-M', 'M', 'xanh dương', '#496583,#354F6A,#5E7A95', 450000.00, 410000.00, 49, 'KE-F12', 'DANG_BAN'),
('BT00000544', 'SP00000052', 'YFS-W-QN-052-DEN-M', 'M', 'đen', '#1F2028', 350000.00, NULL, 60, 'KE-F13', 'DANG_BAN'),
('BT00000545', 'SP00000053', 'YFS-W-QN-053-XANHOLIVE-M', 'M', 'xanh olive', '#7E774D', 350000.00, NULL, 31, 'KE-F14', 'DANG_BAN'),
('BT00000546', 'SP00000055', 'YFS-W-QS-055-DEN-M', 'M', 'đen', '#1F1F22', 250000.00, NULL, 42, 'KE-F16', 'DANG_BAN'),
('BT00000547', 'SP00000057', 'YFS-W-QS-057-NAU-M', 'M', 'nâu', '#405768,#263744,#5E798D,#D6D6D3,#89A0B1', 250000.00, 210000.00, 53, 'KE-F18', 'DANG_BAN'),
('BT00000548', 'SP00000058', 'YFS-W-QS-058-DEN-M', 'M', 'đen', '#441F21', 250000.00, NULL, 64, 'KE-F19', 'DANG_BAN'),
('BT00000549', 'SP00000059', 'YFS-W-QS-059-BE-M', 'M', 'be', '#CAC2B8', 250000.00, NULL, 35, 'KE-F20', 'DANG_BAN'),
('BT00000550', 'SP00000060', 'YFS-W-QS-060-BE-M', 'M', 'be', '#E49680,#D88874,#BF715D', 250000.00, 210000.00, 46, 'KE-F01', 'DANG_BAN'),
('BT00000551', 'SP00000061', 'YFS-W-QS-061-TRANG-M', 'M', 'trắng', '#F1EDE9,#E6E0D9,#DAD0C6', 250000.00, NULL, 57, 'KE-F02', 'DANG_BAN'),
('BT00000552', 'SP00000062', 'YFS-W-QTCS-062-DEN-M', 'M', 'đen', '#1D1D22', 450000.00, NULL, 28, 'KE-F03', 'DANG_BAN'),
('BT00000553', 'SP00000063', 'YFS-W-QTCS-063-DEN-M', 'M', 'đen', '#181822', 450000.00, 410000.00, 39, 'KE-F04', 'DANG_BAN'),
('BT00000554', 'SP00000064', 'YFS-W-QTCS-064-XANHNAVY-M', 'M', 'xanh navy', '#403F42,#49494E,#302F33,#D9D7D4', 450000.00, NULL, 50, 'KE-F05', 'DANG_BAN'),
('BT00000555', 'SP00000065', 'YFS-W-QTCS-065-XANHNAVY-M', 'M', 'xanh navy', '#3B3F40,#2F3133', 450000.00, NULL, 61, 'KE-F06', 'DANG_BAN'),
('BT00000556', 'SP00000066', 'YFS-W-QTCS-066-NAU-M', 'M', 'nâu', '#54433D,#281E1B', 450000.00, 410000.00, 32, 'KE-F07', 'DANG_BAN'),
('BT00000557', 'SP00000067', 'YFS-M-AGV-067-NAU-M', 'M', 'nâu', '#565354,#423F40,#6E6A6D,#2D2C2D', 690000.00, NULL, 43, 'KE-M08', 'DANG_BAN'),
('BT00000558', 'SP00000069', 'YFS-M-AGV-069-DEN-M', 'M', 'đen', '#21222D', 690000.00, 650000.00, 54, 'KE-M10', 'DANG_BAN'),
('BT00000559', 'SP00000070', 'YFS-M-AGV-070-KEM-M', 'M', 'kem', '#EAD7C5,#E1CAB9', 690000.00, NULL, 25, 'KE-M11', 'DANG_BAN'),
('BT00000560', 'SP00000071', 'YFS-M-AGV-071-XANHNAVY-M', 'M', 'xanh navy', '#2C303F,#191F2A', 690000.00, NULL, 36, 'KE-M12', 'DANG_BAN'),
('BT00000561', 'SP00000072', 'YFS-M-ALC-072-XAM-M', 'M', 'xám', '#72757F,#595D66', 350000.00, 310000.00, 47, 'KE-M13', 'DANG_BAN'),
('BT00000562', 'SP00000073', 'YFS-M-ALC-073-DEN-M', 'M', 'đen', '#181C29', 350000.00, NULL, 58, 'KE-M14', 'DANG_BAN'),
('BT00000563', 'SP00000074', 'YFS-M-ALC-074-BE-M', 'M', 'be', '#DDCAB6,#ECE0D1,#7C161D', 350000.00, NULL, 29, 'KE-M15', 'DANG_BAN'),
('BT00000564', 'SP00000077', 'YFS-M-ANH-077-TRANG-M', 'M', 'trắng', '#EFEAE4,#E2DBD5,#D7D1C9', 350000.00, NULL, 40, 'KE-M18', 'DANG_BAN'),
('BT00000565', 'SP00000078', 'YFS-M-ANH-078-DEN-M', 'M', 'đen', '#0E111E,#282B39', 350000.00, 310000.00, 51, 'KE-M19', 'DANG_BAN'),
('BT00000566', 'SP00000079', 'YFS-M-ANH-079-KEM-M', 'M', 'kem', '#E8E0D2,#EFE8DC', 350000.00, NULL, 62, 'KE-M20', 'DANG_BAN'),
('BT00000567', 'SP00000080', 'YFS-M-ANH-080-TRANG-M', 'M', 'trắng', '#EFE3D7,#E6D8CA,#D4C3B3,#B7A390', 350000.00, NULL, 33, 'KE-M01', 'DANG_BAN'),
('BT00000568', 'SP00000081', 'YFS-M-ANH-081-BE-M', 'M', 'be', '#D0C2B0,#E3D8C9,#EDE5D6', 350000.00, 310000.00, 44, 'KE-M02', 'DANG_BAN'),
('BT00000569', 'SP00000082', 'YFS-M-AP-082-DEN-M', 'M', 'đen', '#1B1D1F', 390000.00, NULL, 55, 'KE-M03', 'DANG_BAN'),
('BT00000570', 'SP00000083', 'YFS-M-AP-083-TRANG-M', 'M', 'trắng', '#E9E9E9,#CDCDCD', 390000.00, NULL, 26, 'KE-M04', 'DANG_BAN'),
('BT00000571', 'SP00000084', 'YFS-M-AP-084-DEN-M', 'M', 'đen', '#1E212C,#333A47,#DEDEDE', 390000.00, 350000.00, 37, 'KE-M05', 'DANG_BAN'),
('BT00000572', 'SP00000086', 'YFS-M-AP-086-XANHCYAN-M', 'M', 'xanh cyan', '#789EB3,#5A7B8F,#456275,#293F4D', 390000.00, NULL, 48, 'KE-M07', 'DANG_BAN'),
('BT00000573', 'SP00000087', 'YFS-M-ASM-087-KEM-M', 'M', 'kem', '#DCDCD9,#E5E4E2,#CECECC', 390000.00, 350000.00, 59, 'KE-M08', 'DANG_BAN'),
('BT00000574', 'SP00000088', 'YFS-M-ASM-088-DEN-M', 'M', 'đen', '#15161F,#2C2D3F', 390000.00, NULL, 30, 'KE-M09', 'DANG_BAN'),
('BT00000575', 'SP00000089', 'YFS-M-ASM-089-BE-M', 'M', 'be', '#C1B8AE,#96897E', 390000.00, NULL, 41, 'KE-M10', 'DANG_BAN'),
('BT00000576', 'SP00000090', 'YFS-M-ASM-090-XANHMINT-M', 'M', 'xanh mint', '#ACC6DE', 390000.00, 350000.00, 52, 'KE-M11', 'DANG_BAN'),
('BT00000577', 'SP00000091', 'YFS-M-ASM-091-XANHMINT-M', 'M', 'xanh mint', '#A9C3D3,#C4DDEB', 390000.00, NULL, 63, 'KE-M12', 'DANG_BAN'),
('BT00000578', 'SP00000092', 'YFS-M-AT-092-XAM-M', 'M', 'xám', '#998778', 250000.00, NULL, 34, 'KE-M13', 'DANG_BAN'),
('BT00000579', 'SP00000093', 'YFS-M-AT-093-DEN-M', 'M', 'đen', '#1A1A26', 250000.00, 210000.00, 45, 'KE-M14', 'DANG_BAN'),
('BT00000580', 'SP00000095', 'YFS-M-AT-095-TRANG-M', 'M', 'trắng', '#F2F0EC', 250000.00, NULL, 56, 'KE-M16', 'DANG_BAN'),
('BT00000581', 'SP00000096', 'YFS-M-AT-096-BE-M', 'M', 'be', '#E7C3BD', 250000.00, 210000.00, 27, 'KE-M17', 'DANG_BAN'),
('BT00000582', 'SP00000097', 'YFS-M-QJ-097-XANHMINT-M', 'M', 'xanh mint', '#A7B1B8,#808D98', 450000.00, NULL, 38, 'KE-M18', 'DANG_BAN'),
('BT00000583', 'SP00000099', 'YFS-M-QJ-099-TRANG-M', 'M', 'trắng', '#EBE8DE', 450000.00, 410000.00, 49, 'KE-M20', 'DANG_BAN'),
('BT00000584', 'SP00000100', 'YFS-M-QJ-100-NAU-M', 'M', 'nâu', '#444549,#37393A', 450000.00, NULL, 60, 'KE-M01', 'DANG_BAN'),
('BT00000585', 'SP00000101', 'YFS-M-QJ-101-TRANG-M', 'M', 'trắng', '#EDEDE7', 450000.00, NULL, 31, 'KE-M02', 'DANG_BAN'),
('BT00000586', 'SP00000102', 'YFS-M-QJTT-102-XANHNAVY-M', 'M', 'xanh navy', '#343543', 350000.00, 310000.00, 42, 'KE-M03', 'DANG_BAN'),
('BT00000587', 'SP00000103', 'YFS-M-QJTT-103-DEN-M', 'M', 'đen', '#222223', 350000.00, NULL, 53, 'KE-M04', 'DANG_BAN'),
('BT00000588', 'SP00000104', 'YFS-M-QJTT-104-DEN-M', 'M', 'đen', '#242424', 350000.00, NULL, 64, 'KE-M05', 'DANG_BAN'),
('BT00000589', 'SP00000105', 'YFS-M-QJTT-105-XANHNAVY-M', 'M', 'xanh navy', '#2B3746', 350000.00, 310000.00, 35, 'KE-M06', 'DANG_BAN'),
('BT00000590', 'SP00000106', 'YFS-M-QJTT-106-XANHNAVY-M', 'M', 'xanh navy', '#313946', 350000.00, NULL, 46, 'KE-M07', 'DANG_BAN'),
('BT00000591', 'SP00000108', 'YFS-M-QKC-108-NAU-M', 'M', 'nâu', '#54553C,#63654A', 350000.00, 310000.00, 57, 'KE-M09', 'DANG_BAN'),
('BT00000592', 'SP00000110', 'YFS-M-QKC-110-DEN-M', 'M', 'đen', '#323232,#3C3C3C,#464646', 350000.00, NULL, 28, 'KE-M11', 'DANG_BAN'),
('BT00000593', 'SP00000111', 'YFS-M-QKC-111-DEN-M', 'M', 'đen', '#111111', 350000.00, 310000.00, 39, 'KE-M12', 'DANG_BAN'),
('BT00000594', 'SP00000112', 'YFS-M-QS-112-XANHCYAN-M', 'M', 'xanh cyan', '#8EA3B3,#A8BCCB,#C8D8E4,#6F8698', 250000.00, NULL, 50, 'KE-M13', 'DANG_BAN'),
('BT00000595', 'SP00000113', 'YFS-M-QS-113-BE-M', 'M', 'be', '#D2C2AD,#E4D6C5', 250000.00, NULL, 61, 'KE-M14', 'DANG_BAN'),
('BT00000596', 'SP00000114', 'YFS-M-QS-114-DEN-M', 'M', 'đen', '#282828,#363636', 250000.00, 210000.00, 32, 'KE-M15', 'DANG_BAN'),
('BT00000597', 'SP00000116', 'YFS-M-QS-116-XAM-M', 'M', 'xám', '#5F6A70,#515C62', 250000.00, NULL, 43, 'KE-M17', 'DANG_BAN'),
('BT00000598', 'SP00000118', 'YFS-M-QTA-118-XAM-M', 'M', 'xám', '#7D7E6F', 450000.00, NULL, 54, 'KE-M19', 'DANG_BAN'),
('BT00000599', 'SP00000119', 'YFS-M-QTA-119-XAM-M', 'M', 'xám', '#6A6C6F,#535354', 450000.00, NULL, 25, 'KE-M20', 'DANG_BAN'),
('BT00000600', 'SP00000120', 'YFS-M-QTA-120-KEM-M', 'M', 'kem', '#E6DBCF,#DBD2C7', 450000.00, 410000.00, 36, 'KE-M01', 'DANG_BAN'),
('BT00000601', 'SP00000121', 'YFS-M-QTA-121-DEN-M', 'M', 'đen', '#202130,#272D3D', 450000.00, NULL, 47, 'KE-M02', 'DANG_BAN'),
('BT00000602', 'SP00000001', 'YFS-W-AGC-001-DEN-L', 'L', 'đen', '#1A1919', 350000.00, NULL, 58, 'KE-F02', 'DANG_BAN'),
('BT00000603', 'SP00000002', 'YFS-W-AGC-002-TRANG-L', 'L', 'trắng', '#EEEEEC', 350000.00, NULL, 29, 'KE-F03', 'DANG_BAN'),
('BT00000604', 'SP00000003', 'YFS-W-AGC-003-KEM-L', 'L', 'kem', '#CAD8D4,#BBC9C6,#F1EBDF', 350000.00, 310000.00, 40, 'KE-F04', 'DANG_BAN'),
('BT00000605', 'SP00000004', 'YFS-W-AGC-004-TRANG-L', 'L', 'trắng', '#EBEAEC', 350000.00, NULL, 51, 'KE-F05', 'DANG_BAN'),
('BT00000606', 'SP00000005', 'YFS-W-AGC-005-BE-L', 'L', 'be', '#CEAF87,#B5936B', 350000.00, NULL, 62, 'KE-F06', 'DANG_BAN'),
('BT00000607', 'SP00000006', 'YFS-W-AKB-006-TRANG-L', 'L', 'trắng', '#F0EBE2,#DFD7C7,#CEC8BE', 350000.00, 310000.00, 33, 'KE-F07', 'DANG_BAN'),
('BT00000608', 'SP00000007', 'YFS-W-AKB-007-XAM-L', 'L', 'xám', '#A38873,#EEECE2,#CBC1BA,#725844', 350000.00, NULL, 44, 'KE-F08', 'DANG_BAN'),
('BT00000609', 'SP00000008', 'YFS-W-AKB-008-DEN-L', 'L', 'đen', '#181818', 350000.00, NULL, 55, 'KE-F09', 'DANG_BAN'),
('BT00000610', 'SP00000009', 'YFS-W-AKB-009-KEM-L', 'L', 'kem', '#E4D8CD,#C5B5A5,#F2E8DB', 350000.00, 310000.00, 26, 'KE-F10', 'DANG_BAN'),
('BT00000611', 'SP00000010', 'YFS-W-AKB-010-TRANG-L', 'L', 'trắng', '#F1EBDF,#E4DDD1,#DAD1C4', 350000.00, NULL, 37, 'KE-F11', 'DANG_BAN'),
('BT00000612', 'SP00000011', 'YFS-W-ALC-011-DEN-L', 'L', 'đen', '#0C0C0C', 350000.00, NULL, 48, 'KE-F12', 'DANG_BAN'),
('BT00000613', 'SP00000012', 'YFS-W-ALC-012-DEN-L', 'L', 'đen', '#25262A', 350000.00, 310000.00, 59, 'KE-F13', 'DANG_BAN'),
('BT00000614', 'SP00000013', 'YFS-W-ALC-013-TRANG-L', 'L', 'trắng', '#F7E0DB,#EFD1CC,#BBCBD3', 350000.00, NULL, 30, 'KE-F14', 'DANG_BAN'),
('BT00000615', 'SP00000014', 'YFS-W-ALC-014-XAM-L', 'L', 'xám', '#8F7E81,#B2A1A5,#4E4040,#D8CECE', 350000.00, NULL, 41, 'KE-F15', 'DANG_BAN'),
('BT00000616', 'SP00000015', 'YFS-W-ALC-015-KEM-L', 'L', 'kem', '#EBE9BC', 350000.00, 310000.00, 52, 'KE-F16', 'DANG_BAN'),
('BT00000617', 'SP00000016', 'YFS-W-AN-016-DODO-L', 'L', 'đỏ đô', '#652B32,#73373F,#4A1D23', 350000.00, NULL, 63, 'KE-F17', 'DANG_BAN'),
('BT00000618', 'SP00000017', 'YFS-W-AN-017-DODO-L', 'L', 'đỏ đô', '#66293A,#36111B', 350000.00, NULL, 34, 'KE-F18', 'DANG_BAN'),
('BT00000619', 'SP00000018', 'YFS-W-AN-018-XANHOLIVE-L', 'L', 'xanh olive', '#958D5D,#B7B487,#6D6237', 350000.00, 310000.00, 45, 'KE-F19', 'DANG_BAN'),
('BT00000620', 'SP00000019', 'YFS-W-ASM-019-TRANG-L', 'L', 'trắng', '#F2EEEA,#E4DDD6,#CFC6BF', 390000.00, NULL, 56, 'KE-F20', 'DANG_BAN'),
('BT00000621', 'SP00000020', 'YFS-W-ASM-020-TRANG-L', 'L', 'trắng', '#EEEDEB', 390000.00, NULL, 27, 'KE-F01', 'DANG_BAN'),
('BT00000622', 'SP00000021', 'YFS-W-ASM-021-BE-L', 'L', 'be', '#CFC3B3,#E7E0D3', 390000.00, 350000.00, 38, 'KE-F02', 'DANG_BAN'),
('BT00000623', 'SP00000022', 'YFS-W-ASM-022-BE-L', 'L', 'be', '#D4B7BE,#AC909A,#EFD2D6', 390000.00, NULL, 49, 'KE-F03', 'DANG_BAN'),
('BT00000624', 'SP00000023', 'YFS-W-ASM-023-TRANG-L', 'L', 'trắng', '#E9EAEB,#DADADC', 390000.00, NULL, 60, 'KE-F04', 'DANG_BAN'),
('BT00000625', 'SP00000024', 'YFS-W-ASM-024-XAM-L', 'L', 'xám', '#7B84A3,#929BB6,#F7F7F8', 390000.00, 350000.00, 31, 'KE-F05', 'DANG_BAN'),
('BT00000626', 'SP00000025', 'YFS-W-ATP-025-DEN-L', 'L', 'đen', '#171E2C,#2A3240,#EEE8E3', 390000.00, NULL, 42, 'KE-F06', 'DANG_BAN'),
('BT00000627', 'SP00000026', 'YFS-W-ATP-026-TRANG-L', 'L', 'trắng', '#EDECE8', 390000.00, NULL, 53, 'KE-F07', 'DANG_BAN'),
('BT00000628', 'SP00000027', 'YFS-W-ATP-027-DEN-L', 'L', 'đen', '#331E1F', 390000.00, 350000.00, 64, 'KE-F08', 'DANG_BAN'),
('BT00000629', 'SP00000028', 'YFS-W-ATP-028-BE-L', 'L', 'be', '#C6C6C8,#AFAEB2', 390000.00, NULL, 35, 'KE-F09', 'DANG_BAN'),
('BT00000630', 'SP00000029', 'YFS-W-ATP-029-DEN-L', 'L', 'đen', '#232323', 390000.00, NULL, 46, 'KE-F10', 'DANG_BAN'),
('BT00000631', 'SP00000030', 'YFS-W-ADTTCT-030-KEM-L', 'L', 'kem', '#ECD7C4,#DDBFA4', 690000.00, 650000.00, 57, 'KE-F11', 'DANG_BAN'),
('BT00000632', 'SP00000031', 'YFS-W-ADTTCT-031-BE-L', 'L', 'be', '#C3CA87,#D8DFA3', 690000.00, NULL, 28, 'KE-F12', 'DANG_BAN'),
('BT00000633', 'SP00000032', 'YFS-W-ADTTCT-032-KEM-L', 'L', 'kem', '#E6E2BC,#CFC99E', 690000.00, NULL, 39, 'KE-F13', 'DANG_BAN'),
('BT00000634', 'SP00000033', 'YFS-W-ADTTCT-033-BE-L', 'L', 'be', '#D9B3C5,#EDD0DF,#BD8FA5', 690000.00, 650000.00, 50, 'KE-F14', 'DANG_BAN'),
('BT00000635', 'SP00000034', 'YFS-W-ADTTCT-034-KEM-L', 'L', 'kem', '#F5DAD9,#FBE6E4,#EDCCC8', 690000.00, NULL, 61, 'KE-F15', 'DANG_BAN'),
('BT00000636', 'SP00000035', 'YFS-W-CV-035-XANHNAVY-L', 'L', 'xanh navy', '#2B374F,#131C2C', 690000.00, NULL, 32, 'KE-F16', 'DANG_BAN'),
('BT00000637', 'SP00000036', 'YFS-W-CV-036-XANHNAVY-L', 'L', 'xanh navy', '#363D5D,#434D70,#0D0E17', 690000.00, 650000.00, 43, 'KE-F17', 'DANG_BAN'),
('BT00000638', 'SP00000037', 'YFS-W-CV-037-BE-L', 'L', 'be', '#B7B4BF,#98949D', 690000.00, NULL, 54, 'KE-F18', 'DANG_BAN'),
('BT00000639', 'SP00000038', 'YFS-W-CV-038-XAM-L', 'L', 'xám', '#5180B9,#4571AE', 690000.00, NULL, 25, 'KE-F19', 'DANG_BAN'),
('BT00000640', 'SP00000039', 'YFS-W-CV-039-NAU-L', 'L', 'nâu', '#554C4B,#2B2424,#736968', 690000.00, 650000.00, 36, 'KE-F20', 'DANG_BAN'),
('BT00000641', 'SP00000040', 'YFS-W-CV-040-TRANG-L', 'L', 'trắng', '#F1F1F1', 690000.00, NULL, 47, 'KE-F01', 'DANG_BAN'),
('BT00000642', 'SP00000041', 'YFS-W-DLT-041-BE-L', 'L', 'be', '#DAB4AF', 690000.00, NULL, 58, 'KE-F02', 'DANG_BAN'),
('BT00000643', 'SP00000042', 'YFS-W-DLT-042-DEN-L', 'L', 'đen', '#141414', 690000.00, 650000.00, 29, 'KE-F03', 'DANG_BAN'),
('BT00000644', 'SP00000043', 'YFS-W-DLT-043-TRANG-L', 'L', 'trắng', '#EFE6DA,#E4DBCF', 690000.00, NULL, 40, 'KE-F04', 'DANG_BAN'),
('BT00000645', 'SP00000044', 'YFS-W-DLT-044-XANHNAVY-L', 'L', 'xanh navy', '#1D263B,#131B32', 690000.00, NULL, 51, 'KE-F05', 'DANG_BAN'),
('BT00000646', 'SP00000045', 'YFS-W-DLT-045-BE-L', 'L', 'be', '#BDAA80', 690000.00, 650000.00, 62, 'KE-F06', 'DANG_BAN'),
('BT00000647', 'SP00000046', 'YFS-W-QJ-046-DEN-L', 'L', 'đen', '#171717', 450000.00, NULL, 33, 'KE-F07', 'DANG_BAN'),
('BT00000648', 'SP00000047', 'YFS-W-QJ-047-DEN-L', 'L', 'đen', '#191C2A', 450000.00, NULL, 44, 'KE-F08', 'DANG_BAN'),
('BT00000649', 'SP00000048', 'YFS-W-QJ-048-TRANG-L', 'L', 'trắng', '#F0E8DD,#E3D9CC,#48515C', 450000.00, 410000.00, 55, 'KE-F09', 'DANG_BAN'),
('BT00000650', 'SP00000049', 'YFS-W-QJ-049-XAM-L', 'L', 'xám', '#7B8C94,#8F9FA6,#A4B3B8', 450000.00, NULL, 26, 'KE-F10', 'DANG_BAN'),
('BT00000651', 'SP00000050', 'YFS-W-QJ-050-XAM-L', 'L', 'xám', '#5D768C,#3D566D,#8CA1B0', 450000.00, NULL, 37, 'KE-F11', 'DANG_BAN'),
('BT00000652', 'SP00000051', 'YFS-W-QJ-051-XANHDUONG-L', 'L', 'xanh dương', '#496583,#354F6A,#5E7A95', 450000.00, 410000.00, 48, 'KE-F12', 'DANG_BAN'),
('BT00000653', 'SP00000052', 'YFS-W-QN-052-DEN-L', 'L', 'đen', '#1F2028', 350000.00, NULL, 59, 'KE-F13', 'DANG_BAN'),
('BT00000654', 'SP00000053', 'YFS-W-QN-053-XANHOLIVE-L', 'L', 'xanh olive', '#7E774D', 350000.00, NULL, 30, 'KE-F14', 'DANG_BAN'),
('BT00000655', 'SP00000054', 'YFS-W-QN-054-NAU-L', 'L', 'nâu', '#615151', 350000.00, 310000.00, 41, 'KE-F15', 'DANG_BAN'),
('BT00000656', 'SP00000055', 'YFS-W-QS-055-DEN-L', 'L', 'đen', '#1F1F22', 250000.00, NULL, 52, 'KE-F16', 'DANG_BAN'),
('BT00000657', 'SP00000056', 'YFS-W-QS-056-BE-L', 'L', 'be', '#BABB96,#8E9067,#D9D9C7,#5F613D', 250000.00, NULL, 63, 'KE-F17', 'DANG_BAN'),
('BT00000658', 'SP00000057', 'YFS-W-QS-057-NAU-L', 'L', 'nâu', '#405768,#263744,#5E798D,#D6D6D3,#89A0B1', 250000.00, 210000.00, 34, 'KE-F18', 'DANG_BAN'),
('BT00000659', 'SP00000058', 'YFS-W-QS-058-DEN-L', 'L', 'đen', '#441F21', 250000.00, NULL, 45, 'KE-F19', 'DANG_BAN'),
('BT00000660', 'SP00000059', 'YFS-W-QS-059-BE-L', 'L', 'be', '#CAC2B8', 250000.00, NULL, 56, 'KE-F20', 'DANG_BAN'),
('BT00000661', 'SP00000060', 'YFS-W-QS-060-BE-L', 'L', 'be', '#E49680,#D88874,#BF715D', 250000.00, 210000.00, 27, 'KE-F01', 'DANG_BAN'),
('BT00000662', 'SP00000061', 'YFS-W-QS-061-TRANG-L', 'L', 'trắng', '#F1EDE9,#E6E0D9,#DAD0C6', 250000.00, NULL, 38, 'KE-F02', 'DANG_BAN'),
('BT00000663', 'SP00000062', 'YFS-W-QTCS-062-DEN-L', 'L', 'đen', '#1D1D22', 450000.00, NULL, 49, 'KE-F03', 'DANG_BAN'),
('BT00000664', 'SP00000063', 'YFS-W-QTCS-063-DEN-L', 'L', 'đen', '#181822', 450000.00, 410000.00, 60, 'KE-F04', 'DANG_BAN'),
('BT00000665', 'SP00000064', 'YFS-W-QTCS-064-XANHNAVY-L', 'L', 'xanh navy', '#403F42,#49494E,#302F33,#D9D7D4', 450000.00, NULL, 31, 'KE-F05', 'DANG_BAN'),
('BT00000666', 'SP00000065', 'YFS-W-QTCS-065-XANHNAVY-L', 'L', 'xanh navy', '#3B3F40,#2F3133', 450000.00, NULL, 42, 'KE-F06', 'DANG_BAN'),
('BT00000667', 'SP00000066', 'YFS-W-QTCS-066-NAU-L', 'L', 'nâu', '#54433D,#281E1B', 450000.00, 410000.00, 53, 'KE-F07', 'DANG_BAN'),
('BT00000668', 'SP00000067', 'YFS-M-AGV-067-NAU-L', 'L', 'nâu', '#565354,#423F40,#6E6A6D,#2D2C2D', 690000.00, NULL, 64, 'KE-M08', 'DANG_BAN'),
('BT00000669', 'SP00000068', 'YFS-M-AGV-068-DEN-L', 'L', 'đen', '#23212C', 690000.00, NULL, 35, 'KE-M09', 'DANG_BAN'),
('BT00000670', 'SP00000069', 'YFS-M-AGV-069-DEN-L', 'L', 'đen', '#21222D', 690000.00, 650000.00, 46, 'KE-M10', 'DANG_BAN'),
('BT00000671', 'SP00000070', 'YFS-M-AGV-070-KEM-L', 'L', 'kem', '#EAD7C5,#E1CAB9', 690000.00, NULL, 57, 'KE-M11', 'DANG_BAN'),
('BT00000672', 'SP00000071', 'YFS-M-AGV-071-XANHNAVY-L', 'L', 'xanh navy', '#2C303F,#191F2A', 690000.00, NULL, 28, 'KE-M12', 'DANG_BAN'),
('BT00000673', 'SP00000072', 'YFS-M-ALC-072-XAM-L', 'L', 'xám', '#72757F,#595D66', 350000.00, 310000.00, 39, 'KE-M13', 'DANG_BAN'),
('BT00000674', 'SP00000073', 'YFS-M-ALC-073-DEN-L', 'L', 'đen', '#181C29', 350000.00, NULL, 50, 'KE-M14', 'DANG_BAN'),
('BT00000675', 'SP00000074', 'YFS-M-ALC-074-BE-L', 'L', 'be', '#DDCAB6,#ECE0D1,#7C161D', 350000.00, NULL, 61, 'KE-M15', 'DANG_BAN'),
('BT00000676', 'SP00000076', 'YFS-M-ALC-076-XANHNAVY-L', 'L', 'xanh navy', '#353C49,#484F5B,#222836', 350000.00, NULL, 32, 'KE-M17', 'DANG_BAN'),
('BT00000677', 'SP00000077', 'YFS-M-ANH-077-TRANG-L', 'L', 'trắng', '#EFEAE4,#E2DBD5,#D7D1C9', 350000.00, NULL, 43, 'KE-M18', 'DANG_BAN'),
('BT00000678', 'SP00000078', 'YFS-M-ANH-078-DEN-L', 'L', 'đen', '#0E111E,#282B39', 350000.00, 310000.00, 54, 'KE-M19', 'DANG_BAN');


-- -------------------------------------------------------------------------------------
-- BẢNG 8: HinhAnhSanPham (607 ảnh gốc móc treo & ảnh bóc nền sạch phông trên R2)
-- -------------------------------------------------------------------------------------
INSERT INTO HinhAnhSanPham (MaHinhAnh, MaSanPham, DuongDanAnhGoc, DuongDanAnhBocNen, MaMauSac, LaAnhDaiDien, ThuTuHienThi) VALUES
('HA00000001', 'SP00000001', 'catalog/products/w-ao-Gile-tuytxi-hai-lop-co-tron/w-ao-Gile-tuytxi-hai-lop-co-tron--ref01--v01--original.png', NULL, '#1A1919', 1, 1),
('HA00000002', 'SP00000001', 'catalog/products/w-ao-Gile-tuytxi-hai-lop-co-tron/w-ao-Gile-tuytxi-hai-lop-co-tron--ref02--v01--original.png', NULL, '#1A1919', 0, 2),
('HA00000003', 'SP00000001', 'catalog/products/w-ao-Gile-tuytxi-hai-lop-co-tron/w-ao-Gile-tuytxi-hai-lop-co-tron--img01--v01--original.png', 'catalog/products/w-ao-Gile-tuytxi-hai-lop-co-tron/w-ao-Gile-tuytxi-hai-lop-co-tron--img01--v01--cutout.png', '#1A1919', 0, 3),
('HA00000004', 'SP00000002', 'catalog/products/w-ao-Gile-nu-vai-tuytxi-co-hai-ve-lien/w-ao-Gile-nu-vai-tuytxi-co-hai-ve-lien--ref01--v01--original.png', NULL, '#EEEEEC', 1, 1),
('HA00000005', 'SP00000002', 'catalog/products/w-ao-Gile-nu-vai-tuytxi-co-hai-ve-lien/w-ao-Gile-nu-vai-tuytxi-co-hai-ve-lien--ref02--v01--original.png', NULL, '#EEEEEC', 0, 2),
('HA00000006', 'SP00000002', 'catalog/products/w-ao-Gile-nu-vai-tuytxi-co-hai-ve-lien/w-ao-Gile-nu-vai-tuytxi-co-hai-ve-lien--img01--v01--original.png', 'catalog/products/w-ao-Gile-nu-vai-tuytxi-co-hai-ve-lien/w-ao-Gile-nu-vai-tuytxi-co-hai-ve-lien--img01--v01--cutout.png', '#EEEEEC', 0, 3),
('HA00000007', 'SP00000003', 'catalog/products/w-ao-Xuan-He-dang-croptop/w-ao-Xuan-He-dang-croptop--ref01--v01--original.png', NULL, '#CAD8D4,#BBC9C6,#F1EBDF', 1, 1),
('HA00000008', 'SP00000003', 'catalog/products/w-ao-Xuan-He-dang-croptop/w-ao-Xuan-He-dang-croptop--ref02--v01--original.png', NULL, '#CABEB2', 0, 2),
('HA00000009', 'SP00000003', 'catalog/products/w-ao-Xuan-He-dang-croptop/w-ao-Xuan-He-dang-croptop--img01--v01--original.png', 'catalog/products/w-ao-Xuan-He-dang-croptop/w-ao-Xuan-He-dang-croptop--img01--v01--cutout.png', '#CAD8D4,#BBC9C6,#F1EBDF', 0, 3),
('HA00000010', 'SP00000003', 'catalog/products/w-ao-Xuan-He-dang-croptop/w-ao-Xuan-He-dang-croptop--img02--v01--original.png', 'catalog/products/w-ao-Xuan-He-dang-croptop/w-ao-Xuan-He-dang-croptop--img02--v01--cutout.png', '#CABEB2', 0, 4),
('HA00000011', 'SP00000003', 'catalog/products/w-ao-Xuan-He-dang-croptop/w-ao-Xuan-He-dang-croptop--img03--v01--original.png', 'catalog/products/w-ao-Xuan-He-dang-croptop/w-ao-Xuan-He-dang-croptop--img03--v01--cutout.png', '#D5C3C3,#E7E5E5,#E0D8D8', 0, 5),
('HA00000012', 'SP00000004', 'catalog/products/w-ao-so-mi-croptop-phoi-co-va-mang-sec/w-ao-so-mi-croptop-phoi-co-va-mang-sec--ref01--v01--original.png', NULL, '#EBEAEC', 1, 1),
('HA00000013', 'SP00000004', 'catalog/products/w-ao-so-mi-croptop-phoi-co-va-mang-sec/w-ao-so-mi-croptop-phoi-co-va-mang-sec--img01--v01--original.png', 'catalog/products/w-ao-so-mi-croptop-phoi-co-va-mang-sec/w-ao-so-mi-croptop-phoi-co-va-mang-sec--img01--v01--cutout.png', '#EBEAEC', 0, 2),
('HA00000014', 'SP00000004', 'catalog/products/w-ao-so-mi-croptop-phoi-co-va-mang-sec/w-ao-so-mi-croptop-phoi-co-va-mang-sec--img02--v01--original.png', 'catalog/products/w-ao-so-mi-croptop-phoi-co-va-mang-sec/w-ao-so-mi-croptop-phoi-co-va-mang-sec--img02--v01--cutout.png', '#203454', 0, 3),
('HA00000015', 'SP00000005', 'catalog/products/w-ao-croptop-co-duc-cach-dieu-dinh-no/w-ao-croptop-co-duc-cach-dieu-dinh-no--ref01--v01--original.png', NULL, '#CEAF87,#B5936B', 1, 1),
('HA00000016', 'SP00000005', 'catalog/products/w-ao-croptop-co-duc-cach-dieu-dinh-no/w-ao-croptop-co-duc-cach-dieu-dinh-no--ref02--v01--original.png', NULL, '#C6B8A8', 0, 2),
('HA00000017', 'SP00000005', 'catalog/products/w-ao-croptop-co-duc-cach-dieu-dinh-no/w-ao-croptop-co-duc-cach-dieu-dinh-no--img01--v01--original.png', 'catalog/products/w-ao-croptop-co-duc-cach-dieu-dinh-no/w-ao-croptop-co-duc-cach-dieu-dinh-no--img01--v01--cutout.png', '#CEAF87,#B5936B', 0, 3),
('HA00000018', 'SP00000005', 'catalog/products/w-ao-croptop-co-duc-cach-dieu-dinh-no/w-ao-croptop-co-duc-cach-dieu-dinh-no--img02--v01--original.png', 'catalog/products/w-ao-croptop-co-duc-cach-dieu-dinh-no/w-ao-croptop-co-duc-cach-dieu-dinh-no--img02--v01--cutout.png', '#C6B8A8', 0, 4),
('HA00000019', 'SP00000005', 'catalog/products/w-ao-croptop-co-duc-cach-dieu-dinh-no/w-ao-croptop-co-duc-cach-dieu-dinh-no--img03--v01--original.png', 'catalog/products/w-ao-croptop-co-duc-cach-dieu-dinh-no/w-ao-croptop-co-duc-cach-dieu-dinh-no--img03--v01--cutout.png', '#9F9890,#B9B4AB', 0, 5),
('HA00000020', 'SP00000006', 'catalog/products/w-ao-kieu-co-duc-dang-om/w-ao-kieu-co-duc-dang-om--ref01--v01--original.png', NULL, '#F0EBE2,#DFD7C7,#CEC8BE', 1, 1),
('HA00000021', 'SP00000006', 'catalog/products/w-ao-kieu-co-duc-dang-om/w-ao-kieu-co-duc-dang-om--ref02--v01--original.png', NULL, '#1C2837,#2B3846,#E8E9EC,#C3C4CB', 0, 2),
('HA00000022', 'SP00000006', 'catalog/products/w-ao-kieu-co-duc-dang-om/w-ao-kieu-co-duc-dang-om--img01--v01--original.png', 'catalog/products/w-ao-kieu-co-duc-dang-om/w-ao-kieu-co-duc-dang-om--img01--v01--cutout.png', '#F0EBE2,#DFD7C7,#CEC8BE', 0, 3),
('HA00000023', 'SP00000006', 'catalog/products/w-ao-kieu-co-duc-dang-om/w-ao-kieu-co-duc-dang-om--img02--v01--original.png', 'catalog/products/w-ao-kieu-co-duc-dang-om/w-ao-kieu-co-duc-dang-om--img02--v01--cutout.png', '#1C2837,#2B3846,#E8E9EC,#C3C4CB', 0, 4),
('HA00000024', 'SP00000007', 'catalog/products/w-ao-kieu-co-tron-dang-om-suong-khan-buoc/w-ao-kieu-co-tron-dang-om-suong-khan-buoc--ref01--v01--original.png', NULL, '#A38873,#EEECE2,#CBC1BA,#725844', 1, 1),
('HA00000025', 'SP00000007', 'catalog/products/w-ao-kieu-co-tron-dang-om-suong-khan-buoc/w-ao-kieu-co-tron-dang-om-suong-khan-buoc--ref02--v01--original.png', NULL, '#111F33,#EBEAE7,#C1C2C3,#3E4655', 0, 2),
('HA00000026', 'SP00000007', 'catalog/products/w-ao-kieu-co-tron-dang-om-suong-khan-buoc/w-ao-kieu-co-tron-dang-om-suong-khan-buoc--img01--v01--original.png', 'catalog/products/w-ao-kieu-co-tron-dang-om-suong-khan-buoc/w-ao-kieu-co-tron-dang-om-suong-khan-buoc--img01--v01--cutout.png', '#A38873,#EEECE2,#CBC1BA,#725844', 0, 3),
('HA00000027', 'SP00000007', 'catalog/products/w-ao-kieu-co-tron-dang-om-suong-khan-buoc/w-ao-kieu-co-tron-dang-om-suong-khan-buoc--img02--v01--original.png', 'catalog/products/w-ao-kieu-co-tron-dang-om-suong-khan-buoc/w-ao-kieu-co-tron-dang-om-suong-khan-buoc--img02--v01--cutout.png', '#111F33,#EBEAE7,#C1C2C3,#3E4655', 0, 4),
('HA00000028', 'SP00000007', 'catalog/products/w-ao-kieu-co-tron-dang-om-suong-khan-buoc/w-ao-kieu-co-tron-dang-om-suong-khan-buoc--img03--v01--original.png', 'catalog/products/w-ao-kieu-co-tron-dang-om-suong-khan-buoc/w-ao-kieu-co-tron-dang-om-suong-khan-buoc--img03--v01--cutout.png', '#EBE7DD,#121C28,#C8C5BF,#313841', 0, 5),
('HA00000029', 'SP00000008', 'catalog/products/w-ao-kieu-co-polo-coc-tay/w-ao-kieu-co-polo-coc-tay--ref01--v01--original.png', NULL, '#181818', 1, 1),
('HA00000030', 'SP00000008', 'catalog/products/w-ao-kieu-co-polo-coc-tay/w-ao-kieu-co-polo-coc-tay--ref02--v01--original.png', NULL, '#D9E4EF,#C1B3A6,#B9C7D8', 0, 2),
('HA00000031', 'SP00000008', 'catalog/products/w-ao-kieu-co-polo-coc-tay/w-ao-kieu-co-polo-coc-tay--ref03--v01--original.png', NULL, '#EFEEED', 0, 3),
('HA00000032', 'SP00000008', 'catalog/products/w-ao-kieu-co-polo-coc-tay/w-ao-kieu-co-polo-coc-tay--img01--v01--original.png', 'catalog/products/w-ao-kieu-co-polo-coc-tay/w-ao-kieu-co-polo-coc-tay--img01--v01--cutout.png', '#181818', 0, 4),
('HA00000033', 'SP00000008', 'catalog/products/w-ao-kieu-co-polo-coc-tay/w-ao-kieu-co-polo-coc-tay--img02--v01--original.png', 'catalog/products/w-ao-kieu-co-polo-coc-tay/w-ao-kieu-co-polo-coc-tay--img02--v01--cutout.png', '#D9E4EF,#C1B3A6,#B9C7D8', 0, 5),
('HA00000034', 'SP00000008', 'catalog/products/w-ao-kieu-co-polo-coc-tay/w-ao-kieu-co-polo-coc-tay--img03--v01--original.png', 'catalog/products/w-ao-kieu-co-polo-coc-tay/w-ao-kieu-co-polo-coc-tay--img03--v01--cutout.png', '#EFEEED', 0, 6),
('HA00000035', 'SP00000009', 'catalog/products/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no--ref01--v01--original.png', NULL, '#E4D8CD,#C5B5A5,#F2E8DB', 1, 1),
('HA00000036', 'SP00000009', 'catalog/products/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no--ref02--v01--original.png', NULL, '#CED6E3,#242E3B,#C1C8D8', 0, 2),
('HA00000037', 'SP00000009', 'catalog/products/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no--img01--v01--original.png', 'catalog/products/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no--img01--v01--cutout.png', '#E4D8CD,#C5B5A5,#F2E8DB', 0, 3),
('HA00000038', 'SP00000009', 'catalog/products/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no--img02--v01--original.png', 'catalog/products/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no/w-ao-Xuan-He-kieu-hai-hang-cuc-phoi-so-mi-co-no--img02--v01--cutout.png', '#CED6E3,#242E3B,#C1C8D8', 0, 4),
('HA00000039', 'SP00000010', 'catalog/products/w-ao-kieu-dang-om-phoi-beo/w-ao-kieu-dang-om-phoi-beo--ref01--v01--original.png', NULL, '#F1EBDF,#E4DDD1,#DAD1C4', 1, 1),
('HA00000040', 'SP00000010', 'catalog/products/w-ao-kieu-dang-om-phoi-beo/w-ao-kieu-dang-om-phoi-beo--ref02--v01--original.png', NULL, '#F1EBDF,#E4DDD1,#DAD1C4', 0, 2),
('HA00000041', 'SP00000010', 'catalog/products/w-ao-kieu-dang-om-phoi-beo/w-ao-kieu-dang-om-phoi-beo--img01--v01--original.png', 'catalog/products/w-ao-kieu-dang-om-phoi-beo/w-ao-kieu-dang-om-phoi-beo--img01--v01--cutout.png', '#F1EBDF,#E4DDD1,#DAD1C4', 0, 3),
('HA00000042', 'SP00000011', 'catalog/products/w-ao-len-co-tron-dai-tay-hai-lop/w-ao-len-co-tron-dai-tay-hai-lop--ref01--v01--original.png', NULL, '#0C0C0C', 1, 1),
('HA00000043', 'SP00000011', 'catalog/products/w-ao-len-co-tron-dai-tay-hai-lop/w-ao-len-co-tron-dai-tay-hai-lop--ref02--v01--original.png', NULL, '#EDE8E1,#E3DCD6,#D9D1C8', 0, 2),
('HA00000044', 'SP00000011', 'catalog/products/w-ao-len-co-tron-dai-tay-hai-lop/w-ao-len-co-tron-dai-tay-hai-lop--img01--v01--original.png', 'catalog/products/w-ao-len-co-tron-dai-tay-hai-lop/w-ao-len-co-tron-dai-tay-hai-lop--img01--v01--cutout.png', '#0C0C0C', 0, 3),
('HA00000045', 'SP00000011', 'catalog/products/w-ao-len-co-tron-dai-tay-hai-lop/w-ao-len-co-tron-dai-tay-hai-lop--img02--v01--original.png', 'catalog/products/w-ao-len-co-tron-dai-tay-hai-lop/w-ao-len-co-tron-dai-tay-hai-lop--img02--v01--cutout.png', '#EDE8E1,#E3DCD6,#D9D1C8', 0, 4),
('HA00000046', 'SP00000012', 'catalog/products/w-ao-len-phoi-co-duc/w-ao-len-phoi-co-duc--ref01--v01--original.png', NULL, '#25262A', 1, 1),
('HA00000047', 'SP00000012', 'catalog/products/w-ao-len-phoi-co-duc/w-ao-len-phoi-co-duc--img01--v01--original.png', 'catalog/products/w-ao-len-phoi-co-duc/w-ao-len-phoi-co-duc--img01--v01--cutout.png', '#25262A', 0, 2),
('HA00000048', 'SP00000012', 'catalog/products/w-ao-len-phoi-co-duc/w-ao-len-phoi-co-duc--img02--v01--original.png', 'catalog/products/w-ao-len-phoi-co-duc/w-ao-len-phoi-co-duc--img02--v01--cutout.png', '#C39F7A,#A5825F,#E5E4DF', 0, 3),
('HA00000049', 'SP00000013', 'catalog/products/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted--ref01--v01--original.png', NULL, '#F7E0DB,#EFD1CC,#BBCBD3', 1, 1),
('HA00000050', 'SP00000013', 'catalog/products/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted--ref02--v01--original.png', NULL, '#EDEEE9', 0, 2),
('HA00000051', 'SP00000013', 'catalog/products/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted--img01--v01--original.png', 'catalog/products/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted--img01--v01--cutout.png', '#F7E0DB,#EFD1CC,#BBCBD3', 0, 3),
('HA00000052', 'SP00000013', 'catalog/products/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted--img02--v01--original.png', 'catalog/products/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted/w-ao-Cardigan-Slimme-Nu-Co-Tron-Dong-Cuc-Form-Fitted--img02--v01--cutout.png', '#EDEEE9', 0, 4),
('HA00000053', 'SP00000014', 'catalog/products/w-ao-cardigan-dang-dai-hoa-tiet/w-ao-cardigan-dang-dai-hoa-tiet--ref01--v01--original.png', NULL, '#8F7E81,#B2A1A5,#4E4040,#D8CECE', 1, 1),
('HA00000054', 'SP00000014', 'catalog/products/w-ao-cardigan-dang-dai-hoa-tiet/w-ao-cardigan-dang-dai-hoa-tiet--ref02--v01--original.png', NULL, '#DFC6C7,#F3D7D5', 0, 2),
('HA00000055', 'SP00000014', 'catalog/products/w-ao-cardigan-dang-dai-hoa-tiet/w-ao-cardigan-dang-dai-hoa-tiet--ref03--v01--original.png', NULL, '#131213', 0, 3),
('HA00000056', 'SP00000014', 'catalog/products/w-ao-cardigan-dang-dai-hoa-tiet/w-ao-cardigan-dang-dai-hoa-tiet--img01--v01--original.png', 'catalog/products/w-ao-cardigan-dang-dai-hoa-tiet/w-ao-cardigan-dang-dai-hoa-tiet--img01--v01--cutout.png', '#8F7E81,#B2A1A5,#4E4040,#D8CECE', 0, 4),
('HA00000057', 'SP00000014', 'catalog/products/w-ao-cardigan-dang-dai-hoa-tiet/w-ao-cardigan-dang-dai-hoa-tiet--img02--v01--original.png', 'catalog/products/w-ao-cardigan-dang-dai-hoa-tiet/w-ao-cardigan-dang-dai-hoa-tiet--img02--v01--cutout.png', '#DFC6C7,#F3D7D5', 0, 5),
('HA00000058', 'SP00000014', 'catalog/products/w-ao-cardigan-dang-dai-hoa-tiet/w-ao-cardigan-dang-dai-hoa-tiet--img03--v01--original.png', 'catalog/products/w-ao-cardigan-dang-dai-hoa-tiet/w-ao-cardigan-dang-dai-hoa-tiet--img03--v01--cutout.png', '#131213', 0, 6),
('HA00000059', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--ref01--v01--original.png', NULL, '#EBE9BC', 1, 1),
('HA00000060', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--ref02--v01--original.png', NULL, '#2A324A', 0, 2),
('HA00000061', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--ref03--v01--original.png', NULL, '#F8F2E2', 0, 3),
('HA00000062', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img01--v01--original.png', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img01--v01--cutout.png', '#EBE9BC', 0, 4),
('HA00000063', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img02--v01--original.png', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img02--v01--cutout.png', '#2A324A', 0, 5),
('HA00000064', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img03--v01--original.png', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img03--v01--cutout.png', '#F8F2E2', 0, 6),
('HA00000065', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img04--v01--original.png', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img04--v01--cutout.png', '#FB4A7B', 0, 7),
('HA00000066', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img05--v01--original.png', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img05--v01--cutout.png', '#AFCFF1,#BFDCFB', 0, 8),
('HA00000067', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img06--v01--original.png', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img06--v01--cutout.png', '#C4C4C2,#B1B0AF', 0, 9),
('HA00000068', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img07--v01--original.png', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img07--v01--cutout.png', '#212121', 0, 10),
('HA00000069', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img08--v01--original.png', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img08--v01--cutout.png', '#392826,#46352F', 0, 11),
('HA00000070', 'SP00000015', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img09--v01--original.png', 'catalog/products/w-ao-Len-Cashmere/w-ao-Len-Cashmere--img09--v01--cutout.png', '#C2B1A0', 0, 12),
('HA00000071', 'SP00000016', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--ref01--v01--original.png', NULL, '#652B32,#73373F,#4A1D23', 1, 1),
('HA00000072', 'SP00000016', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--ref02--v01--original.png', NULL, '#BFC1C0,#A3A4A4', 0, 2),
('HA00000073', 'SP00000016', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img01--v01--original.png', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img01--v01--cutout.png', '#652B32,#73373F,#4A1D23', 0, 3),
('HA00000074', 'SP00000016', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img02--v01--original.png', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img02--v01--cutout.png', '#BFC1C0,#A3A4A4', 0, 4),
('HA00000075', 'SP00000016', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img03--v01--original.png', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img03--v01--cutout.png', '#1D1D1C', 0, 5),
('HA00000076', 'SP00000016', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img04--v01--original.png', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img04--v01--cutout.png', '#2E3953', 0, 6),
('HA00000077', 'SP00000016', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img05--v01--original.png', 'catalog/products/w-ao-Ni-Chui-Dau-Cai-Nut/w-ao-Ni-Chui-Dau-Cai-Nut--img05--v01--cutout.png', '#EEEDE2,#DEDCCF', 0, 7),
('HA00000078', 'SP00000017', 'catalog/products/w-ao-chui-dau-ni-theu-trang-tri/w-ao-chui-dau-ni-theu-trang-tri--ref01--v01--original.png', NULL, '#66293A,#36111B', 1, 1),
('HA00000079', 'SP00000017', 'catalog/products/w-ao-chui-dau-ni-theu-trang-tri/w-ao-chui-dau-ni-theu-trang-tri--ref02--v01--original.png', NULL, '#3A4F43,#475F50,#121B15', 0, 2),
('HA00000080', 'SP00000017', 'catalog/products/w-ao-chui-dau-ni-theu-trang-tri/w-ao-chui-dau-ni-theu-trang-tri--img01--v01--original.png', 'catalog/products/w-ao-chui-dau-ni-theu-trang-tri/w-ao-chui-dau-ni-theu-trang-tri--img01--v01--cutout.png', '#66293A,#36111B', 0, 3),
('HA00000081', 'SP00000017', 'catalog/products/w-ao-chui-dau-ni-theu-trang-tri/w-ao-chui-dau-ni-theu-trang-tri--img02--v01--original.png', 'catalog/products/w-ao-chui-dau-ni-theu-trang-tri/w-ao-chui-dau-ni-theu-trang-tri--img02--v01--cutout.png', '#3A4F43,#475F50,#121B15', 0, 4),
('HA00000082', 'SP00000018', 'catalog/products/w-ao-chui-dau-ni-co-cao/w-ao-chui-dau-ni-co-cao--ref01--v01--original.png', NULL, '#958D5D,#B7B487,#6D6237', 1, 1),
('HA00000083', 'SP00000018', 'catalog/products/w-ao-chui-dau-ni-co-cao/w-ao-chui-dau-ni-co-cao--ref02--v01--original.png', NULL, '#958D5D,#B7B487,#6D6237', 0, 2),
('HA00000084', 'SP00000018', 'catalog/products/w-ao-chui-dau-ni-co-cao/w-ao-chui-dau-ni-co-cao--img01--v01--original.png', 'catalog/products/w-ao-chui-dau-ni-co-cao/w-ao-chui-dau-ni-co-cao--img01--v01--cutout.png', '#958D5D,#B7B487,#6D6237', 0, 3),
('HA00000085', 'SP00000019', 'catalog/products/w-ao-so-mi-vai-tho-op-eo-xep-nep-trang-tri/w-ao-so-mi-vai-tho-op-eo-xep-nep-trang-tri--ref01--v01--original.png', NULL, '#F2EEEA,#E4DDD6,#CFC6BF', 1, 1),
('HA00000086', 'SP00000019', 'catalog/products/w-ao-so-mi-vai-tho-op-eo-xep-nep-trang-tri/w-ao-so-mi-vai-tho-op-eo-xep-nep-trang-tri--ref02--v01--original.png', NULL, '#F2EEEA,#E4DDD6,#CFC6BF', 0, 2),
('HA00000087', 'SP00000019', 'catalog/products/w-ao-so-mi-vai-tho-op-eo-xep-nep-trang-tri/w-ao-so-mi-vai-tho-op-eo-xep-nep-trang-tri--img01--v01--original.png', 'catalog/products/w-ao-so-mi-vai-tho-op-eo-xep-nep-trang-tri/w-ao-so-mi-vai-tho-op-eo-xep-nep-trang-tri--img01--v01--cutout.png', '#F2EEEA,#E4DDD6,#CFC6BF', 0, 3),
('HA00000088', 'SP00000020', 'catalog/products/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular--ref01--v01--original.png', NULL, '#EEEDEB', 1, 1),
('HA00000089', 'SP00000020', 'catalog/products/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular--ref02--v01--original.png', NULL, '#E8B8B5,#F7D0CE,#FCDFDD', 0, 2),
('HA00000090', 'SP00000020', 'catalog/products/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular--img01--v01--original.png', 'catalog/products/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular--img01--v01--cutout.png', '#EEEDEB', 0, 3),
('HA00000091', 'SP00000020', 'catalog/products/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular--img02--v01--original.png', 'catalog/products/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular/w-ao-so-mi-tay-ngan-nu-vai-texture-Regular--img02--v01--cutout.png', '#E8B8B5,#F7D0CE,#FCDFDD', 0, 4),
('HA00000092', 'SP00000021', 'catalog/products/w-ao-so-mi-beo-co-tron/w-ao-so-mi-beo-co-tron--ref01--v01--original.png', NULL, '#CFC3B3,#E7E0D3', 1, 1),
('HA00000093', 'SP00000021', 'catalog/products/w-ao-so-mi-beo-co-tron/w-ao-so-mi-beo-co-tron--ref02--v01--original.png', NULL, '#B37D6F,#D39C90,#FCFCFB', 0, 2),
('HA00000094', 'SP00000021', 'catalog/products/w-ao-so-mi-beo-co-tron/w-ao-so-mi-beo-co-tron--img01--v01--original.png', 'catalog/products/w-ao-so-mi-beo-co-tron/w-ao-so-mi-beo-co-tron--img01--v01--cutout.png', '#CFC3B3,#E7E0D3', 0, 3),
('HA00000095', 'SP00000021', 'catalog/products/w-ao-so-mi-beo-co-tron/w-ao-so-mi-beo-co-tron--img02--v01--original.png', 'catalog/products/w-ao-so-mi-beo-co-tron/w-ao-so-mi-beo-co-tron--img02--v01--cutout.png', '#B37D6F,#D39C90,#FCFCFB', 0, 4),
('HA00000096', 'SP00000022', 'catalog/products/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc--ref01--v01--original.png', NULL, '#D4B7BE,#AC909A,#EFD2D6', 1, 1),
('HA00000097', 'SP00000022', 'catalog/products/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc--ref02--v01--original.png', NULL, '#D3D8D0,#F0ECDF,#B4BCB4', 0, 2),
('HA00000098', 'SP00000022', 'catalog/products/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc--img01--v01--original.png', 'catalog/products/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc--img01--v01--cutout.png', '#D4B7BE,#AC909A,#EFD2D6', 0, 3),
('HA00000099', 'SP00000022', 'catalog/products/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc--img02--v01--original.png', 'catalog/products/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc/w-ao-So-Mi-Vai-Cotton-Tay-Phong-Ke-Soc--img02--v01--cutout.png', '#D3D8D0,#F0ECDF,#B4BCB4', 0, 4),
('HA00000100', 'SP00000023', 'catalog/products/w-ao-so-mi-vai-tho-dang-om/w-ao-so-mi-vai-tho-dang-om--ref01--v01--original.png', NULL, '#E9EAEB,#DADADC', 1, 1),
('HA00000101', 'SP00000023', 'catalog/products/w-ao-so-mi-vai-tho-dang-om/w-ao-so-mi-vai-tho-dang-om--ref02--v01--original.png', NULL, '#E9EAEB,#DADADC', 0, 2),
('HA00000102', 'SP00000023', 'catalog/products/w-ao-so-mi-vai-tho-dang-om/w-ao-so-mi-vai-tho-dang-om--img01--v01--original.png', 'catalog/products/w-ao-so-mi-vai-tho-dang-om/w-ao-so-mi-vai-tho-dang-om--img01--v01--cutout.png', '#E9EAEB,#DADADC', 0, 3),
('HA00000103', 'SP00000024', 'catalog/products/w-ao-so-mi-vai-tho-phoi-vai-theu-trang-tri/w-ao-so-mi-vai-tho-phoi-vai-theu-trang-tri--ref01--v01--original.png', NULL, '#7B84A3,#929BB6,#F7F7F8', 1, 1),
('HA00000104', 'SP00000024', 'catalog/products/w-ao-so-mi-vai-tho-phoi-vai-theu-trang-tri/w-ao-so-mi-vai-tho-phoi-vai-theu-trang-tri--ref02--v01--original.png', NULL, '#7B84A3,#929BB6,#F7F7F8', 0, 2),
('HA00000105', 'SP00000024', 'catalog/products/w-ao-so-mi-vai-tho-phoi-vai-theu-trang-tri/w-ao-so-mi-vai-tho-phoi-vai-theu-trang-tri--img01--v01--original.png', 'catalog/products/w-ao-so-mi-vai-tho-phoi-vai-theu-trang-tri/w-ao-so-mi-vai-tho-phoi-vai-theu-trang-tri--img01--v01--cutout.png', '#7B84A3,#929BB6,#F7F7F8', 0, 3),
('HA00000106', 'SP00000025', 'catalog/products/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay--ref01--v01--original.png', NULL, '#171E2C,#2A3240,#EEE8E3', 1, 1),
('HA00000107', 'SP00000025', 'catalog/products/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay--ref02--v01--original.png', NULL, '#F4EFE8,#E2DDD2', 0, 2),
('HA00000108', 'SP00000025', 'catalog/products/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay--img01--v01--original.png', 'catalog/products/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay--img01--v01--cutout.png', '#171E2C,#2A3240,#EEE8E3', 0, 3),
('HA00000109', 'SP00000025', 'catalog/products/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay--img02--v01--original.png', 'catalog/products/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay/w-ao-polo-co-sen-phoi-vien-co-va-gau-tay--img02--v01--cutout.png', '#F4EFE8,#E2DDD2', 0, 4),
('HA00000110', 'SP00000026', 'catalog/products/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc--ref01--v01--original.png', NULL, '#EDECE8', 1, 1),
('HA00000111', 'SP00000026', 'catalog/products/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc--img01--v01--original.png', 'catalog/products/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc--img01--v01--cutout.png', '#EDECE8', 0, 2),
('HA00000112', 'SP00000026', 'catalog/products/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc--img02--v01--original.png', 'catalog/products/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc/w-ao-Thun-Slimme-Nu-Tay-Ngan-Co-Chu-U-Phoi-Cuc--img02--v01--cutout.png', '#EFD9D3,#FBE8E4,#444240', 0, 3),
('HA00000113', 'SP00000027', 'catalog/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--ref01--v01--original.png', NULL, '#331E1F', 1, 1),
('HA00000114', 'SP00000027', 'catalog/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--ref02--v01--original.png', NULL, '#24283B,#101323,#DCDBD7', 0, 2),
('HA00000115', 'SP00000027', 'catalog/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--img01--v01--original.png', 'catalog/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--img01--v01--cutout.png', '#331E1F', 0, 3),
('HA00000116', 'SP00000027', 'catalog/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--img02--v01--original.png', 'catalog/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--img02--v01--cutout.png', '#24283B,#101323,#DCDBD7', 0, 4),
('HA00000117', 'SP00000027', 'catalog/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--img03--v01--original.png', 'catalog/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--img03--v01--cutout.png', '#EEEBE2,#DED9CC,#657587', 0, 5),
('HA00000118', 'SP00000027', 'catalog/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--img04--v01--original.png', 'catalog/products/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted/w-ao-Thun-Slimme-Nu-Co-Polo-Hang-Cuc-Form-Fitted--img04--v01--cutout.png', '#FAE6DC,#EFD2C5,#E1BFB2,#626F7F', 0, 6),
('HA00000119', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--ref01--v01--original.png', NULL, '#C6C6C8,#AFAEB2', 1, 1),
('HA00000120', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--ref02--v01--original.png', NULL, '#6C2A34', 0, 2),
('HA00000121', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--ref03--v01--original.png', NULL, '#3C63B2', 0, 3),
('HA00000122', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--ref04--v01--original.png', NULL, '#293145', 0, 4),
('HA00000123', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img01--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img01--v01--cutout.png', '#C6C6C8,#AFAEB2', 0, 5),
('HA00000124', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img02--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img02--v01--cutout.png', '#6C2A34', 0, 6),
('HA00000125', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img03--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img03--v01--cutout.png', '#3C63B2', 0, 7),
('HA00000126', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img04--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img04--v01--cutout.png', '#293145', 0, 8),
('HA00000127', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img05--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img05--v01--cutout.png', '#222222', 0, 9),
('HA00000128', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img06--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img06--v01--cutout.png', '#EFEEEE', 0, 10),
('HA00000129', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img07--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img07--v01--cutout.png', '#EBE8BB', 0, 11),
('HA00000130', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img08--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img08--v01--cutout.png', '#F78B9A', 0, 12),
('HA00000131', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img09--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img09--v01--cutout.png', '#F9D7D0', 0, 13),
('HA00000132', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img10--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img10--v01--cutout.png', '#CE9F6A,#C29462', 0, 14),
('HA00000133', 'SP00000028', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img11--v01--original.png', 'catalog/products/w-ao-Thun-Mini/w-ao-Thun-Mini--img11--v01--cutout.png', '#4E3433', 0, 15),
('HA00000134', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--ref01--v01--original.png', NULL, '#232323', 1, 1),
('HA00000135', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--ref02--v01--original.png', NULL, '#F1CBC0', 0, 2),
('HA00000136', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--ref03--v01--original.png', NULL, '#DED4C5,#D6C8B8', 0, 3),
('HA00000137', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img01--v01--original.png', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img01--v01--cutout.png', '#232323', 0, 4),
('HA00000138', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img02--v01--original.png', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img02--v01--cutout.png', '#F1CBC0', 0, 5),
('HA00000139', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img03--v01--original.png', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img03--v01--cutout.png', '#DED4C5,#D6C8B8', 0, 6),
('HA00000140', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img04--v01--original.png', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img04--v01--cutout.png', '#F6ECA0', 0, 7),
('HA00000141', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img05--v01--original.png', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img05--v01--cutout.png', '#A0B2A6', 0, 8),
('HA00000142', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img06--v01--original.png', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img06--v01--cutout.png', '#2C4640,#223A35', 0, 9),
('HA00000143', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img07--v01--original.png', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img07--v01--cutout.png', '#567095,#4B6489', 0, 10),
('HA00000144', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img08--v01--original.png', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img08--v01--cutout.png', '#777776,#5F5F5F', 0, 11),
('HA00000145', 'SP00000029', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img09--v01--original.png', 'catalog/products/w-ao-thun-cotton-dang-suong/w-ao-thun-cotton-dang-suong--img09--v01--cutout.png', '#4C372E,#432F24', 0, 12),
('HA00000146', 'SP00000030', 'catalog/products/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo--ref01--v01--original.png', NULL, '#ECD7C4,#DDBFA4', 1, 1),
('HA00000147', 'SP00000030', 'catalog/products/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo--ref02--v01--original.png', NULL, '#ECC8C5,#FAE1E0,#F5D6D2', 0, 2),
('HA00000148', 'SP00000030', 'catalog/products/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo--img01--v01--original.png', 'catalog/products/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo--img01--v01--cutout.png', '#ECD7C4,#DDBFA4', 0, 3),
('HA00000149', 'SP00000030', 'catalog/products/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo--img02--v01--original.png', 'catalog/products/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo--img02--v01--cutout.png', '#ECC8C5,#FAE1E0,#F5D6D2', 0, 4),
('HA00000150', 'SP00000030', 'catalog/products/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo--img03--v01--original.png', 'catalog/products/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo/w-ao-dai-Ngoc-Tam-suong-hai-ta-tay-lo--img03--v01--cutout.png', '#BA2C46,#98132B', 0, 5),
('HA00000151', 'SP00000031', 'catalog/products/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no--ref01--v01--original.png', NULL, '#C3CA87,#D8DFA3', 1, 1),
('HA00000152', 'SP00000031', 'catalog/products/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no--ref02--v01--original.png', NULL, '#EBC9C9,#F1D4D5,#F7DFDF', 0, 2),
('HA00000153', 'SP00000031', 'catalog/products/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no--img01--v01--original.png', 'catalog/products/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no--img01--v01--cutout.png', '#C3CA87,#D8DFA3', 0, 3),
('HA00000154', 'SP00000031', 'catalog/products/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no--img02--v01--original.png', 'catalog/products/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no/w-ao-dai-Hoa-Vu-suong-hai-ta-phoi-to-dinh-hoa-no--img02--v01--cutout.png', '#EBC9C9,#F1D4D5,#F7DFDF', 0, 4),
('HA00000155', 'SP00000032', 'catalog/products/w-ao-dai-Luc-Khue-om-tay-A-chat-lua/w-ao-dai-Luc-Khue-om-tay-A-chat-lua--ref01--v01--original.png', NULL, '#E6E2BC,#CFC99E', 1, 1),
('HA00000156', 'SP00000032', 'catalog/products/w-ao-dai-Luc-Khue-om-tay-A-chat-lua/w-ao-dai-Luc-Khue-om-tay-A-chat-lua--ref02--v01--original.png', NULL, '#EBE9E6,#DBD7D1', 0, 2),
('HA00000157', 'SP00000032', 'catalog/products/w-ao-dai-Luc-Khue-om-tay-A-chat-lua/w-ao-dai-Luc-Khue-om-tay-A-chat-lua--img01--v01--original.png', 'catalog/products/w-ao-dai-Luc-Khue-om-tay-A-chat-lua/w-ao-dai-Luc-Khue-om-tay-A-chat-lua--img01--v01--cutout.png', '#E6E2BC,#CFC99E', 0, 3),
('HA00000158', 'SP00000032', 'catalog/products/w-ao-dai-Luc-Khue-om-tay-A-chat-lua/w-ao-dai-Luc-Khue-om-tay-A-chat-lua--img02--v01--original.png', 'catalog/products/w-ao-dai-Luc-Khue-om-tay-A-chat-lua/w-ao-dai-Luc-Khue-om-tay-A-chat-lua--img02--v01--cutout.png', '#EBE9E6,#DBD7D1', 0, 4),
('HA00000159', 'SP00000033', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--ref01--v01--original.png', NULL, '#D9B3C5,#EDD0DF,#BD8FA5', 1, 1),
('HA00000160', 'SP00000033', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--ref02--v01--original.png', NULL, '#869FC9,#A5BFE7', 0, 2),
('HA00000161', 'SP00000033', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--ref03--v01--original.png', NULL, '#C4C7C9,#D5D8D9,#B2B5B5,#E6E9EA', 0, 3),
('HA00000162', 'SP00000033', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--img01--v01--original.png', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--img01--v01--cutout.png', '#D9B3C5,#EDD0DF,#BD8FA5', 0, 4),
('HA00000163', 'SP00000033', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--img02--v01--original.png', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--img02--v01--cutout.png', '#869FC9,#A5BFE7', 0, 5),
('HA00000164', 'SP00000033', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--img03--v01--original.png', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--img03--v01--cutout.png', '#C4C7C9,#D5D8D9,#B2B5B5,#E6E9EA', 0, 6),
('HA00000165', 'SP00000033', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--img04--v01--original.png', 'catalog/products/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban/w-ao-dai-nu-cach-tan-hoa-tiet-in-tay-lo-co-dinh-ngoc-ban--img04--v01--cutout.png', '#9C112B,#C52846', 0, 7),
('HA00000166', 'SP00000034', 'catalog/products/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no--ref01--v01--original.png', NULL, '#F5DAD9,#FBE6E4,#EDCCC8', 1, 1),
('HA00000167', 'SP00000034', 'catalog/products/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no--img01--v01--original.png', 'catalog/products/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no--img01--v01--cutout.png', '#F5DAD9,#FBE6E4,#EDCCC8', 0, 2),
('HA00000168', 'SP00000034', 'catalog/products/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no--img02--v01--original.png', 'catalog/products/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no--img02--v01--cutout.png', '#C0C9C6,#D7DDDC,#A3ADA8', 0, 3),
('HA00000169', 'SP00000034', 'catalog/products/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no--img03--v01--original.png', 'catalog/products/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no/w-ao-dai-Mi-Sac-co-tau-dinh-no-tay-xe-no--img03--v01--cutout.png', '#B92B47,#90132C', 0, 4),
('HA00000170', 'SP00000035', 'catalog/products/w-Vay-denim-nu-xep-ly-Aline/w-Vay-denim-nu-xep-ly-Aline--ref01--v01--original.png', NULL, '#2B374F,#131C2C', 1, 1),
('HA00000171', 'SP00000035', 'catalog/products/w-Vay-denim-nu-xep-ly-Aline/w-Vay-denim-nu-xep-ly-Aline--ref02--v01--original.png', NULL, '#2B374F,#131C2C', 0, 2),
('HA00000172', 'SP00000035', 'catalog/products/w-Vay-denim-nu-xep-ly-Aline/w-Vay-denim-nu-xep-ly-Aline--img01--v01--original.png', 'catalog/products/w-Vay-denim-nu-xep-ly-Aline/w-Vay-denim-nu-xep-ly-Aline--img01--v01--cutout.png', '#2B374F,#131C2C', 0, 3),
('HA00000173', 'SP00000036', 'catalog/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--ref01--v01--original.png', NULL, '#363D5D,#434D70,#0D0E17', 1, 1),
('HA00000174', 'SP00000036', 'catalog/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--ref02--v01--original.png', NULL, '#484849,#181818,#383839', 0, 2),
('HA00000175', 'SP00000036', 'catalog/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--img01--v01--original.png', 'catalog/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--img01--v01--cutout.png', '#363D5D,#434D70,#0D0E17', 0, 3),
('HA00000176', 'SP00000036', 'catalog/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--img02--v01--original.png', 'catalog/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--img02--v01--cutout.png', '#484849,#181818,#383839', 0, 4),
('HA00000177', 'SP00000036', 'catalog/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--img03--v01--original.png', 'catalog/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--img03--v01--cutout.png', '#EFEFEF', 0, 5),
('HA00000178', 'SP00000036', 'catalog/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--img04--v01--original.png', 'catalog/products/w-chan-vay-Xep-Ly-Vai-Nylon/w-chan-vay-Xep-Ly-Vai-Nylon--img04--v01--cutout.png', '#90927B', 0, 6),
('HA00000179', 'SP00000037', 'catalog/products/w-chan-vay-ngan-nu-xep-ly-A-line/w-chan-vay-ngan-nu-xep-ly-A-line--ref01--v01--original.png', NULL, '#B7B4BF,#98949D', 1, 1),
('HA00000180', 'SP00000037', 'catalog/products/w-chan-vay-ngan-nu-xep-ly-A-line/w-chan-vay-ngan-nu-xep-ly-A-line--img01--v01--original.png', 'catalog/products/w-chan-vay-ngan-nu-xep-ly-A-line/w-chan-vay-ngan-nu-xep-ly-A-line--img01--v01--cutout.png', '#B7B4BF,#98949D', 0, 2),
('HA00000181', 'SP00000038', 'catalog/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--ref01--v01--original.png', NULL, '#5180B9,#4571AE', 1, 1),
('HA00000182', 'SP00000038', 'catalog/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--ref02--v01--original.png', NULL, '#202840', 0, 2),
('HA00000183', 'SP00000038', 'catalog/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--img01--v01--original.png', 'catalog/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--img01--v01--cutout.png', '#5180B9,#4571AE', 0, 3),
('HA00000184', 'SP00000038', 'catalog/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--img02--v01--original.png', 'catalog/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--img02--v01--cutout.png', '#202840', 0, 4),
('HA00000185', 'SP00000038', 'catalog/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--img03--v01--original.png', 'catalog/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--img03--v01--cutout.png', '#83878A,#A5A9AD,#585C5F', 0, 5),
('HA00000186', 'SP00000038', 'catalog/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--img04--v01--original.png', 'catalog/products/w-chan-vay-xep-ly-de-day-cap/w-chan-vay-xep-ly-de-day-cap--img04--v01--cutout.png', '#D8BEBA', 0, 6),
('HA00000187', 'SP00000039', 'catalog/products/w-chan-vay-nu-lung-thun-hai-lop-A-line/w-chan-vay-nu-lung-thun-hai-lop-A-line--ref01--v01--original.png', NULL, '#554C4B,#2B2424,#736968', 1, 1),
('HA00000188', 'SP00000039', 'catalog/products/w-chan-vay-nu-lung-thun-hai-lop-A-line/w-chan-vay-nu-lung-thun-hai-lop-A-line--ref02--v01--original.png', NULL, '#151516,#2F2E31,#3B393F', 0, 2),
('HA00000189', 'SP00000039', 'catalog/products/w-chan-vay-nu-lung-thun-hai-lop-A-line/w-chan-vay-nu-lung-thun-hai-lop-A-line--img01--v01--original.png', 'catalog/products/w-chan-vay-nu-lung-thun-hai-lop-A-line/w-chan-vay-nu-lung-thun-hai-lop-A-line--img01--v01--cutout.png', '#554C4B,#2B2424,#736968', 0, 3),
('HA00000190', 'SP00000039', 'catalog/products/w-chan-vay-nu-lung-thun-hai-lop-A-line/w-chan-vay-nu-lung-thun-hai-lop-A-line--img02--v01--original.png', 'catalog/products/w-chan-vay-nu-lung-thun-hai-lop-A-line/w-chan-vay-nu-lung-thun-hai-lop-A-line--img02--v01--cutout.png', '#151516,#2F2E31,#3B393F', 0, 4),
('HA00000191', 'SP00000039', 'catalog/products/w-chan-vay-nu-lung-thun-hai-lop-A-line/w-chan-vay-nu-lung-thun-hai-lop-A-line--img03--v01--original.png', 'catalog/products/w-chan-vay-nu-lung-thun-hai-lop-A-line/w-chan-vay-nu-lung-thun-hai-lop-A-line--img03--v01--cutout.png', '#EFEEE9', 0, 5),
('HA00000192', 'SP00000040', 'catalog/products/w-chan-vay-hoa-tiet-xep-ly-hai-tang/w-chan-vay-hoa-tiet-xep-ly-hai-tang--ref01--v01--original.png', NULL, '#F1F1F1', 1, 1),
('HA00000193', 'SP00000040', 'catalog/products/w-chan-vay-hoa-tiet-xep-ly-hai-tang/w-chan-vay-hoa-tiet-xep-ly-hai-tang--img01--v01--original.png', 'catalog/products/w-chan-vay-hoa-tiet-xep-ly-hai-tang/w-chan-vay-hoa-tiet-xep-ly-hai-tang--img01--v01--cutout.png', '#F1F1F1', 0, 2),
('HA00000194', 'SP00000040', 'catalog/products/w-chan-vay-hoa-tiet-xep-ly-hai-tang/w-chan-vay-hoa-tiet-xep-ly-hai-tang--img02--v01--original.png', 'catalog/products/w-chan-vay-hoa-tiet-xep-ly-hai-tang/w-chan-vay-hoa-tiet-xep-ly-hai-tang--img02--v01--cutout.png', '#CEC4BB', 0, 3),
('HA00000195', 'SP00000040', 'catalog/products/w-chan-vay-hoa-tiet-xep-ly-hai-tang/w-chan-vay-hoa-tiet-xep-ly-hai-tang--img03--v01--original.png', 'catalog/products/w-chan-vay-hoa-tiet-xep-ly-hai-tang/w-chan-vay-hoa-tiet-xep-ly-hai-tang--img03--v01--cutout.png', '#706E7D,#555462', 0, 4),
('HA00000196', 'SP00000040', 'catalog/products/w-chan-vay-hoa-tiet-xep-ly-hai-tang/w-chan-vay-hoa-tiet-xep-ly-hai-tang--img04--v01--original.png', 'catalog/products/w-chan-vay-hoa-tiet-xep-ly-hai-tang/w-chan-vay-hoa-tiet-xep-ly-hai-tang--img04--v01--cutout.png', '#E0D9D6,#D2C8C5', 0, 5),
('HA00000197', 'SP00000041', 'catalog/products/w-dam-Xuan-He-dang-A-no-co-hai-tui-op/w-dam-Xuan-He-dang-A-no-co-hai-tui-op--ref01--v01--original.png', NULL, '#DAB4AF', 1, 1),
('HA00000198', 'SP00000041', 'catalog/products/w-dam-Xuan-He-dang-A-no-co-hai-tui-op/w-dam-Xuan-He-dang-A-no-co-hai-tui-op--ref02--v01--original.png', NULL, '#E3E0D0,#F0EDDF', 0, 2),
('HA00000199', 'SP00000041', 'catalog/products/w-dam-Xuan-He-dang-A-no-co-hai-tui-op/w-dam-Xuan-He-dang-A-no-co-hai-tui-op--img01--v01--original.png', 'catalog/products/w-dam-Xuan-He-dang-A-no-co-hai-tui-op/w-dam-Xuan-He-dang-A-no-co-hai-tui-op--img01--v01--cutout.png', '#DAB4AF', 0, 3),
('HA00000200', 'SP00000041', 'catalog/products/w-dam-Xuan-He-dang-A-no-co-hai-tui-op/w-dam-Xuan-He-dang-A-no-co-hai-tui-op--img02--v01--original.png', 'catalog/products/w-dam-Xuan-He-dang-A-no-co-hai-tui-op/w-dam-Xuan-He-dang-A-no-co-hai-tui-op--img02--v01--cutout.png', '#E3E0D0,#F0EDDF', 0, 4),
('HA00000201', 'SP00000042', 'catalog/products/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo--ref01--v01--original.png', NULL, '#141414', 1, 1),
('HA00000202', 'SP00000042', 'catalog/products/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo--ref02--v01--original.png', NULL, '#CABEBA,#A79893', 0, 2),
('HA00000203', 'SP00000042', 'catalog/products/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo--img01--v01--original.png', 'catalog/products/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo--img01--v01--cutout.png', '#141414', 0, 3),
('HA00000204', 'SP00000042', 'catalog/products/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo--img02--v01--original.png', 'catalog/products/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo/w-dam-Thun-Slimme-Nu-Raglan-Xe-Ta-Truoc-Nhun-Eo--img02--v01--cutout.png', '#CABEBA,#A79893', 0, 4),
('HA00000205', 'SP00000043', 'catalog/products/w-dam-ngan-tay-chan-A-phoi-beo/w-dam-ngan-tay-chan-A-phoi-beo--ref01--v01--original.png', NULL, '#EFE6DA,#E4DBCF', 1, 1),
('HA00000206', 'SP00000043', 'catalog/products/w-dam-ngan-tay-chan-A-phoi-beo/w-dam-ngan-tay-chan-A-phoi-beo--img01--v01--original.png', 'catalog/products/w-dam-ngan-tay-chan-A-phoi-beo/w-dam-ngan-tay-chan-A-phoi-beo--img01--v01--cutout.png', '#EFE6DA,#E4DBCF', 0, 2),
('HA00000207', 'SP00000043', 'catalog/products/w-dam-ngan-tay-chan-A-phoi-beo/w-dam-ngan-tay-chan-A-phoi-beo--img02--v01--original.png', 'catalog/products/w-dam-ngan-tay-chan-A-phoi-beo/w-dam-ngan-tay-chan-A-phoi-beo--img02--v01--cutout.png', '#F5DEE0,#ECD2D5', 0, 3),
('HA00000208', 'SP00000044', 'catalog/products/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum--ref01--v01--original.png', NULL, '#1D263B,#131B32', 1, 1),
('HA00000209', 'SP00000044', 'catalog/products/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum--img01--v01--original.png', 'catalog/products/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum--img01--v01--cutout.png', '#1D263B,#131B32', 0, 2),
('HA00000210', 'SP00000044', 'catalog/products/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum--img02--v01--original.png', 'catalog/products/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum/w-dam-Xuan-He-co-duc-hai-lop-chan-xep-ly-chum--img02--v01--cutout.png', '#D5C9BB,#E8DDCE', 0, 3),
('HA00000211', 'SP00000045', 'catalog/products/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly--ref01--v01--original.png', NULL, '#BDAA80', 1, 1),
('HA00000212', 'SP00000045', 'catalog/products/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly--img01--v01--original.png', 'catalog/products/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly--img01--v01--cutout.png', '#BDAA80', 0, 2),
('HA00000213', 'SP00000045', 'catalog/products/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly--img02--v01--original.png', 'catalog/products/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly--img02--v01--cutout.png', '#3E659E', 0, 3),
('HA00000214', 'SP00000045', 'catalog/products/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly--img03--v01--original.png', 'catalog/products/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly/w-dam-co-U-nho-phoi-so-mi-chan-xep-ly--img03--v01--cutout.png', '#202330', 0, 4),
('HA00000215', 'SP00000046', 'catalog/products/w-quan-jean-ong-loe-hai-tui/w-quan-jean-ong-loe-hai-tui--ref01--v01--original.png', NULL, '#171717', 1, 1),
('HA00000216', 'SP00000046', 'catalog/products/w-quan-jean-ong-loe-hai-tui/w-quan-jean-ong-loe-hai-tui--ref02--v01--original.png', NULL, '#F1EADE', 0, 2),
('HA00000217', 'SP00000046', 'catalog/products/w-quan-jean-ong-loe-hai-tui/w-quan-jean-ong-loe-hai-tui--img01--v01--original.png', 'catalog/products/w-quan-jean-ong-loe-hai-tui/w-quan-jean-ong-loe-hai-tui--img01--v01--cutout.png', '#171717', 0, 3),
('HA00000218', 'SP00000046', 'catalog/products/w-quan-jean-ong-loe-hai-tui/w-quan-jean-ong-loe-hai-tui--img02--v01--original.png', 'catalog/products/w-quan-jean-ong-loe-hai-tui/w-quan-jean-ong-loe-hai-tui--img02--v01--cutout.png', '#F1EADE', 0, 4),
('HA00000219', 'SP00000046', 'catalog/products/w-quan-jean-ong-loe-hai-tui/w-quan-jean-ong-loe-hai-tui--img03--v01--original.png', 'catalog/products/w-quan-jean-ong-loe-hai-tui/w-quan-jean-ong-loe-hai-tui--img03--v01--cutout.png', '#EDEBEA', 0, 5),
('HA00000220', 'SP00000047', 'catalog/products/w-quan-denim-nu-Relax/w-quan-denim-nu-Relax--ref01--v01--original.png', NULL, '#191C2A', 1, 1),
('HA00000221', 'SP00000047', 'catalog/products/w-quan-denim-nu-Relax/w-quan-denim-nu-Relax--ref02--v01--original.png', NULL, '#9CA5B0,#B2BAC4,#828C98,#D5D8D9', 0, 2),
('HA00000222', 'SP00000047', 'catalog/products/w-quan-denim-nu-Relax/w-quan-denim-nu-Relax--img01--v01--original.png', 'catalog/products/w-quan-denim-nu-Relax/w-quan-denim-nu-Relax--img01--v01--cutout.png', '#191C2A', 0, 3),
('HA00000223', 'SP00000047', 'catalog/products/w-quan-denim-nu-Relax/w-quan-denim-nu-Relax--img02--v01--original.png', 'catalog/products/w-quan-denim-nu-Relax/w-quan-denim-nu-Relax--img02--v01--cutout.png', '#9CA5B0,#B2BAC4,#828C98,#D5D8D9', 0, 4),
('HA00000224', 'SP00000048', 'catalog/products/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat--ref01--v01--original.png', NULL, '#F0E8DD,#E3D9CC,#48515C', 1, 1),
('HA00000225', 'SP00000048', 'catalog/products/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat--ref02--v01--original.png', NULL, '#E9DDD2,#D6C7B9', 0, 2),
('HA00000226', 'SP00000048', 'catalog/products/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat--img01--v01--original.png', 'catalog/products/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat--img01--v01--cutout.png', '#F0E8DD,#E3D9CC,#48515C', 0, 3),
('HA00000227', 'SP00000048', 'catalog/products/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat--img02--v01--original.png', 'catalog/products/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat/w-quan-Jeans-Nu-Form-Cocoon-Duong-May-Doc-Noi-Bat--img02--v01--cutout.png', '#E9DDD2,#D6C7B9', 0, 4),
('HA00000228', 'SP00000049', 'catalog/products/w-quan-Jean-dang-rong/w-quan-Jean-dang-rong--ref01--v01--original.png', NULL, '#7B8C94,#8F9FA6,#A4B3B8', 1, 1),
('HA00000229', 'SP00000049', 'catalog/products/w-quan-Jean-dang-rong/w-quan-Jean-dang-rong--ref02--v01--original.png', NULL, '#161B29', 0, 2),
('HA00000230', 'SP00000049', 'catalog/products/w-quan-Jean-dang-rong/w-quan-Jean-dang-rong--img01--v01--original.png', 'catalog/products/w-quan-Jean-dang-rong/w-quan-Jean-dang-rong--img01--v01--cutout.png', '#7B8C94,#8F9FA6,#A4B3B8', 0, 3),
('HA00000231', 'SP00000049', 'catalog/products/w-quan-Jean-dang-rong/w-quan-Jean-dang-rong--img02--v01--original.png', 'catalog/products/w-quan-Jean-dang-rong/w-quan-Jean-dang-rong--img02--v01--cutout.png', '#161B29', 0, 4),
('HA00000232', 'SP00000050', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--ref01--v01--original.png', NULL, '#5D768C,#3D566D,#8CA1B0', 1, 1),
('HA00000233', 'SP00000050', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--ref02--v01--original.png', NULL, '#2E3E52,#48596C,#1B2637,#687785', 0, 2),
('HA00000234', 'SP00000050', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--ref03--v01--original.png', NULL, '#7A7A7C,#ACACAC,#474749', 0, 3),
('HA00000235', 'SP00000050', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img01--v01--original.png', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img01--v01--cutout.png', '#5D768C,#3D566D,#8CA1B0', 0, 4),
('HA00000236', 'SP00000050', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img02--v01--original.png', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img02--v01--cutout.png', '#2E3E52,#48596C,#1B2637,#687785', 0, 5),
('HA00000237', 'SP00000050', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img03--v01--original.png', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img03--v01--cutout.png', '#7A7A7C,#ACACAC,#474749', 0, 6),
('HA00000238', 'SP00000050', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img04--v01--original.png', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img04--v01--cutout.png', '#C6B9A3,#E0D6C4', 0, 7),
('HA00000239', 'SP00000050', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img05--v01--original.png', 'catalog/products/w-quan-Jeans-Baggy-Ong-Cong-Barrel/w-quan-Jeans-Baggy-Ong-Cong-Barrel--img05--v01--cutout.png', '#635340,#95846D', 0, 8),
('HA00000240', 'SP00000051', 'catalog/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--ref01--v01--original.png', NULL, '#496583,#354F6A,#5E7A95', 1, 1),
('HA00000241', 'SP00000051', 'catalog/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--ref02--v01--original.png', NULL, '#7C9ABC,#5E7B9F', 0, 2),
('HA00000242', 'SP00000051', 'catalog/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--img01--v01--original.png', 'catalog/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--img01--v01--cutout.png', '#496583,#354F6A,#5E7A95', 0, 3),
('HA00000243', 'SP00000051', 'catalog/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--img02--v01--original.png', 'catalog/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--img02--v01--cutout.png', '#7C9ABC,#5E7B9F', 0, 4),
('HA00000244', 'SP00000051', 'catalog/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--img03--v01--original.png', 'catalog/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--img03--v01--cutout.png', '#414140,#2F2F2F', 0, 5),
('HA00000245', 'SP00000051', 'catalog/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--img04--v01--original.png', 'catalog/products/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong/w-quan-Jeans-EZY-Dang-Rong-Ong-Suong--img04--v01--cutout.png', '#2F364A', 0, 6),
('HA00000246', 'SP00000052', 'catalog/products/w-quan-dai-bo-gau-ni-cap-chun/w-quan-dai-bo-gau-ni-cap-chun--ref01--v01--original.png', NULL, '#1F2028', 1, 1),
('HA00000247', 'SP00000052', 'catalog/products/w-quan-dai-bo-gau-ni-cap-chun/w-quan-dai-bo-gau-ni-cap-chun--ref02--v01--original.png', NULL, '#365348,#43675B,#4D776C', 0, 2),
('HA00000248', 'SP00000052', 'catalog/products/w-quan-dai-bo-gau-ni-cap-chun/w-quan-dai-bo-gau-ni-cap-chun--img01--v01--original.png', 'catalog/products/w-quan-dai-bo-gau-ni-cap-chun/w-quan-dai-bo-gau-ni-cap-chun--img01--v01--cutout.png', '#1F2028', 0, 3),
('HA00000249', 'SP00000052', 'catalog/products/w-quan-dai-bo-gau-ni-cap-chun/w-quan-dai-bo-gau-ni-cap-chun--img02--v01--original.png', 'catalog/products/w-quan-dai-bo-gau-ni-cap-chun/w-quan-dai-bo-gau-ni-cap-chun--img02--v01--cutout.png', '#365348,#43675B,#4D776C', 0, 4),
('HA00000250', 'SP00000052', 'catalog/products/w-quan-dai-bo-gau-ni-cap-chun/w-quan-dai-bo-gau-ni-cap-chun--img03--v01--original.png', 'catalog/products/w-quan-dai-bo-gau-ni-cap-chun/w-quan-dai-bo-gau-ni-cap-chun--img03--v01--cutout.png', '#7C5145,#946859', 0, 5),
('HA00000251', 'SP00000053', 'catalog/products/w-quan-ong-suong-ni-cap-chun-luon-day/w-quan-ong-suong-ni-cap-chun-luon-day--ref01--v01--original.png', NULL, '#7E774D', 1, 1),
('HA00000252', 'SP00000053', 'catalog/products/w-quan-ong-suong-ni-cap-chun-luon-day/w-quan-ong-suong-ni-cap-chun-luon-day--ref02--v01--original.png', NULL, '#7E774D', 0, 2),
('HA00000253', 'SP00000053', 'catalog/products/w-quan-ong-suong-ni-cap-chun-luon-day/w-quan-ong-suong-ni-cap-chun-luon-day--img01--v01--original.png', 'catalog/products/w-quan-ong-suong-ni-cap-chun-luon-day/w-quan-ong-suong-ni-cap-chun-luon-day--img01--v01--cutout.png', '#7E774D', 0, 3),
('HA00000254', 'SP00000054', 'catalog/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--ref01--v01--original.png', NULL, '#615151', 1, 1),
('HA00000255', 'SP00000054', 'catalog/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--ref02--v01--original.png', NULL, '#CCCCCF,#DDDEE0', 0, 2),
('HA00000256', 'SP00000054', 'catalog/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--img01--v01--original.png', 'catalog/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--img01--v01--cutout.png', '#615151', 0, 3),
('HA00000257', 'SP00000054', 'catalog/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--img02--v01--original.png', 'catalog/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--img02--v01--cutout.png', '#CCCCCF,#DDDEE0', 0, 4),
('HA00000258', 'SP00000054', 'catalog/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--img03--v01--original.png', 'catalog/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--img03--v01--cutout.png', '#464645,#3C3C3C,#323232', 0, 5),
('HA00000259', 'SP00000054', 'catalog/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--img04--v01--original.png', 'catalog/products/w-quan-Ni-Lot-Long-Dang-Rong/w-quan-Ni-Lot-Long-Dang-Rong--img04--v01--cutout.png', '#313C5E,#3F4970', 0, 6),
('HA00000260', 'SP00000055', 'catalog/products/w-quan-short-nu-ong-rong-form-loose/w-quan-short-nu-ong-rong-form-loose--ref01--v01--original.png', NULL, '#1F1F22', 1, 1),
('HA00000261', 'SP00000055', 'catalog/products/w-quan-short-nu-ong-rong-form-loose/w-quan-short-nu-ong-rong-form-loose--img01--v01--original.png', 'catalog/products/w-quan-short-nu-ong-rong-form-loose/w-quan-short-nu-ong-rong-form-loose--img01--v01--cutout.png', '#1F1F22', 0, 2),
('HA00000262', 'SP00000055', 'catalog/products/w-quan-short-nu-ong-rong-form-loose/w-quan-short-nu-ong-rong-form-loose--img02--v01--original.png', 'catalog/products/w-quan-short-nu-ong-rong-form-loose/w-quan-short-nu-ong-rong-form-loose--img02--v01--cutout.png', '#D3BCAC', 0, 3),
('HA00000263', 'SP00000056', 'catalog/products/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose--ref01--v01--original.png', NULL, '#BABB96,#8E9067,#D9D9C7,#5F613D', 1, 1),
('HA00000264', 'SP00000056', 'catalog/products/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose--img01--v01--original.png', 'catalog/products/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose--img01--v01--cutout.png', '#BABB96,#8E9067,#D9D9C7,#5F613D', 0, 2),
('HA00000265', 'SP00000056', 'catalog/products/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose--img02--v01--original.png', 'catalog/products/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose/w-quan-Short-Nu-Cotton-Dap-Noi-Lung-Thun-Form-Loose--img02--v01--cutout.png', '#EAC1C0,#F6D8D7', 0, 3),
('HA00000266', 'SP00000057', 'catalog/products/w-quan-short-denim-nu-Relax/w-quan-short-denim-nu-Relax--ref01--v01--original.png', NULL, '#405768,#263744,#5E798D,#D6D6D3,#89A0B1', 1, 1),
('HA00000267', 'SP00000057', 'catalog/products/w-quan-short-denim-nu-Relax/w-quan-short-denim-nu-Relax--ref02--v01--original.png', NULL, '#879AA9,#A7B8C6,#D1D7DC,#657887,#40505D', 0, 2),
('HA00000268', 'SP00000057', 'catalog/products/w-quan-short-denim-nu-Relax/w-quan-short-denim-nu-Relax--img01--v01--original.png', 'catalog/products/w-quan-short-denim-nu-Relax/w-quan-short-denim-nu-Relax--img01--v01--cutout.png', '#405768,#263744,#5E798D,#D6D6D3,#89A0B1', 0, 3),
('HA00000269', 'SP00000057', 'catalog/products/w-quan-short-denim-nu-Relax/w-quan-short-denim-nu-Relax--img02--v01--original.png', 'catalog/products/w-quan-short-denim-nu-Relax/w-quan-short-denim-nu-Relax--img02--v01--cutout.png', '#879AA9,#A7B8C6,#D1D7DC,#657887,#40505D', 0, 4),
('HA00000270', 'SP00000058', 'catalog/products/w-quan-short-vai-tuytxi-day-lung-roi/w-quan-short-vai-tuytxi-day-lung-roi--ref01--v01--original.png', NULL, '#441F21', 1, 1),
('HA00000271', 'SP00000058', 'catalog/products/w-quan-short-vai-tuytxi-day-lung-roi/w-quan-short-vai-tuytxi-day-lung-roi--ref02--v01--original.png', NULL, '#525F7F,#3D4765,#6A7798', 0, 2),
('HA00000272', 'SP00000058', 'catalog/products/w-quan-short-vai-tuytxi-day-lung-roi/w-quan-short-vai-tuytxi-day-lung-roi--img01--v01--original.png', 'catalog/products/w-quan-short-vai-tuytxi-day-lung-roi/w-quan-short-vai-tuytxi-day-lung-roi--img01--v01--cutout.png', '#441F21', 0, 3),
('HA00000273', 'SP00000058', 'catalog/products/w-quan-short-vai-tuytxi-day-lung-roi/w-quan-short-vai-tuytxi-day-lung-roi--img02--v01--original.png', 'catalog/products/w-quan-short-vai-tuytxi-day-lung-roi/w-quan-short-vai-tuytxi-day-lung-roi--img02--v01--cutout.png', '#525F7F,#3D4765,#6A7798', 0, 4),
('HA00000274', 'SP00000059', 'catalog/products/w-quan-shorts-dui-dang-ong-suong-tui-gia/w-quan-shorts-dui-dang-ong-suong-tui-gia--ref01--v01--original.png', NULL, '#CAC2B8', 1, 1),
('HA00000275', 'SP00000059', 'catalog/products/w-quan-shorts-dui-dang-ong-suong-tui-gia/w-quan-shorts-dui-dang-ong-suong-tui-gia--img01--v01--original.png', 'catalog/products/w-quan-shorts-dui-dang-ong-suong-tui-gia/w-quan-shorts-dui-dang-ong-suong-tui-gia--img01--v01--cutout.png', '#CAC2B8', 0, 2),
('HA00000276', 'SP00000060', 'catalog/products/w-quan-short-vai-tuytxi-theu-trang-tri/w-quan-short-vai-tuytxi-theu-trang-tri--ref01--v01--original.png', NULL, '#E49680,#D88874,#BF715D', 1, 1),
('HA00000277', 'SP00000060', 'catalog/products/w-quan-short-vai-tuytxi-theu-trang-tri/w-quan-short-vai-tuytxi-theu-trang-tri--img01--v01--original.png', 'catalog/products/w-quan-short-vai-tuytxi-theu-trang-tri/w-quan-short-vai-tuytxi-theu-trang-tri--img01--v01--cutout.png', '#E49680,#D88874,#BF715D', 0, 2),
('HA00000278', 'SP00000061', 'catalog/products/w-quan-short-nu-cotton-lung-chun-tui-sau-relax/w-quan-short-nu-cotton-lung-chun-tui-sau-relax--ref01--v01--original.png', NULL, '#F1EDE9,#E6E0D9,#DAD0C6', 1, 1),
('HA00000279', 'SP00000061', 'catalog/products/w-quan-short-nu-cotton-lung-chun-tui-sau-relax/w-quan-short-nu-cotton-lung-chun-tui-sau-relax--img01--v01--original.png', 'catalog/products/w-quan-short-nu-cotton-lung-chun-tui-sau-relax/w-quan-short-nu-cotton-lung-chun-tui-sau-relax--img01--v01--cutout.png', '#F1EDE9,#E6E0D9,#DAD0C6', 0, 2),
('HA00000280', 'SP00000061', 'catalog/products/w-quan-short-nu-cotton-lung-chun-tui-sau-relax/w-quan-short-nu-cotton-lung-chun-tui-sau-relax--img02--v01--original.png', 'catalog/products/w-quan-short-nu-cotton-lung-chun-tui-sau-relax/w-quan-short-nu-cotton-lung-chun-tui-sau-relax--img02--v01--cutout.png', '#C2C3A4,#DDDECA,#A1A27B', 0, 3),
('HA00000281', 'SP00000062', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--ref01--v01--original.png', NULL, '#1D1D22', 1, 1),
('HA00000282', 'SP00000062', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--ref02--v01--original.png', NULL, '#202E4B', 0, 2),
('HA00000283', 'SP00000062', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--ref03--v01--original.png', NULL, '#464343,#333130', 0, 3),
('HA00000284', 'SP00000062', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--img01--v01--original.png', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--img01--v01--cutout.png', '#1D1D22', 0, 4),
('HA00000285', 'SP00000062', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--img02--v01--original.png', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--img02--v01--cutout.png', '#202E4B', 0, 5),
('HA00000286', 'SP00000062', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--img03--v01--original.png', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--img03--v01--cutout.png', '#464343,#333130', 0, 6),
('HA00000287', 'SP00000062', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--img04--v01--original.png', 'catalog/products/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe/w-quan-ong-suong-tuytxi-cap-roi-quai-nhe--img04--v01--cutout.png', '#EAEAE8', 0, 7),
('HA00000288', 'SP00000063', 'catalog/products/w-quan-au-nu-vai-tuytxi-ong-suong-dai/w-quan-au-nu-vai-tuytxi-ong-suong-dai--ref01--v01--original.png', NULL, '#181822', 1, 1),
('HA00000289', 'SP00000063', 'catalog/products/w-quan-au-nu-vai-tuytxi-ong-suong-dai/w-quan-au-nu-vai-tuytxi-ong-suong-dai--ref02--v01--original.png', NULL, '#F1EAE5', 0, 2),
('HA00000290', 'SP00000063', 'catalog/products/w-quan-au-nu-vai-tuytxi-ong-suong-dai/w-quan-au-nu-vai-tuytxi-ong-suong-dai--img01--v01--original.png', 'catalog/products/w-quan-au-nu-vai-tuytxi-ong-suong-dai/w-quan-au-nu-vai-tuytxi-ong-suong-dai--img01--v01--cutout.png', '#181822', 0, 3),
('HA00000291', 'SP00000063', 'catalog/products/w-quan-au-nu-vai-tuytxi-ong-suong-dai/w-quan-au-nu-vai-tuytxi-ong-suong-dai--img02--v01--original.png', 'catalog/products/w-quan-au-nu-vai-tuytxi-ong-suong-dai/w-quan-au-nu-vai-tuytxi-ong-suong-dai--img02--v01--cutout.png', '#F1EAE5', 0, 4),
('HA00000292', 'SP00000064', 'catalog/products/w-quan-Dai-Nu-Lung-Thun-Ly-Gan-Giua-Form-Straight/w-quan-Dai-Nu-Lung-Thun-Ly-Gan-Giua-Form-Straight--ref01--v01--original.png', NULL, '#403F42,#49494E,#302F33,#D9D7D4', 1, 1),
('HA00000293', 'SP00000064', 'catalog/products/w-quan-Dai-Nu-Lung-Thun-Ly-Gan-Giua-Form-Straight/w-quan-Dai-Nu-Lung-Thun-Ly-Gan-Giua-Form-Straight--ref02--v01--original.png', NULL, '#403F42,#49494E,#302F33,#D9D7D4', 0, 2),
('HA00000294', 'SP00000064', 'catalog/products/w-quan-Dai-Nu-Lung-Thun-Ly-Gan-Giua-Form-Straight/w-quan-Dai-Nu-Lung-Thun-Ly-Gan-Giua-Form-Straight--img01--v01--original.png', 'catalog/products/w-quan-Dai-Nu-Lung-Thun-Ly-Gan-Giua-Form-Straight/w-quan-Dai-Nu-Lung-Thun-Ly-Gan-Giua-Form-Straight--img01--v01--cutout.png', '#403F42,#49494E,#302F33,#D9D7D4', 0, 3),
('HA00000295', 'SP00000065', 'catalog/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--ref01--v01--original.png', NULL, '#3B3F40,#2F3133', 1, 1),
('HA00000296', 'SP00000065', 'catalog/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--ref02--v01--original.png', NULL, '#2C2C2B', 0, 2),
('HA00000297', 'SP00000065', 'catalog/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--img01--v01--original.png', 'catalog/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--img01--v01--cutout.png', '#3B3F40,#2F3133', 0, 3),
('HA00000298', 'SP00000065', 'catalog/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--img02--v01--original.png', 'catalog/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--img02--v01--cutout.png', '#2C2C2B', 0, 4),
('HA00000299', 'SP00000065', 'catalog/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--img03--v01--original.png', 'catalog/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--img03--v01--cutout.png', '#F1F0EA', 0, 5),
('HA00000300', 'SP00000065', 'catalog/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--img04--v01--original.png', 'catalog/products/w-quan-Smart-Pants-Dang-Rong-Ong-Suong/w-quan-Smart-Pants-Dang-Rong-Ong-Suong--img04--v01--cutout.png', '#ACADAF,#969799', 0, 6),
('HA00000301', 'SP00000066', 'catalog/products/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel--ref01--v01--original.png', NULL, '#54433D,#281E1B', 1, 1),
('HA00000302', 'SP00000066', 'catalog/products/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel--img01--v01--original.png', 'catalog/products/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel--img01--v01--cutout.png', '#54433D,#281E1B', 0, 2),
('HA00000303', 'SP00000066', 'catalog/products/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel--img02--v01--original.png', 'catalog/products/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel/w-quan-Dai-Xep-Ly-Ong-Cong-Barrel--img02--v01--cutout.png', '#222223,#353435', 0, 3),
('HA00000304', 'SP00000067', 'catalog/products/m-ao-vest-nam-ke-o-Fitted/m-ao-vest-nam-ke-o-Fitted--ref01--v01--original.png', NULL, '#565354,#423F40,#6E6A6D,#2D2C2D', 1, 1),
('HA00000305', 'SP00000067', 'catalog/products/m-ao-vest-nam-ke-o-Fitted/m-ao-vest-nam-ke-o-Fitted--img01--v01--original.png', 'catalog/products/m-ao-vest-nam-ke-o-Fitted/m-ao-vest-nam-ke-o-Fitted--img01--v01--cutout.png', '#565354,#423F40,#6E6A6D,#2D2C2D', 0, 2),
('HA00000306', 'SP00000068', 'catalog/products/m-ao-Vest-Nam-Cao-Cap-Form-Fitted/m-ao-Vest-Nam-Cao-Cap-Form-Fitted--ref01--v01--original.png', NULL, '#D6CAC5,#E6DCD8', 1, 1),
('HA00000307', 'SP00000068', 'catalog/products/m-ao-Vest-Nam-Cao-Cap-Form-Fitted/m-ao-Vest-Nam-Cao-Cap-Form-Fitted--img01--v01--original.png', 'catalog/products/m-ao-Vest-Nam-Cao-Cap-Form-Fitted/m-ao-Vest-Nam-Cao-Cap-Form-Fitted--img01--v01--cutout.png', '#23212C', 0, 2),
('HA00000308', 'SP00000068', 'catalog/products/m-ao-Vest-Nam-Cao-Cap-Form-Fitted/m-ao-Vest-Nam-Cao-Cap-Form-Fitted--img02--v01--original.png', 'catalog/products/m-ao-Vest-Nam-Cao-Cap-Form-Fitted/m-ao-Vest-Nam-Cao-Cap-Form-Fitted--img02--v01--cutout.png', '#C3C0C1,#A7A4A6,#88828C', 0, 3),
('HA00000309', 'SP00000068', 'catalog/products/m-ao-Vest-Nam-Cao-Cap-Form-Fitted/m-ao-Vest-Nam-Cao-Cap-Form-Fitted--img03--v01--original.png', 'catalog/products/m-ao-Vest-Nam-Cao-Cap-Form-Fitted/m-ao-Vest-Nam-Cao-Cap-Form-Fitted--img03--v01--cutout.png', '#181818', 0, 4),
('HA00000310', 'SP00000068', 'catalog/products/m-ao-Vest-Nam-Cao-Cap-Form-Fitted/m-ao-Vest-Nam-Cao-Cap-Form-Fitted--img04--v01--original.png', 'catalog/products/m-ao-Vest-Nam-Cao-Cap-Form-Fitted/m-ao-Vest-Nam-Cao-Cap-Form-Fitted--img04--v01--cutout.png', '#D6CAC5,#E6DCD8', 0, 5),
('HA00000311', 'SP00000069', 'catalog/products/m-ao-Vest-Blazer-Denim-Nam-Dark-Navy-Form-Regular/m-ao-Vest-Blazer-Denim-Nam-Dark-Navy-Form-Regular--ref01--v01--original.png', NULL, '#21222D', 1, 1),
('HA00000312', 'SP00000069', 'catalog/products/m-ao-Vest-Blazer-Denim-Nam-Dark-Navy-Form-Regular/m-ao-Vest-Blazer-Denim-Nam-Dark-Navy-Form-Regular--ref02--v01--original.png', NULL, '#21222D', 0, 2),
('HA00000313', 'SP00000069', 'catalog/products/m-ao-Vest-Blazer-Denim-Nam-Dark-Navy-Form-Regular/m-ao-Vest-Blazer-Denim-Nam-Dark-Navy-Form-Regular--img01--v01--original.png', 'catalog/products/m-ao-Vest-Blazer-Denim-Nam-Dark-Navy-Form-Regular/m-ao-Vest-Blazer-Denim-Nam-Dark-Navy-Form-Regular--img01--v01--cutout.png', '#21222D', 0, 3),
('HA00000314', 'SP00000070', 'catalog/products/m-ao-blazer-nam-knitting-form-regular/m-ao-blazer-nam-knitting-form-regular--ref01--v01--original.png', NULL, '#EAD7C5,#E1CAB9', 1, 1),
('HA00000315', 'SP00000070', 'catalog/products/m-ao-blazer-nam-knitting-form-regular/m-ao-blazer-nam-knitting-form-regular--ref02--v01--original.png', NULL, '#EAD7C5,#E1CAB9', 0, 2),
('HA00000316', 'SP00000070', 'catalog/products/m-ao-blazer-nam-knitting-form-regular/m-ao-blazer-nam-knitting-form-regular--img01--v01--original.png', 'catalog/products/m-ao-blazer-nam-knitting-form-regular/m-ao-blazer-nam-knitting-form-regular--img01--v01--cutout.png', '#EAD7C5,#E1CAB9', 0, 3),
('HA00000317', 'SP00000071', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--ref01--v01--original.png', NULL, '#2C303F,#191F2A', 1, 1),
('HA00000318', 'SP00000071', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--ref02--v01--original.png', NULL, '#B9B9B9,#A9A9A9,#888789', 0, 2),
('HA00000319', 'SP00000071', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--ref03--v01--original.png', NULL, '#DDD3CD,#D1C7BF', 0, 3),
('HA00000320', 'SP00000071', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--img01--v01--original.png', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--img01--v01--cutout.png', '#2C303F,#191F2A', 0, 4),
('HA00000321', 'SP00000071', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--img02--v01--original.png', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--img02--v01--cutout.png', '#B9B9B9,#A9A9A9,#888789', 0, 5),
('HA00000322', 'SP00000071', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--img03--v01--original.png', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--img03--v01--cutout.png', '#DDD3CD,#D1C7BF', 0, 6),
('HA00000323', 'SP00000071', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--img04--v01--original.png', 'catalog/products/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted/m-ao-Blazer-Nam-Det-Jacquard-Dot-Chi-Form-Fitted--img04--v01--cutout.png', '#131313', 0, 7),
('HA00000324', 'SP00000072', 'catalog/products/m-ao-len-co-be-tay-dai/m-ao-len-co-be-tay-dai--ref01--v01--original.png', NULL, '#72757F,#595D66', 1, 1),
('HA00000325', 'SP00000072', 'catalog/products/m-ao-len-co-be-tay-dai/m-ao-len-co-be-tay-dai--ref02--v01--original.png', NULL, '#CDC8BC', 0, 2),
('HA00000326', 'SP00000072', 'catalog/products/m-ao-len-co-be-tay-dai/m-ao-len-co-be-tay-dai--img01--v01--original.png', 'catalog/products/m-ao-len-co-be-tay-dai/m-ao-len-co-be-tay-dai--img01--v01--cutout.png', '#72757F,#595D66', 0, 3),
('HA00000327', 'SP00000072', 'catalog/products/m-ao-len-co-be-tay-dai/m-ao-len-co-be-tay-dai--img02--v01--original.png', 'catalog/products/m-ao-len-co-be-tay-dai/m-ao-len-co-be-tay-dai--img02--v01--cutout.png', '#CDC8BC', 0, 4),
('HA00000328', 'SP00000073', 'catalog/products/m-ao-Polo-len-basic-theu-logo-nguc/m-ao-Polo-len-basic-theu-logo-nguc--ref01--v01--original.png', NULL, '#181C29', 1, 1),
('HA00000329', 'SP00000073', 'catalog/products/m-ao-Polo-len-basic-theu-logo-nguc/m-ao-Polo-len-basic-theu-logo-nguc--img01--v01--original.png', 'catalog/products/m-ao-Polo-len-basic-theu-logo-nguc/m-ao-Polo-len-basic-theu-logo-nguc--img01--v01--cutout.png', '#181C29', 0, 2),
('HA00000330', 'SP00000073', 'catalog/products/m-ao-Polo-len-basic-theu-logo-nguc/m-ao-Polo-len-basic-theu-logo-nguc--img02--v01--original.png', 'catalog/products/m-ao-Polo-len-basic-theu-logo-nguc/m-ao-Polo-len-basic-theu-logo-nguc--img02--v01--cutout.png', '#DDCBBB,#EEDFCE', 0, 3),
('HA00000331', 'SP00000074', 'catalog/products/m-ao-det-kim-tay-ngan-nam-co-tron/m-ao-det-kim-tay-ngan-nam-co-tron--ref01--v01--original.png', NULL, '#DDCAB6,#ECE0D1,#7C161D', 1, 1),
('HA00000332', 'SP00000074', 'catalog/products/m-ao-det-kim-tay-ngan-nam-co-tron/m-ao-det-kim-tay-ngan-nam-co-tron--img01--v01--original.png', 'catalog/products/m-ao-det-kim-tay-ngan-nam-co-tron/m-ao-det-kim-tay-ngan-nam-co-tron--img01--v01--cutout.png', '#DDCAB6,#ECE0D1,#7C161D', 0, 2),
('HA00000333', 'SP00000075', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--ref01--v01--original.png', NULL, '#625251', 1, 1),
('HA00000334', 'SP00000075', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--ref02--v01--original.png', NULL, '#4D564D,#5E675E', 0, 2),
('HA00000335', 'SP00000075', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--ref03--v01--original.png', NULL, '#58595F', 0, 3),
('HA00000336', 'SP00000075', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img01--v01--original.png', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img01--v01--cutout.png', '#625251', 0, 4),
('HA00000337', 'SP00000075', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img02--v01--original.png', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img02--v01--cutout.png', '#4D564D,#5E675E', 0, 5),
('HA00000338', 'SP00000075', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img03--v01--original.png', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img03--v01--cutout.png', '#58595F', 0, 6),
('HA00000339', 'SP00000075', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img04--v01--original.png', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img04--v01--cutout.png', '#B1313E', 0, 7),
('HA00000340', 'SP00000075', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img05--v01--original.png', 'catalog/products/m-ao-Len-Merino-Co-Tron/m-ao-Len-Merino-Co-Tron--img05--v01--cutout.png', '#4A5B74', 0, 8),
('HA00000341', 'SP00000076', 'catalog/products/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic--ref01--v01--original.png', NULL, '#353C49,#484F5B,#222836', 1, 1),
('HA00000342', 'SP00000076', 'catalog/products/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic--ref02--v01--original.png', NULL, '#47463A,#333329', 0, 2),
('HA00000343', 'SP00000076', 'catalog/products/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic--img01--v01--original.png', 'catalog/products/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic--img01--v01--cutout.png', '#353C49,#484F5B,#222836', 0, 3),
('HA00000344', 'SP00000076', 'catalog/products/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic--img02--v01--original.png', 'catalog/products/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic--img02--v01--cutout.png', '#47463A,#333329', 0, 4),
('HA00000345', 'SP00000076', 'catalog/products/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic--img03--v01--original.png', 'catalog/products/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic/m-ao-Cardigan-Co-So-Mi-Vai-Merino-Pha-Acrylic--img03--v01--cutout.png', '#3B3C3E,#4D4F50,#28292B', 0, 5),
('HA00000346', 'SP00000077', 'catalog/products/m-ao-ni-tron-basic/m-ao-ni-tron-basic--ref01--v01--original.png', NULL, '#EFEAE4,#E2DBD5,#D7D1C9', 1, 1),
('HA00000347', 'SP00000077', 'catalog/products/m-ao-ni-tron-basic/m-ao-ni-tron-basic--img01--v01--original.png', 'catalog/products/m-ao-ni-tron-basic/m-ao-ni-tron-basic--img01--v01--cutout.png', '#EFEAE4,#E2DBD5,#D7D1C9', 0, 2),
('HA00000348', 'SP00000077', 'catalog/products/m-ao-ni-tron-basic/m-ao-ni-tron-basic--img02--v01--original.png', 'catalog/products/m-ao-ni-tron-basic/m-ao-ni-tron-basic--img02--v01--cutout.png', '#363B42,#23292D,#4A4F55,#686E74', 0, 3),
('HA00000349', 'SP00000077', 'catalog/products/m-ao-ni-tron-basic/m-ao-ni-tron-basic--img03--v01--original.png', 'catalog/products/m-ao-ni-tron-basic/m-ao-ni-tron-basic--img03--v01--cutout.png', '#181C2C', 0, 4),
('HA00000350', 'SP00000077', 'catalog/products/m-ao-ni-tron-basic/m-ao-ni-tron-basic--img04--v01--original.png', 'catalog/products/m-ao-ni-tron-basic/m-ao-ni-tron-basic--img04--v01--cutout.png', '#151515', 0, 5),
('HA00000351', 'SP00000078', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--ref01--v01--original.png', NULL, '#0E111E,#282B39', 1, 1),
('HA00000352', 'SP00000078', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img01--v01--original.png', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img01--v01--cutout.png', '#0E111E,#282B39', 0, 2),
('HA00000353', 'SP00000078', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img02--v01--original.png', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img02--v01--cutout.png', '#5D504A,#81736E,#2B1F1A,#A99D97,#DCD1CC', 0, 3),
('HA00000354', 'SP00000078', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img03--v01--original.png', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img03--v01--cutout.png', '#8C8B88,#63625F,#B7B6B3,#EBEAE8,#2B2A28', 0, 4),
('HA00000355', 'SP00000078', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img04--v01--original.png', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img04--v01--cutout.png', '#2C2E34,#0A0B0F,#515358,#7E8085', 0, 5),
('HA00000356', 'SP00000078', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img05--v01--original.png', 'catalog/products/m-ao-ni-can-phoi-tay/m-ao-ni-can-phoi-tay--img05--v01--cutout.png', '#F2EDE9,#CAC3BF', 0, 6),
('HA00000357', 'SP00000079', 'catalog/products/m-ao-ni-hoa-tiet-theu-logo-ngua/m-ao-ni-hoa-tiet-theu-logo-ngua--ref01--v01--original.png', NULL, '#E8E0D2,#EFE8DC', 1, 1),
('HA00000358', 'SP00000079', 'catalog/products/m-ao-ni-hoa-tiet-theu-logo-ngua/m-ao-ni-hoa-tiet-theu-logo-ngua--img01--v01--original.png', 'catalog/products/m-ao-ni-hoa-tiet-theu-logo-ngua/m-ao-ni-hoa-tiet-theu-logo-ngua--img01--v01--cutout.png', '#E8E0D2,#EFE8DC', 0, 2),
('HA00000359', 'SP00000080', 'catalog/products/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted--ref01--v01--original.png', NULL, '#EFE3D7,#E6D8CA,#D4C3B3,#B7A390', 1, 1),
('HA00000360', 'SP00000080', 'catalog/products/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted--ref02--v01--original.png', NULL, '#27272B', 0, 2),
('HA00000361', 'SP00000080', 'catalog/products/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted--ref03--v01--original.png', NULL, '#EFE3D7,#E6D8CA,#D4C3B3,#B7A390', 0, 3),
('HA00000362', 'SP00000080', 'catalog/products/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted--ref04--v01--original.png', NULL, '#27272B', 0, 4),
('HA00000363', 'SP00000080', 'catalog/products/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted--img01--v01--original.png', 'catalog/products/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted--img01--v01--cutout.png', '#EFE3D7,#E6D8CA,#D4C3B3,#B7A390', 0, 5),
('HA00000364', 'SP00000080', 'catalog/products/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted--img02--v01--original.png', 'catalog/products/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted/m-ao-Sweatshirt-Nam-Tay-Dai-Vai-Ni-Form-Fitted--img02--v01--cutout.png', '#27272B', 0, 6),
('HA00000365', 'SP00000081', 'catalog/products/m-ao-Hoodie-Nam-Vai-Ni-Chan-Cua-Fom-Boxy/m-ao-Hoodie-Nam-Vai-Ni-Chan-Cua-Fom-Boxy--ref01--v01--original.png', NULL, '#D0C2B0,#E3D8C9,#EDE5D6', 1, 1),
('HA00000366', 'SP00000081', 'catalog/products/m-ao-Hoodie-Nam-Vai-Ni-Chan-Cua-Fom-Boxy/m-ao-Hoodie-Nam-Vai-Ni-Chan-Cua-Fom-Boxy--img01--v01--original.png', 'catalog/products/m-ao-Hoodie-Nam-Vai-Ni-Chan-Cua-Fom-Boxy/m-ao-Hoodie-Nam-Vai-Ni-Chan-Cua-Fom-Boxy--img01--v01--cutout.png', '#D0C2B0,#E3D8C9,#EDE5D6', 0, 2),
('HA00000367', 'SP00000082', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--ref01--v01--original.png', NULL, '#1B1D1F', 1, 1),
('HA00000368', 'SP00000082', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--ref02--v01--original.png', NULL, '#28344E,#141C2E', 0, 2),
('HA00000369', 'SP00000082', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--ref03--v01--original.png', NULL, '#E8E7ED,#CDCCD3,#232935', 0, 3),
('HA00000370', 'SP00000082', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img01--v01--original.png', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img01--v01--cutout.png', '#1B1D1F', 0, 4),
('HA00000371', 'SP00000082', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img02--v01--original.png', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img02--v01--cutout.png', '#28344E,#141C2E', 0, 5),
('HA00000372', 'SP00000082', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img03--v01--original.png', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img03--v01--cutout.png', '#E8E7ED,#CDCCD3,#232935', 0, 6),
('HA00000373', 'SP00000082', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img04--v01--original.png', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img04--v01--cutout.png', '#736E76,#524C53', 0, 7),
('HA00000374', 'SP00000082', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img05--v01--original.png', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img05--v01--cutout.png', '#BFBEC2,#A5A5A9,#8A898E', 0, 8),
('HA00000375', 'SP00000082', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img06--v01--original.png', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img06--v01--cutout.png', '#32231E', 0, 9),
('HA00000376', 'SP00000082', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img07--v01--original.png', 'catalog/products/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian/m-ao-polo-nam-tron-bo-ke-Silk-Touch-co-gian--img07--v01--cutout.png', '#642434,#42121D', 0, 10),
('HA00000377', 'SP00000083', 'catalog/products/m-ao-polo-ke-bo-tay/m-ao-polo-ke-bo-tay--ref01--v01--original.png', NULL, '#E9E9E9,#CDCDCD', 1, 1),
('HA00000378', 'SP00000083', 'catalog/products/m-ao-polo-ke-bo-tay/m-ao-polo-ke-bo-tay--img01--v01--original.png', 'catalog/products/m-ao-polo-ke-bo-tay/m-ao-polo-ke-bo-tay--img01--v01--cutout.png', '#E9E9E9,#CDCDCD', 0, 2),
('HA00000379', 'SP00000083', 'catalog/products/m-ao-polo-ke-bo-tay/m-ao-polo-ke-bo-tay--img02--v01--original.png', 'catalog/products/m-ao-polo-ke-bo-tay/m-ao-polo-ke-bo-tay--img02--v01--cutout.png', '#959899,#B9BEBF,#666767', 0, 3),
('HA00000380', 'SP00000083', 'catalog/products/m-ao-polo-ke-bo-tay/m-ao-polo-ke-bo-tay--img03--v01--original.png', 'catalog/products/m-ao-polo-ke-bo-tay/m-ao-polo-ke-bo-tay--img03--v01--cutout.png', '#262D3F,#131821', 0, 4),
('HA00000381', 'SP00000084', 'catalog/products/m-ao-polo-monogram-in-tran-hoa-tiet/m-ao-polo-monogram-in-tran-hoa-tiet--ref01--v01--original.png', NULL, '#1E212C,#333A47,#DEDEDE', 1, 1),
('HA00000382', 'SP00000084', 'catalog/products/m-ao-polo-monogram-in-tran-hoa-tiet/m-ao-polo-monogram-in-tran-hoa-tiet--img01--v01--original.png', 'catalog/products/m-ao-polo-monogram-in-tran-hoa-tiet/m-ao-polo-monogram-in-tran-hoa-tiet--img01--v01--cutout.png', '#1E212C,#333A47,#DEDEDE', 0, 2),
('HA00000383', 'SP00000084', 'catalog/products/m-ao-polo-monogram-in-tran-hoa-tiet/m-ao-polo-monogram-in-tran-hoa-tiet--img02--v01--original.png', 'catalog/products/m-ao-polo-monogram-in-tran-hoa-tiet/m-ao-polo-monogram-in-tran-hoa-tiet--img02--v01--cutout.png', '#E8E8E8,#D9D9D8,#C7C5C3,#1A1B23', 0, 3),
('HA00000384', 'SP00000085', 'catalog/products/m-ao-polo-tron-bo-ke-theu-logo-nguc/m-ao-polo-tron-bo-ke-theu-logo-nguc--ref01--v01--original.png', NULL, '#E9E9E9,#C7C6C6', 1, 1),
('HA00000385', 'SP00000085', 'catalog/products/m-ao-polo-tron-bo-ke-theu-logo-nguc/m-ao-polo-tron-bo-ke-theu-logo-nguc--img01--v01--original.png', 'catalog/products/m-ao-polo-tron-bo-ke-theu-logo-nguc/m-ao-polo-tron-bo-ke-theu-logo-nguc--img01--v01--cutout.png', '#E9E9E9,#C7C6C6', 0, 2),
('HA00000386', 'SP00000085', 'catalog/products/m-ao-polo-tron-bo-ke-theu-logo-nguc/m-ao-polo-tron-bo-ke-theu-logo-nguc--img02--v01--original.png', 'catalog/products/m-ao-polo-tron-bo-ke-theu-logo-nguc/m-ao-polo-tron-bo-ke-theu-logo-nguc--img02--v01--cutout.png', '#F3EBE3,#DFD4CA,#C4B7AC,#2A2B37', 0, 3),
('HA00000387', 'SP00000085', 'catalog/products/m-ao-polo-tron-bo-ke-theu-logo-nguc/m-ao-polo-tron-bo-ke-theu-logo-nguc--img03--v01--original.png', 'catalog/products/m-ao-polo-tron-bo-ke-theu-logo-nguc/m-ao-polo-tron-bo-ke-theu-logo-nguc--img03--v01--cutout.png', '#1A1E2A', 0, 4),
('HA00000388', 'SP00000086', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--ref01--v01--original.png', NULL, '#789EB3,#5A7B8F,#456275,#293F4D', 1, 1),
('HA00000389', 'SP00000086', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--ref02--v01--original.png', NULL, '#D8B8BE,#AC898F', 0, 2),
('HA00000390', 'SP00000086', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img01--v01--original.png', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img01--v01--cutout.png', '#789EB3,#5A7B8F,#456275,#293F4D', 0, 3),
('HA00000391', 'SP00000086', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img02--v01--original.png', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img02--v01--cutout.png', '#D8B8BE,#AC898F', 0, 4),
('HA00000392', 'SP00000086', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img03--v01--original.png', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img03--v01--cutout.png', '#D8B981,#F5DAA6,#B4925D', 0, 5),
('HA00000393', 'SP00000086', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img04--v01--original.png', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img04--v01--cutout.png', '#161A27', 0, 6),
('HA00000394', 'SP00000086', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img05--v01--original.png', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img05--v01--cutout.png', '#869797,#ABBDBE,#C7D8D9', 0, 7),
('HA00000395', 'SP00000086', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img06--v01--original.png', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img06--v01--cutout.png', '#E8E8E8,#CFCECD', 0, 8),
('HA00000396', 'SP00000086', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img07--v01--original.png', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img07--v01--cutout.png', '#D0C1B4,#EEE3D8,#AC9A8C', 0, 9),
('HA00000397', 'SP00000086', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img08--v01--original.png', 'catalog/products/m-ao-Polo-tron-vai-luc-giac-logo-nguc/m-ao-Polo-tron-vai-luc-giac-logo-nguc--img08--v01--cutout.png', '#1B1A1B', 0, 10),
('HA00000398', 'SP00000087', 'catalog/products/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong--ref01--v01--original.png', NULL, '#DCDCD9,#E5E4E2,#CECECC', 1, 1),
('HA00000399', 'SP00000087', 'catalog/products/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong--ref02--v01--original.png', NULL, '#C2C2C0', 0, 2),
('HA00000400', 'SP00000087', 'catalog/products/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong--ref03--v01--original.png', NULL, '#393D47,#484D58', 0, 3),
('HA00000401', 'SP00000087', 'catalog/products/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong--img01--v01--original.png', 'catalog/products/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong--img01--v01--cutout.png', '#DCDCD9,#E5E4E2,#CECECC', 0, 4),
('HA00000402', 'SP00000087', 'catalog/products/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong--img02--v01--original.png', 'catalog/products/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong--img02--v01--cutout.png', '#C2C2C0', 0, 5),
('HA00000403', 'SP00000087', 'catalog/products/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong--img03--v01--original.png', 'catalog/products/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong/m-ao-so-mi-ngan-tay-vai-thun-khong-duong-may-dang-suong--img03--v01--cutout.png', '#393D47,#484D58', 0, 6),
('HA00000404', 'SP00000088', 'catalog/products/m-So-mi-dai-tay-tron/m-So-mi-dai-tay-tron--ref01--v01--original.png', NULL, '#15161F,#2C2D3F', 1, 1),
('HA00000405', 'SP00000088', 'catalog/products/m-So-mi-dai-tay-tron/m-So-mi-dai-tay-tron--img01--v01--original.png', 'catalog/products/m-So-mi-dai-tay-tron/m-So-mi-dai-tay-tron--img01--v01--cutout.png', '#15161F,#2C2D3F', 0, 2),
('HA00000406', 'SP00000088', 'catalog/products/m-So-mi-dai-tay-tron/m-So-mi-dai-tay-tron--img02--v01--original.png', 'catalog/products/m-So-mi-dai-tay-tron/m-So-mi-dai-tay-tron--img02--v01--cutout.png', '#C7CCDD,#DEE2F1,#B1B4C6', 0, 3),
('HA00000407', 'SP00000088', 'catalog/products/m-So-mi-dai-tay-tron/m-So-mi-dai-tay-tron--img03--v01--original.png', 'catalog/products/m-So-mi-dai-tay-tron/m-So-mi-dai-tay-tron--img03--v01--cutout.png', '#C3D5F1,#A5BADD,#849BC0,#5B739B', 0, 4),
('HA00000408', 'SP00000088', 'catalog/products/m-So-mi-dai-tay-tron/m-So-mi-dai-tay-tron--img04--v01--original.png', 'catalog/products/m-So-mi-dai-tay-tron/m-So-mi-dai-tay-tron--img04--v01--cutout.png', '#EAE9EB,#D6D6D9,#BEBCC2', 0, 5),
('HA00000409', 'SP00000089', 'catalog/products/m-So-mi-dai-tay-tron-det-kim/m-So-mi-dai-tay-tron-det-kim--ref01--v01--original.png', NULL, '#C1B8AE,#96897E', 1, 1),
('HA00000410', 'SP00000089', 'catalog/products/m-So-mi-dai-tay-tron-det-kim/m-So-mi-dai-tay-tron-det-kim--img01--v01--original.png', 'catalog/products/m-So-mi-dai-tay-tron-det-kim/m-So-mi-dai-tay-tron-det-kim--img01--v01--cutout.png', '#C1B8AE,#96897E', 0, 2),
('HA00000411', 'SP00000089', 'catalog/products/m-So-mi-dai-tay-tron-det-kim/m-So-mi-dai-tay-tron-det-kim--img02--v01--original.png', 'catalog/products/m-So-mi-dai-tay-tron-det-kim/m-So-mi-dai-tay-tron-det-kim--img02--v01--cutout.png', '#EAE8EB,#D7D7DA,#C1BFC5', 0, 3),
('HA00000412', 'SP00000089', 'catalog/products/m-So-mi-dai-tay-tron-det-kim/m-So-mi-dai-tay-tron-det-kim--img03--v01--original.png', 'catalog/products/m-So-mi-dai-tay-tron-det-kim/m-So-mi-dai-tay-tron-det-kim--img03--v01--cutout.png', '#8992A2,#A2ACBC,#626976', 0, 4),
('HA00000413', 'SP00000090', 'catalog/products/m-ao-so-mi-knitted-fabric-co-gian-co-duc/m-ao-so-mi-knitted-fabric-co-gian-co-duc--ref01--v01--original.png', NULL, '#ACC6DE', 1, 1),
('HA00000414', 'SP00000090', 'catalog/products/m-ao-so-mi-knitted-fabric-co-gian-co-duc/m-ao-so-mi-knitted-fabric-co-gian-co-duc--ref02--v01--original.png', NULL, '#1A1D2B', 0, 2),
('HA00000415', 'SP00000090', 'catalog/products/m-ao-so-mi-knitted-fabric-co-gian-co-duc/m-ao-so-mi-knitted-fabric-co-gian-co-duc--img01--v01--original.png', 'catalog/products/m-ao-so-mi-knitted-fabric-co-gian-co-duc/m-ao-so-mi-knitted-fabric-co-gian-co-duc--img01--v01--cutout.png', '#ACC6DE', 0, 3),
('HA00000416', 'SP00000090', 'catalog/products/m-ao-so-mi-knitted-fabric-co-gian-co-duc/m-ao-so-mi-knitted-fabric-co-gian-co-duc--img02--v01--original.png', 'catalog/products/m-ao-so-mi-knitted-fabric-co-gian-co-duc/m-ao-so-mi-knitted-fabric-co-gian-co-duc--img02--v01--cutout.png', '#1A1D2B', 0, 4),
('HA00000417', 'SP00000091', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--ref01--v01--original.png', NULL, '#A9C3D3,#C4DDEB', 1, 1),
('HA00000418', 'SP00000091', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--ref02--v01--original.png', NULL, '#F0E3E9,#E3D6D9,#D1BCBD', 0, 2),
('HA00000419', 'SP00000091', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--ref03--v01--original.png', NULL, '#EDE4E5,#D6C9C7', 0, 3),
('HA00000420', 'SP00000091', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img01--v01--original.png', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img01--v01--cutout.png', '#A9C3D3,#C4DDEB', 0, 4),
('HA00000421', 'SP00000091', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img02--v01--original.png', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img02--v01--cutout.png', '#F0E3E9,#E3D6D9,#D1BCBD', 0, 5),
('HA00000422', 'SP00000091', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img03--v01--original.png', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img03--v01--cutout.png', '#EDE4E5,#D6C9C7', 0, 6),
('HA00000423', 'SP00000091', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img04--v01--original.png', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img04--v01--cutout.png', '#253049,#0C1124', 0, 7),
('HA00000424', 'SP00000091', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img05--v01--original.png', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img05--v01--cutout.png', '#A7BBB3,#C0CFC8,#D3DEDA', 0, 8),
('HA00000425', 'SP00000091', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img06--v01--original.png', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img06--v01--cutout.png', '#EBEBEB,#DCDCDC,#D1D1D1', 0, 9),
('HA00000426', 'SP00000091', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img07--v01--original.png', 'catalog/products/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted/m-ao-So-Mi-Nam-Smart-shirt-Tay-Dai-Co-Gai-Nut-Fitted--img07--v01--cutout.png', '#C7C6CB,#E1E1E2', 0, 10),
('HA00000427', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--ref01--v01--original.png', NULL, '#998778', 1, 1),
('HA00000428', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--ref02--v01--original.png', NULL, '#49403B,#39312D', 0, 2),
('HA00000429', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img01--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img01--v01--cutout.png', '#998778', 0, 3),
('HA00000430', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img02--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img02--v01--cutout.png', '#49403B,#39312D', 0, 4),
('HA00000431', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img03--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img03--v01--cutout.png', '#121213', 0, 5),
('HA00000432', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img04--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img04--v01--cutout.png', '#4C4B39,#343224', 0, 6),
('HA00000433', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img05--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img05--v01--cutout.png', '#C6CCCD,#E0E4E7', 0, 7),
('HA00000434', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img06--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img06--v01--cutout.png', '#EAE9EA,#D9D9D9,#C8C7C8', 0, 8),
('HA00000435', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img07--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img07--v01--cutout.png', '#D0C4BB', 0, 9),
('HA00000436', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img08--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img08--v01--cutout.png', '#6A3633,#401A1A', 0, 10),
('HA00000437', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img09--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img09--v01--cutout.png', '#171B2A,#262B3F', 0, 11),
('HA00000438', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img10--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img10--v01--cutout.png', '#373536,#2B2929', 0, 12),
('HA00000439', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img11--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img11--v01--cutout.png', '#465164,#384254,#56647D', 0, 13),
('HA00000440', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img12--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img12--v01--cutout.png', '#37404C,#475160', 0, 14),
('HA00000441', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img13--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img13--v01--cutout.png', '#383637,#2B292A', 0, 15),
('HA00000442', 'SP00000092', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img14--v01--original.png', 'catalog/products/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex/m-ao-thun-nam-Baby-Cotton-Fresh-Spandex--img14--v01--cutout.png', '#49556D,#353E51', 0, 16),
('HA00000443', 'SP00000093', 'catalog/products/m-ao-thun-det-lien-dang-suong/m-ao-thun-det-lien-dang-suong--ref01--v01--original.png', NULL, '#1A1A26', 1, 1),
('HA00000444', 'SP00000093', 'catalog/products/m-ao-thun-det-lien-dang-suong/m-ao-thun-det-lien-dang-suong--ref02--v01--original.png', NULL, '#625857,#786B6B', 0, 2),
('HA00000445', 'SP00000093', 'catalog/products/m-ao-thun-det-lien-dang-suong/m-ao-thun-det-lien-dang-suong--img01--v01--original.png', 'catalog/products/m-ao-thun-det-lien-dang-suong/m-ao-thun-det-lien-dang-suong--img01--v01--cutout.png', '#1A1A26', 0, 3),
('HA00000446', 'SP00000093', 'catalog/products/m-ao-thun-det-lien-dang-suong/m-ao-thun-det-lien-dang-suong--img02--v01--original.png', 'catalog/products/m-ao-thun-det-lien-dang-suong/m-ao-thun-det-lien-dang-suong--img02--v01--cutout.png', '#625857,#786B6B', 0, 4),
('HA00000447', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--ref01--v01--original.png', NULL, '#868968,#787A5A', 1, 1),
('HA00000448', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--ref02--v01--original.png', NULL, '#293447', 0, 2),
('HA00000449', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--ref03--v01--original.png', NULL, '#7C7A85', 0, 3),
('HA00000450', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img01--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img01--v01--cutout.png', '#868968,#787A5A', 0, 4),
('HA00000451', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img02--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img02--v01--cutout.png', '#293447', 0, 5),
('HA00000452', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img03--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img03--v01--cutout.png', '#7C7A85', 0, 6),
('HA00000453', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img04--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img04--v01--cutout.png', '#E7B2B4', 0, 7),
('HA00000454', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img05--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img05--v01--cutout.png', '#F3F2F4', 0, 8),
('HA00000455', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img06--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img06--v01--cutout.png', '#4D4E52', 0, 9),
('HA00000456', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img07--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img07--v01--cutout.png', '#74292A', 0, 10),
('HA00000457', 'SP00000094', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img08--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Khong-Tay/m-AIRism-Cotton-Ao-Thun-Khong-Tay--img08--v01--cutout.png', '#AAB0A2,#B6BBAF,#EAECEA', 0, 11),
('HA00000458', 'SP00000095', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--ref01--v01--original.png', NULL, '#F2F0EC', 1, 1),
('HA00000459', 'SP00000095', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--ref02--v01--original.png', NULL, '#292929,#353534', 0, 2),
('HA00000460', 'SP00000095', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--ref03--v01--original.png', NULL, '#405B8A', 0, 3),
('HA00000461', 'SP00000095', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img01--v01--original.png', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img01--v01--cutout.png', '#F2F0EC', 0, 4),
('HA00000462', 'SP00000095', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img02--v01--original.png', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img02--v01--cutout.png', '#292929,#353534', 0, 5),
('HA00000463', 'SP00000095', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img03--v01--original.png', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img03--v01--cutout.png', '#405B8A', 0, 6),
('HA00000464', 'SP00000095', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img04--v01--original.png', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img04--v01--cutout.png', '#CAB9A4', 0, 7),
('HA00000465', 'SP00000095', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img05--v01--original.png', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img05--v01--cutout.png', '#515256,#5F6063,#3D3D42', 0, 8),
('HA00000466', 'SP00000095', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img06--v01--original.png', 'catalog/products/m-ao-Thun-Vai-Waffle-Co-Henley/m-ao-Thun-Vai-Waffle-Co-Henley--img06--v01--cutout.png', '#747462', 0, 9),
('HA00000467', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--ref01--v01--original.png', NULL, '#E7C3BD', 1, 1),
('HA00000468', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--ref02--v01--original.png', NULL, '#DCDAD2,#E4E4DB,#CCCBBF', 0, 2),
('HA00000469', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--ref03--v01--original.png', NULL, '#75768A', 0, 3),
('HA00000470', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img01--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img01--v01--cutout.png', '#E7C3BD', 0, 4),
('HA00000471', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img02--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img02--v01--cutout.png', '#DCDAD2,#E4E4DB,#CCCBBF', 0, 5),
('HA00000472', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img03--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img03--v01--cutout.png', '#75768A', 0, 6),
('HA00000473', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img04--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img04--v01--cutout.png', '#7B2E37', 0, 7),
('HA00000474', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img05--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img05--v01--cutout.png', '#52463C', 0, 8),
('HA00000475', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img06--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img06--v01--cutout.png', '#333B4A', 0, 9),
('HA00000476', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img07--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img07--v01--cutout.png', '#6D6F82', 0, 10),
('HA00000477', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img08--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img08--v01--cutout.png', '#DCD7CB,#CFCBBD', 0, 11),
('HA00000478', 'SP00000096', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img09--v01--original.png', 'catalog/products/m-AIRism-Cotton-Ao-Thun-Dai-Tay/m-AIRism-Cotton-Ao-Thun-Dai-Tay--img09--v01--cutout.png', '#373839,#222224', 0, 12),
('HA00000479', 'SP00000097', 'catalog/products/m-quan-jeans-denim-nam-Loose/m-quan-jeans-denim-nam-Loose--ref01--v01--original.png', NULL, '#A7B1B8,#808D98', 1, 1),
('HA00000480', 'SP00000097', 'catalog/products/m-quan-jeans-denim-nam-Loose/m-quan-jeans-denim-nam-Loose--ref02--v01--original.png', NULL, '#A7B1B8,#808D98', 0, 2),
('HA00000481', 'SP00000097', 'catalog/products/m-quan-jeans-denim-nam-Loose/m-quan-jeans-denim-nam-Loose--img01--v01--original.png', 'catalog/products/m-quan-jeans-denim-nam-Loose/m-quan-jeans-denim-nam-Loose--img01--v01--cutout.png', '#A7B1B8,#808D98', 0, 3),
('HA00000482', 'SP00000098', 'catalog/products/m-quan-jeans-denim-nam-Straight/m-quan-jeans-denim-nam-Straight--ref01--v01--original.png', NULL, '#A4B6C1,#6B8497,#3F576C', 1, 1),
('HA00000483', 'SP00000098', 'catalog/products/m-quan-jeans-denim-nam-Straight/m-quan-jeans-denim-nam-Straight--img01--v01--original.png', 'catalog/products/m-quan-jeans-denim-nam-Straight/m-quan-jeans-denim-nam-Straight--img01--v01--cutout.png', '#A4B6C1,#6B8497,#3F576C', 0, 2),
('HA00000484', 'SP00000098', 'catalog/products/m-quan-jeans-denim-nam-Straight/m-quan-jeans-denim-nam-Straight--img02--v01--original.png', 'catalog/products/m-quan-jeans-denim-nam-Straight/m-quan-jeans-denim-nam-Straight--img02--v01--cutout.png', '#AAB8BF,#CBD6DB,#83939C', 0, 3),
('HA00000485', 'SP00000099', 'catalog/products/m-quan-jeans-denim-nam-Barrel/m-quan-jeans-denim-nam-Barrel--ref01--v01--original.png', NULL, '#EBE8DE', 1, 1),
('HA00000486', 'SP00000099', 'catalog/products/m-quan-jeans-denim-nam-Barrel/m-quan-jeans-denim-nam-Barrel--ref02--v01--original.png', NULL, '#56422C', 0, 2),
('HA00000487', 'SP00000099', 'catalog/products/m-quan-jeans-denim-nam-Barrel/m-quan-jeans-denim-nam-Barrel--img01--v01--original.png', 'catalog/products/m-quan-jeans-denim-nam-Barrel/m-quan-jeans-denim-nam-Barrel--img01--v01--cutout.png', '#EBE8DE', 0, 3),
('HA00000488', 'SP00000099', 'catalog/products/m-quan-jeans-denim-nam-Barrel/m-quan-jeans-denim-nam-Barrel--img02--v01--original.png', 'catalog/products/m-quan-jeans-denim-nam-Barrel/m-quan-jeans-denim-nam-Barrel--img02--v01--cutout.png', '#56422C', 0, 4),
('HA00000489', 'SP00000100', 'catalog/products/m-quan-jeans-denim-nam-Wide-leg/m-quan-jeans-denim-nam-Wide-leg--ref01--v01--original.png', NULL, '#444549,#37393A', 1, 1),
('HA00000490', 'SP00000100', 'catalog/products/m-quan-jeans-denim-nam-Wide-leg/m-quan-jeans-denim-nam-Wide-leg--ref02--v01--original.png', NULL, '#444549,#37393A', 0, 2),
('HA00000491', 'SP00000100', 'catalog/products/m-quan-jeans-denim-nam-Wide-leg/m-quan-jeans-denim-nam-Wide-leg--img01--v01--original.png', 'catalog/products/m-quan-jeans-denim-nam-Wide-leg/m-quan-jeans-denim-nam-Wide-leg--img01--v01--cutout.png', '#444549,#37393A', 0, 3),
('HA00000492', 'SP00000101', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--ref01--v01--original.png', NULL, '#EDEDE7', 1, 1),
('HA00000493', 'SP00000101', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--ref02--v01--original.png', NULL, '#809EBC,#587CA3,#426691,#2B4A70', 0, 2),
('HA00000494', 'SP00000101', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--ref03--v01--original.png', NULL, '#A0BBD5,#7D9FC3,#6084AC', 0, 3),
('HA00000495', 'SP00000101', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--img01--v01--original.png', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--img01--v01--cutout.png', '#EDEDE7', 0, 4),
('HA00000496', 'SP00000101', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--img02--v01--original.png', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--img02--v01--cutout.png', '#809EBC,#587CA3,#426691,#2B4A70', 0, 5),
('HA00000497', 'SP00000101', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--img03--v01--original.png', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--img03--v01--cutout.png', '#A0BBD5,#7D9FC3,#6084AC', 0, 6),
('HA00000498', 'SP00000101', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--img04--v01--original.png', 'catalog/products/m-quan-jeans-baggy/m-quan-jeans-baggy--img04--v01--cutout.png', '#515150,#363536,#757573', 0, 7),
('HA00000499', 'SP00000102', 'catalog/products/m-quan-gio-bo-can-phoi-mu-lien/m-quan-gio-bo-can-phoi-mu-lien--ref01--v01--original.png', NULL, '#343543', 1, 1),
('HA00000500', 'SP00000102', 'catalog/products/m-quan-gio-bo-can-phoi-mu-lien/m-quan-gio-bo-can-phoi-mu-lien--img01--v01--original.png', 'catalog/products/m-quan-gio-bo-can-phoi-mu-lien/m-quan-gio-bo-can-phoi-mu-lien--img01--v01--cutout.png', '#343543', 0, 2),
('HA00000501', 'SP00000102', 'catalog/products/m-quan-gio-bo-can-phoi-mu-lien/m-quan-gio-bo-can-phoi-mu-lien--img02--v01--original.png', 'catalog/products/m-quan-gio-bo-can-phoi-mu-lien/m-quan-gio-bo-can-phoi-mu-lien--img02--v01--cutout.png', '#BDBDBD,#AAAAAA', 0, 3),
('HA00000502', 'SP00000102', 'catalog/products/m-quan-gio-bo-can-phoi-mu-lien/m-quan-gio-bo-can-phoi-mu-lien--img03--v01--original.png', 'catalog/products/m-quan-gio-bo-can-phoi-mu-lien/m-quan-gio-bo-can-phoi-mu-lien--img03--v01--cutout.png', '#2C2A2E,#353438', 0, 4),
('HA00000503', 'SP00000103', 'catalog/products/m-quan-gio-bo-can-phoi-mau/m-quan-gio-bo-can-phoi-mau--ref01--v01--original.png', NULL, '#222223', 1, 1),
('HA00000504', 'SP00000103', 'catalog/products/m-quan-gio-bo-can-phoi-mau/m-quan-gio-bo-can-phoi-mau--img01--v01--original.png', 'catalog/products/m-quan-gio-bo-can-phoi-mau/m-quan-gio-bo-can-phoi-mau--img01--v01--cutout.png', '#222223', 0, 2),
('HA00000505', 'SP00000103', 'catalog/products/m-quan-gio-bo-can-phoi-mau/m-quan-gio-bo-can-phoi-mau--img02--v01--original.png', 'catalog/products/m-quan-gio-bo-can-phoi-mau/m-quan-gio-bo-can-phoi-mau--img02--v01--cutout.png', '#8D8E93', 0, 3),
('HA00000506', 'SP00000103', 'catalog/products/m-quan-gio-bo-can-phoi-mau/m-quan-gio-bo-can-phoi-mau--img03--v01--original.png', 'catalog/products/m-quan-gio-bo-can-phoi-mau/m-quan-gio-bo-can-phoi-mau--img03--v01--cutout.png', '#272F43,#1B2336', 0, 4),
('HA00000507', 'SP00000104', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--ref01--v01--original.png', NULL, '#242424', 1, 1),
('HA00000508', 'SP00000104', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--ref02--v01--original.png', NULL, '#11532D,#094020', 0, 2),
('HA00000509', 'SP00000104', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--ref03--v01--original.png', NULL, '#DDDBBE,#CCC8AC', 0, 3),
('HA00000510', 'SP00000104', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img01--v01--original.png', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img01--v01--cutout.png', '#242424', 0, 4),
('HA00000511', 'SP00000104', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img02--v01--original.png', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img02--v01--cutout.png', '#11532D,#094020', 0, 5),
('HA00000512', 'SP00000104', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img03--v01--original.png', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img03--v01--cutout.png', '#DDDBBE,#CCC8AC', 0, 6),
('HA00000513', 'SP00000104', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img04--v01--original.png', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img04--v01--cutout.png', '#59262E,#4B1B23,#71373F', 0, 7),
('HA00000514', 'SP00000104', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img05--v01--original.png', 'catalog/products/m-quan-Jogger-Gia-Long-Cuu/m-quan-Jogger-Gia-Long-Cuu--img05--v01--cutout.png', '#4C5359,#373D43,#61686F', 0, 8),
('HA00000515', 'SP00000105', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--ref01--v01--original.png', NULL, '#2B3746', 1, 1),
('HA00000516', 'SP00000105', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--ref02--v01--original.png', NULL, '#50504F', 0, 2),
('HA00000517', 'SP00000105', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img01--v01--original.png', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img01--v01--cutout.png', '#2B3746', 0, 3),
('HA00000518', 'SP00000105', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img02--v01--original.png', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img02--v01--cutout.png', '#50504F', 0, 4),
('HA00000519', 'SP00000105', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img03--v01--original.png', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img03--v01--cutout.png', '#969798,#AFB0B1,#C0C1C1', 0, 5),
('HA00000520', 'SP00000105', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img04--v01--original.png', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img04--v01--cutout.png', '#262627', 0, 6),
('HA00000521', 'SP00000105', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img05--v01--original.png', 'catalog/products/m-quan-Jogger-The-Thao-Sieu-Co-Gian/m-quan-Jogger-The-Thao-Sieu-Co-Gian--img05--v01--cutout.png', '#B8B6A8,#A7A697', 0, 7),
('HA00000522', 'SP00000106', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--ref01--v01--original.png', NULL, '#313946', 1, 1),
('HA00000523', 'SP00000106', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--ref02--v01--original.png', NULL, '#707071', 0, 2),
('HA00000524', 'SP00000106', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--ref03--v01--original.png', NULL, '#313130', 0, 3),
('HA00000525', 'SP00000106', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img01--v01--original.png', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img01--v01--cutout.png', '#313946', 0, 4),
('HA00000526', 'SP00000106', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img02--v01--original.png', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img02--v01--cutout.png', '#707071', 0, 5),
('HA00000527', 'SP00000106', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img03--v01--original.png', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img03--v01--cutout.png', '#313130', 0, 6),
('HA00000528', 'SP00000106', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img04--v01--original.png', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img04--v01--cutout.png', '#C2AC8F', 0, 7),
('HA00000529', 'SP00000106', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img05--v01--original.png', 'catalog/products/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian/m-quan-Dai-The-Thao-Ong-Om-Dan-Sieu-Co-Gian--img05--v01--cutout.png', '#65665E,#595953', 0, 8),
('HA00000530', 'SP00000107', 'catalog/products/m-quan-kaki-nam-premium-cotton-poly-slimcrop/m-quan-kaki-nam-premium-cotton-poly-slimcrop--ref01--v01--original.png', NULL, '#B7B2A3,#A7A193', 1, 1),
('HA00000531', 'SP00000107', 'catalog/products/m-quan-kaki-nam-premium-cotton-poly-slimcrop/m-quan-kaki-nam-premium-cotton-poly-slimcrop--img01--v01--original.png', 'catalog/products/m-quan-kaki-nam-premium-cotton-poly-slimcrop/m-quan-kaki-nam-premium-cotton-poly-slimcrop--img01--v01--cutout.png', '#B7B2A3,#A7A193', 0, 2),
('HA00000532', 'SP00000107', 'catalog/products/m-quan-kaki-nam-premium-cotton-poly-slimcrop/m-quan-kaki-nam-premium-cotton-poly-slimcrop--img02--v01--original.png', 'catalog/products/m-quan-kaki-nam-premium-cotton-poly-slimcrop/m-quan-kaki-nam-premium-cotton-poly-slimcrop--img02--v01--cutout.png', '#CCA27D', 0, 3),
('HA00000533', 'SP00000107', 'catalog/products/m-quan-kaki-nam-premium-cotton-poly-slimcrop/m-quan-kaki-nam-premium-cotton-poly-slimcrop--img03--v01--original.png', 'catalog/products/m-quan-kaki-nam-premium-cotton-poly-slimcrop/m-quan-kaki-nam-premium-cotton-poly-slimcrop--img03--v01--cutout.png', '#1A1A1A', 0, 4),
('HA00000534', 'SP00000107', 'catalog/products/m-quan-kaki-nam-premium-cotton-poly-slimcrop/m-quan-kaki-nam-premium-cotton-poly-slimcrop--img04--v01--original.png', 'catalog/products/m-quan-kaki-nam-premium-cotton-poly-slimcrop/m-quan-kaki-nam-premium-cotton-poly-slimcrop--img04--v01--cutout.png', '#E5DBD0,#ECE4DA,#DBD3C9', 0, 5),
('HA00000535', 'SP00000108', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--ref01--v01--original.png', NULL, '#54553C,#63654A', 1, 1),
('HA00000536', 'SP00000108', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--ref02--v01--original.png', NULL, '#313130,#3D3D3C', 0, 2),
('HA00000537', 'SP00000108', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--ref03--v01--original.png', NULL, '#373D4D', 0, 3),
('HA00000538', 'SP00000108', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img01--v01--original.png', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img01--v01--cutout.png', '#54553C,#63654A', 0, 4),
('HA00000539', 'SP00000108', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img02--v01--original.png', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img02--v01--cutout.png', '#313130,#3D3D3C', 0, 5),
('HA00000540', 'SP00000108', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img03--v01--original.png', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img03--v01--cutout.png', '#373D4D', 0, 6),
('HA00000541', 'SP00000108', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img04--v01--original.png', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img04--v01--cutout.png', '#874B3E', 0, 7),
('HA00000542', 'SP00000108', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img05--v01--original.png', 'catalog/products/m-quan-Chino-Dang-om/m-quan-Chino-Dang-om--img05--v01--cutout.png', '#C1B7A1', 0, 8),
('HA00000543', 'SP00000109', 'catalog/products/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered--ref01--v01--original.png', NULL, '#E3DED3,#EBE7DF,#D8D1C5', 1, 1),
('HA00000544', 'SP00000109', 'catalog/products/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered--ref02--v01--original.png', NULL, '#202020', 0, 2),
('HA00000545', 'SP00000109', 'catalog/products/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered--img01--v01--original.png', 'catalog/products/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered--img01--v01--cutout.png', '#E3DED3,#EBE7DF,#D8D1C5', 0, 3),
('HA00000546', 'SP00000109', 'catalog/products/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered--img02--v01--original.png', 'catalog/products/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered--img02--v01--cutout.png', '#202020', 0, 4),
('HA00000547', 'SP00000109', 'catalog/products/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered--img03--v01--original.png', 'catalog/products/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered/m-quan-dai-kaki-nam-nhan-kim-loai-Tapered--img03--v01--cutout.png', '#E0DACC,#CFC8B7', 0, 5),
('HA00000548', 'SP00000110', 'catalog/products/m-quan-Chino-Dang-Barrel/m-quan-Chino-Dang-Barrel--ref01--v01--original.png', NULL, '#323232,#3C3C3C,#464646', 1, 1),
('HA00000549', 'SP00000110', 'catalog/products/m-quan-Chino-Dang-Barrel/m-quan-Chino-Dang-Barrel--ref02--v01--original.png', NULL, '#5F5346,#7C7061', 0, 2),
('HA00000550', 'SP00000110', 'catalog/products/m-quan-Chino-Dang-Barrel/m-quan-Chino-Dang-Barrel--img01--v01--original.png', 'catalog/products/m-quan-Chino-Dang-Barrel/m-quan-Chino-Dang-Barrel--img01--v01--cutout.png', '#323232,#3C3C3C,#464646', 0, 3),
('HA00000551', 'SP00000110', 'catalog/products/m-quan-Chino-Dang-Barrel/m-quan-Chino-Dang-Barrel--img02--v01--original.png', 'catalog/products/m-quan-Chino-Dang-Barrel/m-quan-Chino-Dang-Barrel--img02--v01--cutout.png', '#5F5346,#7C7061', 0, 4),
('HA00000552', 'SP00000110', 'catalog/products/m-quan-Chino-Dang-Barrel/m-quan-Chino-Dang-Barrel--img03--v01--original.png', 'catalog/products/m-quan-Chino-Dang-Barrel/m-quan-Chino-Dang-Barrel--img03--v01--cutout.png', '#4C4D4F', 0, 5),
('HA00000553', 'SP00000111', 'catalog/products/m-quan-dai-kaki-nam-theu-Loose-cropped/m-quan-dai-kaki-nam-theu-Loose-cropped--ref01--v01--original.png', NULL, '#111111', 1, 1),
('HA00000554', 'SP00000111', 'catalog/products/m-quan-dai-kaki-nam-theu-Loose-cropped/m-quan-dai-kaki-nam-theu-Loose-cropped--img01--v01--original.png', 'catalog/products/m-quan-dai-kaki-nam-theu-Loose-cropped/m-quan-dai-kaki-nam-theu-Loose-cropped--img01--v01--cutout.png', '#111111', 0, 2),
('HA00000555', 'SP00000111', 'catalog/products/m-quan-dai-kaki-nam-theu-Loose-cropped/m-quan-dai-kaki-nam-theu-Loose-cropped--img02--v01--original.png', 'catalog/products/m-quan-dai-kaki-nam-theu-Loose-cropped/m-quan-dai-kaki-nam-theu-Loose-cropped--img02--v01--cutout.png', '#C6B189,#A28A5D', 0, 3),
('HA00000556', 'SP00000112', 'catalog/products/m-quan-short-denim-nam-Loose/m-quan-short-denim-nam-Loose--ref01--v01--original.png', NULL, '#8EA3B3,#A8BCCB,#C8D8E4,#6F8698', 1, 1),
('HA00000557', 'SP00000112', 'catalog/products/m-quan-short-denim-nam-Loose/m-quan-short-denim-nam-Loose--img01--v01--original.png', 'catalog/products/m-quan-short-denim-nam-Loose/m-quan-short-denim-nam-Loose--img01--v01--cutout.png', '#8EA3B3,#A8BCCB,#C8D8E4,#6F8698', 0, 2),
('HA00000558', 'SP00000113', 'catalog/products/m-quan-short-nam-lung-thun-Loose/m-quan-short-nam-lung-thun-Loose--ref01--v01--original.png', NULL, '#D2C2AD,#E4D6C5', 1, 1),
('HA00000559', 'SP00000113', 'catalog/products/m-quan-short-nam-lung-thun-Loose/m-quan-short-nam-lung-thun-Loose--img01--v01--original.png', 'catalog/products/m-quan-short-nam-lung-thun-Loose/m-quan-short-nam-lung-thun-Loose--img01--v01--cutout.png', '#D2C2AD,#E4D6C5', 0, 2),
('HA00000560', 'SP00000113', 'catalog/products/m-quan-short-nam-lung-thun-Loose/m-quan-short-nam-lung-thun-Loose--img02--v01--original.png', 'catalog/products/m-quan-short-nam-lung-thun-Loose/m-quan-short-nam-lung-thun-Loose--img02--v01--cutout.png', '#161618', 0, 3),
('HA00000561', 'SP00000114', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--ref01--v01--original.png', NULL, '#282828,#363636', 1, 1),
('HA00000562', 'SP00000114', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img01--v01--original.png', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img01--v01--cutout.png', '#282828,#363636', 0, 2),
('HA00000563', 'SP00000114', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img02--v01--original.png', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img02--v01--cutout.png', '#313A4E', 0, 3),
('HA00000564', 'SP00000114', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img03--v01--original.png', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img03--v01--cutout.png', '#6B7680,#535C65,#2A323A', 0, 4),
('HA00000565', 'SP00000114', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img04--v01--original.png', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img04--v01--cutout.png', '#366296', 0, 5),
('HA00000566', 'SP00000114', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img05--v01--original.png', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img05--v01--cutout.png', '#475662,#2F3C45', 0, 6),
('HA00000567', 'SP00000114', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img06--v01--original.png', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img06--v01--cutout.png', '#BEC0C0,#A6A7A8', 0, 7),
('HA00000568', 'SP00000114', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img07--v01--original.png', 'catalog/products/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light/m-quan-short-nam-gio-the-thao-duc-lo-suon-Wind-Light--img07--v01--cutout.png', '#777777', 0, 8),
('HA00000569', 'SP00000115', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--ref01--v01--original.png', NULL, '#8F8E90', 1, 1),
('HA00000570', 'SP00000115', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img01--v01--original.png', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img01--v01--cutout.png', '#8F8E90', 0, 2),
('HA00000571', 'SP00000115', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img02--v01--original.png', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img02--v01--cutout.png', '#C3C1C3,#D9D6D7,#A7A5A6', 0, 3),
('HA00000572', 'SP00000115', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img03--v01--original.png', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img03--v01--cutout.png', '#6C6F5E,#565848', 0, 4),
('HA00000573', 'SP00000115', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img04--v01--original.png', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img04--v01--cutout.png', '#253148,#192435', 0, 5),
('HA00000574', 'SP00000115', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img05--v01--original.png', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img05--v01--cutout.png', '#252324', 0, 6),
('HA00000575', 'SP00000115', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img06--v01--original.png', 'catalog/products/m-quan-short-nam-dui-cap-chun-Organic-Linen/m-quan-short-nam-dui-cap-chun-Organic-Linen--img06--v01--cutout.png', '#E8E9EA,#D9DBDC,#D1D1D1', 0, 7),
('HA00000576', 'SP00000116', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--ref01--v01--original.png', NULL, '#5F6A70,#515C62', 1, 1),
('HA00000577', 'SP00000116', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--ref02--v01--original.png', NULL, '#4A4E51,#3C4041', 0, 2),
('HA00000578', 'SP00000116', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--ref03--v01--original.png', NULL, '#DCD8C7,#CDC8B6', 0, 3),
('HA00000579', 'SP00000116', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img01--v01--original.png', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img01--v01--cutout.png', '#5F6A70,#515C62', 0, 4),
('HA00000580', 'SP00000116', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img02--v01--original.png', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img02--v01--cutout.png', '#4A4E51,#3C4041', 0, 5),
('HA00000581', 'SP00000116', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img03--v01--original.png', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img03--v01--cutout.png', '#DCD8C7,#CDC8B6', 0, 6),
('HA00000582', 'SP00000116', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img04--v01--original.png', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img04--v01--cutout.png', '#517389,#426479', 0, 7),
('HA00000583', 'SP00000116', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img05--v01--original.png', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img05--v01--cutout.png', '#AA895F', 0, 8),
('HA00000584', 'SP00000116', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img06--v01--original.png', 'catalog/products/m-quan-Shorts-Geared/m-quan-Shorts-Geared--img06--v01--cutout.png', '#636C57,#6B755F,#5A624F', 0, 9),
('HA00000585', 'SP00000117', 'catalog/products/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed--ref01--v01--original.png', NULL, '#CCCCCC,#DFDEDF', 1, 1),
('HA00000586', 'SP00000117', 'catalog/products/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed--ref02--v01--original.png', NULL, '#D2C6BC,#DFD7CC', 0, 2),
('HA00000587', 'SP00000117', 'catalog/products/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed--img01--v01--original.png', 'catalog/products/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed--img01--v01--cutout.png', '#CCCCCC,#DFDEDF', 0, 3),
('HA00000588', 'SP00000117', 'catalog/products/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed--img02--v01--original.png', 'catalog/products/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed--img02--v01--cutout.png', '#D2C6BC,#DFD7CC', 0, 4),
('HA00000589', 'SP00000117', 'catalog/products/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed--img03--v01--original.png', 'catalog/products/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed/m-quan-tay-nam-ui-ly-ben-form-nut-an-Slim-Cropeed--img03--v01--cutout.png', '#232323', 0, 5),
('HA00000590', 'SP00000118', 'catalog/products/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau--ref01--v01--original.png', NULL, '#7D7E6F', 1, 1),
('HA00000591', 'SP00000118', 'catalog/products/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau--ref02--v01--original.png', NULL, '#28272C,#363638', 0, 2),
('HA00000592', 'SP00000118', 'catalog/products/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau--img01--v01--original.png', 'catalog/products/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau--img01--v01--cutout.png', '#7D7E6F', 0, 3),
('HA00000593', 'SP00000118', 'catalog/products/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau--img02--v01--original.png', 'catalog/products/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau/m-quan-Au-vai-cotton-dang-suong-cap-chun-sau--img02--v01--cutout.png', '#28272C,#363638', 0, 4),
('HA00000594', 'SP00000119', 'catalog/products/m-quan-Au-vai-kaki-dang-suong/m-quan-Au-vai-kaki-dang-suong--ref01--v01--original.png', NULL, '#6A6C6F,#535354', 1, 1),
('HA00000595', 'SP00000119', 'catalog/products/m-quan-Au-vai-kaki-dang-suong/m-quan-Au-vai-kaki-dang-suong--ref02--v01--original.png', NULL, '#252525', 0, 2),
('HA00000596', 'SP00000119', 'catalog/products/m-quan-Au-vai-kaki-dang-suong/m-quan-Au-vai-kaki-dang-suong--img01--v01--original.png', 'catalog/products/m-quan-Au-vai-kaki-dang-suong/m-quan-Au-vai-kaki-dang-suong--img01--v01--cutout.png', '#6A6C6F,#535354', 0, 3),
('HA00000597', 'SP00000119', 'catalog/products/m-quan-Au-vai-kaki-dang-suong/m-quan-Au-vai-kaki-dang-suong--img02--v01--original.png', 'catalog/products/m-quan-Au-vai-kaki-dang-suong/m-quan-Au-vai-kaki-dang-suong--img02--v01--cutout.png', '#252525', 0, 4),
('HA00000598', 'SP00000120', 'catalog/products/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim--ref01--v01--original.png', NULL, '#E6DBCF,#DBD2C7', 1, 1),
('HA00000599', 'SP00000120', 'catalog/products/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim--ref02--v01--original.png', NULL, '#1D1C1C', 0, 2),
('HA00000600', 'SP00000120', 'catalog/products/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim--img01--v01--original.png', 'catalog/products/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim--img01--v01--cutout.png', '#E6DBCF,#DBD2C7', 0, 3),
('HA00000601', 'SP00000120', 'catalog/products/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim--img02--v01--original.png', 'catalog/products/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim--img02--v01--cutout.png', '#1D1C1C', 0, 4),
('HA00000602', 'SP00000120', 'catalog/products/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim--img03--v01--original.png', 'catalog/products/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim/m-quan-Tay-Nam-Dai-Cotton-Lung-Chun-An-Form-Slim--img03--v01--cutout.png', '#D2CFD0,#DDDBDD', 0, 5),
('HA00000603', 'SP00000121', 'catalog/products/m-quan-au-dang-suong-vua/m-quan-au-dang-suong-vua--ref01--v01--original.png', NULL, '#202130,#272D3D', 1, 1),
('HA00000604', 'SP00000121', 'catalog/products/m-quan-au-dang-suong-vua/m-quan-au-dang-suong-vua--ref02--v01--original.png', NULL, '#676767,#545454', 0, 2),
('HA00000605', 'SP00000121', 'catalog/products/m-quan-au-dang-suong-vua/m-quan-au-dang-suong-vua--img01--v01--original.png', 'catalog/products/m-quan-au-dang-suong-vua/m-quan-au-dang-suong-vua--img01--v01--cutout.png', '#202130,#272D3D', 0, 3),
('HA00000606', 'SP00000121', 'catalog/products/m-quan-au-dang-suong-vua/m-quan-au-dang-suong-vua--img02--v01--original.png', 'catalog/products/m-quan-au-dang-suong-vua/m-quan-au-dang-suong-vua--img02--v01--cutout.png', '#676767,#545454', 0, 4),
('HA00000607', 'SP00000121', 'catalog/products/m-quan-au-dang-suong-vua/m-quan-au-dang-suong-vua--img03--v01--original.png', 'catalog/products/m-quan-au-dang-suong-vua/m-quan-au-dang-suong-vua--img03--v01--cutout.png', '#CECBCA', 0, 5);


-- -------------------------------------------------------------------------------------
-- BẢNG 11: KhuyenMai (6 chương trình khuyến mãi & voucher)
-- -------------------------------------------------------------------------------------
INSERT INTO KhuyenMai (MaKhuyenMai, MaPhieuGiamGia, TenChuongTrinh, LoaiGiamGia, GiaTriGiam, GiaTriDonHangToiThieu, GiamToiDa, SoLuongPhatHanh, SoLuongDaDung, NgayBatDau, NgayKetThuc, TrangThai) VALUES
('KM000001', 'YOFASO10', 'Ưu đãi 10% đơn hàng đầu tiên', 'PHAN_TRAM', 10.00, 300000.00, 100000.00, 500, 0, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 'DANG_DIEN_RA'),
('KM000002', 'FREESHIP50', 'Miễn phí vận chuyển toàn quốc', 'MIEN_PHI_VAN_CHUYEN', 30000.00, 250000.00, 30000.00, 1000, 0, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 'DANG_DIEN_RA'),
('KM000003', 'GIAM50K', 'Giảm ngay 50.000đ cho đơn từ 500.000đ', 'TIEN_MAT_TRUC_TIEP', 50000.00, 500000.00, 50000.00, 300, 0, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 'DANG_DIEN_RA'),
('KM000004', 'VIPGOLD15', 'Đặc quyền tri ân hội viên Vàng & Kim Cương', 'PHAN_TRAM', 15.00, 600000.00, 200000.00, 200, 0, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 'DANG_DIEN_RA'),
('KM000005', 'SINHNHATYOFASO', 'Quà tặng sinh nhật tháng vàng', 'PHAN_TRAM', 20.00, 400000.00, 250000.00, 100, 0, '2026-05-01 00:00:00', '2027-05-31 23:59:59', 'TAM_DUNG'),
('KM000006', 'HEVTON2026', 'Lễ hội thử đồ ảo mùa hè VTON', 'TIEN_MAT_TRUC_TIEP', 70000.00, 700000.00, 70000.00, 400, 0, '2026-06-01 00:00:00', '2027-08-31 23:59:59', 'DANG_DIEN_RA');

INSERT INTO KhuyenMai (MaKhuyenMai, MaPhieuGiamGia, TenChuongTrinh, LoaiGiamGia, GiaTriGiam, GiaTriDonHangToiThieu, GiamToiDa, SoLuongPhatHanh, SoLuongDaDung, NgayBatDau, NgayKetThuc, TrangThai) VALUES
('KM000007', 'YOFASO15', 'Ưu đãi 15% đơn hàng đầu tiên', 'PHAN_TRAM', 15.00, 350000.00, 150000.00, 500, 0, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 'DANG_DIEN_RA'),
('KM000008', 'FREESHIP', 'Miễn phí vận chuyển giao hàng toàn quốc', 'MIEN_PHI_VAN_CHUYEN', 30000.00, 500000.00, 30000.00, 1000, 0, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 'DANG_DIEN_RA'),
('KM000009', 'VTON100', 'Voucher kích hoạt hồ sơ AI dáng người', 'TIEN_MAT_TRUC_TIEP', 100000.00, 600000.00, 100000.00, 300, 0, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 'DANG_DIEN_RA');

INSERT INTO KhuyenMai (MaKhuyenMai, MaPhieuGiamGia, TenChuongTrinh, LoaiGiamGia, GiaTriGiam, GiaTriDonHangToiThieu, GiamToiDa, SoLuongPhatHanh, SoLuongDaDung, NgayBatDau, NgayKetThuc, TrangThai) VALUES
('KM000010', 'VTON5', 'Giảm 5% cho trọn bộ combo thử đồ VTON', 'PHAN_TRAM', 5.00, 0.00, 50000.00, 10000, 0, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 'DANG_DIEN_RA'),
('KM000011', 'FREESHIP1000k', 'Miễn phí vận chuyển toàn quốc cho đơn từ 1.000.000đ', 'MIEN_PHI_VAN_CHUYEN', 30000.00, 1000000.00, 30000.00, 10000, 0, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 'DANG_DIEN_RA'),
('KM000012', 'BIRTHDAY15', 'Voucher mừng sinh nhật giảm 15% độc quyền', 'PHAN_TRAM', 15.00, 0.00, 150000.00, 5000, 0, '2026-01-01 00:00:00', '2027-12-31 23:59:59', 'DANG_DIEN_RA');


-- -------------------------------------------------------------------------------------
-- BẢNG 16: BienDongKho — Tự động khởi tạo 100% sổ cái tồn đầu kỳ cho toàn bộ biến thể
-- -------------------------------------------------------------------------------------
INSERT INTO BienDongKho (MaBienDong, MaBienThe, LoaiBienDong, SoLuongThayDoi, SoLuongTonTruoc, SoLuongTonSau, MaThamChieu, MaNhanVienThucHien, GhiChu, NgayThucHien)
SELECT
    CONCAT('BDK', LPAD(ROW_NUMBER() OVER (ORDER BY bt.MaBienThe), 8, '0')) AS MaBienDong,
    bt.MaBienThe,
    'NHAP_KHO_BO_SUNG' AS LoaiBienDong,
    bt.SoLuongTonKho AS SoLuongThayDoi,
    0 AS SoLuongTonTruoc,
    bt.SoLuongTonKho AS SoLuongTonSau,
    'KHOI_TAO_TON_DAU_KY' AS MaThamChieu,
    'ND00000001' AS MaNhanVienThucHien,
    'Khởi tạo tồn kho đầu kỳ hệ thống (121 sản phẩm ban đầu)' AS GhiChu,
    CURRENT_TIMESTAMP AS NgayThucHien
FROM BienTheSanPham bt
WHERE bt.SoLuongTonKho > 0
  AND NOT EXISTS (SELECT 1 FROM BienDongKho bdk WHERE bdk.MaBienThe = bt.MaBienThe);

-- -------------------------------------------------------------------------------------
-- BẢNG 30: DonViVanChuyen — Đối tác vận chuyển 3PL & đội xe gom hàng liên tỉnh mặc định
-- -------------------------------------------------------------------------------------
INSERT IGNORE INTO DonViVanChuyen (MaDonViVanChuyen, TenDonVi, LoaiDichVu, SoDienThoaiLienHe, MauUrlTraCuu, DangHoatDong, NgayTao) VALUES
('DV00000001', 'Giao Hàng Nhanh (GHN)', 'TOAN_QUOC', '1900636677', 'https://donhang.ghn.vn/?order_code={code}', 1, '2026-01-01 08:00:00'),
('DV00000002', 'Giao Hàng Tiết Kiệm (GHTK)', 'TOAN_QUOC', '19006092', 'https://i.ghtk.vn/{code}', 1, '2026-01-01 08:00:00'),
('DV00000003', 'Viettel Post', 'TOAN_QUOC', '19008095', 'https://viettelpost.com.vn/tra-cuu-hanh-trinh-don/?id={code}', 1, '2026-01-01 08:00:00'),
('DV00000004', 'Đội xe tải gom hàng Miền Trung', 'LIEN_TINH', '0905888999', NULL, 1, '2026-01-01 08:00:00');

-- Đảm bảo không còn voucher chào mừng gắn vào nhân sự nội bộ (nếu trigger đã kích hoạt)
DELETE FROM NguoiDung_KhuyenMai
WHERE MaNguoiDung IN (SELECT MaNguoiDung FROM NguoiDung_VaiTro WHERE MaVaiTro <> 'VT002');

SET FOREIGN_KEY_CHECKS = 1;
-- =====================================================================================
-- KẾT THÚC CLEAN SEED YOFASOSHOP (30 BẢNG)
-- =====================================================================================
