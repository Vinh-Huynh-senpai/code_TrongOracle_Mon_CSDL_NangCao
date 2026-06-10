/*
=============================================================================
  ĐỀ TÀI 20: QUẢN LÝ THUÊ BAO ĐIỆN THOẠI CỐ ĐỊNH
  Kiến trúc: CƠ SỞ DỮ LIỆU TẬP TRUNG (Centralized Database)
  Hệ quản trị: Oracle Database
  File: 01_CREATE_TABLES.sql
  Thứ tự chạy:
    1. 01_CREATE_TABLES.sql  (file này - tạo bảng + sequence + trigger)
    2. 02_INSERT_DATA.sql     (dữ liệu mẫu)
    3. 03_VIEWS_QUERIES.sql   (view báo cáo)
=============================================================================
*/

-- ============================================================
-- BƯỚC 0: XÓA BẢNG / SEQUENCE CŨ (chạy lại được an toàn)
-- ============================================================
BEGIN EXECUTE IMMEDIATE 'DROP TABLE BIEN_PHAP_XU_LY CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE DANG_KY_LAP_DAT CASCADE CONSTRAINTS'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE THANH_TOAN CASCADE CONSTRAINTS';       EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE HOA_DON CASCADE CONSTRAINTS';          EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE CHI_TIET_CUOC CASCADE CONSTRAINTS';    EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE THUE_BAO CASCADE CONSTRAINTS';         EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE KHACH_HANG CASCADE CONSTRAINTS';       EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE NHAN_VIEN CASCADE CONSTRAINTS';        EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE BIEU_GIA CASCADE CONSTRAINTS';         EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE GOI_CUOC CASCADE CONSTRAINTS';         EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE NHA_MANG CASCADE CONSTRAINTS';         EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE KHU_VUC CASCADE CONSTRAINTS';          EXCEPTION WHEN OTHERS THEN NULL; END;
/

BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_KH';   EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_TB';   EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_CTC';  EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_HD';   EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_TT';   EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_BPXL'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_DKLD'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_NV';   EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_NM';   EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- ============================================================
-- NHÓM 1: BẢNG DANH MỤC (lookup tables)
-- ============================================================

/*
  Bảng KHU_VUC
  Lưu các khu vực địa lý (quận/huyện, phường/xã).
  Có tự tham chiếu: phường thuộc quận (MaKVCha).
*/
CREATE TABLE KHU_VUC (
    MaKV        VARCHAR2(10)   NOT NULL,
    TenKV       NVARCHAR2(100) NOT NULL,
    LoaiKV      VARCHAR2(20)   NOT NULL,  -- 'THANH_PHO','QUAN','HUYEN','PHUONG','XA'
    MaKVCha     VARCHAR2(10),             -- NULL nếu là cấp cao nhất
    GhiChu      NVARCHAR2(200),
    CONSTRAINT PK_KHU_VUC PRIMARY KEY (MaKV),
    CONSTRAINT FK_KV_CHA   FOREIGN KEY (MaKVCha) REFERENCES KHU_VUC(MaKV),
    CONSTRAINT CK_KV_LOAI  CHECK (LoaiKV IN ('THANH_PHO','QUAN','HUYEN','PHUONG','XA'))
);

/*
  Bảng NHA_MANG
  Lưu thông tin các nhà cung cấp dịch vụ điện thoại cố định tại Việt Nam.
  Ví dụ: VNPT, Viettel, FPT Telecom, CMC Telecom...
  MaNM được dùng để phân biệt gói cước và thuê bao thuộc nhà mạng nào.
*/
CREATE TABLE NHA_MANG (
    MaNM        VARCHAR2(10)   NOT NULL,
    TenNM       NVARCHAR2(100) NOT NULL,            -- Tên nhà mạng: VNPT, Viettel...
    TenVietTat  VARCHAR2(20)   NOT NULL,            -- VD: 'VNPT','VTT','FPT','CMC'
    MaSoThue    VARCHAR2(20),                       -- Mã số thuế của công ty
    DiaChiTruSo NVARCHAR2(300),                     -- Địa chỉ trụ sở chính
    SoDienThoai VARCHAR2(15),
    Email       VARCHAR2(100),
    Website     VARCHAR2(100),
    NgayThanhLap DATE,
    TrangThai   VARCHAR2(20)   DEFAULT 'HOAT_DONG' NOT NULL,
    GhiChu      NVARCHAR2(300),
    CONSTRAINT PK_NHA_MANG     PRIMARY KEY (MaNM),
    CONSTRAINT UQ_NM_VIETTAT  UNIQUE (TenVietTat),
    CONSTRAINT CK_NM_TRANGTHAI CHECK (TrangThai IN ('HOAT_DONG','NGUNG_HOAT_DONG'))
);

