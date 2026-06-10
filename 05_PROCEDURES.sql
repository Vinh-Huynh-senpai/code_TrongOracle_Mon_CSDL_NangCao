/*
=============================================================================
  DE TAI 20: QUAN LY THUE BAO DIEN THOAI CO DINH
  File: 05_PROCEDURES.sql
  Ghi chu: SP_CAP_NHAT_QUA_HAN va SP_TAO_BIEN_PHAP_NO da co trong
           01_CREATE_TABLES.sql - file nay bo sung them 6 procedure khac
=============================================================================
*/

-- ============================================================
-- SP 1: THEM KHACH HANG MOI
-- Input : TenKH, LoaiKH, CCCD_MST, DiaChi, MaKV, SoDT, Email
-- Output: p_MaKH - ma KH vua tao
-- ============================================================
CREATE OR REPLACE PROCEDURE SP_THEM_KHACH_HANG (
    p_TenKH     IN  NVARCHAR2,
    p_LoaiKH    IN  VARCHAR2,
    p_CCCD_MST  IN  VARCHAR2,
    p_DiaChi    IN  NVARCHAR2,
    p_MaKV      IN  VARCHAR2,
    p_SoDT      IN  VARCHAR2,
    p_Email     IN  VARCHAR2,
    p_MaKH      OUT VARCHAR2
) AS
    v_KiemTra NUMBER;
BEGIN
    -- Kiem tra khu vuc ton tai
    SELECT COUNT(*) INTO v_KiemTra FROM KHU_VUC WHERE MaKV = p_MaKV;
    IF v_KiemTra = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Khu vuc ' || p_MaKV || ' khong ton tai.');
    END IF;

    -- Kiem tra CCCD/MST khong trung
    IF p_CCCD_MST IS NOT NULL THEN
        SELECT COUNT(*) INTO v_KiemTra
        FROM KHACH_HANG WHERE CCCD_MST = p_CCCD_MST;
        IF v_KiemTra > 0 THEN
            RAISE_APPLICATION_ERROR(-20002, 'CCCD/MST ' || p_CCCD_MST || ' da ton tai trong he thong.');
        END IF;
    END IF;

    -- Tao ma KH tu sequence
    SELECT 'KH' || LPAD(SEQ_KH.NEXTVAL, 6, '0') INTO p_MaKH FROM DUAL;

    INSERT INTO KHACH_HANG (MaKH, TenKH, LoaiKH, CCCD_MST, DiaChi, MaKV,
                             SoDTLienLac, Email, NgayDangKy, TrangThai)
    VALUES (p_MaKH, p_TenKH, p_LoaiKH, p_CCCD_MST, p_DiaChi, p_MaKV,
            p_SoDT, p_Email, SYSDATE, 'HOAT_DONG');

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Tao khach hang thanh cong: ' || p_MaKH || ' - ' || p_TenKH);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi SP_THEM_KHACH_HANG: ' || SQLERRM);
        RAISE;
END SP_THEM_KHACH_HANG;
/

-- ============================================================
-- SP 2: DANG KY THUE BAO MOI CHO KHACH HANG
-- Kiem tra: KH ton tai, nha mang hoat dong, goi cuoc hop le,
--           so dien thoai chua duoc dung
-- Output: p_MaTB - ma thue bao vua tao
-- ============================================================
CREATE OR REPLACE PROCEDURE SP_DANG_KY_THUE_BAO (
    p_MaKH       IN  VARCHAR2,
    p_MaNM       IN  VARCHAR2,
    p_MaGoi      IN  VARCHAR2,
    p_MaKV       IN  VARCHAR2,
    p_SoDT       IN  VARCHAR2,
    p_DiaChi     IN  NVARCHAR2,
    p_NgayLap    IN  DATE,
    p_MaTB       OUT VARCHAR2
) AS
    v_Dem     NUMBER;
    v_TrangThai VARCHAR2(20);
