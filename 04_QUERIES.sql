/*
=============================================================================
  DE TAI 20: QUAN LY THUE BAO DIEN THOAI CO DINH
  File: 04_QUERIES.sql
  Noi dung: 15 cau truy van SQL thuc hanh
  Ky thuat: SELECT, INNER/LEFT/RIGHT JOIN, GROUP BY, HAVING,
            Subquery, COUNT, SUM, AVG, MAX, MIN
=============================================================================
*/

-- ============================================================
-- CAU 1: Danh sach khach hang va tat ca thue bao dang HOAT_DONG
-- Ky thuat: INNER JOIN nhieu bang
-- Y nghia: Biet khach hang nao dang su dung may thue bao, nha mang nao
-- ============================================================
SELECT
    kh.MaKH,
    kh.TenKH,
    kh.LoaiKH,
    kh.SoDTLienLac,
    tb.SoDienThoai,
    tb.TrangThai        AS TrangThaiThueBao,
    nm.TenVietTat       AS NhaMang,
    gc.TenGoi           AS GoiCuoc,
    kv.TenKV            AS KhuVucLapDat
FROM KHACH_HANG  kh
INNER JOIN THUE_BAO  tb ON kh.MaKH  = tb.MaKH
INNER JOIN NHA_MANG  nm ON tb.MaNM  = nm.MaNM
INNER JOIN GOI_CUOC  gc ON tb.MaGoi = gc.MaGoi
INNER JOIN KHU_VUC   kv ON tb.MaKV  = kv.MaKV
WHERE tb.TrangThai = 'HOAT_DONG'
ORDER BY kh.MaKH, tb.SoDienThoai;


-- ============================================================
-- CAU 2: Khach hang CHUA co thue bao nao (moi dang ky)
-- Ky thuat: LEFT JOIN + IS NULL
-- Y nghia: Tim KH da dang ki nhung chua duoc cap so dien thoai
-- ============================================================
SELECT
    kh.MaKH,
    kh.TenKH,
    kh.LoaiKH,
    kh.DiaChi,
    kh.NgayDangKy
FROM KHACH_HANG kh
LEFT JOIN THUE_BAO tb ON kh.MaKH = tb.MaKH
WHERE tb.MaTB IS NULL
ORDER BY kh.NgayDangKy DESC;


-- ============================================================
-- CAU 3: Tong cuoc phi tung thue bao theo thang/nam
-- Ky thuat: INNER JOIN + GROUP BY + SUM (nhieu cot)
-- Y nghia: Bao cao tieu thu hang thang gui cho KH
-- ============================================================
SELECT
    tb.SoDienThoai,
    kh.TenKH,
    nm.TenVietTat        AS NhaMang,
    hd.Thang,
    hd.Nam,
    SUM(hd.CuocThue)     AS TongCuocThue,
    SUM(hd.CuocNoiHat)   AS TongCuocNoiHat,
    SUM(hd.CuocLienTinh) AS TongCuocLienTinh,
    SUM(hd.CuocQuocTe)   AS TongCuocQuocTe,
    SUM(hd.TongTien)     AS TongTienPhaiTra
FROM HOA_DON     hd
INNER JOIN THUE_BAO   tb ON hd.MaTB = tb.MaTB
INNER JOIN KHACH_HANG kh ON tb.MaKH = kh.MaKH
INNER JOIN NHA_MANG   nm ON tb.MaNM = nm.MaNM
GROUP BY tb.SoDienThoai, kh.TenKH, nm.TenVietTat, hd.Thang, hd.Nam
ORDER BY hd.Nam DESC, hd.Thang DESC, TongTienPhaiTra DESC;


-- ============================================================
-- CAU 4: Danh sach KH no cuoc >= 2 thang (yeu cau chinh de tai)
-- Ky thuat: JOIN + LEFT JOIN (pre-aggregate) + GROUP BY + HAVING
-- Toi uu: Thay correlated subquery bang LEFT JOIN GROUP BY 1 lan
-- Y nghia: Lap danh sach KH can ap dung bien phap xu ly
-- ============================================================
SELECT
    kh.MaKH,
    kh.TenKH,
    kh.SoDTLienLac,
    tb.SoDienThoai,
    COUNT(hd.MaHD)                          AS SoThangNo,
    SUM(hd.TongTien - NVL(tt_agg.DaTT, 0)) AS TongTienConNo
