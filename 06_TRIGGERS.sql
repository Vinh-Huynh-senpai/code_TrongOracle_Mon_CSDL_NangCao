/*
=============================================================================
  DE TAI 20: QUAN LY THUE BAO DIEN THOAI CO DINH
  File: 06_TRIGGERS.sql
  Ghi chu: 2 trigger co ban (TRG_UPDATE_HOA_DON, TRG_TINH_TONG_TIEN_HD)
           da co trong 01_CREATE_TABLES.sql.
           File nay bo sung 5 trigger nghiep vu quan trong them.
=============================================================================
*/

-- ============================================================
-- TRIGGER 3: Kiem tra du lieu truoc khi INSERT/UPDATE THUE_BAO
-- Bao ve: so dien thoai phai dung dinh dang Viet Nam,
--         ngay ket thuc phai sau ngay lap dat
-- ============================================================
CREATE OR REPLACE TRIGGER TRG_KIEM_TRA_THUE_BAO
BEFORE INSERT OR UPDATE ON THUE_BAO
FOR EACH ROW
BEGIN
    -- Kiem tra dinh dang so dien thoai co dinh Viet Nam
    -- Co dinh: 02x.xxxx.xxxx (10-11 so, bat dau 02)
    IF :NEW.SoDienThoai IS NOT NULL THEN
        IF NOT REGEXP_LIKE(:NEW.SoDienThoai, '^(02[0-9]{8,9}|0[3-9][0-9]{8})$') THEN
            RAISE_APPLICATION_ERROR(-20100,
                'So dien thoai "' || :NEW.SoDienThoai ||
                '" khong dung dinh dang Viet Nam (VD: 02812345678).');
        END IF;
    END IF;

    -- Kiem tra NgayKetThuc >= NgayLapDat (neu co)
    IF :NEW.NgayKetThuc IS NOT NULL AND :NEW.NgayKetThuc < :NEW.NgayLapDat THEN
        RAISE_APPLICATION_ERROR(-20101,
            'NgayKetThuc phai lon hon hoac bang NgayLapDat.');
    END IF;

    -- Khi cham dut thue bao, tu dong gan NgayKetThuc
    IF :NEW.TrangThai = 'CHAM_DUT' AND :NEW.NgayKetThuc IS NULL THEN
        :NEW.NgayKetThuc := SYSDATE;
    END IF;
END;
/

-- ============================================================
-- TRIGGER 4: Kiem tra truoc khi INSERT thanh toan
-- Bao ve: hoa don phai ton tai va chua dong du,
--         so tien phai hop le, hinh thuc hop le
-- ============================================================
CREATE OR REPLACE TRIGGER TRG_KIEM_TRA_THANH_TOAN
BEFORE INSERT ON THANH_TOAN
FOR EACH ROW
DECLARE
    v_TrangThai HOA_DON.TrangThaiHD%TYPE;
    v_TongTien  HOA_DON.TongTien%TYPE;
    v_DaTT      NUMBER(14,2);
BEGIN
    -- Lay trang thai hoa don
    BEGIN
        SELECT TrangThaiHD, TongTien
        INTO   v_TrangThai, v_TongTien
        FROM   HOA_DON WHERE MaHD = :NEW.MaHD;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20110, 'Hoa don ' || :NEW.MaHD || ' khong ton tai.');
    END;

    -- Khong cho thanh toan hoa don da dong du
    IF v_TrangThai = 'DA_TT' THEN
        RAISE_APPLICATION_ERROR(-20111,
            'Hoa don ' || :NEW.MaHD || ' da duoc thanh toan day du, khong can them.');
    END IF;

    -- So tien phai > 0
    IF :NEW.SoTienTT <= 0 THEN
        RAISE_APPLICATION_ERROR(-20112, 'So tien thanh toan phai lon hon 0.');
    END IF;

    -- Gan NgayTT mac dinh la SYSDATE neu khong truyen
    IF :NEW.NgayTT IS NULL THEN
        :NEW.NgayTT := SYSDATE;
    END IF;
END;
/

