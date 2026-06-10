/*
=============================================================================
  DE TAI 20: QUAN LY THUE BAO DIEN THOAI CO DINH
  File: 03_VIEWS.sql
  Noi dung: Cac VIEW phuc vu bao cao va tra cuu
  Chay sau: 01_CREATE_TABLES.sql va 02_INSERT_DATA.sql
=============================================================================
*/


-- ============================================================
-- VIEW 1: VW_THUE_BAO_CHITIET
-- Thong tin day du cua tung thue bao (gom KH, nha mang, goi cuoc, khu vuc)
-- Dung cho: Man hinh quan ly thue bao, in danh sach thue bao
-- ============================================================
CREATE OR REPLACE VIEW VW_THUE_BAO_CHITIET AS
SELECT
    tb.MaTB,
    tb.SoDienThoai,
    tb.TrangThai             AS TrangThaiThueBao,
    tb.NgayLapDat,
    tb.NgayKetThuc,
    tb.DiaChiLapDat,
    -- Khach hang
    kh.MaKH,
    kh.TenKH,
    kh.LoaiKH,
    kh.SoDTLienLac           AS DienThoaiLienLac,
    kh.Email                 AS EmailKH,
    -- Nha mang
    nm.MaNM,
    nm.TenVietTat            AS NhaMang,
    nm.TenNM                 AS TenNhaMang,
    -- Goi cuoc
    gc.MaGoi,
    gc.TenGoi,
    gc.CuocThueThang,
    -- Khu vuc
    kv.TenKV                 AS KhuVucLapDat,
    kv.LoaiKV
FROM THUE_BAO    tb
INNER JOIN KHACH_HANG kh ON tb.MaKH  = kh.MaKH
INNER JOIN NHA_MANG   nm ON tb.MaNM  = nm.MaNM
INNER JOIN GOI_CUOC   gc ON tb.MaGoi = gc.MaGoi
INNER JOIN KHU_VUC    kv ON tb.MaKV  = kv.MaKV;

COMMENT ON TABLE VW_THUE_BAO_CHITIET IS
    'Thong tin day du cua tung thue bao: KH, nha mang, goi cuoc, khu vuc';


-- ============================================================
-- VIEW 2: VW_HOA_DON_CHITIET
-- Hoa don kem thong tin KH va trang thai thanh toan thuc te
-- Dung cho: Man hinh hoa don, in phieu thu, doi soat cong no
-- ============================================================
CREATE OR REPLACE VIEW VW_HOA_DON_CHITIET AS
SELECT
    hd.MaHD,
    hd.Thang,
    hd.Nam,
    hd.TrangThaiHD,
    hd.NgayLapHoaDon,
    hd.HanThanhToan,
    -- Cuoc phi chi tiet
    hd.CuocThue,
    hd.CuocNoiHat,
    hd.CuocLienTinh,
    hd.CuocQuocTe,
    hd.TongTien,
    -- Da thanh toan
    NVL(tt_agg.TongDaTT, 0)             AS DaThanhToan,
    hd.TongTien - NVL(tt_agg.TongDaTT, 0) AS ConLai,
    -- Thue bao
    tb.SoDienThoai,
    tb.TrangThai                        AS TrangThaiThueBao,
    -- Khach hang
    kh.MaKH,
    kh.TenKH,
    kh.LoaiKH,
    kh.SoDTLienLac,
    -- Nha mang
    nm.TenVietTat                       AS NhaMang
FROM HOA_DON     hd
INNER JOIN THUE_BAO   tb ON hd.MaTB = tb.MaTB
INNER JOIN KHACH_HANG kh ON tb.MaKH = kh.MaKH
INNER JOIN NHA_MANG   nm ON tb.MaNM = nm.MaNM
LEFT  JOIN (
    SELECT MaHD, SUM(SoTienTT) AS TongDaTT
    FROM   THANH_TOAN
    GROUP  BY MaHD
) tt_agg ON hd.MaHD = tt_agg.MaHD;

COMMENT ON TABLE VW_HOA_DON_CHITIET IS
    'Hoa don kem thong tin KH, trang thai thanh toan thuc te va so tien con lai';


-- ============================================================
-- VIEW 3: VW_KHACH_HANG_NO_CUOC  (Yeu cau bat buoc cua de tai)
-- Danh sach KH co hoa don chua thanh toan >= 2 thang
-- Dung cho: Bao cao no cuoc, lap danh sach xu ly
-- ============================================================
CREATE OR REPLACE VIEW VW_KHACH_HANG_NO_CUOC AS
SELECT
    kh.MaKH,
    kh.TenKH,
    kh.LoaiKH,
    kh.SoDTLienLac,
    kh.DiaChi,
    tb.MaTB,
    tb.SoDienThoai,
    nm.TenVietTat                           AS NhaMang,
    COUNT(hd.MaHD)                          AS SoThangNo,
    SUM(hd.TongTien - NVL(tt_agg.DaTT, 0)) AS TongTienConNo,
    MIN(hd.HanThanhToan)                    AS HanTTSomNhat,
    MAX(hd.Thang || '/' || hd.Nam)          AS ThangNoCuoiCung