FROM HOA_DON     hd
INNER JOIN THUE_BAO   tb     ON hd.MaTB  = tb.MaTB
INNER JOIN KHACH_HANG kh     ON tb.MaKH  = kh.MaKH
LEFT  JOIN (
    -- Pre-aggregate: tinh tong da thanh toan cho tung hoa don (1 lan duy nhat)
    SELECT MaHD, SUM(SoTienTT) AS DaTT
    FROM   THANH_TOAN
    GROUP  BY MaHD
) tt_agg ON hd.MaHD = tt_agg.MaHD
WHERE hd.TrangThaiHD IN ('CHUA_TT', 'QUA_HAN', 'TT_MOT_PHAN')
GROUP BY kh.MaKH, kh.TenKH, kh.SoDTLienLac, tb.SoDienThoai
HAVING COUNT(hd.MaHD) >= 2
ORDER BY SoThangNo DESC, TongTienConNo DESC;


-- ============================================================
-- CAU 5: Doanh thu thu duoc theo tung nha mang trong nam hien tai
-- Ky thuat: JOIN + GROUP BY + SUM + AVG + MAX + HAVING
-- Y nghia: So sanh hieu qua kinh doanh giua cac nha mang
-- ============================================================
SELECT
    nm.TenNM,
    nm.TenVietTat,
    COUNT(DISTINCT tb.MaTB)  AS TongThueBaoHoatDong,
    COUNT(tt.MaTT)           AS SoLanThu,
    SUM(tt.SoTienTT)         AS TongDoanhThu,
    ROUND(AVG(tt.SoTienTT),0)AS TrungBinhMotLanThu,
    MAX(tt.SoTienTT)         AS LanThuLonNhat
FROM NHA_MANG    nm
INNER JOIN THUE_BAO   tb ON nm.MaNM  = tb.MaNM
INNER JOIN HOA_DON    hd ON tb.MaTB  = hd.MaTB
INNER JOIN THANH_TOAN tt ON hd.MaHD  = tt.MaHD
WHERE EXTRACT(YEAR FROM tt.NgayTT) = EXTRACT(YEAR FROM SYSDATE)
GROUP BY nm.TenNM, nm.TenVietTat
HAVING SUM(tt.SoTienTT) > 0
ORDER BY TongDoanhThu DESC;


-- ============================================================
-- CAU 6: Top 5 khach hang tieu dung nhieu nhat
-- Ky thuat: GROUP BY + ORDER BY + FETCH FIRST (Oracle 12c+)
-- Toi uu: Thay ROWNUM boc ngoai bang FETCH FIRST - gon hon
-- Y nghia: Xac dinh KH VIP, uu tien cham soc khach hang
-- ============================================================
SELECT
    kh.MaKH,
    kh.TenKH,
    kh.LoaiKH,
    COUNT(DISTINCT tb.MaTB)  AS SoThueBao,
    SUM(hd.TongTien)         AS TongCuocPhi,
    SUM(hd.CuocNoiHat
        + hd.CuocLienTinh
        + hd.CuocQuocTe)     AS TongCuocGoi
FROM KHACH_HANG  kh
INNER JOIN THUE_BAO   tb ON kh.MaKH = tb.MaKH
INNER JOIN HOA_DON    hd ON tb.MaTB  = hd.MaTB
GROUP BY kh.MaKH, kh.TenKH, kh.LoaiKH
ORDER BY TongCuocPhi DESC
FETCH FIRST 5 ROWS ONLY;


-- ============================================================
-- CAU 7: Tinh hinh thanh toan theo thang/nam
-- Ky thuat: GROUP BY + COUNT + SUM + AVG + MIN + MAX
-- Y nghia: Bao cao thu tien hang thang cua phong ke toan
-- ============================================================
SELECT
    EXTRACT(YEAR  FROM tt.NgayTT) AS Nam,
    EXTRACT(MONTH FROM tt.NgayTT) AS Thang,
    COUNT(tt.MaTT)                AS SoLanThu,
    COUNT(DISTINCT tt.MaHD)       AS SoHoaDonDaTT,
    SUM(tt.SoTienTT)              AS TongThuDuoc,
    ROUND(AVG(tt.SoTienTT), 0)    AS TrungBinhMotLan,
    MIN(tt.SoTienTT)              AS NhoNhat,
    MAX(tt.SoTienTT)              AS LonNhat