-- ============================================================
-- TRIGGER 5: Tu dong cap nhat TrangThai KHACH_HANG
-- Khi TAT CA thue bao cua KH chuyen sang CHAM_DUT
-- -> tu dong set TrangThai KH = 'CHAM_DUT'
-- Nguoc lai, neu co bat ky TB nao HOAT_DONG -> KH = 'HOAT_DONG'
-- ============================================================
CREATE OR REPLACE TRIGGER TRG_CAP_NHAT_TRANG_THAI_KH
AFTER UPDATE OF TrangThai ON THUE_BAO
FOR EACH ROW
DECLARE
    v_SoTBHoatDong NUMBER;
    v_SoTBTongCong NUMBER;
BEGIN
    -- Chi xu ly khi trang thai thay doi
    IF :OLD.TrangThai = :NEW.TrangThai THEN RETURN; END IF;

    -- Dem so thue bao theo trang thai cua KH nay
    SELECT
        COUNT(CASE WHEN TrangThai = 'HOAT_DONG' THEN 1 END),
        COUNT(*)
    INTO v_SoTBHoatDong, v_SoTBTongCong
    FROM THUE_BAO WHERE MaKH = :NEW.MaKH;

    IF v_SoTBHoatDong > 0 THEN
        -- Con it nhat 1 thue bao hoat dong -> KH HOAT_DONG
        UPDATE KHACH_HANG SET TrangThai = 'HOAT_DONG'
        WHERE MaKH = :NEW.MaKH AND TrangThai != 'HOAT_DONG';
    ELSIF v_SoTBTongCong > 0 AND v_SoTBHoatDong = 0 THEN
        -- Tat ca thue bao da cham dut/cat dich vu -> KH CHAM_DUT
        UPDATE KHACH_HANG SET TrangThai = 'CHAM_DUT'
        WHERE MaKH = :NEW.MaKH;
    END IF;
END;
/

-- ============================================================
-- TRIGGER 6: Kiem tra truoc khi INSERT hoa don
-- Bao ve: thang/nam hop le, khong lap hoa don tuong lai,
--         thue bao phai dang hoat dong
-- ============================================================
CREATE OR REPLACE TRIGGER TRG_KIEM_TRA_HOA_DON
BEFORE INSERT ON HOA_DON
FOR EACH ROW
DECLARE
    v_TrangThaiTB VARCHAR2(20);
    v_ThangHienTai NUMBER;
    v_NamHienTai   NUMBER;
BEGIN
    v_ThangHienTai := EXTRACT(MONTH FROM SYSDATE);
    v_NamHienTai   := EXTRACT(YEAR  FROM SYSDATE);

    -- Khong cho lap hoa don cho thang tuong lai
    IF :NEW.Nam > v_NamHienTai OR
       (:NEW.Nam = v_NamHienTai AND :NEW.Thang > v_ThangHienTai) THEN
        RAISE_APPLICATION_ERROR(-20120,
            'Khong duoc lap hoa don cho thang tuong lai (' ||
            :NEW.Thang || '/' || :NEW.Nam || ').');
    END IF;

    -- Kiem tra thue bao dang hoat dong
    BEGIN
        SELECT TrangThai INTO v_TrangThaiTB
        FROM THUE_BAO WHERE MaTB = :NEW.MaTB;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20121, 'Thue bao ' || :NEW.MaTB || ' khong ton tai.');
    END;

    IF v_TrangThaiTB NOT IN ('HOAT_DONG', 'TAM_NGUNG') THEN
        RAISE_APPLICATION_ERROR(-20122,
            'Thue bao ' || :NEW.MaTB || ' da CHAM_DUT/CAT_DV, khong the lap hoa don.');
    END IF;

    -- Gan MaHD mac dinh neu chua co (dung sequence)
    IF :NEW.MaHD IS NULL THEN
        SELECT 'HD' || LPAD(SEQ_HD.NEXTVAL, 6, '0') INTO :NEW.MaHD FROM DUAL;
    END IF;
END;
/