/*
  Bảng GOI_CUOC
  Các gói dịch vụ điện thoại cố định, thuộc một nhà mạng cụ thể.
  CuocThueThang: phí thuê bao cố định hàng tháng (VNĐ).
*/
CREATE TABLE GOI_CUOC (
    MaGoi         VARCHAR2(10)   NOT NULL,
    MaNM          VARCHAR2(10)   NOT NULL,            -- Thuộc nhà mạng nào
    TenGoi        NVARCHAR2(100) NOT NULL,
    MoTa          NVARCHAR2(300),
    CuocThueThang NUMBER(12,2)   NOT NULL,  -- phí thuê bao/tháng
    TrangThai     VARCHAR2(20)   DEFAULT 'HOAT_DONG' NOT NULL,
    CONSTRAINT PK_GOI_CUOC     PRIMARY KEY (MaGoi),
    CONSTRAINT FK_GC_NM        FOREIGN KEY (MaNM) REFERENCES NHA_MANG(MaNM),
    CONSTRAINT CK_GC_CUOC      CHECK (CuocThueThang >= 0),
    CONSTRAINT CK_GC_TRANGTHAI CHECK (TrangThai IN ('HOAT_DONG','NGUNG'))
);

/*
  Bảng BIEU_GIA
  Đơn giá tính cước theo loại cuộc gọi, có hiệu lực theo thời gian.
  Cho phép thay đổi giá theo năm mà không mất dữ liệu cũ.
*/
CREATE TABLE BIEU_GIA (
    MaBG        VARCHAR2(10)   NOT NULL,
    LoaiCuocGoi VARCHAR2(20)   NOT NULL,  -- 'NOI_HAT','LIEN_TINH','QUOC_TE'
    DonGia      NUMBER(12,2)   NOT NULL,  -- VNĐ / phút
    NgayBatDau  DATE           NOT NULL,
    NgayKetThuc DATE,                     -- NULL = đang áp dụng
    GhiChu      NVARCHAR2(200),
    CONSTRAINT PK_BIEU_GIA   PRIMARY KEY (MaBG),
    CONSTRAINT CK_BG_LOAI    CHECK (LoaiCuocGoi IN ('NOI_HAT','LIEN_TINH','QUOC_TE')),
    CONSTRAINT CK_BG_DONGIA  CHECK (DonGia > 0),
    CONSTRAINT CK_BG_NGAY    CHECK (NgayKetThuc IS NULL OR NgayKetThuc > NgayBatDau)
);

/*
  Bảng NHAN_VIEN
  Nhân viên vận hành: thu ngân, kỹ thuật viên, quản lý.
*/
CREATE TABLE NHAN_VIEN (
    MaNV        VARCHAR2(10)   NOT NULL,
    HoTen       NVARCHAR2(100) NOT NULL,
    ChucVu      NVARCHAR2(50)  NOT NULL,
    SoDienThoai VARCHAR2(15),
    Email       VARCHAR2(100),
    MaKV        VARCHAR2(10),             -- Khu vực phụ trách
    NgayVaoLam  DATE           DEFAULT SYSDATE,
    TrangThai   VARCHAR2(20)   DEFAULT 'DANG_LAM' NOT NULL,
    CONSTRAINT PK_NHAN_VIEN     PRIMARY KEY (MaNV),
    CONSTRAINT FK_NV_KV         FOREIGN KEY (MaKV) REFERENCES KHU_VUC(MaKV),
    CONSTRAINT CK_NV_TRANGTHAI  CHECK (TrangThai IN ('DANG_LAM','NGHI_VIEC'))
);


-- ============================================================
-- NHÓM 2: KHÁCH HÀNG & THUÊ BAO
-- ============================================================