FROM THANH_TOAN tt
GROUP BY EXTRACT(YEAR FROM tt.NgayTT), EXTRACT(MONTH FROM tt.NgayTT)
ORDER BY Nam DESC, Thang DESC;


-- ============================================================
-- CAU 8: So phut goi trung binh theo loai cuoc goi va nha mang
-- Ky thuat: JOIN + GROUP BY + AVG + MAX + MIN
-- Y nghia: Phan tich hanh vi goi de lap ke hoach gia cuoc
-- ============================================================
SELECT
    nm.TenVietTat                     AS NhaMang,
    ctc.Thang,
    ctc.Nam,
    ROUND(AVG(ctc.SoPhutNoiHat),   2) AS TB_Phut_NoiHat,
    ROUND(AVG(ctc.SoPhutLienTinh), 2) AS TB_Phut_LienTinh,
    ROUND(AVG(ctc.SoPhutQuocTe),   2) AS TB_Phut_QuocTe,
    MAX(ctc.SoPhutNoiHat)             AS Max_NoiHat,
    MAX(ctc.SoPhutLienTinh)           AS Max_LienTinh,
    MAX(ctc.SoPhutQuocTe)             AS Max_QuocTe
FROM CHI_TIET_CUOC ctc
INNER JOIN THUE_BAO tb ON ctc.MaTB = tb.MaTB
INNER JOIN NHA_MANG nm ON tb.MaNM  = nm.MaNM
GROUP BY nm.TenVietTat, ctc.Thang, ctc.Nam
ORDER BY ctc.Nam DESC, ctc.Thang DESC;


-- ============================================================
-- CAU 9: Thue bao HOAT_DONG khong phat sinh hoa don thang nay
-- Ky thuat: LEFT JOIN + IS NULL + WHERE dieu kien phuc hop
-- Y nghia: Phat hien thue bao bi bo sot chua ghi so lieu cuoc
-- ============================================================
SELECT
    tb.MaTB,
    tb.SoDienThoai,
    kh.TenKH,
    nm.TenVietTat  AS NhaMang,
    tb.NgayLapDat,
    kv.TenKV       AS KhuVuc
FROM THUE_BAO     tb
INNER JOIN KHACH_HANG kh ON tb.MaKH = kh.MaKH
INNER JOIN NHA_MANG   nm ON tb.MaNM = nm.MaNM
INNER JOIN KHU_VUC    kv ON tb.MaKV = kv.MaKV
LEFT  JOIN HOA_DON    hd ON tb.MaTB = hd.MaTB
                         AND hd.Thang = EXTRACT(MONTH FROM SYSDATE)
                         AND hd.Nam   = EXTRACT(YEAR  FROM SYSDATE)
WHERE hd.MaHD      IS NULL
  AND tb.TrangThai =  'HOAT_DONG'
ORDER BY nm.TenVietTat, tb.SoDienThoai;


-- ============================================================
-- CAU 10: Bien phap xu ly da ap dung + KH chua co bien phap
-- Ky thuat: LEFT JOIN (thay the RIGHT JOIN) - de doc hon
-- Toi uu: Doi thu tu bang, dung LEFT JOIN thay RIGHT JOIN
-- Y nghia: Theo doi lich su va phat hien KH can xu ly khan
-- ============================================================
SELECT
    kh.MaKH,
    kh.TenKH,
    kh.SoDTLienLac,
    NVL(tb.SoDienThoai, '(chua co)')  AS SoDienThoai,
    NVL(bp.BienPhap,    'CHUA_CO')    AS BienPhap,
    bp.SoThangNo,
    bp.TongTienNo,
    bp.NgayApDung,
    NVL(bp.TrangThai,   'CHUA_XU_LY') AS TrangThaiBP,
    bp.KetQua,
    nv.HoTen                           AS NhanVienPhuTrach
