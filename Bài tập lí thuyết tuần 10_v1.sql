CREATE TABLE Phong (
    MaPhong VARCHAR2(10) PRIMARY KEY,
    LoaiPhong VARCHAR2(50),
    TrangThai VARCHAR2(20) CHECK (TrangThai IN ('TRONG','DA_THUE','BAO_TRI')),
    GiaTheoGio NUMBER,
    GiaTheoNgay NUMBER,
    SoNguoiToiDa NUMBER
);
CREATE TABLE KhachHang (
    MaKH VARCHAR2(10) PRIMARY KEY,
    HoTen VARCHAR2(100),
    CCCD VARCHAR2(20),
    SoDT VARCHAR2(15),
    Email VARCHAR2(100),
    QuocTich VARCHAR2(50)
);
CREATE TABLE HoaDon (
    MaHD VARCHAR2(10) PRIMARY KEY,
    MaKH VARCHAR2(10),
    MaPhong VARCHAR2(10),
    NgayNhan DATE,
    NgayTra DATE,
    SoNguoi NUMBER,
    TongTien NUMBER,
    TrangThai VARCHAR2(20) CHECK (TrangThai IN ('CHO_NHAN','DANG_O','DA_TRA','HUY')),
    CONSTRAINT FK_HD_KH FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH),    
    CONSTRAINT FK_HD_PHONG FOREIGN KEY (MaPhong) REFERENCES Phong(MaPhong)
);
CREATE TABLE ChiPhiPhuThu (
    MaCP VARCHAR2(10) PRIMARY KEY,
    MaHD VARCHAR2(10),
    MoTa VARCHAR2(255),
    SoTien NUMBER,
    ThoiGian DATE,
    
    CONSTRAINT FK_CP_HD FOREIGN KEY (MaHD) REFERENCES HoaDon(MaHD)
);
CREATE TABLE LichSuPhong (
    MaLS VARCHAR2(10) PRIMARY KEY,
    MaPhong VARCHAR2(10),
    MaHD VARCHAR2(10),
    NgayNhan DATE,
    NgayTra DATE,
    GhiChu VARCHAR2(255),  
    CONSTRAINT FK_LS_PHONG FOREIGN KEY (MaPhong) REFERENCES Phong(MaPhong),    
    CONSTRAINT FK_LS_HD FOREIGN KEY (MaHD) REFERENCES HoaDon(MaHD)
);
INSERT INTO Phong VALUES ('P1','Đơn','TRONG',100000,500000,2);
INSERT INTO Phong VALUES ('P2','Đôi','TRONG',150000,800000,4);
INSERT INTO Phong VALUES ('P3','VIP','BAO_TRI',300000,1500000,6);
INSERT INTO KhachHang VALUES ('KH1','Nguyễn Văn A','123456789','0901','a@gmail.com','VN');
INSERT INTO KhachHang VALUES ('KH2','Trần Thị B','987654321','0902','b@gmail.com','VN');

CREATE OR REPLACE TRIGGER trg_DatPhong
BEFORE INSERT ON HoaDon
FOR EACH ROW
DECLARE
    v_trangthai VARCHAR2(20);
    v_songuoitoida NUMBER;
    v_gia NUMBER;
    v_songay NUMBER;
BEGIN
    DECLARE v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count 
        FROM KhachHang 
        WHERE MaKH = :NEW.MaKH;

        IF v_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20010, 'MaKH khong ton tai!');
        END IF;
    END;

    SELECT TrangThai, SoNguoiToiDa, GiaTheoNgay
    INTO v_trangthai, v_songuoitoida, v_gia
    FROM Phong
    WHERE MaPhong = :NEW.MaPhong;

    IF v_trangthai != 'TRONG' THEN
        RAISE_APPLICATION_ERROR(-20011, 'Phong khong trong!');
    END IF;

    IF :NEW.SoNguoi > v_songuoitoida THEN
        RAISE_APPLICATION_ERROR(-20012, 'Vuot qua so nguoi toi da!');
    END IF;

    IF :NEW.NgayNhan >= :NEW.NgayTra OR :NEW.NgayNhan < TRUNC(SYSDATE) THEN
        RAISE_APPLICATION_ERROR(-20013, 'Ngay khong hop le!');
    END IF;

    v_songay := :NEW.NgayTra - :NEW.NgayNhan;

    :NEW.TongTien := v_songay * v_gia;

    UPDATE Phong
    SET TrangThai = 'DA_THUE'
    WHERE MaPhong = :NEW.MaPhong;

