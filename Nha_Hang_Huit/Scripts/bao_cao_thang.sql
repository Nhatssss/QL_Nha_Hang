SET NOCOUNT ON;
-- ============================================================
-- Bao cao: doanh thu theo thang + phat hien hoa don loi value = 0
-- Chay truc tiep tu GitHub:
--   $q = irm https://raw.githubusercontent.com/Nhatssss/QL_Nha_Hang/main/Nha_Hang_Huit/Scripts/bao_cao_thang.sql
--   sqlcmd -S "(LocalDB)\MSSQLLocalDB" -d NhaHang_HaiDiLao_Mini -W -Q $q
-- ============================================================

DECLARE @Nam int, @Thang int;

-- Uu tien thang hien tai; neu thang nay chua co hoa don thi lay thang gan nhat co du lieu
IF EXISTS (SELECT 1 FROM tblHoaDon
           WHERE YEAR(ThoiGianTao) = YEAR(GETDATE())
             AND MONTH(ThoiGianTao) = MONTH(GETDATE()))
    SELECT @Nam = YEAR(GETDATE()), @Thang = MONTH(GETDATE());
ELSE
    SELECT TOP 1 @Nam = YEAR(ThoiGianTao), @Thang = MONTH(ThoiGianTao)
    FROM tblHoaDon
    ORDER BY ThoiGianTao DESC;

PRINT '== DOANH THU THANG ' + CAST(@Thang AS varchar(2)) + '/' + CAST(@Nam AS varchar(4)) + ' ==';

SELECT COUNT(*)                        AS SoHoaDon,
       ISNULL(SUM(TongThanhToan), 0)   AS DoanhThu,
       ISNULL(SUM(SoTienGiamGia), 0)   AS GiamGia
FROM tblHoaDon
WHERE YEAR(ThoiGianTao) = @Nam
  AND MONTH(ThoiGianTao) = @Thang
  AND TrangThai = N'DaThanhToan';

PRINT '== HOA DON LOI: TongThanhToan = 0 nhung chi tiet <> 0 ==';

SELECT h.MaHoaDon,
       CONVERT(varchar(19), h.ThoiGianTao, 120) AS ThoiGian,
       h.TongTienGoc,
       h.TongThanhToan,
       ISNULL(SUM(ct.ThanhTien), 0)             AS TongChiTiet,
       COUNT(ct.MaChiTiet)                      AS SoDong,
       h.TrangThai
FROM tblHoaDon h
LEFT JOIN tblChiTietHoaDon ct ON ct.MaHoaDon = h.MaHoaDon
WHERE h.TongThanhToan = 0
GROUP BY h.MaHoaDon, h.ThoiGianTao, h.TongTienGoc, h.TongThanhToan, h.TrangThai
HAVING ISNULL(SUM(ct.ThanhTien), 0) <> 0
ORDER BY h.MaHoaDon;

PRINT '== KET LUAN ==';

SELECT CASE WHEN EXISTS (
           SELECT 1
           FROM tblHoaDon h
           LEFT JOIN tblChiTietHoaDon ct ON ct.MaHoaDon = h.MaHoaDon
           WHERE h.TongThanhToan = 0
           GROUP BY h.MaHoaDon
           HAVING ISNULL(SUM(ct.ThanhTien), 0) <> 0
       )
       THEN N'CO LOI: header TongThanhToan = 0 nhung chi tiet > 0 -> tong hoa don chua duoc cap nhat'
       ELSE N'Khong phat hien hoa don loi value = 0'
END AS KetLuan;