FROM KHACH_HANG      kh
LEFT JOIN BIEN_PHAP_XU_LY bp ON kh.MaKH = bp.MaKH
LEFT JOIN THUE_BAO         tb ON bp.MaTB = tb.MaTB
LEFT JOIN NHAN_VIEN        nv ON bp.MaNV = nv.MaNV
ORDER BY bp.NgayApDung DESC NULLS LAST, kh.MaKH;


-- ============================================================
-- CAU 11: Danh sach noi can lap dat dien thoai theo khu vuc
-- Ky thuat: INNER JOIN + GROUP BY + COUNT + SUM CASE
-- Y nghia: Lap ke hoach trien khai ky thuat theo dia ban
-- ============================================================
SELECT
    kv.TenKV                AS KhuVuc,
    kv.LoaiKV,
    COUNT(dk.MaDK)          AS TongDonDangKy,
    SUM(CASE WHEN dk.TrangThai = 'CHO_XU_LY'     THEN 1 ELSE 0 END) AS ChoXuLy,
    SUM(CASE WHEN dk.TrangThai = 'DANG_KHAO_SAT' THEN 1 ELSE 0 END) AS DangKhaoSat,
    SUM(CASE WHEN dk.TrangThai = 'DA_LAP'         THEN 1 ELSE 0 END) AS DaLap,
    SUM(CASE WHEN dk.TrangThai = 'TU_CHOI'        THEN 1 ELSE 0 END) AS TuChoi,
    MIN(dk.NgayDangKy)      AS DonSomNhat,
    MAX(dk.NgayDangKy)      AS DonGanNhat
FROM KHU_VUC kv
INNER JOIN DANG_KY_LAP_DAT dk ON kv.MaKV = dk.MaKV
GROUP BY kv.TenKV, kv.LoaiKV
ORDER BY ChoXuLy DESC, TongDonDangKy DESC;


-- ============================================================
-- CAU 12: Nhan vien thu tien va hieu suat cong viec
-- Ky thuat: JOIN + GROUP BY + COUNT + SUM + HAVING
-- Y nghia: Danh gia hieu suat nhan vien phong thu ngan
-- ============================================================
SELECT
    nv.MaNV,
    nv.HoTen,
    nv.ChucVu,
    COUNT(tt.MaTT)              AS SoLanThu,
    SUM(tt.SoTienTT)            AS TongSoTienDaThu,
    ROUND(AVG(tt.SoTienTT), 0)  AS TrungBinhMotLan,
    MAX(tt.NgayTT)              AS LanThuGanNhat
FROM NHAN_VIEN nv
INNER JOIN THANH_TOAN tt ON nv.MaNV = tt.MaNV
GROUP BY nv.MaNV, nv.HoTen, nv.ChucVu
HAVING COUNT(tt.MaTT) > 0
ORDER BY TongSoTienDaThu DESC;