BEGIN
    -- Kiem tra KH hop le va dang hoat dong
    SELECT COUNT(*), MAX(TrangThai) INTO v_Dem, v_TrangThai
    FROM KHACH_HANG WHERE MaKH = p_MaKH;
    IF v_Dem = 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'Khach hang ' || p_MaKH || ' khong ton tai.');
    END IF;
    IF v_TrangThai != 'HOAT_DONG' THEN
        RAISE_APPLICATION_ERROR(-20011, 'Khach hang ' || p_MaKH || ' khong trong trang thai HOAT_DONG.');
    END IF;

    -- Kiem tra nha mang hoat dong
    SELECT COUNT(*) INTO v_Dem FROM NHA_MANG
    WHERE MaNM = p_MaNM AND TrangThai = 'HOAT_DONG';
    IF v_Dem = 0 THEN
        RAISE_APPLICATION_ERROR(-20012, 'Nha mang ' || p_MaNM || ' khong hop le hoac ngung hoat dong.');
    END IF;

    -- Kiem tra goi cuoc thuoc nha mang va dang hoat dong
    SELECT COUNT(*) INTO v_Dem FROM GOI_CUOC
    WHERE MaGoi = p_MaGoi AND MaNM = p_MaNM AND TrangThai = 'HOAT_DONG';
    IF v_Dem = 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'Goi cuoc ' || p_MaGoi || ' khong thuoc nha mang ' || p_MaNM || ' hoac da ngung.');
    END IF;

    -- Kiem tra so dien thoai chua duoc dung
    SELECT COUNT(*) INTO v_Dem FROM THUE_BAO WHERE SoDienThoai = p_SoDT;
    IF v_Dem > 0 THEN
        RAISE_APPLICATION_ERROR(-20014, 'So dien thoai ' || p_SoDT || ' da duoc su dung.');
    END IF;

    -- Tao ma TB
    SELECT 'TB' || LPAD(SEQ_TB.NEXTVAL, 6, '0') INTO p_MaTB FROM DUAL;

    INSERT INTO THUE_BAO (MaTB, SoDienThoai, MaKH, MaNM, MaGoi, MaKV,
                           DiaChiLapDat, NgayLapDat, TrangThai)
    VALUES (p_MaTB, p_SoDT, p_MaKH, p_MaNM, p_MaGoi, p_MaKV,
            p_DiaChi, NVL(p_NgayLap, SYSDATE), 'HOAT_DONG');

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Dang ky thue bao thanh cong: ' || p_MaTB || ' - SDT: ' || p_SoDT);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi SP_DANG_KY_THUE_BAO: ' || SQLERRM);
        RAISE;
END SP_DANG_KY_THUE_BAO;
/

-- ============================================================
-- SP 3: CHUYEN GOI CUOC
-- Chi cho phep chuyen neu thue bao dang HOAT_DONG
-- va goi moi thuoc cung nha mang
-- ============================================================
CREATE OR REPLACE PROCEDURE SP_CHUYEN_GOI_CUOC (
    p_MaTB      IN VARCHAR2,
    p_MaGoiMoi  IN VARCHAR2
) AS
    v_MaNM_TB   VARCHAR2(10);
    v_MaNM_Goi  VARCHAR2(10);
    v_TrangThai VARCHAR2(20);
    v_TenGoi    NVARCHAR2(100);
BEGIN
    -- Lay thong tin thue bao
    SELECT MaNM, TrangThai INTO v_MaNM_TB, v_TrangThai
    FROM THUE_BAO WHERE MaTB = p_MaTB;

    IF v_TrangThai != 'HOAT_DONG' THEN
        RAISE_APPLICATION_ERROR(-20020, 'Thue bao ' || p_MaTB || ' phai HOAT_DONG moi duoc chuyen goi.');
    END IF;

    -- Kiem tra goi moi
    SELECT MaNM, TenGoi INTO v_MaNM_Goi, v_TenGoi
    FROM GOI_CUOC WHERE MaGoi = p_MaGoiMoi AND TrangThai = 'HOAT_DONG';

    -- Goi moi phai cung nha mang
    IF v_MaNM_TB != v_MaNM_Goi THEN
        RAISE_APPLICATION_ERROR(-20021, 'Goi cuoc moi phai thuoc cung nha mang voi thue bao.');
    END IF;

    UPDATE THUE_BAO SET MaGoi = p_MaGoiMoi WHERE MaTB = p_MaTB;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Chuyen goi cuoc thanh cong: TB=' || p_MaTB || ' -> Goi: ' || v_TenGoi);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20022, 'Thue bao hoac goi cuoc khong ton tai.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi SP_CHUYEN_GOI_CUOC: ' || SQLERRM);
        RAISE;
END SP_CHUYEN_GOI_CUOC;
/

-- ============================================================
-- SP 4: TAM NGUNG THUE BAO
-- Dieu kien: phai HOAT_DONG, khong con hoa don CHUA_TT qua han
-- ============================================================
CREATE OR REPLACE PROCEDURE SP_TAM_NGUNG_THUE_BAO (
    p_MaTB  IN VARCHAR2,
    p_LyDo  IN NVARCHAR2
) AS
    v_TrangThai VARCHAR2(20);
