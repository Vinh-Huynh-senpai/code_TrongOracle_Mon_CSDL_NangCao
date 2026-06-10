CREATE TABLE HangSX (
MaHangSX VARCHAR2(10) CONSTRAINT pk_hangsx PRIMARY KEY,
TenHang VARCHAR2(30) NOT NULL,
DiaChi VARCHAR2(50),
SoDT VARCHAR2(15),
Email VARCHAR2(50)
);
CREATE TABLE SanPham (
MaSP VARCHAR2(10) CONSTRAINT pk_sanpham PRIMARY KEY,
MaHangSX VARCHAR2(10) REFERENCES HangSX(MaHangSX),
TenSP VARCHAR2(50) NOT NULL,
SoLuong NUMBER(10),
MauSac VARCHAR2(20),
GiaBan NUMBER(15,2),
DonViTinh VARCHAR2(15),
MoTa CLOB
);
CREATE TABLE NhanVien (
MaNV VARCHAR2(10) CONSTRAINT pk_nhanvien PRIMARY KEY,
TenNV VARCHAR2(50) NOT NULL,
GioiTinh VARCHAR2(10),
DiaChi VARCHAR2(100),
SoDT VARCHAR2(15),
Email VARCHAR2(50),
TenPhong VARCHAR2(30)
);
CREATE TABLE PNhap (
SoHDN VARCHAR2(10) CONSTRAINT pk_pnhap PRIMARY KEY,
NgayNhap DATE,
MaNV VARCHAR2(10) REFERENCES NhanVien(MaNV)
);
CREATE TABLE Nhap (
SoHDN VARCHAR2(10) REFERENCES PNhap(SoHDN),
MaSP VARCHAR2(10) REFERENCES SanPham(MaSP),
SoLuongN NUMBER(10),
DonGiaN NUMBER(15,2),
CONSTRAINT pk_nhap PRIMARY KEY (SoHDN, MaSP)
);
CREATE TABLE PXuat (
SoHDX VARCHAR2(10) CONSTRAINT pk_pxuat PRIMARY KEY,
NgayXuat DATE,
MaNV VARCHAR2(10) REFERENCES NhanVien(MaNV)
);
CREATE TABLE Xuat (
SoHDX VARCHAR2(10) REFERENCES PXuat(SoHDX),
MaSP VARCHAR2(10) REFERENCES SanPham(MaSP),
SoLuongX NUMBER(10),
CONSTRAINT pk_xuat PRIMARY KEY (SoHDX, MaSP)
);
INSERT INTO HangSX VALUES ('HSX1','Samsung','HCM','0901','ss@gmail.com');
INSERT INTO HangSX VALUES ('HSX2','Apple','HCM','0902','apple@gmail.com');
INSERT INTO SanPham VALUES ('SP1','HSX1','Điện thoại Samsung',10,'Đen',5000000,'Cái','Android');
INSERT INTO SanPham VALUES ('SP2','HSX2','iPhone',5,'Trắng',20000000,'Cái','iOS');
INSERT INTO NhanVien VALUES ('NV1','Nguyễn Văn A','Nam','HCM','0999','a@gmail.com','Kinh doanh');
INSERT INTO NhanVien VALUES ('NV2','Trần Thị B','Nữ','HCM','0888','b@gmail.com','Kho');
INSERT INTO PNhap VALUES ('HDN1',SYSDATE,'NV1');
INSERT INTO PNhap VALUES ('HDN2',SYSDATE,'NV2');
INSERT INTO PXuat VALUES ('HDX1',SYSDATE,'NV1');
INSERT INTO PXuat VALUES ('HDX2',SYSDATE,'NV2');

CREATE OR REPLACE TRIGGER trg_nhap
BEFORE INSERT ON Nhap
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN

    SELECT COUNT(*) INTO v_count
    FROM SanPham
    WHERE MaSP = :NEW.MaSP;

    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Ma khong ton tai!');
    END IF;

    IF :NEW.SoLuongN <= 0 OR :NEW.DonGiaN <= 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Soluong va dongia phai > 0');
    END IF;

    UPDATE SanPham
    SET SoLuong = SoLuong + :NEW.SoLuongN
    WHERE MaSP = :NEW.MaSP;

END;
/
INSERT INTO Nhap VALUES ('HDN1','SP1',-5,4000000);
INSERT INTO Nhap VALUES ('HDN1','SP999',5,4000000);
INSERT INTO Nhap VALUES ('HDN1','SP1',5,4000000);