/*
  Bảng KHACH_HANG
  Định danh chủ thuê bao (hộ dân hoặc cơ quan).
  Một khách hàng có thể có nhiều số điện thoại (nhiều THUE_BAO).
*/
CREATE TABLE KHACH_HANG (
    MaKH        VARCHAR2(10)   NOT NULL,
    TenKH       NVARCHAR2(150) NOT NULL,  -- Họ tên / Tên cơ quan
    LoaiKH      VARCHAR2(20)   NOT NULL,  -- 'HO_DAN','CO_QUAN','DOANH_NGHIEP'
    CCCD_MST    VARCHAR2(20),             -- CCCD (hộ dân) hoặc Mã số thuế (cơ quan)
    DiaChi      NVARCHAR2(300) NOT NULL,
    MaKV        VARCHAR2(10)   NOT NULL,
    SoDTLienLac VARCHAR2(15),
    Email       VARCHAR2(100),
    NgayDangKy  DATE           DEFAULT SYSDATE NOT NULL,
    TrangThai   VARCHAR2(20)   DEFAULT 'HOAT_DONG' NOT NULL,
    CONSTRAINT PK_KHACH_HANG    PRIMARY KEY (MaKH),
    CONSTRAINT FK_KH_KV         FOREIGN KEY (MaKV) REFERENCES KHU_VUC(MaKV),
    CONSTRAINT CK_KH_LOAI       CHECK (LoaiKH IN ('HO_DAN','CO_QUAN','DOANH_NGHIEP')),
    CONSTRAINT CK_KH_TRANGTHAI  CHECK (TrangThai IN ('HOAT_DONG','DINH_CHI','CHAM_DUT'))
);

/*
  Bảng THUE_BAO
  Mỗi bản ghi là một số điện thoại cố định được cấp.
  SoDienThoai phải là duy nhất toàn hệ thống (UNIQUE).
*/
CREATE TABLE THUE_BAO (
    MaTB         VARCHAR2(10)   NOT NULL,
    SoDienThoai  VARCHAR2(15)   NOT NULL,
    MaKH         VARCHAR2(10)   NOT NULL,
    MaNM         VARCHAR2(10)   NOT NULL,            -- Nhà mạng cấp số này
    MaGoi        VARCHAR2(10)   NOT NULL,
    MaKV         VARCHAR2(10)   NOT NULL,
    DiaChiLapDat NVARCHAR2(300) NOT NULL,
    NgayLapDat   DATE           NOT NULL,
    NgayKetThuc  DATE,                    -- NULL = còn hoạt động
    TrangThai    VARCHAR2(20)   DEFAULT 'HOAT_DONG' NOT NULL,
    GhiChu       NVARCHAR2(300),
    CONSTRAINT PK_THUE_BAO     PRIMARY KEY (MaTB),
    CONSTRAINT UQ_SDT          UNIQUE (SoDienThoai),
    CONSTRAINT FK_TB_KH        FOREIGN KEY (MaKH)  REFERENCES KHACH_HANG(MaKH),
    CONSTRAINT FK_TB_NM        FOREIGN KEY (MaNM)  REFERENCES NHA_MANG(MaNM),
    CONSTRAINT FK_TB_GOI       FOREIGN KEY (MaGoi) REFERENCES GOI_CUOC(MaGoi),
    CONSTRAINT FK_TB_KV        FOREIGN KEY (MaKV)  REFERENCES KHU_VUC(MaKV),
    CONSTRAINT CK_TB_TRANGTHAI CHECK (TrangThai IN ('HOAT_DONG','TAM_NGUNG','CAT_DICH_VU','CHAM_DUT')),
    CONSTRAINT CK_TB_NGAY      CHECK (NgayKetThuc IS NULL OR NgayKetThuc >= NgayLapDat)
);


-- ============================================================
-- NHÓM 3: SỐ LIỆU TIÊU THỤ & HÓA ĐƠN
-- ============================================================

