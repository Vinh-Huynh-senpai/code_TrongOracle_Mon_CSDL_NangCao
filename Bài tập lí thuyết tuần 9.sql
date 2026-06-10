CREATE TABLE Hang(
    Mahang VARCHAR(10) PRIMARY KEY,
    Tenhang VARCHAR(50),
    Soluong INT,
    Giaban FLOAT
);
CREATE TABLE Hoadon(
    Mahd VARCHAR(10) PRIMARY KEY,
    Mahang VARCHAR(10),
    Soluongban INT,
    Ngayban DATE,
    FOREIGN KEY (Mahang) REFERENCES Hang(Mahang)
);
    
INSERT INTO Hang VALUES ('H01','But bi',50,5000);
INSERT INTO Hang VALUES ('H02','Vo hoc sinh',30,10000);
INSERT INTO Hang VALUES ('H03','But chi',50,50000);
INSERT INTO Hang VALUES ('H04','But chi',50,50000);

INSERT INTO Hoadon VALUES ('HD01','H01',5,SYSDATE);
INSERT INTO Hoadon VALUES ('HD02','H02',5,SYSDATE);
INSERT INTO Hoadon VALUES ('HD03','H03',5,SYSDATE);

CREATE OR REPLACE TRIGGER TR_INSERT_HOADON
BEFORE INSERT ON Hoadon
FOR EACH ROW
DECLARE
    v_soluong NUMBER;
    v_ton_tai NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_ton_tai
    FROM Hang
    WHERE Mahang = :NEW.Mahang;

    IF v_ton_tai = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Mã hàng không tồn tại');
    END IF;

    SELECT Soluong INTO v_soluong
    FROM Hang
    WHERE Mahang = :NEW.Mahang;

    IF :NEW.Soluongban > v_soluong THEN
        RAISE_APPLICATION_ERROR(-20001, 'Không đủ hàng trong kho');
    END IF;

    UPDATE Hang
    SET Soluong = Soluong - :NEW.Soluongban
    WHERE Mahang = :NEW.Mahang;
END;
/
SET SERVEROUTPUT ON;
CREATE OR REPLACE TRIGGER TR_DELETE_HOADON
AFTER DELETE ON Hoadon
FOR EACH ROW
BEGIN
    UPDATE Hang
    SET Soluong = Soluong + :OLD.Soluongban
    WHERE Mahang = :OLD.Mahang;
    DBMS_OUTPUT.PUT_LINE('Đã xóa và cập nhật lại');
END;
/

DELETE FROM Hoadon
WHERE Mahd = 'HD03';

CREATE OR REPLACE TRIGGER TR_UPDATE_HOADON
AFTER UPDATE ON Hoadon
FOR EACH ROW
BEGIN
    UPDATE Hang
    SET Soluong = Soluong - (:NEW.Soluongban - :OLD.Soluongban)
    WHERE Mahang = :NEW.Mahang;
    DBMS_OUTPUT.PUT_LINE('Đã cập nhật lại');
END;
/

UPDATE Hoadon
SET Soluongban = 20
WHERE Mahd = 'HD01';

