CREATE TABLE KHOA (
    Makhoa VARCHAR2(10) PRIMARY KEY,
    Tenkhoa VARCHAR2(100),
    Dienthoai VARCHAR2(15)
);
CREATE TABLE LOP (
    Malop VARCHAR2(10) PRIMARY KEY,
    Tenlop VARCHAR2(100),
    Khoa NUMBER(4),
    Hedt VARCHAR2(50),
    Namnhaphoc NUMBER(4),
    Makhoa VARCHAR2(10),
    CONSTRAINT fk_lop_khoa
        FOREIGN KEY (Makhoa)
        REFERENCES KHOA(Makhoa)
);
INSERT INTO KHOA VALUES ('CNTT', 'Cong nghe thong tin', '0909123456');
INSERT INTO KHOA VALUES ('QTKD', 'Quan tri kinh doanh', '0909555666');

INSERT INTO LOP VALUES ('ACNTT5', 'CNTT5', 32, 'Chinh quy', 2026, 'CNTT');



CREATE OR REPLACE PROCEDURE pro_insert_khoa(
    p_makhoa    VARCHAR2,
    p_tenkhoa   VARCHAR2,
    p_dienthoai VARCHAR2
)
IS
    v_count NUMBER;
BEGIN
    -- kiểm tra tên khoa tồn tại không
    SELECT COUNT(*)
    INTO v_count
    FROM KHOA
    WHERE Tenkhoa = p_tenkhoa;

    IF v_count > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Ten khoa da ton tai');
    ELSE
        INSERT INTO KHOA
        VALUES (p_makhoa, p_tenkhoa, p_dienthoai);

        DBMS_OUTPUT.PUT_LINE('Them thanh cong');
    END IF;
END;
/

SET SERVEROUTPUT ON;

BEGIN
    pro_insert_khoa('QLMT', 'Quan ly moi truong', '0911222333');
END;
/

BEGIN
    pro_insert_khoa('CNTT', 'Cong nghe thong tin', '09992323239');
END;
/

SELECT * FROM KHOA;

CREATE OR REPLACE PROCEDURE pro_insert_lop(
    p_malop       VARCHAR2,
    p_tenlop      VARCHAR2,
    p_khoa        NUMBER,
    p_hedt        VARCHAR2,
    p_namnhaphoc  NUMBER,
    p_makhoa      VARCHAR2
)
IS
    v_count1 NUMBER;
    v_count2 NUMBER;
BEGIN
    -- Kiểm tra tên lớp đã tồn tại chưa
    SELECT COUNT(*)
    INTO v_count1
    FROM LOP
    WHERE Tenlop = p_tenlop;

    IF v_count1 > 0 THEN
        DBMS_OUTPUT.PUT_LINE('Ten lop da ton tai');

    ELSE
        -- Kiểm tra Makhoa có tồn tại không
        SELECT COUNT(*)
        INTO v_count2
        FROM KHOA
        WHERE Makhoa = p_makhoa;

    IF v_count2 = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Ma khoa khong ton tai');
    ELSE
        INSERT INTO LOP
        VALUES (p_malop, p_tenlop, p_khoa, p_hedt, p_namnhaphoc, p_makhoa);

        DBMS_OUTPUT.PUT_LINE('Them lop thanh cong');
    END IF;
    END IF;

END;
/
SET SERVEROUTPUT ON;

BEGIN
    pro_insert_lop('AQTKD5', 'QTKD5', 41, 'Chinh quy', 2026, 'QTKD');
END;
/

BEGIN
    pro_insert_lop('AQTKD5', 'QTKD5', 43, 'Chinh quy', 2024, 'QTKD');
END;
/

BEGIN
    pro_insert_lop('ACNTT5', 'CNTT4', 42, 'Chinh quy', 2026, 'abcd');
END;
/

SELECT * FROM LOP;

CREATE OR REPLACE PROCEDURE pro_insert_khoa2(
    p_makhoa     VARCHAR2,
    p_tenkhoa    VARCHAR2,
    p_dienthoai  VARCHAR2,
    p_ketqua     OUT NUMBER
)
IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM KHOA
    WHERE Tenkhoa = p_tenkhoa;

    IF v_count > 0 THEN
        p_ketqua := 0;  
    ELSE
        INSERT INTO KHOA
        VALUES (p_makhoa, p_tenkhoa, p_dienthoai);

        p_ketqua := 1;  
    END IF;

END;
/

DECLARE
    v_kq NUMBER;
BEGIN
    PRO_INSERT_KHOA2('CNNT1', 'Cong nghe thong tin', '0911222333', v_kq);
    DBMS_OUTPUT.PUT_LINE('gia tri = ' || v_kq);
END;
/

DECLARE
    v_kq NUMBER;
BEGIN
    PRO_INSERT_KHOA2('KT', 'Ke toan', '0911222333', v_kq);
    DBMS_OUTPUT.PUT_LINE('Ket qua = ' || v_kq);
END;
/

DELETE FROM KHOA
WHERE Makhoa = 'KT';

CREATE OR REPLACE PROCEDURE pro_insert_lop2(
    p_malop       VARCHAR2,
    p_tenlop      VARCHAR2,
    p_khoa        NUMBER,
    p_hedt        VARCHAR2,
    p_namnhaphoc  NUMBER,
    p_makhoa      VARCHAR2,
    p_ketqua      OUT NUMBER
)
IS
    v_count1 NUMBER;
    v_count2 NUMBER;
BEGIN
    -- Kiểm tra tên lớp
    SELECT COUNT(*)
    INTO v_count1
    FROM LOP
    WHERE Tenlop = p_tenlop;

    IF v_count1 > 0 THEN
        p_ketqua := 0;

    ELSE
        -- Kiểm tra mã khoa
        SELECT COUNT(*)
        INTO v_count2
        FROM KHOA
        WHERE Makhoa = p_makhoa;

        IF v_count2 = 0 THEN
            p_ketqua := 1;
        ELSE
            INSERT INTO LOP
            VALUES (p_malop, p_tenlop, p_khoa, p_hedt, p_namnhaphoc, p_makhoa);

            p_ketqua := 2;
        END IF;

    END IF;

END;
/

DECLARE
    v_kq NUMBER;
BEGIN
    PRO_INSERT_LOP2('QTK41', 'QTKD K41', 41, 'Chinh quy', 2022, 'QTKD', v_kq);
    DBMS_OUTPUT.PUT_LINE('Ket qua = ' || v_kq);
END;
/

DECLARE
    v_kq NUMBER;
BEGIN
    PRO_INSERT_LOP2('CTK43', 'CNTT5', 43, 'Chinh quy', 2024, 'CNTT', v_kq);
    DBMS_OUTPUT.PUT_LINE('Ket qua = ' || v_kq);
END;
/

DECLARE
    v_kq NUMBER;
BEGIN
    PRO_INSERT_LOP2('KTK42', 'Ke toan K42', 42, 'Chinh quy', 2023, 'ABCEFG', v_kq);
    DBMS_OUTPUT.PUT_LINE('Ket qua = ' || v_kq);
END;
/

