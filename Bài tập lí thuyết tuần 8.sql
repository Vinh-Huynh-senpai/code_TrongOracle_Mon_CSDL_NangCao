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

CREATE OR REPLACE PROCEDURE sp_NhapHangSX (
    p_MaHangSX VARCHAR2,
    p_TenHang  VARCHAR2,
    p_DiaChi   VARCHAR2,
    p_SoDT     VARCHAR2,
    p_Email    VARCHAR2
)
AS
    v_dem NUMBER := 0;  
BEGIN
    SELECT COUNT(*)
    INTO v_dem
    FROM HangSX
    WHERE TenHang = p_TenHang;

    IF v_dem > 0 THEN
        dbms_output.put_line('Tên đã tồn tại');
    ELSE
        INSERT INTO HangSX (MaHangSX, TenHang, DiaChi, SoDT, Email)
        VALUES (p_MaHangSX, p_TenHang, p_DiaChi, p_SoDT, p_Email);

        dbms_output.put_line('Thêm thành công');
    END IF;

END sp_NhapHangSX;
/

CREATE OR REPLACE PROCEDURE sp_NhapSP (
    p_MaSP VARCHAR2,
    p_TenHang VARCHAR2,
    p_TenSP VARCHAR2,
    p_SoLuong NUMBER,
    p_MauSac VARCHAR2,
    p_GiaBan NUMBER,
    p_DonViTinh VARCHAR2,
    p_MoTa VARCHAR2
) AS
    v_demHang NUMBER:=0;
    v_demSP   NUMBER:=0;
BEGIN
    SELECT COUNT(*) 
    INTO v_demHang 
    FROM HangSX
    WHERE TenHang = p_TenHang;
    IF v_demHang = 0 THEN
        dbms_output.put_line('Hàng đã tồn tại');
    END IF; 
    SELECT COUNT(*) INTO v_demSP 
    FROM SanPham 
    WHERE MaSP = p_MaSP;
    IF v_demSP > 0 THEN
        UPDATE SanPham
        SET TenSP = p_TenSP,
            SoLuong = p_SoLuong,
            MauSac = p_MauSac,
            GiaBan = p_GiaBan,
            DonViTinh = p_DonViTinh,
            MoTa = p_MoTa
        WHERE MaSP = p_MaSP;
        dbms_output.put_line('Đã cập nhật sản phẩm');
    ELSE
        INSERT INTO SanPham (MaSP, TenSP, SoLuong, MauSac, GiaBan, DonViTinh, MoTa)
        VALUES (p_MaSP, p_TenSP, p_SoLuong, p_MauSac, p_GiaBan, p_DonViTinh, p_MoTa);     
        dbms_output.put_line('Đã thêm mới sản phẩm');
    END IF;
END sp_NhapSP;
/

CREATE OR REPLACE PROCEDURE sp_xoaHangSX (
    p_TenHang VARCHAR2
)
AS
    v_dem NUMBER := 0;
BEGIN
    SELECT COUNT(*)
    INTO v_dem
    FROM HangSX
    WHERE TenHang = p_TenHang;
    IF v_dem = 0 THEN
        dbms_output.put_line('Tên hàng không tồn tại');
    ELSE
        DELETE FROM SanPham
        WHERE MaHangSX IN (
            SELECT MaHangSX
            FROM HangSX
            WHERE TenHang = p_TenHang
        );
        DELETE FROM HangSX
        WHERE TenHang = p_TenHang;
        dbms_output.put_line('Xóa thành công');
    END IF;
END sp_XoaHangSX;
/

CREATE OR REPLACE PROCEDURE sp_NhapHang (
    p_SoHDN VARCHAR2,
    p_MaSP VARCHAR2,
    p_MaNV VARCHAR2,
    p_NgayNhap DATE,
    p_SoLuongN NUMBER,
    p_DonGiaN NUMBER
)
AS
    v_demSP NUMBER := 0;
    v_demNV NUMBER := 0;
    v_demHD NUMBER := 0;
BEGIN
    SELECT COUNT(*)
    INTO v_demSP
    FROM SanPham
    WHERE MaSP = p_MaSP;
    IF v_demSP = 0 THEN
        dbms_output.put_line('không tồn tại');
        RETURN;
    END IF;
    SELECT COUNT(*)
    INTO v_demNV
    FROM NhanVien
    WHERE MaNV = p_MaNV;
    IF v_demNV = 0 THEN
        dbms_output.put_line('không tồn tại');
        RETURN;
    END IF;
    SELECT COUNT(*)
    INTO v_demHD
    FROM PNhap
    WHERE SoHDN = p_SoHDN;
    IF v_demHD > 0 THEN
        UPDATE Nhap
        SET SoLuongN = p_SoLuongN,
            DonGiaN  = p_DonGiaN
        WHERE SoHDN = p_SoHDN
        AND MaSP = p_MaSP;
        dbms_output.put_line('Đã cập nhật');
    ELSE
        INSERT INTO PNhap(SoHDN, NgayNhap, MaNV)
        VALUES(p_SoHDN, p_NgayNhap, p_MaNV);
        INSERT INTO Nhap(SoHDN, MaSP, SoLuongN, DonGiaN)
        VALUES(p_SoHDN, p_MaSP, p_SoLuongN, p_DonGiaN);
        dbms_output.put_line('Đã thêm mới');

    END IF;