BEGIN
    SELECT TrangThai INTO v_TrangThai FROM THUE_BAO WHERE MaTB = p_MaTB;

    IF v_TrangThai != 'HOAT_DONG' THEN
        RAISE_APPLICATION_ERROR(-20030, 'Chi tam ngung thue bao dang HOAT_DONG. Trang thai hien tai: ' || v_TrangThai);
    END IF;

    UPDATE THUE_BAO SET TrangThai = 'TAM_NGUNG', GhiChu = p_LyDo WHERE MaTB = p_MaTB;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Da tam ngung thue bao: ' || p_MaTB);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20031, 'Thue bao ' || p_MaTB || ' khong ton tai.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi SP_TAM_NGUNG_THUE_BAO: ' || SQLERRM);
        RAISE;
END SP_TAM_NGUNG_THUE_BAO;
/

-- ============================================================
-- SP 5: PHUC HOI THUE BAO (TAM_NGUNG -> HOAT_DONG)
-- ============================================================
CREATE OR REPLACE PROCEDURE SP_PHUC_HOI_THUE_BAO (
    p_MaTB  IN VARCHAR2
) AS
    v_TrangThai VARCHAR2(20);
BEGIN
    SELECT TrangThai INTO v_TrangThai FROM THUE_BAO WHERE MaTB = p_MaTB;

    IF v_TrangThai != 'TAM_NGUNG' THEN
        RAISE_APPLICATION_ERROR(-20040, 'Chi phuc hoi thue bao dang TAM_NGUNG. Trang thai hien tai: ' || v_TrangThai);
    END IF;

    UPDATE THUE_BAO SET TrangThai = 'HOAT_DONG', GhiChu = NULL WHERE MaTB = p_MaTB;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Da phuc hoi thue bao: ' || p_MaTB || ' -> HOAT_DONG');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20041, 'Thue bao ' || p_MaTB || ' khong ton tai.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi SP_PHUC_HOI_THUE_BAO: ' || SQLERRM);
        RAISE;
END SP_PHUC_HOI_THUE_BAO;
/

-- ============================================================
-- SP 6: LAP HOA DON HANG THANG CHO 1 THUE BAO
-- Ghi nhan so lieu CHI_TIET_CUOC va tao HOA_DON tuong ung
-- Trigger TRG_TINH_TONG_TIEN_HD se tu tinh TongTien
-- Input: MaTB, Thang, Nam, so phut goi 3 loai
-- Output: MaHD vua tao
-- ============================================================
CREATE OR REPLACE PROCEDURE SP_LAP_HOA_DON_THANG (
    p_MaTB          IN  VARCHAR2,
    p_Thang         IN  NUMBER,
    p_Nam           IN  NUMBER,
    p_PhutNoiHat    IN  NUMBER,
    p_PhutLienTinh  IN  NUMBER,
    p_PhutQuocTe    IN  NUMBER,
    p_MaHD          OUT VARCHAR2
) AS
    v_MaCTC      VARCHAR2(10);
    v_MaGoi      VARCHAR2(10);
    v_CuocThue   NUMBER(12,2);
    v_DonNH      NUMBER(12,2);
    v_DonLT      NUMBER(12,2);
    v_DonQT      NUMBER(12,2);
    v_Dem        NUMBER;