/*
  Bảng CHI_TIET_CUOC
  Ghi nhận số phút sử dụng theo từng loại cuộc gọi trong một tháng.
  Ràng buộc UNIQUE (MaTB, Thang, Nam): mỗi thuê bao chỉ có 1 bản ghi/tháng.
*/
CREATE TABLE CHI_TIET_CUOC (
    MaCTC          VARCHAR2(10)  NOT NULL,
    MaTB           VARCHAR2(10)  NOT NULL,
    Thang          NUMBER(2)     NOT NULL,
    Nam            NUMBER(4)     NOT NULL,
    SoPhutNoiHat   NUMBER(10,2)  DEFAULT 0 NOT NULL,
    SoPhutLienTinh NUMBER(10,2)  DEFAULT 0 NOT NULL,
    SoPhutQuocTe   NUMBER(10,2)  DEFAULT 0 NOT NULL,
    NgayGhiNhan    DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_CHI_TIET_CUOC  PRIMARY KEY (MaCTC),
    CONSTRAINT FK_CTC_TB         FOREIGN KEY (MaTB) REFERENCES THUE_BAO(MaTB),
    CONSTRAINT UQ_CTC_TB_THANG   UNIQUE (MaTB, Thang, Nam),
    CONSTRAINT CK_CTC_THANG      CHECK (Thang BETWEEN 1 AND 12),
    CONSTRAINT CK_CTC_NAM        CHECK (Nam >= 2000),
    CONSTRAINT CK_CTC_NH         CHECK (SoPhutNoiHat   >= 0),
    CONSTRAINT CK_CTC_LT         CHECK (SoPhutLienTinh >= 0),
    CONSTRAINT CK_CTC_QT         CHECK (SoPhutQuocTe   >= 0)
);

/*
  Bảng HOA_DON
  Hóa đơn cước phí hàng tháng.
  TongTien = CuocThue + CuocNoiHat + CuocLienTinh + CuocQuocTe.
  TrangThaiHD được cập nhật tự động bởi trigger sau khi thanh toán.
*/
CREATE TABLE HOA_DON (
    MaHD          VARCHAR2(10)  NOT NULL,
    MaTB          VARCHAR2(10)  NOT NULL,
    MaCTC         VARCHAR2(10)  NOT NULL,
    Thang         NUMBER(2)     NOT NULL,
    Nam           NUMBER(4)     NOT NULL,
    CuocThue      NUMBER(12,2)  DEFAULT 0 NOT NULL,
    CuocNoiHat    NUMBER(12,2)  DEFAULT 0 NOT NULL,
    CuocLienTinh  NUMBER(12,2)  DEFAULT 0 NOT NULL,
    CuocQuocTe    NUMBER(12,2)  DEFAULT 0 NOT NULL,
    TongTien      NUMBER(12,2)  NOT NULL,
    NgayLapHoaDon DATE          DEFAULT SYSDATE NOT NULL,
    HanThanhToan  DATE          NOT NULL,
    TrangThaiHD   VARCHAR2(20)  DEFAULT 'CHUA_TT' NOT NULL,
    CONSTRAINT PK_HOA_DON         PRIMARY KEY (MaHD),
    CONSTRAINT FK_HD_TB           FOREIGN KEY (MaTB)  REFERENCES THUE_BAO(MaTB),
    CONSTRAINT FK_HD_CTC          FOREIGN KEY (MaCTC) REFERENCES CHI_TIET_CUOC(MaCTC),
    CONSTRAINT UQ_HD_TB_THANG     UNIQUE (MaTB, Thang, Nam),
    CONSTRAINT CK_HD_TRANGTHAI    CHECK (TrangThaiHD IN ('CHUA_TT','DA_TT','QUA_HAN','TT_MOT_PHAN')),
    CONSTRAINT CK_HD_TONGTIEN     CHECK (TongTien >= 0),
    CONSTRAINT CK_HD_HAN          CHECK (HanThanhToan >= NgayLapHoaDon)
);


-- ============================================================
-- NHÓM 4: THANH TOÁN
-- ============================================================

/*
  Bảng THANH_TOAN
  Ghi nhận mỗi lần khách hàng trả tiền cho một hóa đơn.
  Một hóa đơn có thể được thanh toán nhiều lần (trả dần).
*/
CREATE TABLE THANH_TOAN (
    MaTT       VARCHAR2(10)  NOT NULL,
    MaHD       VARCHAR2(10)  NOT NULL,
    NgayTT     DATE          DEFAULT SYSDATE NOT NULL,
    SoTienTT   NUMBER(12,2)  NOT NULL,
    HinhThucTT VARCHAR2(20)  NOT NULL,  -- 'TIEN_MAT','CHUYEN_KHOAN','APP','POS'
    MaNV       VARCHAR2(10),            -- Nhân viên thu (NULL nếu tự chuyển khoản)
    GhiChu     NVARCHAR2(300),
    CONSTRAINT PK_THANH_TOAN   PRIMARY KEY (MaTT),
    CONSTRAINT FK_TT_HD        FOREIGN KEY (MaHD) REFERENCES HOA_DON(MaHD),
    CONSTRAINT FK_TT_NV        FOREIGN KEY (MaNV) REFERENCES NHAN_VIEN(MaNV),
    CONSTRAINT CK_TT_SOTIEN    CHECK (SoTienTT > 0),
    CONSTRAINT CK_TT_HINHTHUC  CHECK (HinhThucTT IN ('TIEN_MAT','CHUYEN_KHOAN','APP','POS'))
);