FROM HOA_DON     hd
INNER JOIN THUE_BAO   tb ON hd.MaTB = tb.MaTB
INNER JOIN KHACH_HANG kh ON tb.MaKH = kh.MaKH
INNER JOIN NHA_MANG   nm ON tb.MaNM = nm.MaNM
LEFT  JOIN (
    SELECT MaHD, SUM(SoTienTT) AS DaTT
    FROM   THANH_TOAN GROUP BY MaHD
) tt_agg ON hd.MaHD = tt_agg.MaHD
WHERE hd.TrangThaiHD IN ('CHUA_TT', 'QUA_HAN', 'TT_MOT_PHAN')
GROUP BY
    kh.MaKH, kh.TenKH, kh.LoaiKH, kh.SoDTLienLac, kh.DiaChi,
    tb.MaTB, tb.SoDienThoai, nm.TenVietTat
HAVING COUNT(hd.MaHD) >= 2;

COMMENT ON TABLE VW_KHACH_HANG_NO_CUOC IS
    'Danh sach KH co >= 2 hoa don chua thanh toan - dap ung yeu cau chinh cua de tai';


-- ============================================================
-- VIEW 4: VW_TINH_HINH_THU_TIEN
-- Tong hop tinh hinh thu tien theo thang/nam va nha mang
-- Dung cho: Bao cao doanh thu hang thang gui ban giam doc
-- ============================================================
CREATE OR REPLACE VIEW VW_TINH_HINH_THU_TIEN AS
SELECT
    hd.Nam,
    hd.Thang,
    nm.TenVietTat                     AS NhaMang,
    COUNT(DISTINCT hd.MaHD)           AS TongHoaDon,
    COUNT(DISTINCT hd.MaTB)           AS TongThueBaoPhatSinh,
    SUM(hd.TongTien)                  AS TongPhaiThu,
    SUM(NVL(tt_agg.DaTT, 0))         AS TongDaThu,
    SUM(hd.TongTien - NVL(tt_agg.DaTT, 0)) AS TongConNo,
    -- So hoa don theo trang thai
    SUM(CASE WHEN hd.TrangThaiHD = 'DA_TT'       THEN 1 ELSE 0 END) AS HD_DaTT,
    SUM(CASE WHEN hd.TrangThaiHD = 'CHUA_TT'     THEN 1 ELSE 0 END) AS HD_ChuaTT,
    SUM(CASE WHEN hd.TrangThaiHD = 'QUA_HAN'     THEN 1 ELSE 0 END) AS HD_QuaHan,
    SUM(CASE WHEN hd.TrangThaiHD = 'TT_MOT_PHAN' THEN 1 ELSE 0 END) AS HD_TTMotPhan,
    -- Ti le thu hoi (%)
    ROUND(
        SUM(NVL(tt_agg.DaTT, 0)) * 100.0 / NULLIF(SUM(hd.TongTien), 0)
    , 1)                              AS PhanTramThuHoi
FROM HOA_DON   hd
INNER JOIN THUE_BAO tb ON hd.MaTB = tb.MaTB
INNER JOIN NHA_MANG nm ON tb.MaNM = nm.MaNM
LEFT  JOIN (
    SELECT MaHD, SUM(SoTienTT) AS DaTT
    FROM   THANH_TOAN GROUP BY MaHD
) tt_agg ON hd.MaHD = tt_agg.MaHD
GROUP BY hd.Nam, hd.Thang, nm.TenVietTat;

COMMENT ON TABLE VW_TINH_HINH_THU_TIEN IS
    'Tong hop tinh hinh thu tien theo thang/nam/nha mang, kem ti le thu hoi';