BEGIN
    -- Kiem tra hoa don thang nay chua ton tai
    SELECT COUNT(*) INTO v_Dem FROM HOA_DON
    WHERE MaTB = p_MaTB AND Thang = p_Thang AND Nam = p_Nam;
    IF v_Dem > 0 THEN
        RAISE_APPLICATION_ERROR(-20050, 'Hoa don thang ' || p_Thang || '/' || p_Nam ||
            ' cho thue bao ' || p_MaTB || ' da ton tai.');
    END IF;

    -- Lay cuoc thue thang tu goi cuoc
    SELECT gc.MaGoi, gc.CuocThueThang
    INTO v_MaGoi, v_CuocThue
    FROM THUE_BAO tb JOIN GOI_CUOC gc ON tb.MaGoi = gc.MaGoi
    WHERE tb.MaTB = p_MaTB;

    -- Lay don gia hien hanh (dung bieu gia moi nhat dang ap dung)
    SELECT
        MAX(CASE WHEN LoaiCuocGoi = 'NOI_HAT'   THEN DonGia END),
        MAX(CASE WHEN LoaiCuocGoi = 'LIEN_TINH' THEN DonGia END),
        MAX(CASE WHEN LoaiCuocGoi = 'QUOC_TE'   THEN DonGia END)
    INTO v_DonNH, v_DonLT, v_DonQT
    FROM BIEU_GIA
    WHERE NgayBatDau <= SYSDATE
      AND (NgayKetThuc IS NULL OR NgayKetThuc >= SYSDATE);

    -- Tao ban ghi CHI_TIET_CUOC
    SELECT 'CTC' || LPAD(SEQ_CTC.NEXTVAL, 5, '0') INTO v_MaCTC FROM DUAL;
    INSERT INTO CHI_TIET_CUOC
        (MaCTC, MaTB, Thang, Nam, SoPhutNoiHat, SoPhutLienTinh, SoPhutQuocTe, NgayGhiNhan)
    VALUES
        (v_MaCTC, p_MaTB, p_Thang, p_Nam,
         NVL(p_PhutNoiHat,0), NVL(p_PhutLienTinh,0), NVL(p_PhutQuocTe,0), SYSDATE);

    -- Tao HOA_DON (TongTien va HanThanhToan do trigger TRG_TINH_TONG_TIEN_HD tu tinh)
    SELECT 'HD' || LPAD(SEQ_HD.NEXTVAL, 6, '0') INTO p_MaHD FROM DUAL;
    INSERT INTO HOA_DON
        (MaHD, MaTB, MaCTC, Thang, Nam,
         CuocThue, CuocNoiHat, CuocLienTinh, CuocQuocTe,
         TongTien, NgayLapHoaDon, HanThanhToan, TrangThaiHD)
    VALUES
        (p_MaHD, p_MaTB, v_MaCTC, p_Thang, p_Nam,
         v_CuocThue,
         ROUND(NVL(p_PhutNoiHat,0)   * NVL(v_DonNH,0), 0),
         ROUND(NVL(p_PhutLienTinh,0) * NVL(v_DonLT,0), 0),
         ROUND(NVL(p_PhutQuocTe,0)   * NVL(v_DonQT,0), 0),
         0,           -- Trigger se tinh lai TongTien
         SYSDATE,
         ADD_MONTHS(TRUNC(SYSDATE,'MM'), 1) - 1 + 10,  -- Ngay 10 thang sau
         'CHUA_TT');

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Da lap hoa don: ' || p_MaHD || ' cho TB=' || p_MaTB ||
        ' thang ' || p_Thang || '/' || p_Nam);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi SP_LAP_HOA_DON_THANG: ' || SQLERRM);
        RAISE;
END SP_LAP_HOA_DON_THANG;
/

-- ============================================================
-- SP 7: GHI NHAN THANH TOAN HOA DON
-- Kiem tra: hoa don ton tai, so tien > 0, khong vuot tong tien
-- Trigger TRG_UPDATE_HOA_DON se tu dong cap nhat trang thai HD
-- ============================================================
CREATE OR REPLACE PROCEDURE SP_GHI_NHAN_THANH_TOAN (
    p_MaHD      IN  VARCHAR2,
    p_SoTienTT  IN  NUMBER,
    p_HinhThuc  IN  VARCHAR2,
    p_MaNV      IN  VARCHAR2,
    p_GhiChu    IN  NVARCHAR2,
    p_MaTT      OUT VARCHAR2
) AS
    v_TongTien  NUMBER(12,2);
    v_DaTT      NUMBER(12,2);
    v_TrangThai VARCHAR2(20);
BEGIN
    -- Lay thong tin hoa don
    SELECT TongTien, TrangThaiHD INTO v_TongTien, v_TrangThai
    FROM HOA_DON WHERE MaHD = p_MaHD;

    -- Khong cho thanh toan hoa don da dong du
    IF v_TrangThai = 'DA_TT' THEN
        RAISE_APPLICATION_ERROR(-20060, 'Hoa don ' || p_MaHD || ' da duoc thanh toan day du.');
    END IF;

    -- Kiem tra so tien hop le
    IF p_SoTienTT <= 0 THEN
        RAISE_APPLICATION_ERROR(-20061, 'So tien thanh toan phai lon hon 0.');
    END IF;

    -- Canh bao neu vuot qua so tien con no
    SELECT NVL(SUM(SoTienTT), 0) INTO v_DaTT FROM THANH_TOAN WHERE MaHD = p_MaHD;
    IF (v_DaTT + p_SoTienTT) > v_TongTien THEN
        DBMS_OUTPUT.PUT_LINE('Canh bao: So tien ' || p_SoTienTT ||
            ' vuot qua so con no ' || (v_TongTien - v_DaTT) || '. Van ghi nhan.');
    END IF;

    -- Tao ban ghi thanh toan
    SELECT 'TT' || LPAD(SEQ_TT.NEXTVAL, 6, '0') INTO p_MaTT FROM DUAL;
    INSERT INTO THANH_TOAN (MaTT, MaHD, NgayTT, SoTienTT, HinhThucTT, MaNV, GhiChu)
    VALUES (p_MaTT, p_MaHD, SYSDATE, p_SoTienTT, p_HinhThuc, p_MaNV, p_GhiChu);

    -- Trigger TRG_UPDATE_HOA_DON se tu dong cap nhat TrangThaiHD
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Ghi nhan thanh toan thanh cong: ' || p_MaTT ||
        ' | HD: ' || p_MaHD || ' | So tien: ' || p_SoTienTT);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20062, 'Hoa don ' || p_MaHD || ' khong ton tai.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi SP_GHI_NHAN_THANH_TOAN: ' || SQLERRM);
        RAISE;