-- ============================================================
-- NHÓM 5: XỬ LÝ NỢ CƯỚC
-- ============================================================

/*
  Bảng BIEN_PHAP_XU_LY
  Ghi nhận các biện pháp đã áp dụng với khách hàng nợ cước >= 2 tháng.
  Biện pháp tăng dần: NHAC_NO -> CANH_BAO -> TAM_NGUNG -> CAT_DV -> KHOI_KIEN
*/
CREATE TABLE BIEN_PHAP_XU_LY (
    MaXuLy     VARCHAR2(10)  NOT NULL,
    MaKH       VARCHAR2(10)  NOT NULL,
    MaTB       VARCHAR2(10),            -- NULL = áp dụng cho mọi thuê bao của KH
    SoThangNo  NUMBER(3)     NOT NULL,
    TongTienNo NUMBER(14,2)  DEFAULT 0 NOT NULL,
    BienPhap   VARCHAR2(20)  NOT NULL,
    NgayApDung DATE          DEFAULT SYSDATE NOT NULL,
    MaNV       VARCHAR2(10),
    KetQua     NVARCHAR2(300),
    TrangThai  VARCHAR2(20)  DEFAULT 'CHO_XU_LY' NOT NULL,
    CONSTRAINT PK_BIEN_PHAP    PRIMARY KEY (MaXuLy),
    CONSTRAINT FK_BP_KH        FOREIGN KEY (MaKH) REFERENCES KHACH_HANG(MaKH),
    CONSTRAINT FK_BP_TB        FOREIGN KEY (MaTB) REFERENCES THUE_BAO(MaTB),
    CONSTRAINT FK_BP_NV        FOREIGN KEY (MaNV) REFERENCES NHAN_VIEN(MaNV),
    CONSTRAINT CK_BP_BIENPHÁP  CHECK (BienPhap IN ('NHAC_NO','CANH_BAO','TAM_NGUNG','CAT_DV','KHOI_KIEN')),
    CONSTRAINT CK_BP_TRANGTHAI CHECK (TrangThai IN ('CHO_XU_LY','DA_XU_LY','HOAN_THANH')),
    CONSTRAINT CK_BP_SOTHANG   CHECK (SoThangNo > 0)
);


-- ============================================================
-- NHÓM 6: ĐĂNG KÝ LẮP ĐẶT MỚI
-- ============================================================

/*
  Bảng DANG_KY_LAP_DAT
  Danh sách các hộ/cơ quan/khu dân cư cần lắp đặt điện thoại cố định.
  Sau khi lắp xong, MaKH được gán để liên kết với KHACH_HANG.
*/
CREATE TABLE DANG_KY_LAP_DAT (
    MaDK          VARCHAR2(10)   NOT NULL,
    TenDangKy     NVARCHAR2(150) NOT NULL,
    LoaiDangKy    VARCHAR2(20)   NOT NULL,  -- 'HO_DAN','CO_QUAN','KHU_DAN_CU'
    DiaChi        NVARCHAR2(300) NOT NULL,
    MaKV          VARCHAR2(10)   NOT NULL,
    SoDTLienLac   VARCHAR2(15),
    NgayDangKy    DATE           DEFAULT SYSDATE NOT NULL,
    TrangThai     VARCHAR2(20)   DEFAULT 'CHO_XU_LY' NOT NULL,
    NgayLapDuKien DATE,
    MaNV          VARCHAR2(10),
    MaKH          VARCHAR2(10),             -- Gán sau khi lắp đặt xong
    GhiChu        NVARCHAR2(300),
    CONSTRAINT PK_DANG_KY      PRIMARY KEY (MaDK),
    CONSTRAINT FK_DK_KV        FOREIGN KEY (MaKV) REFERENCES KHU_VUC(MaKV),
    CONSTRAINT FK_DK_NV        FOREIGN KEY (MaNV) REFERENCES NHAN_VIEN(MaNV),
    CONSTRAINT FK_DK_KH        FOREIGN KEY (MaKH) REFERENCES KHACH_HANG(MaKH),
    CONSTRAINT CK_DK_LOAI      CHECK (LoaiDangKy IN ('HO_DAN','CO_QUAN','KHU_DAN_CU')),
    CONSTRAINT CK_DK_TRANGTHAI CHECK (TrangThai IN ('CHO_XU_LY','DANG_KHAO_SAT','DA_LAP','TU_CHOI'))
);