-- ============================================================
-- TRIGGER 7: Kiem tra truoc khi INSERT dang ky lap dat
-- Bao ve: NgayLapDuKien phai trong tuong lai,
--         khong cho dang ky trung dia chi + khu vuc da co
-- ============================================================
CREATE OR REPLACE TRIGGER TRG_KIEM_TRA_DANG_KY
BEFORE INSERT ON DANG_KY_LAP_DAT
FOR EACH ROW
DECLARE
    v_Dem NUMBER;
BEGIN
    -- NgayLapDuKien phai trong tuong lai (neu co)
    IF :NEW.NgayLapDuKien IS NOT NULL AND
       TRUNC(:NEW.NgayLapDuKien) <= TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20130,
            'NgayLapDuKien phai la ngay trong tuong lai.');
    END IF;

    -- Canh bao trung dia chi trong cung khu vuc dang cho xu ly
    SELECT COUNT(*) INTO v_Dem
    FROM DANG_KY_LAP_DAT
    WHERE MaKV     = :NEW.MaKV
      AND DiaChi   = :NEW.DiaChi
      AND TrangThai IN ('CHO_XU_LY', 'DANG_KHAO_SAT');

    IF v_Dem > 0 THEN
        -- Chi canh bao, khong chan (co the la dang ky lan 2 hop le)
        DBMS_OUTPUT.PUT_LINE('CANH BAO: Dia chi "' || :NEW.DiaChi ||
            '" trong khu vuc ' || :NEW.MaKV ||
            ' da co don dang ky dang xu ly. Kiem tra truoc khi tiep nhan.');
    END IF;

    -- Gan MaDK tu dong neu chua co
    IF :NEW.MaDK IS NULL THEN
        SELECT 'DK' || LPAD(SEQ_DKLD.NEXTVAL, 6, '0') INTO :NEW.MaDK FROM DUAL;
    END IF;
END;
/

-- ============================================================
-- Kiem tra tat ca trigger da tao
-- ============================================================
SELECT
    TRIGGER_NAME,
    TRIGGER_TYPE,
    TRIGGERING_EVENT,
    TABLE_NAME,
    STATUS
FROM USER_TRIGGERS
WHERE TRIGGER_NAME IN (
    'TRG_UPDATE_HOA_DON',
    'TRG_TINH_TONG_TIEN_HD',
    'TRG_KIEM_TRA_THUE_BAO',
    'TRG_KIEM_TRA_THANH_TOAN',
    'TRG_CAP_NHAT_TRANG_THAI_KH',
    'TRG_KIEM_TRA_HOA_DON',
    'TRG_KIEM_TRA_DANG_KY'
)
ORDER BY TABLE_NAME, TRIGGER_TYPE;

/*
=============================================================================
  TONG KET 7 TRIGGER
  +-------------------------------+----------+-------------+-------------------+
  | Trigger                       | Thoi diem| Bang        | Chuc nang         |
  +-------------------------------+----------+-------------+-------------------+
  | TRG_TINH_TONG_TIEN_HD [*]     | BEF INS  | HOA_DON     | Tu tinh TongTien  |
  | TRG_KIEM_TRA_HOA_DON          | BEF INS  | HOA_DON     | KT thang/TB HopLe |
  | TRG_KIEM_TRA_THUE_BAO         | BEF I/U  | THUE_BAO    | KT SoDT, ngay     |
  | TRG_CAP_NHAT_TRANG_THAI_KH    | AFT UPD  | THUE_BAO    | Dong bo TrangThai |
  | TRG_KIEM_TRA_THANH_TOAN       | BEF INS  | THANH_TOAN  | KT HD, so tien    |
  | TRG_UPDATE_HOA_DON [*]        | AFT INS  | THANH_TOAN  | Cap nhat TrangThai|
  | TRG_KIEM_TRA_DANG_KY          | BEF INS  | DANG_KY_... | KT ngay, trung DC |
  +-------------------------------+----------+-------------+-------------------+
  [*] Da dinh nghia trong 01_CREATE_TABLES.sql
=============================================================================
*/