END;
/
CREATE OR REPLACE TRIGGER trg_CapNhatTrangThaiHD
BEFORE UPDATE OF TrangThai ON HoaDon
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    IF :OLD.TrangThai = 'CHO_NHAN' THEN
        IF :NEW.TrangThai NOT IN ('DANG_O','HUY') THEN
            RAISE_APPLICATION_ERROR(-20020, 'Chuyen khong thanh cong');
        END IF;

    ELSIF :OLD.TrangThai = 'DANG_O' THEN
        IF :NEW.TrangThai != 'DA_TRA' THEN
            RAISE_APPLICATION_ERROR(-20021, 'Chi duoc chuyen sang DA_TRA');
        END IF;

    ELSIF :OLD.TrangThai IN ('DA_TRA','HUY') THEN
        RAISE_APPLICATION_ERROR(-20022, 'Khong duoc thay doi');
    END IF;

    IF :NEW.TrangThai = 'DA_TRA' THEN
        UPDATE Phong
        SET TrangThai = 'TRONG'
        WHERE MaPhong = :OLD.MaPhong;

        INSERT INTO LichSuPhong
        VALUES (
            'LS' || TO_CHAR(SYSDATE,'HH24MISS'),
            :OLD.MaPhong,
            :OLD.MaHD,
            :OLD.NgayNhan,
            :OLD.NgayTra,
            'Khach da tra phong'
        );
    END IF;

    IF :NEW.TrangThai = 'HUY' THEN
        UPDATE Phong
        SET TrangThai = 'TRONG'
        WHERE MaPhong = :OLD.MaPhong;
    END IF;

END;
/
CREATE OR REPLACE TRIGGER trg_SuaChiPhi
FOR INSERT OR UPDATE ON ChiPhiPhuThu
COMPOUND TRIGGER
    v_count NUMBER := 0;
    BEFORE EACH ROW IS
    BEGIN
        v_count := v_count + 1;

        IF :NEW.SoTien <= 0 OR :NEW.SoTien >= 50000000 THEN
            RAISE_APPLICATION_ERROR(-20030, 'SoTien phai > 0 va < 50,000,000');
        END IF;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        IF v_count > 5 THEN
            RAISE_APPLICATION_ERROR(-20031, 'Khong the thao tac ');
        END IF;

        UPDATE HoaDon hd
        SET TongTien = 
            (SELECT NVL(SUM(cp.SoTien),0)
             FROM ChiPhiPhuThu cp
             WHERE cp.MaHD = hd.MaHD)
            + NVL(hd.TongTien,0);
    END AFTER STATEMENT;

END;
/
CREATE SEQUENCE SEQ_HD
START WITH 1
INCREMENT BY 1;
CREATE OR REPLACE VIEW vw_PhongTrong AS
SELECT 
    MaPhong,
    LoaiPhong,
    GiaTheoNgay,
    SoNguoiToiDa
FROM Phong
WHERE TrangThai = 'TRONG';

CREATE OR REPLACE TRIGGER trg_vwPhongTrong_ins
INSTEAD OF INSERT ON vw_PhongTrong
FOR EACH ROW
DECLARE
    v_MaKH VARCHAR2(10);
    v_count NUMBER;
BEGIN

    SELECT MaKH INTO v_MaKH
    FROM KhachHang
    WHERE SoDT = :NEW.SoDT;

EXCEPTION

    WHEN NO_DATA_FOUND THEN
        v_MaKH := 'KH' || TO_CHAR(SYSDATE,'HH24MISS');

        INSERT INTO KhachHang
        VALUES (v_MaKH, :NEW.HoTen, NULL, :NEW.SoDT, NULL, 'VN');

BEGIN

    INSERT INTO HoaDon (
        MaHD, MaKH, MaPhong, NgayNhan, NgayTra, SoNguoi, TongTien, TrangThai
    )
    VALUES (
        'HD' || TO_CHAR(SEQ_HD.NEXTVAL,'FM0000'),
        v_MaKH,
        :NEW.MaPhong,
        :NEW.NgayNhan,
        :NEW.NgayTra,
        :NEW.SoNguoi,
        NULL,
        'CHO_NHAN'
    );
END;

END;
/