-- ============================================================
-- SEQUENCES (thay cho AUTO INCREMENT của SQL Server)
-- ============================================================
CREATE SEQUENCE SEQ_NM   START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_KH   START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_NV   START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_TB   START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_CTC  START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_HD   START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_TT   START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_BPXL START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_DKLD START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;


-- ============================================================
-- TRIGGER 1: Tu dong cap nhat TrangThaiHD sau khi them THANH_TOAN
-- - Neu da DA_TT roi thi bo qua (bao ve)
-- - Da tra du: set DA_TT
-- - Moi tra mot phan: set TT_MOT_PHAN (ke ca hoa don dang QUA_HAN)
-- ============================================================
CREATE OR REPLACE TRIGGER TRG_UPDATE_HOA_DON
AFTER INSERT ON THANH_TOAN
FOR EACH ROW
DECLARE
    v_TongTien  HOA_DON.TongTien%TYPE;
    v_TrangThai HOA_DON.TrangThaiHD%TYPE;
    v_DaThanh   NUMBER(14,2);
BEGIN
    SELECT TongTien, TrangThaiHD
    INTO   v_TongTien, v_TrangThai
    FROM   HOA_DON WHERE MaHD = :NEW.MaHD;

    -- Bao ve: khong ghi de khi hoa don da thanh toan du
    IF v_TrangThai = 'DA_TT' THEN
        RETURN;
    END IF;

    SELECT NVL(SUM(SoTienTT), 0)
    INTO   v_DaThanh
    FROM   THANH_TOAN WHERE MaHD = :NEW.MaHD;

    IF v_DaThanh >= v_TongTien THEN
        UPDATE HOA_DON SET TrangThaiHD = 'DA_TT'
        WHERE  MaHD = :NEW.MaHD;
    ELSE
        UPDATE HOA_DON SET TrangThaiHD = 'TT_MOT_PHAN'
        WHERE  MaHD = :NEW.MaHD;
    END IF;
END;
/

-- ============================================================
-- TRIGGER 2: Tu dong tinh TongTien truoc khi INSERT hoa don
-- TongTien = CuocThue + CuocNoiHat + CuocLienTinh + CuocQuocTe
-- HanThanhToan mac dinh = NgayLapHoaDon + 30 neu khong truyen
-- ============================================================
CREATE OR REPLACE TRIGGER TRG_TINH_TONG_TIEN_HD
BEFORE INSERT ON HOA_DON
FOR EACH ROW
BEGIN
    :NEW.TongTien := NVL(:NEW.CuocThue, 0)
                   + NVL(:NEW.CuocNoiHat, 0)
                   + NVL(:NEW.CuocLienTinh, 0)
                   + NVL(:NEW.CuocQuocTe, 0);

    IF :NEW.HanThanhToan IS NULL THEN
        :NEW.HanThanhToan := NVL(:NEW.NgayLapHoaDon, SYSDATE) + 30;
    END IF;
END;
/

-- ============================================================
-- PROCEDURE 1: Cap nhat hoa don qua han thanh toan
-- Xu ly CA 'CHUA_TT' lan 'TT_MOT_PHAN' da qua HanThanhToan
-- Nen chay hang ngay bang DBMS_SCHEDULER
-- ============================================================
CREATE OR REPLACE PROCEDURE SP_CAP_NHAT_QUA_HAN AS
    v_SoHoaDon NUMBER;
BEGIN
    UPDATE HOA_DON
    SET    TrangThaiHD = 'QUA_HAN'
    WHERE  TrangThaiHD IN ('CHUA_TT', 'TT_MOT_PHAN')
      AND  TRUNC(HanThanhToan) < TRUNC(SYSDATE);

    v_SoHoaDon := SQL%ROWCOUNT;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Cap nhat ' || v_SoHoaDon || ' hoa don -> QUA_HAN.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi: ' || SQLERRM);
        RAISE;