-- ============================================================
-- CAU 13: Phan tich cuoc phi theo goi dich vu
-- Ky thuat: JOIN + GROUP BY + SUM CASE (tinh ty le)
-- Y nghia: Bao cao hieu qua thu hoi cong no theo tung goi cuoc
-- ============================================================
SELECT
    gc.TenGoi,
    nm.TenVietTat               AS NhaMang,
    COUNT(hd.MaHD)              AS TongHoaDon,
    SUM(hd.TongTien)            AS TongDoanhThu,
    MIN(hd.TongTien)            AS ThapNhat,
    MAX(hd.TongTien)            AS CaoNhat,
    ROUND(AVG(hd.TongTien), 0)  AS TrungBinh,
    -- Ti le hoa don da thanh toan
    ROUND(
        SUM(CASE WHEN hd.TrangThaiHD = 'DA_TT' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(hd.MaHD), 1
    )                           AS PhanTram_DaTT
FROM HOA_DON   hd
INNER JOIN THUE_BAO tb ON hd.MaTB  = tb.MaTB
INNER JOIN GOI_CUOC gc ON tb.MaGoi = gc.MaGoi
INNER JOIN NHA_MANG nm ON tb.MaNM  = nm.MaNM
GROUP BY gc.TenGoi, nm.TenVietTat
ORDER BY TongDoanhThu DESC;


-- ============================================================
-- CAU 14: KH co hoa don QUA_HAN nhung CHUA duoc xu ly
-- Ky thuat: LEFT JOIN (pre-aggregate) + NOT EXISTS + HAVING
-- Toi uu: Thay correlated subquery bang LEFT JOIN GROUP BY
-- Y nghia: Danh sach uu tien nhac no thu cong khan cap
-- ============================================================
SELECT
    kh.MaKH,
    kh.TenKH,
    kh.SoDTLienLac,
    tb.SoDienThoai,
    COUNT(hd.MaHD)                          AS SoHoaDonQuaHan,
    SUM(hd.TongTien - NVL(tt_agg.DaTT, 0)) AS TongTienConNo,
    MIN(hd.HanThanhToan)                    AS HanTTSomNhat
FROM HOA_DON     hd
INNER JOIN THUE_BAO   tb     ON hd.MaTB  = tb.MaTB
INNER JOIN KHACH_HANG kh     ON tb.MaKH  = kh.MaKH
LEFT  JOIN (
    -- Pre-aggregate thanh toan (1 lan duy nhat)
    SELECT MaHD, SUM(SoTienTT) AS DaTT
    FROM   THANH_TOAN
    GROUP  BY MaHD
) tt_agg ON hd.MaHD = tt_agg.MaHD
WHERE hd.TrangThaiHD = 'QUA_HAN'
  AND NOT EXISTS (
      -- NOT EXISTS hieu nang tot hon NOT IN khi co NULL
      SELECT 1 FROM BIEN_PHAP_XU_LY bp
      WHERE  bp.MaKH     = kh.MaKH
        AND  bp.TrangThai = 'CHO_XU_LY'
  )
GROUP BY kh.MaKH, kh.TenKH, kh.SoDTLienLac, tb.SoDienThoai
HAVING COUNT(hd.MaHD) >= 2
ORDER BY TongTienConNo DESC;


-- ============================================================
-- CAU 15: So sanh so phut goi thang nay vs thang truoc
-- Ky thuat: LEFT JOIN 1 lan (thay 3 correlated subquery)
-- Toi uu: Join bang thang truoc 1 lan -> giam 2/3 so lan quet
-- Y nghia: Theo doi xu huong tieu dung de du bao doanh thu
-- ============================================================
SELECT
    tb.SoDienThoai,
    kh.TenKH,
    ctc.Thang,
    ctc.Nam,
    -- Thang nay
    ctc.SoPhutNoiHat                          AS PhutNH_ThangNay,
    ctc.SoPhutLienTinh                        AS PhutLT_ThangNay,
    ctc.SoPhutQuocTe                          AS PhutQT_ThangNay,
    -- Thang truoc (JOIN 1 lan, lay 3 cot cung luc)
    ctc_truoc.SoPhutNoiHat                    AS PhutNH_ThangTruoc,
    ctc_truoc.SoPhutLienTinh                  AS PhutLT_ThangTruoc,
    ctc_truoc.SoPhutQuocTe                    AS PhutQT_ThangTruoc,
    -- Chenh lech (+ tang / - giam)
    ctc.SoPhutNoiHat   - NVL(ctc_truoc.SoPhutNoiHat,   0) AS ChenhlNH,
    ctc.SoPhutLienTinh - NVL(ctc_truoc.SoPhutLienTinh, 0) AS ChenhlLT,
    ctc.SoPhutQuocTe   - NVL(ctc_truoc.SoPhutQuocTe,   0) AS ChenhlQT
FROM CHI_TIET_CUOC ctc
INNER JOIN THUE_BAO    tb ON ctc.MaTB = tb.MaTB
INNER JOIN KHACH_HANG  kh ON tb.MaKH  = kh.MaKH
-- Join toi bang thang truoc chi 1 lan
LEFT  JOIN CHI_TIET_CUOC ctc_truoc
       ON  ctc_truoc.MaTB  = ctc.MaTB
      AND  ctc_truoc.Nam   = CASE WHEN ctc.Thang = 1
                                  THEN ctc.Nam - 1 ELSE ctc.Nam END
      AND  ctc_truoc.Thang = CASE WHEN ctc.Thang = 1
                                  THEN 12 ELSE ctc.Thang - 1 END
WHERE ctc.Thang = EXTRACT(MONTH FROM SYSDATE)
  AND ctc.Nam   = EXTRACT(YEAR  FROM SYSDATE)
ORDER BY kh.TenKH;