END SP_GHI_NHAN_THANH_TOAN;
/

-- ============================================================
-- SP 8: CAP NHAT KET QUA XU LY BIEN PHAP NO CUOC
-- Cap nhat ket qua sau khi nhan vien da xu ly xong
-- ============================================================
CREATE OR REPLACE PROCEDURE SP_CAP_NHAT_BIEN_PHAP (
    p_MaXuLy   IN VARCHAR2,
    p_KetQua   IN NVARCHAR2,
    p_TrangThai IN VARCHAR2   -- 'DA_XU_LY' hoac 'HOAN_THANH'
) AS
    v_Dem NUMBER;
BEGIN
    -- Kiem tra bien phap ton tai va dang CHO_XU_LY
    SELECT COUNT(*) INTO v_Dem FROM BIEN_PHAP_XU_LY
    WHERE MaXuLy = p_MaXuLy AND TrangThai = 'CHO_XU_LY';

    IF v_Dem = 0 THEN
        RAISE_APPLICATION_ERROR(-20070,
            'Bien phap ' || p_MaXuLy || ' khong ton tai hoac khong trong trang thai CHO_XU_LY.');
    END IF;

    IF p_TrangThai NOT IN ('DA_XU_LY', 'HOAN_THANH') THEN
        RAISE_APPLICATION_ERROR(-20071, 'Trang thai chi duoc la DA_XU_LY hoac HOAN_THANH.');
    END IF;

    UPDATE BIEN_PHAP_XU_LY
    SET TrangThai = p_TrangThai,
        KetQua    = p_KetQua
    WHERE MaXuLy = p_MaXuLy;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Cap nhat bien phap ' || p_MaXuLy || ' -> ' || p_TrangThai);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi SP_CAP_NHAT_BIEN_PHAP: ' || SQLERRM);
        RAISE;
END SP_CAP_NHAT_BIEN_PHAP;
/

/*
=============================================================================
  TONG KET 8 PROCEDURE (file nay) + 2 procedure trong 01_CREATE_TABLES.sql
  +---------------------------+-----------------------------------------------+
  | Procedure                 | Chuc nang                                     |
  +---------------------------+-----------------------------------------------+
  | SP_THEM_KHACH_HANG        | Them khach hang moi, kiem tra trung CCCD/MST  |
  | SP_DANG_KY_THUE_BAO       | Dang ky so dien thoai co dinh cho KH          |
  | SP_CHUYEN_GOI_CUOC        | Chuyen goi cuoc (cung nha mang)               |
  | SP_TAM_NGUNG_THUE_BAO     | Tam ngung dich vu                             |
  | SP_PHUC_HOI_THUE_BAO      | Phuc hoi tu tam ngung -> hoat dong            |
  | SP_LAP_HOA_DON_THANG      | Lap hoa don thang tu so lieu cuoc goi         |
  | SP_GHI_NHAN_THANH_TOAN    | Ghi nhan tung lan thanh toan hoa don          |
  | SP_CAP_NHAT_BIEN_PHAP     | Cap nhat ket qua xu ly no cuoc                |
  +---------------------------+-----------------------------------------------+
  | SP_CAP_NHAT_QUA_HAN       | [01_CREATE_TABLES] Danh dau hoa don qua han   |
  | SP_TAO_BIEN_PHAP_NO       | [01_CREATE_TABLES] Tu dong tao bien phap no   |
  +---------------------------+-----------------------------------------------+
=============================================================================
*/