END sp_NhapHang;
/

CREATE OR REPLACE PROCEDURE sp_XuatHang (
    p_SoHDX   VARCHAR2,
    p_MaSP    VARCHAR2,
    p_MaNV    VARCHAR2,
    p_NgayXuat DATE,
    p_SoLuongX NUMBER
)
AS
    v_demSP NUMBER := 0;
    v_demNV NUMBER := 0;
    v_demHD NUMBER := 0;
    v_soluong NUMBER := 0;
BEGIN
    SELECT COUNT(*)
    INTO v_demSP
    FROM SanPham
    WHERE MaSP = p_MaSP;
    IF v_demSP = 0 THEN
        dbms_output.put_line('0 tồn tại');
    END IF;
    SELECT COUNT(*)
    INTO v_demNV
    FROM NhanVien
    WHERE MaNV = p_MaNV;
    IF v_demNV = 0 THEN
        dbms_output.put_line('0 tồn tại');
    END IF;
    SELECT SoLuong
    INTO v_soluong
    FROM SanPham
    WHERE MaSP = p_MaSP;
    IF p_SoLuongX > v_soluong THEN
        dbms_output.put_line('vượt quá số lượng');
    END IF;
    SELECT COUNT(*)
    INTO v_demHD
    FROM PXuat
    WHERE SoHDX = p_SoHDX;
    IF v_demHD > 0 THEN
        UPDATE Xuat
        SET SoLuongX = p_SoLuongX
        WHERE SoHDX = p_SoHDX
        AND MaSP = p_MaSP;
        dbms_output.put_line('đã cập nhật hóa đơn');
    ELSE    
        INSERT INTO PXuat(SoHDX, NgayXuat, MaNV)
        VALUES(p_SoHDX, p_NgayXuat, p_MaNV);
        INSERT INTO Xuat(SoHDX, MaSP, SoLuongX)
        VALUES(p_SoHDX, p_MaSP, p_SoLuongX);
        dbms_output.put_line('đã thêm');
    END IF;
END;
/

CREATE OR REPLACE PROCEDURE sp_XoaSanPham (
    p_MaSP VARCHAR2
)
AS
    v_dem NUMBER;
BEGIN

    -- Kiểm tra MaSP
    SELECT COUNT(*)
    INTO v_dem
    FROM SanPham
    WHERE MaSP = p_MaSP;

    IF v_dem = 0 THEN
        dbms_output.put_line('mã không tồn tại');
    ELSE
       
        DELETE FROM Nhap
        WHERE MaSP = p_MaSP;
        
        DELETE FROM Xuat
        WHERE MaSP = p_MaSP;

        DELETE FROM SanPham
        WHERE MaSP = p_MaSP;
        dbms_output.put_line('đã xóa');
    END IF;
END sp_XoaSanPham;
/

CREATE OR REPLACE PROCEDURE sp_CapNhatNhanVien (
    p_MaNV VARCHAR2,
    p_TenNV VARCHAR2,
    p_GioiTinh VARCHAR2,
    p_DiaChi VARCHAR2,
    p_SoDT VARCHAR2,
    p_Email VARCHAR2,
    p_TenPhong VARCHAR2,
    p_Flag NUMBER,
    KQ OUT NUMBER
)
AS
BEGIN

    IF p_GioiTinh <> 'Nam' AND p_GioiTinh <> 'Nữ' THEN
        KQ := 1;
    END IF;

    IF p_Flag = 0 THEN
        INSERT INTO NhanVien
        VALUES (p_MaNV, p_TenNV, p_GioiTinh, p_DiaChi, p_SoDT, p_Email, p_TenPhong);
        KQ := 0;
    ELSE
        UPDATE NhanVien
        SET TenNV = p_TenNV,
            GioiTinh = p_GioiTinh,
            DiaChi = p_DiaChi,
            SoDT = p_SoDT,
            Email = p_Email,
            TenPhong = p_TenPhong
        WHERE MaNV = p_MaNV;
        KQ := 0;

    END IF;
END sp_CapNhatNhanVien;
/

CREATE OR REPLACE PROCEDURE sp_CapNhatSanPham (
    p_MaSP VARCHAR2,
    p_TenHang VARCHAR2,
    p_TenSP VARCHAR2,
    p_SoLuong NUMBER,
    p_MauSac VARCHAR2,
    p_GiaBan NUMBER,
    p_DonViTinh VARCHAR2,
    p_MoTa CLOB,
    p_Flag NUMBER,
    kq OUT NUMBER
)
AS
    v_MaHangSX VARCHAR2(10);
    v_dem NUMBER;