END;
/

-- ============================================================
-- PROCEDURE 2: Tu dong tao bien phap xu ly cho KH no >= 2 thang
-- Tim KH co >= 2 hoa don QUA_HAN / TT_MOT_PHAN chua co bien
-- phap NHAC_NO dang CHO_XU_LY -> tu dong tao ban ghi moi
-- ============================================================
CREATE OR REPLACE PROCEDURE SP_TAO_BIEN_PHAP_NO AS
    v_MaBP VARCHAR2(10);
BEGIN
    FOR rec IN (
        SELECT
            tb.MaKH,
            tb.MaTB,
            COUNT(hd.MaHD) AS SoThangNo,
            SUM(hd.TongTien
                - NVL((SELECT SUM(tt.SoTienTT)
                         FROM THANH_TOAN tt
                        WHERE tt.MaHD = hd.MaHD), 0)
               )            AS TongTienNo
        FROM  HOA_DON  hd
        JOIN  THUE_BAO tb ON hd.MaTB = tb.MaTB
        WHERE hd.TrangThaiHD IN ('QUA_HAN', 'TT_MOT_PHAN')
          AND NOT EXISTS (
                  SELECT 1 FROM BIEN_PHAP_XU_LY bp
                  WHERE  bp.MaKH      = tb.MaKH
                    AND  bp.MaTB      = tb.MaTB
                    AND  bp.BienPhap  = 'NHAC_NO'
                    AND  bp.TrangThai = 'CHO_XU_LY'
              )
        GROUP BY tb.MaKH, tb.MaTB
        HAVING COUNT(hd.MaHD) >= 2
    )
    LOOP
        SELECT 'BP' || LPAD(SEQ_BPXL.NEXTVAL, 6, '0')
        INTO   v_MaBP FROM DUAL;

        INSERT INTO BIEN_PHAP_XU_LY
            (MaXuLy, MaKH, MaTB, SoThangNo, TongTienNo,
             BienPhap, NgayApDung, TrangThai)
        VALUES
            (v_MaBP, rec.MaKH, rec.MaTB, rec.SoThangNo, rec.TongTienNo,
             'NHAC_NO', SYSDATE, 'CHO_XU_LY');
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Da tao bien phap xu ly cho KH no cuoc >= 2 thang.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Loi: ' || SQLERRM);
        RAISE;
END;
/


-- ============================================================
-- COMMENTS (mô tả bảng)
-- ============================================================
COMMENT ON TABLE NHA_MANG          IS 'Các nhà cung cấp dịch vụ điện thoại cố định (VNPT, Viettel, FPT...)';
COMMENT ON TABLE KHU_VUC           IS 'Danh mục khu vực địa lý (quận/huyện, phường/xã)';
COMMENT ON TABLE GOI_CUOC          IS 'Các gói cước dịch vụ điện thoại cố định thuộc từng nhà mạng';
COMMENT ON TABLE BIEU_GIA          IS 'Đơn giá tính cước theo loại cuộc gọi, có hiệu lực theo thời gian';
COMMENT ON TABLE NHAN_VIEN         IS 'Nhân viên vận hành hệ thống';
COMMENT ON TABLE KHACH_HANG        IS 'Định danh chủ thuê bao (hộ dân / cơ quan)';
COMMENT ON TABLE THUE_BAO          IS 'Mỗi bản ghi là một số điện thoại cố định, gắn với nhà mạng cấp số';
COMMENT ON TABLE CHI_TIET_CUOC     IS 'Số liệu tiêu thụ (số phút gọi) mỗi tháng của mỗi thuê bao';
COMMENT ON TABLE HOA_DON           IS 'Hóa đơn cước phí hàng tháng';
COMMENT ON TABLE THANH_TOAN        IS 'Ghi nhận mỗi lần thanh toán của khách hàng';
COMMENT ON TABLE BIEN_PHAP_XU_LY   IS 'Biện pháp xử lý đối với khách hàng nợ cước >= 2 tháng';
COMMENT ON TABLE DANG_KY_LAP_DAT   IS 'Danh sách nơi cần lắp đặt điện thoại cố định';

COMMIT;