-- ============================================================
-- VIEW 5: VW_DANG_KY_LAP_DAT_CHITIET  (Yeu cau bat buoc de tai)
-- Danh sach cac noi can lap dat dien thoai co dinh
-- Dung cho: Ke hoach trien khai, phan cong ky thuat vien
-- ============================================================
CREATE OR REPLACE VIEW VW_DANG_KY_LAP_DAT_CHITIET AS
SELECT
    dk.MaDK,
    dk.TenDangKy,
    dk.LoaiDangKy,
    dk.DiaChi,
    dk.SoDTLienLac,
    dk.NgayDangKy,
    dk.TrangThai,
    dk.NgayLapDuKien,
    dk.GhiChu,
    -- Khu vuc
    kv.TenKV        AS KhuVuc,
    kv.LoaiKV,
    -- Nhan vien phu trach
    nv.HoTen        AS NhanVienPhuTrach,
    nv.SoDienThoai  AS DienThoaiNV,
    -- Khach hang (sau khi da lap xong)
    kh.TenKH        AS KhachHangDaLap,
    kh.SoDTLienLac  AS DienThoaiKH,
    -- So ngay cho tinh tu ngay dang ky
    TRUNC(SYSDATE - dk.NgayDangKy) AS SoNgayDaCho
FROM DANG_KY_LAP_DAT dk
INNER JOIN KHU_VUC   kv ON dk.MaKV = kv.MaKV
LEFT  JOIN NHAN_VIEN nv ON dk.MaNV = nv.MaNV
LEFT  JOIN KHACH_HANG kh ON dk.MaKH = kh.MaKH;

COMMENT ON TABLE VW_DANG_KY_LAP_DAT_CHITIET IS
    'Danh sach cac noi can/da lap dat dien thoai co dinh, kem trang thai xu ly';


-- ============================================================
-- VIEW 6: VW_BIEN_PHAP_XU_LY_CHITIET
-- Lich su bien phap xu ly no cuoc kem thong tin KH
-- Dung cho: Bao cao cong no, theo doi ket qua xu ly
-- ============================================================
CREATE OR REPLACE VIEW VW_BIEN_PHAP_XU_LY_CHITIET AS
SELECT
    bp.MaXuLy,
    bp.BienPhap,
    bp.SoThangNo,
    bp.TongTienNo,
    bp.NgayApDung,
    bp.TrangThai     AS TrangThaiBienPhap,
    bp.KetQua,
    -- Khach hang
    kh.MaKH,
    kh.TenKH,
    kh.LoaiKH,
    kh.SoDTLienLac,
    kh.DiaChi,
    -- Thue bao bi anh huong
    tb.SoDienThoai,
    nm.TenVietTat    AS NhaMang,
    -- Nhan vien xu ly
    nv.HoTen         AS NhanVienXuLy,
    nv.ChucVu,
    nv.SoDienThoai   AS DienThoaiNV,
    -- So ngay da xu ly
    TRUNC(SYSDATE - bp.NgayApDung) AS SoNgayDaXuLy
FROM BIEN_PHAP_XU_LY bp
INNER JOIN KHACH_HANG kh ON bp.MaKH = kh.MaKH
LEFT  JOIN THUE_BAO   tb ON bp.MaTB = tb.MaTB
LEFT  JOIN NHA_MANG   nm ON tb.MaNM = nm.MaNM
LEFT  JOIN NHAN_VIEN  nv ON bp.MaNV = nv.MaNV;

COMMENT ON TABLE VW_BIEN_PHAP_XU_LY_CHITIET IS
    'Lich su toan bo bien phap xu ly no cuoc kem thong tin KH va nhan vien xu ly';


-- ============================================================
-- VIEW 7: VW_TONG_QUAN_NHA_MANG
-- Bao cao tong quan hieu qua kinh doanh theo nha mang
-- Dung cho: Ban giam doc xem KPI theo nha mang
-- ============================================================
CREATE OR REPLACE VIEW VW_TONG_QUAN_NHA_MANG AS
SELECT
    nm.MaNM,
    nm.TenNM,
    nm.TenVietTat,
    nm.TrangThai                        AS TrangThaiNhaMang,
    -- So luong
    COUNT(DISTINCT tb.MaTB)             AS TongThueBao,
    COUNT(DISTINCT CASE WHEN tb.TrangThai = 'HOAT_DONG'   THEN tb.MaTB END) AS TB_HoatDong,
    COUNT(DISTINCT CASE WHEN tb.TrangThai = 'TAM_NGUNG'   THEN tb.MaTB END) AS TB_TamNgung,
    COUNT(DISTINCT CASE WHEN tb.TrangThai = 'CAT_DICH_VU' THEN tb.MaTB END) AS TB_CatDV,
    COUNT(DISTINCT kh.MaKH)             AS TongKhachHang,
    COUNT(DISTINCT gc.MaGoi)            AS TongGoiCuoc,
    -- Doanh thu (chi tinh tu thanh toan thuc te)
    NVL(SUM(tt.SoTienTT), 0)           AS TongDoanhThu,
    ROUND(NVL(AVG(tt.SoTienTT), 0), 0) AS TrungBinhMotLanThu