BEGIN

    SELECT COUNT(*)
    INTO v_dem
    FROM HangSX
    WHERE TenHang = p_TenHang;

    IF v_dem = 0 THEN
        kq := 1;
        RETURN;
    END IF;

    SELECT MaHangSX
    INTO v_MaHangSX
    FROM HangSX
    WHERE TenHang = p_TenHang;

    IF p_SoLuong < 0 THEN
        kq := 2;
        RETURN;
    END IF;

    IF p_Flag = 0 THEN

        INSERT INTO SanPham
        VALUES (p_MaSP,v_MaHangSX,p_TenSP,p_SoLuong,p_MauSac,p_GiaBan,p_DonViTinh,p_MoTa);

    ELSE
        UPDATE SanPham
        SET MaHangSX = v_MaHangSX,
            TenSP = p_TenSP,
            SoLuong = p_SoLuong,
            MauSac = p_MauSac,
            GiaBan = p_GiaBan,
            DonViTinh = p_DonViTinh,
            MoTa = p_MoTa
        WHERE MaSP = p_MaSP;
    END IF;
    kq := 0;
END sp_CapNhatSanPham;
/

CREATE OR REPLACE PROCEDURE sp_XoaSanPham (
    p_MaSP VARCHAR2,
    KQ OUT NUMBER
)
AS
    v_dem NUMBER;
BEGIN

    SELECT COUNT(*)
    INTO v_dem
    FROM SanPham
    WHERE MaSP = p_MaSP;

    IF v_dem = 0 THEN
        KQ := 1;
    ELSE
        DELETE FROM Nhap
        WHERE MaSP = p_MaSP;

        DELETE FROM Xuat
        WHERE MaSP = p_MaSP;

        DELETE FROM SanPham
        WHERE MaSP = p_MaSP;
        KQ := 0;
    END IF;
END sp_XoaSanPham;
/

CREATE OR REPLACE PROCEDURE sp_XoaNhanVien (
    p_MaNV VARCHAR2
)
AS
    v_dem NUMBER;
BEGIN

    SELECT COUNT(*)
    INTO v_dem
    FROM NhanVien
    WHERE MaNV = p_MaNV;

    IF v_dem = 0 THEN
        dbms_output.put_line('không tồn tại');
    ELSE
        DELETE FROM Nhap
        WHERE SoHDN IN (SELECT SoHDN FROM PNhap WHERE MaNV = p_MaNV);

        DELETE FROM Xuat
        WHERE SoHDX IN (SELECT SoHDX FROM PXuat WHERE MaNV = p_MaNV);

        DELETE FROM PNhap
        WHERE MaNV = p_MaNV;

        DELETE FROM PXuat
        WHERE MaNV = p_MaNV;

        DELETE FROM NhanVien
        WHERE MaNV = p_MaNV;
        dbms_output.put_line('đã xóa');

    END IF;

END sp_XoaNhanVien;
/

CREATE OR REPLACE PROCEDURE sp_XoaNhanVien (
    p_MaNV VARCHAR2,
    KQ OUT NUMBER
)
AS
    v_dem NUMBER;
BEGIN

    SELECT COUNT(*)
    INTO v_dem
    FROM NhanVien
    WHERE MaNV = p_MaNV;

    IF v_dem = 0 THEN
        KQ := 1;
    ELSE
        DELETE FROM Nhap
        WHERE SoHDN IN (SELECT SoHDN FROM PNhap WHERE MaNV = p_MaNV);

        DELETE FROM Xuat
        WHERE SoHDX IN (SELECT SoHDX FROM PXuat WHERE MaNV = p_MaNV);

        DELETE FROM PNhap
        WHERE MaNV = p_MaNV;

        DELETE FROM PXuat
        WHERE MaNV = p_MaNV;

        DELETE FROM NhanVien
        WHERE MaNV = p_MaNV;

        KQ := 0;
    END IF;
END sp_XoaNhanVien;
/

CREATE OR REPLACE PROCEDURE sp_NhapHangSX (
    p_MaHangSX VARCHAR2,
    p_TenHang VARCHAR2,
    p_DiaChi VARCHAR2,
    p_SoDT VARCHAR2,
    p_Email VARCHAR2,
    KQ OUT NUMBER
)
AS
    v_dem NUMBER;
BEGIN

    SELECT COUNT(*)
    INTO v_dem
    FROM HangSX
    WHERE TenHang = p_TenHang;

    IF v_dem > 0 THEN
        KQ := 1;
    ELSE

        INSERT INTO HangSX(MaHangSX, TenHang, DiaChi, SoDT, Email)
        VALUES(p_MaHangSX, p_TenHang, p_DiaChi, p_SoDT, p_Email);
        KQ := 0;
    END IF;
END sp_ThemHangSX;
/
            