CREATE OR REPLACE TRIGGER trg_CapNhatXuat
BEFORE INSERT ON Xuat
FOR EACH ROW
DECLARE
    v_soluong NUMBER;
BEGIN

    SELECT SoLuong INTO v_soluong
    FROM SanPham
    WHERE MaSP = :NEW.MaSP;


    IF :NEW.SoLuongX > v_soluong THEN
        RAISE_APPLICATION_ERROR(-20003, 'Khong du hang de xuat');
    END IF;


    UPDATE SanPham
    SET SoLuong = SoLuong - :NEW.SoLuongX
    WHERE MaSP = :NEW.MaSP;

EXCEPTION

    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20004, 'Ma khong ton tai');
END;
/
INSERT INTO Xuat VALUES ('HDX1','SP1',3);
INSERT INTO Xuat VALUES ('HDX1','SP1',100);
INSERT INTO Xuat VALUES ('HDX1','SP999',2);
CREATE OR REPLACE TRIGGER trg_XoaXuat
AFTER DELETE ON Xuat
FOR EACH ROW
BEGIN
    UPDATE SanPham
    SET SoLuong = SoLuong + :OLD.SoLuongX
    WHERE MaSP = :OLD.MaSP;
END;
/
INSERT INTO Xuat VALUES ('HDX1','SP1',3);
DELETE FROM Xuat 
WHERE SoHDX = 'HDX1' AND MaSP = 'SP1';
SELECT MaSP, SoLuong FROM SanPham;

CREATE OR REPLACE PACKAGE pkg_state AS
    row_count NUMBER := 0;
END;
/

CREATE OR REPLACE PACKAGE pkg_state AS
    row_count NUMBER := 0;
END;
/

CREATE OR REPLACE TRIGGER trg_CapNhatXuat
FOR UPDATE ON Xuat
COMPOUND TRIGGER

    BEFORE STATEMENT IS
    BEGIN
        pkg_state.row_count := 0;
    END BEFORE STATEMENT;

    BEFORE EACH ROW IS
        v_soluong NUMBER;
        v_chenhlech NUMBER;
    BEGIN
        pkg_state.row_count := pkg_state.row_count + 1;

        IF :NEW.SoLuongX != :OLD.SoLuongX THEN

            v_chenhlech := :NEW.SoLuongX - :OLD.SoLuongX;

            SELECT SoLuong INTO v_soluong
            FROM SanPham
            WHERE MaSP = :OLD.MaSP;

            IF v_chenhlech > 0 AND v_chenhlech > v_soluong THEN
                RAISE_APPLICATION_ERROR(-20005, 'Khong du hang de cap nhat');
            END IF;

            UPDATE SanPham
            SET SoLuong = SoLuong - v_chenhlech
            WHERE MaSP = :OLD.MaSP;

        END IF;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        IF pkg_state.row_count > 1 THEN
            RAISE_APPLICATION_ERROR(-20006, 'Khong duoc update ');
        END IF;
    END AFTER STATEMENT;

END;
/
INSERT INTO Xuat VALUES ('HDX2','SP1',2);
UPDATE Xuat
SET SoLuongX = 100
WHERE SoHDX = 'HDX2' AND MaSP = 'SP1';
UPDATE Xuat
SET SoLuongX = 4
WHERE SoHDX = 'HDX2' AND MaSP = 'SP1';

CREATE OR REPLACE TRIGGER trg_CapNhatNhap
FOR UPDATE ON Nhap
COMPOUND TRIGGER

    BEFORE STATEMENT IS
    BEGIN
        pkg_state.row_count := 0;
    END BEFORE STATEMENT;

    BEFORE EACH ROW IS
        v_chenhlech NUMBER;
    BEGIN
        pkg_state.row_count := pkg_state.row_count + 1;

        IF :NEW.SoLuongN != :OLD.SoLuongN THEN

            v_chenhlech := :NEW.SoLuongN - :OLD.SoLuongN;

            UPDATE SanPham
            SET SoLuong = SoLuong + v_chenhlech
            WHERE MaSP = :OLD.MaSP;

        END IF;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        IF pkg_state.row_count > 1 THEN
            RAISE_APPLICATION_ERROR(-20007, 'Khong duoc update nhieu dong');
        END IF;
    END AFTER STATEMENT;

END;
/

CREATE OR REPLACE TRIGGER trg_XoaNhap
AFTER DELETE ON Nhap
FOR EACH ROW
BEGIN
    UPDATE SanPham
    SET SoLuong = SoLuong - :OLD.SoLuongN
    WHERE MaSP = :OLD.MaSP;
END;
/