FROM NHA_MANG    nm
LEFT JOIN THUE_BAO    tb ON nm.MaNM  = tb.MaNM
LEFT JOIN KHACH_HANG  kh ON tb.MaKH  = kh.MaKH
LEFT JOIN GOI_CUOC    gc ON tb.MaNM  = gc.MaNM
LEFT JOIN HOA_DON     hd ON tb.MaTB  = hd.MaTB
LEFT JOIN THANH_TOAN  tt ON hd.MaHD  = tt.MaHD
GROUP BY nm.MaNM, nm.TenNM, nm.TenVietTat, nm.TrangThai;

COMMENT ON TABLE VW_TONG_QUAN_NHA_MANG IS
    'Bao cao tong quan KPI theo tung nha mang: so thue bao, doanh thu, ti le hoat dong';


-- ============================================================
-- VIEW 8: VW_HOA_DON_QUA_HAN
-- Chi danh sach hoa don QUA_HAN (quan trong nhat cho xu ly no)
-- Dung cho: Hop bao cao hang tuan, phan cong thu no
-- ============================================================
CREATE OR REPLACE VIEW VW_HOA_DON_QUA_HAN AS
SELECT
    hd.MaHD,
    hd.Thang,
    hd.Nam,
    hd.HanThanhToan,
    TRUNC(SYSDATE - hd.HanThanhToan)        AS SoNgayQuaHan,
    hd.TongTien,
    NVL(tt_agg.TongDaTT, 0)                AS DaThanhToan,
    hd.TongTien - NVL(tt_agg.TongDaTT, 0) AS ConLai,
    -- Thue bao
    tb.SoDienThoai,
    -- Khach hang
    kh.MaKH,
    kh.TenKH,
    kh.SoDTLienLac,
    kh.DiaChi,
    -- Nha mang
    nm.TenVietTat                          AS NhaMang,
    -- Co bien phap xu ly chua?
    CASE
        WHEN EXISTS (
            SELECT 1 FROM BIEN_PHAP_XU_LY bp
            WHERE bp.MaKH = kh.MaKH AND bp.TrangThai = 'CHO_XU_LY'
        ) THEN 'CO'
        ELSE 'CHUA'
    END                                    AS DaCoXuLy
FROM HOA_DON     hd
INNER JOIN THUE_BAO   tb ON hd.MaTB = tb.MaTB
INNER JOIN KHACH_HANG kh ON tb.MaKH = kh.MaKH
INNER JOIN NHA_MANG   nm ON tb.MaNM = nm.MaNM
LEFT  JOIN (
    SELECT MaHD, SUM(SoTienTT) AS TongDaTT
    FROM   THANH_TOAN GROUP BY MaHD
) tt_agg ON hd.MaHD = tt_agg.MaHD
WHERE hd.TrangThaiHD = 'QUA_HAN';

COMMENT ON TABLE VW_HOA_DON_QUA_HAN IS
    'Chi hoa don qua han: so ngay qua han, so tien con lai, trang thai xu ly';


-- ============================================================
-- KIEM TRA: Xem cac VIEW da tao thanh cong
-- ============================================================
SELECT
    VIEW_NAME,
    STATUS,
    TEXT_LENGTH
FROM USER_VIEWS
WHERE VIEW_NAME IN (
    'VW_THUE_BAO_CHITIET',
    'VW_HOA_DON_CHITIET',
    'VW_KHACH_HANG_NO_CUOC',
    'VW_TINH_HINH_THU_TIEN',
    'VW_DANG_KY_LAP_DAT_CHITIET',
    'VW_BIEN_PHAP_XU_LY_CHITIET',
    'VW_TONG_QUAN_NHA_MANG',
    'VW_HOA_DON_QUA_HAN'
)
ORDER BY VIEW_NAME;

/*
=============================================================================
  TONG KET 8 VIEW
  +--------------------------------+----------------------------------------+
  | View                           | Muc dich                               |
  +--------------------------------+----------------------------------------+
  | VW_THUE_BAO_CHITIET            | Quan ly thue bao day du                |
  | VW_HOA_DON_CHITIET             | Hoa don + tien con lai thuc te         |
  | VW_KHACH_HANG_NO_CUOC          | [Bat buoc] KH no >= 2 thang            |
  | VW_TINH_HINH_THU_TIEN          | [Bat buoc] Bao cao thu tien theo thang |
  | VW_DANG_KY_LAP_DAT_CHITIET     | [Bat buoc] Noi can lap dat             |
  | VW_BIEN_PHAP_XU_LY_CHITIET     | Lich su xu ly no cuoc                  |
  | VW_TONG_QUAN_NHA_MANG          | KPI tong quan theo nha mang            |
  | VW_HOA_DON_QUA_HAN             | Hoa don qua han can xu ly gap          |
  +--------------------------------+----------------------------------------+
=============================================================================
*/
