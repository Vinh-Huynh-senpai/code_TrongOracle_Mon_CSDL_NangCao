CREATE TABLE Mathang (
Mahang VARCHAR2(5) CONSTRAINT pk_mathang PRIMARY KEY,
Tenhang VARCHAR2(50) NOT NULL,
Soluong NUMBER(10)
);
CREATE TABLE Nhatkybanhang (
Stt NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
Ngay DATE,
Nguoimua VARCHAR2(50),
Mahang VARCHAR2(5) REFERENCES Mathang(Mahang),
Soluong NUMBER(10),
Giaban NUMBER(15,2)
);

-- Dữ liệu mẫu Mathang
INSERT INTO Mathang VALUES ('1','Hang A', 100);
INSERT INTO Mathang VALUES ('2','Hang B', 200);
INSERT INTO Mathang VALUES ('3','Hang C', 150);

SET SERVEROUTPUT ON;
CREATE OR REPLACE TRIGGER trg_nhatkybanhang_insert
AFTER INSERT ON Nhatkybanhang
FOR EACH ROW
BEGIN
    UPDATE Mathang
    SET Soluong = Soluong - :NEW.Soluong
    WHERE Mahang = :NEW.Mahang;
    DBMS_OUTPUT.PUT_LINE('Đã insert');
END;
/
INSERT INTO Nhatkybanhang(Ngay,Nguoimua,Mahang,Soluong,Giaban)
VALUES(SYSDATE,'An','1',10,5000);

CREATE OR REPLACE TRIGGER trg_nhatkybanhang_update_soluong
AFTER UPDATE OF Soluong ON Nhatkybanhang
FOR EACH ROW
BEGIN
    UPDATE Mathang
    SET Soluong = Soluong - (:NEW.Soluong - :OLD.Soluong)
    WHERE Mahang = :NEW.Mahang;
    DBMS_OUTPUT.PUT_LINE('Đã update');
END;
/
UPDATE Nhatkybanhang
SET Soluong = 20
WHERE Stt = 1;

CREATE OR REPLACE TRIGGER trg_kiemtra
BEFORE INSERT ON Nhatkybanhang
FOR EACH ROW
DECLARE
    v_soluong NUMBER;
BEGIN
    SELECT Soluong INTO v_soluong
    FROM Mathang
    WHERE Mahang = :NEW.Mahang;
    IF :NEW.Soluong > v_soluong THEN
        RAISE_APPLICATION_ERROR(-20001,'Không đủ hàng trong kho');
    END IF;
    UPDATE Mathang
    SET Soluong = Soluong - :NEW.Soluong
    WHERE Mahang = :NEW.Mahang;
    DBMS_OUTPUT.PUT_LINE('Đã thêm vào');
END;
/
INSERT INTO Nhatkybanhang(Ngay,Nguoimua,Mahang,Soluong,Giaban)
VALUES(SYSDATE,'Binh','1',500,5000);

CREATE OR REPLACE TRIGGER trg_KIEMSOAT
FOR UPDATE ON Nhatkybanhang
COMPOUND TRIGGER
    v_count NUMBER := 0;
BEFORE EACH ROW IS
BEGIN
    v_count := v_count + 1;
END BEFORE EACH ROW;
AFTER STATEMENT IS
BEGIN
    IF v_count > 1 THEN
        RAISE_APPLICATION_ERROR(-20002,'Không update nhiều dòng');
    END IF;
END AFTER STATEMENT;
END;
/

CREATE OR REPLACE TRIGGER trg_KIEMSOAT_XOA
FOR DELETE ON Nhatkybanhang
COMPOUND TRIGGER
    v_count NUMBER := 0;
BEFORE EACH ROW IS
BEGIN
    v_count := v_count + 1;
END BEFORE EACH ROW;

AFTER STATEMENT IS
BEGIN
    IF v_count > 1 THEN
        RAISE_APPLICATION_ERROR(-20003,'Không xóa nhiều dòng');
    END IF;
END AFTER STATEMENT;
END;
/

CREATE OR REPLACE TRIGGER trg_update_nangcao
BEFORE UPDATE ON Nhatkybanhang
FOR EACH ROW
DECLARE
    v_soluong NUMBER;
BEGIN
    SELECT Soluong INTO v_soluong
    FROM Mathang
    WHERE Mahang = :NEW.Mahang;

    IF :NEW.Soluong < v_soluong THEN
        RAISE_APPLICATION_ERROR(-20004,'Số lượng không hợp lệ');
    ELSIF :NEW.Soluong = v_soluong THEN
        DBMS_OUTPUT.PUT_LINE('Không cập nhật');
    ELSE
        UPDATE Mathang
        SET Soluong = Soluong - (:NEW.Soluong - :OLD.Soluong)
        WHERE Mahang = :NEW.Mahang;
    END IF;
END;
/
