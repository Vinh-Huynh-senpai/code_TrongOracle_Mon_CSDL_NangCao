CREATE TABLE COURSE (
    COURSENO        NUMBER(8,0)     NOT NULL,
    DESCRIPTION     VARCHAR2(50),
    COST            NUMBER(9,2),
    PREREQUISITE    NUMBER(8,0),
    CREATEDBY       VARCHAR2(30)    NOT NULL,
    CREATEDDATE     DATE            NOT NULL,
    MODIFIEDBY      VARCHAR2(30)    NOT NULL,
    MODIFIEDDATE    DATE            NOT NULL,
    CONSTRAINT PK_COURSE PRIMARY KEY (COURSENO),
    CONSTRAINT FK_COURSE_PREREQ FOREIGN KEY (PREREQUISITE) REFERENCES COURSE(COURSENO)
);

CREATE TABLE INSTRUCTOR (
    INSTRUCTORID    NUMBER(8)       NOT NULL,
    SALUTATION      VARCHAR2(5),
    FIRSTNAME       VARCHAR2(25),
    LASTNAME        VARCHAR2(25),
    ADDRESS         VARCHAR2(50),
    PHONE           VARCHAR2(15),
    CREATEDBY       VARCHAR2(30)    NOT NULL,
    CREATEDDATE     DATE            NOT NULL,
    MODIFIEDBY      VARCHAR2(30)    NOT NULL,
    MODIFIEDDATE    DATE            NOT NULL,
    CONSTRAINT PK_INSTRUCTOR PRIMARY KEY (INSTRUCTORID)
);

CREATE TABLE CLASS (
    CLASSID         NUMBER(8,0)     NOT NULL,
    COURSENO        NUMBER(8,0)     NOT NULL,
    CLASSNO         NUMBER(3)       NOT NULL,
    STARTDATETIME   DATE,
    LOCATION        VARCHAR2(50),
    INSTRUCTORID    NUMBER(8,0)     NOT NULL,
    CAPACITY        NUMBER(3,0),
    CREATEDBY       VARCHAR2(30)    NOT NULL,
    CREATEDDATE     DATE            NOT NULL,
    MODIFIEDBY      VARCHAR2(30)    NOT NULL,
    MODIFIEDDATE    DATE            NOT NULL,
    CONSTRAINT PK_CLASS PRIMARY KEY (CLASSID),
    CONSTRAINT FK_CLASS_COURSE FOREIGN KEY (COURSENO) REFERENCES COURSE(COURSENO),
    CONSTRAINT FK_CLASS_INSTRUCTOR FOREIGN KEY (INSTRUCTORID) REFERENCES INSTRUCTOR(INSTRUCTORID)
);

CREATE TABLE STUDENT (
    STUDENTID         NUMBER(8,0)     NOT NULL,
    SALUTATION        VARCHAR2(5),
    FIRSTNAME         VARCHAR2(25),
    LASTNAME          VARCHAR2(25)    NOT NULL,
    ADDRESS           VARCHAR2(50),
    PHONE             VARCHAR2(15),
    EMPLOYER          VARCHAR2(50),
    REGISTRATIONDATE  DATE            NOT NULL,
    CREATEDBY         VARCHAR2(30)    NOT NULL,
    CREATEDDATE       DATE            NOT NULL,
    MODIFIEDBY        VARCHAR2(30)    NOT NULL,
    MODIFIEDDATE      DATE            NOT NULL,
    CONSTRAINT PK_STUDENT PRIMARY KEY (STUDENTID)
);

CREATE TABLE ENROLLMENT (
    STUDENTID     NUMBER(8,0)     NOT NULL,
    CLASSID       NUMBER(8,0)     NOT NULL,
    ENROLLDATE    DATE            NOT NULL,
    FINALGRADE    NUMBER(3,0),
    CREATEDBY     VARCHAR2(30)    NOT NULL,
    CREATEDDATE   DATE            NOT NULL,
    MODIFIEDBY    VARCHAR2(30)    NOT NULL,
    MODIFIEDDATE  DATE            NOT NULL,
    CONSTRAINT PK_ENROLLMENT PRIMARY KEY (STUDENTID, CLASSID),
    CONSTRAINT FK_ENROLLMENT_STUDENT FOREIGN KEY (STUDENTID) REFERENCES STUDENT(STUDENTID),
    CONSTRAINT FK_ENROLLMENT_CLASS FOREIGN KEY (CLASSID) REFERENCES CLASS(CLASSID)
);

CREATE TABLE GRADE (
    STUDENTID     NUMBER(8)       NOT NULL,
    CLASSID       NUMBER(8)       NOT NULL,
    GRADE         NUMBER(3)       NOT NULL,
    COMMENTS      VARCHAR2(2000),
    CREATEDBY     VARCHAR2(30)    NOT NULL,
    CREATEDDATE   DATE            NOT NULL,
    MODIFIEDBY    VARCHAR2(30)    NOT NULL,
    MODIFIEDDATE  DATE            NOT NULL,
    CONSTRAINT PK_GRADE PRIMARY KEY (STUDENTID, CLASSID),
    CONSTRAINT FK_GRADE_ENROLLMENT FOREIGN KEY (STUDENTID, CLASSID) REFERENCES ENROLLMENT(STUDENTID, CLASSID)
);
INSERT INTO COURSE (COURSENO, DESCRIPTION, COST, PREREQUISITE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (10, 'Cơ sở dữ liệu nâng cao', 1195, NULL, USER, SYSDATE, USER, SYSDATE);

INSERT INTO COURSE (COURSENO, DESCRIPTION, COST, PREREQUISITE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (20, 'Tin học nâng cao', 1195, 10, USER, SYSDATE, USER, SYSDATE);

INSERT INTO COURSE (COURSENO, DESCRIPTION, COST, PREREQUISITE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (30, 'Lập trình Java', 2195, 20, USER, SYSDATE, USER, SYSDATE);

INSERT INTO COURSE (COURSENO, DESCRIPTION, COST, PREREQUISITE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (40, 'Thiết kế Cơ sở dữ liệu', 1595, NULL, USER, SYSDATE, USER, SYSDATE);

INSERT INTO COURSE (COURSENO, DESCRIPTION, COST, PREREQUISITE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (50, 'Lập trình GIS', 2595, 40, USER, SYSDATE, USER, SYSDATE);

INSERT INTO INSTRUCTOR (INSTRUCTORID, SALUTATION, FIRSTNAME, LASTNAME, ADDRESS, PHONE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (200, 'Cô', 'Nguyễn', 'Thị Hương', 'Quận 4, TP.HCM', '0912345678', USER, SYSDATE, USER, SYSDATE);

INSERT INTO STUDENT (STUDENTID, SALUTATION, FIRSTNAME, LASTNAME, ADDRESS, PHONE, EMPLOYER, REGISTRATIONDATE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (101, 'Chị', 'Trần', 'Thị Hà', 'Quận 1, TP.HCM', '0123456789', 'FPT Software', SYSDATE-100, USER, SYSDATE, USER, SYSDATE);

INSERT INTO STUDENT (STUDENTID, SALUTATION, FIRSTNAME, LASTNAME, ADDRESS, PHONE, EMPLOYER, REGISTRATIONDATE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (102, 'Anh', 'Huỳnh', 'Bùi Quốc Vinh', 'Quận 12, TP.HCM', '0987654321', 'VNG Corporation', SYSDATE-90, USER, SYSDATE, USER, SYSDATE);

INSERT INTO STUDENT (STUDENTID, SALUTATION, FIRSTNAME, LASTNAME, ADDRESS, PHONE, EMPLOYER, REGISTRATIONDATE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (103, 'Chị', 'Lê', 'Thị Hà', 'Bình Thạnh, TP.HCM', '0912345678', NULL, SYSDATE-80, USER, SYSDATE, USER, SYSDATE);

INSERT INTO STUDENT (STUDENTID, SALUTATION, FIRSTNAME, LASTNAME, ADDRESS, PHONE, EMPLOYER, REGISTRATIONDATE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (104, 'Anh', 'Phạm', 'Minh Quân', 'Quận 2, TP.HCM', '0909876543', 'TMA Solutions', SYSDATE-70, USER, SYSDATE, USER, SYSDATE);

INSERT INTO STUDENT (STUDENTID, SALUTATION, FIRSTNAME, LASTNAME, ADDRESS, PHONE, EMPLOYER, REGISTRATIONDATE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (105, 'Chị', 'Đặng', 'Thị Ngọc', 'Bình Thạnh, TP.HCM', '0934567890', 'Viettel', SYSDATE-60, USER, SYSDATE, USER, SYSDATE);

INSERT INTO CLASS (CLASSID, COURSENO, CLASSNO, STARTDATETIME, LOCATION, INSTRUCTORID, CAPACITY, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (1002, 20, 1, TO_DATE('2026-05-15 13:00', 'YYYY-MM-DD HH24:MI'), 'Phòng B203', 200, 25, USER, SYSDATE, USER, SYSDATE);

INSERT INTO CLASS (CLASSID, COURSENO, CLASSNO, STARTDATETIME, LOCATION, INSTRUCTORID, CAPACITY, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (1005, 50, 1, TO_DATE('2026-06-20 08:00', 'YYYY-MM-DD HH24:MI'), 'Phòng B202', 200, 22, USER, SYSDATE, USER, SYSDATE);

INSERT INTO ENROLLMENT (STUDENTID, CLASSID, ENROLLDATE, FINALGRADE, CREATEDBY, CREATEDDATE, MODIFIEDBY, MODIFIEDDATE)
VALUES (101, 1002, SYSDATE-40, 92, USER, SYSDATE, USER, SYSDATE);

COMMIT;
ALTER TABLE INSTRUCTOR MODIFY SALUTATION VARCHAR2(10);
ALTER TABLE STUDENT     MODIFY SALUTATION VARCHAR2(10);

DELETE FROM ENROLLMENT
WHERE STUDENTID = 101 AND CLASSID = 1002;
DELETE FROM CLASS
WHERE CLASSID IN (1002, 1005);
DELETE FROM STUDENT
WHERE STUDENTID IN (101, 102, 103, 104, 105);
DELETE FROM INSTRUCTOR
WHERE INSTRUCTORID = 200;
DELETE FROM COURSE
WHERE COURSENO IN (10, 20, 30, 40, 50);

--Cau 1a
CREATE TABLE Cau1 (
ID NUMBER,
NAME VARCHAR2(20)
);
--Cau 1b
CREATE SEQUENCE Cau1Seq
START WITH 5
INCREMENT BY 5;

--Cau 1c-f
DECLARE
v_name VARCHAR2(50);
v_id NUMBER;
BEGIN
-- [d] Them sinh vien dang ki nhieu mon nhat
SELECT firstname || ' ' || lastname
INTO v_name
FROM student
WHERE studentid = (
SELECT studentid FROM enrollment
GROUP BY studentid
HAVING COUNT(*) = (SELECT MAX(COUNT(*)) FROM enrollment GROUP BY
studentid)
FETCH FIRST 1 ROWS ONLY
);

INSERT INTO Cau1 (ID, NAME)
VALUES (Cau1Seq.NEXTVAL, v_name);
SAVEPOINT sp_a; -- Savepoint A

-- [e] Them sinh vien dang ki it mon nhat
SELECT firstname || ' ' || lastname
INTO v_name
FROM student
WHERE studentid = (
SELECT studentid FROM enrollment
GROUP BY studentid
HAVING COUNT(*) = (SELECT MIN(COUNT(*)) FROM enrollment GROUP BY
studentid)
FETCH FIRST 1 ROWS ONLY
);

INSERT INTO Cau1 (ID, NAME)
VALUES (Cau1Seq.NEXTVAL, v_name);
SAVEPOINT sp_b; -- Savepoint B

-- [f] Them giao vien day nhieu lop nhat
SELECT i.firstname || ' ' || i.lastname
INTO v_name
FROM instructor i
WHERE i.instructorid = (
SELECT instructorid FROM class
GROUP BY instructorid
HAVING COUNT(*) = (SELECT MAX(COUNT(*)) FROM class GROUP BY
instructorid)
FETCH FIRST 1 ROWS ONLY
);

INSERT INTO Cau1 (ID, NAME)
VALUES (Cau1Seq.NEXTVAL, v_name);
SAVEPOINT sp_c; -- Savepoint C

-- [g] SELECT INTO: lay ID cua giao vien vua them vao bien v_id
SELECT ID INTO v_id
FROM Cau1
WHERE NAME = v_name;

DBMS_OUTPUT.PUT_LINE('ID giao vien nhieu lop: ' || v_id);

-- [h] Rollback giao vien nhieu lop (ve Savepoint B)
ROLLBACK TO sp_b;

-- [i] Them giao vien it lop nhat, dung v_id da luu
SELECT i.firstname || ' ' || i.lastname
INTO v_name
FROM instructor i
WHERE i.instructorid = (
SELECT instructorid FROM class
GROUP BY instructorid
HAVING COUNT(*) = (SELECT MIN(COUNT(*)) FROM class GROUP BY
instructorid)
FETCH FIRST 1 ROWS ONLY
);

INSERT INTO Cau1 (ID, NAME)
VALUES (v_id, v_name); -- Dung v_id (khong phai sequence)

-- [j] Them lai giao vien nhieu lop, dung sequence
SELECT i.firstname || ' ' || i.lastname
INTO v_name
FROM instructor i
WHERE i.instructorid = (
SELECT instructorid FROM class
GROUP BY instructorid
HAVING COUNT(*) = (SELECT MAX(COUNT(*)) FROM class GROUP BY
instructorid)
FETCH FIRST 1 ROWS ONLY
);

INSERT INTO Cau1 (ID, NAME)
VALUES (Cau1Seq.NEXTVAL, v_name); -- Dung sequence

COMMIT;
DBMS_OUTPUT.PUT_LINE('Hoan tat! Kiem tra: SELECT * FROM Cau1;');

EXCEPTION
WHEN NO_DATA_FOUND THEN
DBMS_OUTPUT.PUT_LINE('Loi: Khong tim thay du lieu!');
ROLLBACK;
WHEN OTHERS THEN
DBMS_OUTPUT.PUT_LINE('Loi: ' || SQLERRM);
ROLLBACK;
END;
/

--Cau 2
DECLARE
v_sid NUMBER := &ma_sinh_vien;
v_fname VARCHAR2(25) := '&ho_sinh_vien';
v_lname VARCHAR2(25) := '&ten_sinh_vien';
v_addr VARCHAR2(50) := '&dia_chi';
v_found VARCHAR2(50);
v_classes NUMBER;
BEGIN
-- Thu tim sinh vien theo ma vua nhap
SELECT firstname || ' ' || lastname
INTO v_found
FROM student
WHERE studentid = v_sid;

-- Neu tim thay: dem so lop dang hoc
SELECT COUNT(*)
INTO v_classes
FROM enrollment
WHERE studentid = v_sid;

DBMS_OUTPUT.PUT_LINE('Ho ten: ' || v_found);
DBMS_OUTPUT.PUT_LINE('So lop dang hoc: ' || v_classes);

EXCEPTION
WHEN NO_DATA_FOUND THEN
-- Sinh vien chua ton tai: them moi
DBMS_OUTPUT.PUT_LINE('Sinh vien chua ton tai. Dang them moi...');
INSERT INTO student (studentid, firstname, lastname, address,
registrationdate, createdby, createddate,
modifiedby, modifieddate)
VALUES (v_sid, v_fname, v_lname, v_addr,
SYSDATE, USER, SYSDATE, USER, SYSDATE);
COMMIT;
DBMS_OUTPUT.PUT_LINE('Da them sinh vien moi: ' || v_fname || ' ' ||
v_lname);
END;
/

--Bai 2
--Cau 1
DECLARE
v_instructor_id NUMBER := &ma_giao_vien;
v_so_lop NUMBER;
BEGIN
-- Dem so lop giao vien dang day
SELECT COUNT(*)
INTO v_so_lop
FROM class
WHERE instructorid = v_instructor_id;

-- Phan nhanh theo ket qua
IF v_so_lop >= 5 THEN
DBMS_OUTPUT.PUT_LINE('Giao vien nay nen nghi ngoi!');
ELSE
DBMS_OUTPUT.PUT_LINE('So lop giao vien dang day: ' || v_so_lop);
END IF;

EXCEPTION
WHEN NO_DATA_FOUND THEN
DBMS_OUTPUT.PUT_LINE('Khong tim thay giao vien co ma: ' ||
v_instructor_id);
END;
/

--Cau 2
SET SERVEROUTPUT ON;

DECLARE
v_sid NUMBER := &ma_sinh_vien;
v_cid NUMBER := &ma_lop;
v_score NUMBER;
v_grade VARCHAR2(2);
v_check NUMBER;
BEGIN
-- Kiem tra sinh vien ton tai
SELECT COUNT(*) INTO v_check
FROM student WHERE studentid = v_sid;
IF v_check = 0 THEN
DBMS_OUTPUT.PUT_LINE('Loi: Ma sinh vien ' || v_sid || ' khong ton tai!');
RETURN;
END IF;

-- Kiem tra lop ton tai
SELECT COUNT(*) INTO v_check
FROM class WHERE classid = v_cid;
IF v_check = 0 THEN
DBMS_OUTPUT.PUT_LINE('Loi: Ma lop ' || v_cid || ' khong ton tai!');
RETURN;
END IF;

-- Lay diem cua sinh vien trong lop
SELECT finalgrade
INTO v_score
FROM enrollment
WHERE studentid = v_sid AND classid = v_cid;

-- Quy doi diem so sang diem chu bang CASE
CASE
WHEN v_score >= 90 THEN v_grade := 'A';
WHEN v_score >= 80 THEN v_grade := 'B';
WHEN v_score >= 70 THEN v_grade := 'C';
WHEN v_score >= 50 THEN v_grade := 'D';
ELSE v_grade := 'F';
END CASE;

DBMS_OUTPUT.PUT_LINE('Diem so: ' || v_score || ' -> Diem chu: ' || v_grade);

EXCEPTION
WHEN NO_DATA_FOUND THEN
DBMS_OUTPUT.PUT_LINE('Sinh vien chua dang ky lop nay hoac chua co diem!');
END;
/

--Bai 3
DECLARE
-- Cursor 1: Duyet tung mon hoc
CURSOR cur_course IS
SELECT courseno, description
FROM course
ORDER BY courseno;
-- Cursor 2: Lay lop hoc cua mot mon (co doi so)
CURSOR cur_class (p_courseno NUMBER) IS
SELECT c.classno, COUNT(e.studentid) AS so_sv
FROM class c
LEFT JOIN enrollment e ON c.classid = e.classid
WHERE c.courseno = p_courseno
GROUP BY c.classno
ORDER BY c.classno;
v_courseno course.courseno%TYPE;
v_desc course.description%TYPE;
v_classno class.classno%TYPE;
v_count NUMBER;
BEGIN
-- Duyet cursor ngoai: tung mon hoc
OPEN cur_course;
LOOP
FETCH cur_course INTO v_courseno, v_desc;
EXIT WHEN cur_course%NOTFOUND;
-- In ten mon hoc
DBMS_OUTPUT.PUT_LINE(v_courseno || ' ' || v_desc);
-- Mo cursor trong voi doi so la ma mon hoc hien tai
OPEN cur_class(v_courseno);
LOOP
FETCH cur_class INTO v_classno, v_count;
EXIT WHEN cur_class%NOTFOUND;
DBMS_OUTPUT.PUT_LINE('Lop: ' || v_classno || ' co so luong sinh vien dang ki: ' || v_count);
END LOOP;
CLOSE cur_class;
END LOOP;
CLOSE cur_course;
EXCEPTION
WHEN OTHERS THEN
IF cur_course%ISOPEN THEN CLOSE cur_course; END IF;
IF cur_class%ISOPEN THEN CLOSE cur_class; END IF;
DBMS_OUTPUT.PUT_LINE('Loi: ' || SQLERRM);
END;
/

--Bai 4
--Cau 1a
CREATE OR REPLACE PROCEDURE find_sname
(i_student_id IN student.studentid%TYPE,
o_first_name OUT student.firstname%TYPE,
o_last_name OUT student.lastname%TYPE)
IS
BEGIN
SELECT firstname, lastname
INTO o_first_name, o_last_name
FROM student
WHERE studentid = i_student_id;

EXCEPTION
WHEN NO_DATA_FOUND THEN
o_first_name := NULL;
o_last_name := NULL;
DBMS_OUTPUT.PUT_LINE('Khong tim thay sinh vien ID: ' ||
i_student_id);
END find_sname;
/

--Cau 1b
CREATE OR REPLACE PROCEDURE print_student_name
(i_student_id IN student.studentid%TYPE)
IS
v_first student.firstname%TYPE;
v_last student.lastname%TYPE;
BEGIN
-- Goi thu tuc find_sname da co san
find_sname(i_student_id, v_first, v_last);

IF v_first IS NOT NULL OR v_last IS NOT NULL THEN
DBMS_OUTPUT.PUT_LINE('Ho ten sinh vien: ' || v_first || ' ' ||
v_last);
END IF;
END print_student_name;
/

-- Goi thu tuc de kiem tra:
BEGIN
print_student_name(101);
END;
/

--Cau 2
CREATE OR REPLACE PROCEDURE Discount
IS
BEGIN
FOR rec IN (
SELECT c.courseno, c.description, c.cost
FROM course c
WHERE (SELECT COUNT(*) FROM enrollment e
JOIN class cl ON e.classid = cl.classid
WHERE cl.courseno = c.courseno) > 15

) LOOP
-- Giam gia 5%
UPDATE course
SET cost = cost * 0.95
WHERE courseno = rec.courseno;

DBMS_OUTPUT.PUT_LINE('Da giam gia mon hoc: ' || rec.description

|| ' | Gia cu: ' || rec.cost
|| ' | Gia moi: ' || ROUND(rec.cost * 0.95, 2));

END LOOP;

COMMIT;
DBMS_OUTPUT.PUT_LINE('Hoan tat giam gia.');
EXCEPTION
WHEN OTHERS THEN
ROLLBACK;
DBMS_OUTPUT.PUT_LINE('Loi: ' || SQLERRM);
END Discount;
/

-- Goi thu tuc:
BEGIN Discount; END;
/

--Cau 3
CREATE OR REPLACE FUNCTION Total_cost_for_student
(p_student_id IN student.studentid%TYPE)
RETURN NUMBER
IS
v_total NUMBER;
v_check NUMBER;
BEGIN
-- Kiem tra sinh vien co ton tai khong
SELECT COUNT(*) INTO v_check
FROM student WHERE studentid = p_student_id;

IF v_check = 0 THEN
RETURN NULL; -- Sinh vien khong ton tai
END IF;

-- Tinh tong chi phi: sum(cost cua tung mon da dang ky)
SELECT NVL(SUM(co.cost), 0)
INTO v_total
FROM enrollment e
JOIN class cl ON e.classid = cl.classid
JOIN course co ON cl.courseno = co.courseno
WHERE e.studentid = p_student_id;

RETURN v_total;

EXCEPTION
WHEN OTHERS THEN
RETURN NULL;
END Total_cost_for_student;
/

-- Goi ham de kiem tra:
SELECT Total_cost_for_student(101) AS "Tong chi phi" FROM DUAL;

-- Hoac trong PL/SQL:
BEGIN
DBMS_OUTPUT.PUT_LINE('Tong chi phi: ' || Total_cost_for_student(101));
END;
/

--Bai 5
--Cau 1
CREATE OR REPLACE TRIGGER trg_course_audit
BEFORE INSERT OR UPDATE ON COURSE
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
-- Luon cap nhat modified (ca khi INSERT lan UPDATE)
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_course_audit;
/

CREATE OR REPLACE TRIGGER trg_class_audit
BEFORE INSERT OR UPDATE ON CLASS
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
    
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_class_audit;
/

-- STUDENT
CREATE OR REPLACE TRIGGER trg_student_audit
BEFORE INSERT OR UPDATE ON STUDENT 
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
    
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_student_audit;
/

-- ENROLLMENT
CREATE OR REPLACE TRIGGER trg_enrollment_audit
BEFORE INSERT OR UPDATE ON enrollment 
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
    
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_student_audit;
/

-- INSTRUCTOR
CREATE OR REPLACE TRIGGER trg_instructor_audit
BEFORE INSERT OR UPDATE ON instructor 
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
    
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_student_audit;
/

-- GRADE
CREATE OR REPLACE TRIGGER trg_grade_audit
BEFORE INSERT OR UPDATE ON grade 
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
    
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_student_audit;
/

--Cau 2
CREATE OR REPLACE TRIGGER trg_max_enrollment
BEFORE INSERT ON enrollment
FOR EACH ROW
DECLARE
v_so_lop NUMBER;
BEGIN
-- Dem so lop sinh vien nay dang dang ky
SELECT COUNT(*)
INTO v_so_lop
FROM enrollment
WHERE studentid = :NEW.studentid;

-- Neu da co 3 lop tro len thi tu choi
IF v_so_lop >= 3 THEN
RAISE_APPLICATION_ERROR(
-20001,
'Sinh vien ' || :NEW.studentid ||
' da dang ky du 3 lop! Khong the dang ky them.'
);
END IF;
END trg_max_enrollment;
/

-- Kiem tra trigger:
-- Gia su sinh vien 101 da co 3 lop, thu them lop thu 4:
INSERT INTO enrollment (studentid, classid, enrolldate, createdby, createddate, modifiedby, modifieddate)
VALUES (101, 1004, SYSDATE, USER, SYSDATE, USER, SYSDATE);

--Bai 2
--Cau 1
DECLARE
v_instructor_id NUMBER := &ma_giao_vien;
v_so_lop NUMBER;
BEGIN
-- Dem so lop giao vien dang day
SELECT COUNT(*)
INTO v_so_lop
FROM class
WHERE instructorid = v_instructor_id;

-- Phan nhanh theo ket qua
IF v_so_lop >= 5 THEN
DBMS_OUTPUT.PUT_LINE('Giao vien nay nen nghi ngoi!');
ELSE
DBMS_OUTPUT.PUT_LINE('So lop giao vien dang day: ' || v_so_lop);
END IF;

EXCEPTION
WHEN NO_DATA_FOUND THEN
DBMS_OUTPUT.PUT_LINE('Khong tim thay giao vien co ma: ' ||
v_instructor_id);
END;
/

--Cau 2
SET SERVEROUTPUT ON;

DECLARE
v_sid NUMBER := &ma_sinh_vien;
v_cid NUMBER := &ma_lop;
v_score NUMBER;
v_grade VARCHAR2(2);
v_check NUMBER;
BEGIN
-- Kiem tra sinh vien ton tai
SELECT COUNT(*) INTO v_check
FROM student WHERE studentid = v_sid;
IF v_check = 0 THEN
DBMS_OUTPUT.PUT_LINE('Loi: Ma sinh vien ' || v_sid || ' khong ton tai!');
RETURN;
END IF;

-- Kiem tra lop ton tai
SELECT COUNT(*) INTO v_check
FROM class WHERE classid = v_cid;
IF v_check = 0 THEN
DBMS_OUTPUT.PUT_LINE('Loi: Ma lop ' || v_cid || ' khong ton tai!');
RETURN;
END IF;

-- Lay diem cua sinh vien trong lop
SELECT finalgrade
INTO v_score
FROM enrollment
WHERE studentid = v_sid AND classid = v_cid;

-- Quy doi diem so sang diem chu bang CASE
CASE
WHEN v_score >= 90 THEN v_grade := 'A';
WHEN v_score >= 80 THEN v_grade := 'B';
WHEN v_score >= 70 THEN v_grade := 'C';
WHEN v_score >= 50 THEN v_grade := 'D';
ELSE v_grade := 'F';
END CASE;

DBMS_OUTPUT.PUT_LINE('Diem so: ' || v_score || ' -> Diem chu: ' || v_grade);

EXCEPTION
WHEN NO_DATA_FOUND THEN
DBMS_OUTPUT.PUT_LINE('Sinh vien chua dang ky lop nay hoac chua co diem!');
END;
/
--Bai 3
DECLARE
-- Cursor 1: Duyet tung mon hoc
CURSOR cur_course IS
SELECT courseno, description
FROM course
ORDER BY courseno;
-- Cursor 2: Lay lop hoc cua mot mon (co doi so)
CURSOR cur_class (p_courseno NUMBER) IS
SELECT c.classno, COUNT(e.studentid) AS so_sv
FROM class c
LEFT JOIN enrollment e ON c.classid = e.classid
WHERE c.courseno = p_courseno
GROUP BY c.classno
ORDER BY c.classno;
v_courseno course.courseno%TYPE;
v_desc course.description%TYPE;
v_classno class.classno%TYPE;
v_count NUMBER;
BEGIN
-- Duyet cursor ngoai: tung mon hoc
OPEN cur_course;
LOOP
FETCH cur_course INTO v_courseno, v_desc;
EXIT WHEN cur_course%NOTFOUND;
-- In ten mon hoc
DBMS_OUTPUT.PUT_LINE(v_courseno || ' ' || v_desc);
-- Mo cursor trong voi doi so la ma mon hoc hien tai
OPEN cur_class(v_courseno);
LOOP
FETCH cur_class INTO v_classno, v_count;
EXIT WHEN cur_class%NOTFOUND;
DBMS_OUTPUT.PUT_LINE('Lop: ' || v_classno || ' co so luong sinh vien dang ki: ' || v_count);
END LOOP;
CLOSE cur_class;
END LOOP;
CLOSE cur_course;
EXCEPTION
WHEN OTHERS THEN
IF cur_course%ISOPEN THEN CLOSE cur_course; END IF;
IF cur_class%ISOPEN THEN CLOSE cur_class; END IF;
DBMS_OUTPUT.PUT_LINE('Loi: ' || SQLERRM);
END;
/
--Bai 4
--Cau 1a
CREATE OR REPLACE PROCEDURE find_sname
(i_student_id IN student.studentid%TYPE,
o_first_name OUT student.firstname%TYPE,
o_last_name OUT student.lastname%TYPE)
IS
BEGIN
SELECT firstname, lastname
INTO o_first_name, o_last_name
FROM student
WHERE studentid = i_student_id;

EXCEPTION
WHEN NO_DATA_FOUND THEN
o_first_name := NULL;
o_last_name := NULL;
DBMS_OUTPUT.PUT_LINE('Khong tim thay sinh vien ID: ' ||
i_student_id);
END find_sname;
/
--Cau 1b
CREATE OR REPLACE PROCEDURE print_student_name
(i_student_id IN student.studentid%TYPE)
IS
v_first student.firstname%TYPE;
v_last student.lastname%TYPE;
BEGIN
-- Goi thu tuc find_sname da co san
find_sname(i_student_id, v_first, v_last);

IF v_first IS NOT NULL OR v_last IS NOT NULL THEN
DBMS_OUTPUT.PUT_LINE('Ho ten sinh vien: ' || v_first || ' ' ||
v_last);
END IF;
END print_student_name;
/

-- Goi thu tuc de kiem tra:
BEGIN
print_student_name(101);
END;
/
--Cau 2
CREATE OR REPLACE PROCEDURE Discount
IS
BEGIN
FOR rec IN (
SELECT c.courseno, c.description, c.cost
FROM course c
WHERE (SELECT COUNT(*) FROM enrollment e
JOIN class cl ON e.classid = cl.classid
WHERE cl.courseno = c.courseno) > 15

) LOOP
-- Giam gia 5%
UPDATE course
SET cost = cost * 0.95
WHERE courseno = rec.courseno;

DBMS_OUTPUT.PUT_LINE('Da giam gia mon hoc: ' || rec.description

|| ' | Gia cu: ' || rec.cost
|| ' | Gia moi: ' || ROUND(rec.cost * 0.95, 2));

END LOOP;

COMMIT;
DBMS_OUTPUT.PUT_LINE('Hoan tat giam gia.');
EXCEPTION
WHEN OTHERS THEN
ROLLBACK;
DBMS_OUTPUT.PUT_LINE('Loi: ' || SQLERRM);
END Discount;
/

-- Goi thu tuc:
BEGIN Discount; END;
/
--Cau 3
CREATE OR REPLACE FUNCTION Total_cost_for_student
(p_student_id IN student.studentid%TYPE)
RETURN NUMBER
IS
v_total NUMBER;
v_check NUMBER;
BEGIN
-- Kiem tra sinh vien co ton tai khong
SELECT COUNT(*) INTO v_check
FROM student WHERE studentid = p_student_id;

IF v_check = 0 THEN
RETURN NULL; -- Sinh vien khong ton tai
END IF;

-- Tinh tong chi phi: sum(cost cua tung mon da dang ky)
SELECT NVL(SUM(co.cost), 0)
INTO v_total
FROM enrollment e
JOIN class cl ON e.classid = cl.classid
JOIN course co ON cl.courseno = co.courseno
WHERE e.studentid = p_student_id;

RETURN v_total;

EXCEPTION
WHEN OTHERS THEN
RETURN NULL;
END Total_cost_for_student;
/

-- Goi ham de kiem tra:
SELECT Total_cost_for_student(101) AS "Tong chi phi" FROM DUAL;

-- Hoac trong PL/SQL:
BEGIN
DBMS_OUTPUT.PUT_LINE('Tong chi phi: ' || Total_cost_for_student(101));
END;
/
--Bai 5
--Cau 1
CREATE OR REPLACE TRIGGER trg_course_audit
BEFORE INSERT OR UPDATE ON COURSE
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
-- Luon cap nhat modified (ca khi INSERT lan UPDATE)
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_course_audit;
/

CREATE OR REPLACE TRIGGER trg_class_audit
BEFORE INSERT OR UPDATE ON CLASS
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
    
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_class_audit;
/

-- STUDENT
CREATE OR REPLACE TRIGGER trg_student_audit
BEFORE INSERT OR UPDATE ON STUDENT 
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
    
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_student_audit;
/

-- ENROLLMENT
CREATE OR REPLACE TRIGGER trg_enrollment_audit
BEFORE INSERT OR UPDATE ON enrollment 
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
    
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_student_audit;
/

-- INSTRUCTOR
CREATE OR REPLACE TRIGGER trg_instructor_audit
BEFORE INSERT OR UPDATE ON instructor 
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
    
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_student_audit;
/

-- GRADE
CREATE OR REPLACE TRIGGER trg_grade_audit
BEFORE INSERT OR UPDATE ON grade 
FOR EACH ROW
BEGIN
IF INSERTING THEN
:NEW.CREATEDBY   := USER;
:NEW.CREATEDDATE := SYSDATE;
END IF;
    
:NEW.MODIFIEDBY   := USER;
:NEW.MODIFIEDDATE := SYSDATE;
END trg_student_audit;
/
--Cau 2
CREATE OR REPLACE TRIGGER trg_max_enrollment
BEFORE INSERT ON enrollment
FOR EACH ROW
DECLARE
v_so_lop NUMBER;
BEGIN
-- Dem so lop sinh vien nay dang dang ky
SELECT COUNT(*)
INTO v_so_lop
FROM enrollment
WHERE studentid = :NEW.studentid;

-- Neu da co 3 lop tro len thi tu choi
IF v_so_lop >= 3 THEN
RAISE_APPLICATION_ERROR(
-20001,
'Sinh vien ' || :NEW.studentid ||
' da dang ky du 3 lop! Khong the dang ky them.'
);
END IF;
END trg_max_enrollment;
/

-- Kiem tra trigger:
-- Gia su sinh vien 101 da co 3 lop, thu them lop thu 4:
INSERT INTO enrollment (studentid, classid, enrolldate, createdby, createddate, modifiedby, modifieddate)
VALUES (101, 1004, SYSDATE, USER, SYSDATE, USER, SYSDATE);
-- -> Oracle se bao loi ORA-20001

--câu 1.1
CREATE OR REPLACE VIEW vw_course_summary AS
SELECT co.courseno,
co.description,
co.cost,
COUNT(DISTINCT cl.classid) AS so_lop,
COUNT(e.studentid) AS tong_sv
FROM course co
LEFT JOIN class cl ON co.courseno = cl.courseno
LEFT JOIN enrollment e ON cl.classid = e.classid
GROUP BY co.courseno, co.description, co.cost
ORDER BY tong_sv DESC;

-- Kiem tra view:
SELECT * FROM vw_course_summary;

--câu 1.2
CREATE OR REPLACE VIEW vw_student_status AS
SELECT s.studentid,
s.firstname || ' ' || s.lastname AS ho_ten,
COUNT(e.classid) AS so_lop_hoc,
NVL(SUM(co.cost), 0) AS tong_hoc_phi,
ROUND(AVG(e.finalgrade), 2) AS diem_tb
FROM student s
JOIN enrollment e ON s.studentid = e.studentid
JOIN class cl ON e.classid = cl.classid
JOIN course co ON cl.courseno = co.courseno
GROUP BY s.studentid, s.firstname, s.lastname
HAVING COUNT(e.classid) >= 1
ORDER BY s.studentid;

SELECT * FROM vw_student_status;

--câu 1.3
CREATE OR REPLACE VIEW vw_class_availability AS
SELECT cl.classid,
cl.courseno,
co.description,
i.firstname || ' ' || i.lastname AS ten_giao_vien,
cl.capacity,
COUNT(e.studentid) AS so_da_dk,
cl.capacity - COUNT(e.studentid) AS cho_trong,
CASE
WHEN cl.capacity - COUNT(e.studentid) > 0 THEN 'Con cho'
ELSE 'Het cho'
END AS trang_thai
FROM class cl
JOIN course co ON cl.courseno = co.courseno
JOIN instructor i ON cl.instructorid = i.instructorid
LEFT JOIN enrollment e ON cl.classid = e.classid
GROUP BY cl.classid, cl.courseno, co.description,
i.firstname, i.lastname, cl.capacity
HAVING cl.capacity - COUNT(e.studentid) > 0
ORDER BY cl.classid;
SELECT * FROM vw_class_availability;

--câu 1.4
CREATE OR REPLACE VIEW vw_top_courses AS
SELECT courseno, description, cost, tong_dk, hang
FROM (
SELECT co.courseno,
co.description,
co.cost,
COUNT(e.studentid) AS tong_dk,
RANK() OVER (ORDER BY COUNT(e.studentid) DESC) AS hang
FROM course co
LEFT JOIN class cl ON co.courseno = cl.courseno
LEFT JOIN enrollment e ON cl.classid = e.classid
GROUP BY co.courseno, co.description, co.cost
)
WHERE hang <= 5
ORDER BY hang
WITH READ ONLY;

SELECT * FROM vw_top_courses;

-- Thu INSERT vao view nay (se bao loi ORA-42399):
INSERT INTO vw_top_courses (courseno, description, cost)
VALUES (999, 'Test', 100);
-- Oracle bao: ORA-42399: cannot perform a DML operation on a read-only view

--câu 1.5
CREATE OR REPLACE VIEW vw_pending_enrollment AS
SELECT studentid, classid, enrolldate, finalgrade,
createdby, createddate, modifiedby, modifieddate
FROM enrollment
WHERE finalgrade IS NULL
WITH CHECK OPTION;

SELECT * FROM vw_pending_enrollment;

-- INSERT 1: FinalGrade = NULL -> THANH CONG (thoa dieu kien WHERE)
INSERT INTO vw_pending_enrollment
(studentid, classid, enrolldate, createdby, createddate,
modifiedby, modifieddate)
VALUES (999, 1, SYSDATE, USER, SYSDATE, USER, SYSDATE);
-- INSERT 2: FinalGrade = 85 -> LOI ORA-01402 (vi pham WITH CHECK OPTION)
INSERT INTO vw_pending_enrollment
(studentid, classid, enrolldate, finalgrade,
createdby, createddate, modifiedby, modifieddate)
VALUES (998, 1, SYSDATE, 85, USER, SYSDATE, USER, SYSDATE);
-- ORA-01402: view WITH CHECK OPTION where-clause violation

--câu 2.1
CREATE OR REPLACE PROCEDURE enroll_student
(p_studentid IN NUMBER,
p_classid IN NUMBER)
IS
v_check NUMBER;
v_capacity NUMBER;
v_enrolled NUMBER;
BEGIN
-- DK1: Sinh vien phai ton tai
SELECT COUNT(*) INTO v_check FROM student WHERE studentid =
p_studentid;
IF v_check = 0 THEN
DBMS_OUTPUT.PUT_LINE('[LOI] Sinh vien ' || p_studentid || ' khong
ton tai!');
RETURN;
END IF;

-- DK2: Lop hoc phai ton tai
SELECT COUNT(*) INTO v_check FROM class WHERE classid =
p_classid;
IF v_check = 0 THEN
DBMS_OUTPUT.PUT_LINE('[LOI] Lop hoc ' || p_classid || ' khong ton
tai!');
RETURN;
END IF;

-- DK3: Kiem tra con cho trong
SELECT capacity INTO v_capacity FROM class WHERE classid =
p_classid;
SELECT COUNT(*) INTO v_enrolled FROM enrollment WHERE classid =
p_classid;
IF v_enrolled >= v_capacity THEN
DBMS_OUTPUT.PUT_LINE('[LOI] Lop ' || p_classid || ' da day! ('
|| v_enrolled || '/' || v_capacity || ')');
RETURN;
END IF;

-- DK4: Sinh vien chua dang ky lop nay
SELECT COUNT(*) INTO v_check FROM enrollment
WHERE studentid = p_studentid AND classid = p_classid;
IF v_check > 0 THEN
DBMS_OUTPUT.PUT_LINE('[LOI] Sinh vien da dang ky lop nay roi!');
RETURN;
END IF;

-- DK5: Sinh vien chua qua 3 lop
SELECT COUNT(*) INTO v_check FROM enrollment WHERE studentid =
p_studentid;
IF v_check >= 3 THEN
DBMS_OUTPUT.PUT_LINE('[LOI] Sinh vien da dang ky du 3 lop!');
RETURN;
END IF;

-- Tat ca OK: INSERT
INSERT INTO enrollment
(studentid, classid, enrolldate, createdby, createddate,
modifiedby, modifieddate)

VALUES
(p_studentid, p_classid, SYSDATE, USER, SYSDATE, USER,
SYSDATE);
COMMIT;
DBMS_OUTPUT.PUT_LINE('[OK] Dang ky thanh cong! SV ' || p_studentid
|| ' -> Lop ' || p_classid);
EXCEPTION
WHEN OTHERS THEN
ROLLBACK;
DBMS_OUTPUT.PUT_LINE('[LOI HE THONG] ' || SQLERRM);
END enroll_student;
/

-- Kiem tra:
BEGIN
enroll_student(101, 5); -- Hop le
enroll_student(999, 5); -- SV khong ton tai
enroll_student(101, 999); -- Lop khong ton tai
END;
/

-- câu 2.2
CREATE OR REPLACE PROCEDURE update_final_grade
(p_studentid IN NUMBER,
p_classid IN NUMBER,
p_grade IN NUMBER)
IS
v_check NUMBER;
v_old_grade NUMBER;
BEGIN
-- Kiem tra diem hop le
IF p_grade < 0 OR p_grade > 100 THEN
DBMS_OUTPUT.PUT_LINE('[LOI] Diem khong hop le! Phai tu 0 den
100.');
RETURN;
END IF;

-- Kiem tra cap (StudentID, ClassID) ton tai trong ENROLLMENT
SELECT COUNT(*) INTO v_check FROM enrollment
WHERE studentid = p_studentid AND classid = p_classid;
IF v_check = 0 THEN
DBMS_OUTPUT.PUT_LINE('[LOI] Sinh vien chua dang ky lop nay!');
RETURN;
END IF;

-- Luu diem cu
SELECT finalgrade INTO v_old_grade FROM enrollment
WHERE studentid = p_studentid AND classid = p_classid;

-- Cap nhat ENROLLMENT
UPDATE enrollment
SET finalgrade = p_grade,
modifiedby = USER, modifieddate = SYSDATE
WHERE studentid = p_studentid AND classid = p_classid;

-- Dong bo sang bang GRADE bang MERGE INTO
MERGE INTO grade g
USING (SELECT p_studentid AS sid, p_classid AS cid FROM DUAL) src
ON (g.studentid = src.sid AND g.classid = src.cid)
WHEN MATCHED THEN
UPDATE SET g.grade = p_grade,
g.modifiedby = USER, g.modifieddate = SYSDATE
WHEN NOT MATCHED THEN
INSERT (studentid, classid, grade, createdby, createddate,
modifiedby, modifieddate)
VALUES (p_studentid, p_classid, p_grade,
USER, SYSDATE, USER, SYSDATE);

COMMIT;
DBMS_OUTPUT.PUT_LINE('[OK] Da cap nhat diem SV ' || p_studentid
|| ' lop ' || p_classid
|| ': Cu=' || NVL(TO_CHAR(v_old_grade),'NULL')
|| ' -> Moi=' || p_grade);
EXCEPTION
WHEN OTHERS THEN
ROLLBACK;
DBMS_OUTPUT.PUT_LINE('[LOI] ' || SQLERRM);
END update_final_grade;

-- câu 2.3 
CREATE OR REPLACE PROCEDURE transfer_student
(p_studentid IN NUMBER,
p_old_classid IN NUMBER,
p_new_classid IN NUMBER)
IS
v_check NUMBER;
v_capacity NUMBER;
v_enrolled NUMBER;
BEGIN
-- DK1: Sinh vien dang hoc o lop cu
SELECT COUNT(*) INTO v_check FROM enrollment
WHERE studentid = p_studentid AND classid = p_old_classid;
IF v_check = 0 THEN
DBMS_OUTPUT.PUT_LINE('[LOI] Sinh vien khong dang hoc lop ' ||
p_old_classid);
RETURN;
END IF;

-- DK2: Lop moi con cho trong
SELECT capacity INTO v_capacity FROM class WHERE classid =
p_new_classid;
SELECT COUNT(*) INTO v_enrolled FROM enrollment WHERE classid =
p_new_classid;
IF v_enrolled >= v_capacity THEN
DBMS_OUTPUT.PUT_LINE('[LOI] Lop moi ' || p_new_classid || ' da
day!');
RETURN;
END IF;

-- DK3: Sinh vien chua dang ky lop moi
SELECT COUNT(*) INTO v_check FROM enrollment
WHERE studentid = p_studentid AND classid = p_new_classid;
IF v_check > 0 THEN
DBMS_OUTPUT.PUT_LINE('[LOI] Sinh vien da o trong lop moi roi!');
RETURN;
END IF;

-- Tat ca OK: thuc hien chuyen lop
SAVEPOINT sp_truoc_chuyen;

-- Buoc 1: Xoa khoi lop cu
DELETE FROM enrollment
WHERE studentid = p_studentid AND classid = p_old_classid;
SAVEPOINT sp_sau_xoa;

-- Buoc 2: Them vao lop moi
INSERT INTO enrollment
(studentid, classid, enrolldate, createdby, createddate,
modifiedby, modifieddate)
VALUES
(p_studentid, p_new_classid, SYSDATE, USER, SYSDATE, USER,
SYSDATE);

COMMIT;
DBMS_OUTPUT.PUT_LINE('[OK] Da chuyen SV ' || p_studentid
|| ' tu lop ' || p_old_classid
|| ' sang lop ' || p_new_classid);
EXCEPTION

WHEN OTHERS THEN
ROLLBACK TO sp_truoc_chuyen;
DBMS_OUTPUT.PUT_LINE('[LOI] Chuyen lop that bai: ' || SQLERRM);
DBMS_OUTPUT.PUT_LINE('Da rollback ve trang thai ban dau.');
END transfer_student;
/

-- câu 2.4
CREATE OR REPLACE PROCEDURE report_class_detail
(p_classid IN NUMBER)
IS
v_check NUMBER;
v_course VARCHAR2(50);
v_courseno NUMBER;
v_gv VARCHAR2(50);
v_loc VARCHAR2(50);
v_cap NUMBER;
v_stt NUMBER := 0;
v_tong NUMBER := 0;
v_sum_d NUMBER := 0;
v_co_d NUMBER := 0;
v_grade_txt VARCHAR2(15);
BEGIN
-- Kiem tra lop ton tai
SELECT COUNT(*) INTO v_check FROM class WHERE classid =
p_classid;
IF v_check = 0 THEN
DBMS_OUTPUT.PUT_LINE('Lop hoc ' || p_classid || ' khong ton tai!');

RETURN;
END IF;

-- Lay thong tin lop
SELECT co.description, co.courseno,
i.firstname || ' ' || i.lastname,
cl.location, cl.capacity
INTO v_course, v_courseno, v_gv, v_loc, v_cap
FROM class cl
JOIN course co ON cl.courseno = co.courseno
JOIN instructor i ON cl.instructorid = i.instructorid
WHERE cl.classid = p_classid;

-- In header bao cao
DBMS_OUTPUT.PUT_LINE('=== BAO CAO LOP HOC: ' || p_classid || '
===');
DBMS_OUTPUT.PUT_LINE('Mon hoc : ' || v_courseno || ' - ' || v_course);
DBMS_OUTPUT.PUT_LINE('Giao vien: ' || v_gv);
DBMS_OUTPUT.PUT_LINE('Phong hoc: ' || NVL(v_loc, 'Chua xep
phong'));
DBMS_OUTPUT.PUT_LINE('Suc chua : ' || v_cap || ' cho');
DBMS_OUTPUT.PUT_LINE(RPAD('-',50,'-'));
DBMS_OUTPUT.PUT_LINE('DANH SACH SINH VIEN:');
DBMS_OUTPUT.PUT_LINE(RPAD('STT',4) || ' | ' || RPAD('Ho Ten',20)
|| ' | ' || LPAD('Diem TK',8) || ' | Xep loai');
DBMS_OUTPUT.PUT_LINE(RPAD('-',50,'-'));

-- Duyet danh sach sinh vien
FOR rec IN (
SELECT s.firstname || ' ' || s.lastname AS ho_ten,
e.finalgrade

FROM enrollment e
JOIN student s ON e.studentid = s.studentid
WHERE e.classid = p_classid
ORDER BY s.lastname, s.firstname
) LOOP
v_stt := v_stt + 1;
v_tong := v_tong + 1;

-- Xep loai
IF rec.finalgrade IS NULL THEN
v_grade_txt := 'Chua co diem';
ELSIF rec.finalgrade >= 90 THEN
v_grade_txt := 'A';
v_sum_d := v_sum_d + rec.finalgrade; v_co_d := v_co_d + 1;
ELSIF rec.finalgrade >= 80 THEN
v_grade_txt := 'B';
v_sum_d := v_sum_d + rec.finalgrade; v_co_d := v_co_d + 1;
ELSIF rec.finalgrade >= 70 THEN
v_grade_txt := 'C';
v_sum_d := v_sum_d + rec.finalgrade; v_co_d := v_co_d + 1;
ELSIF rec.finalgrade >= 50 THEN
v_grade_txt := 'D';
v_sum_d := v_sum_d + rec.finalgrade; v_co_d := v_co_d + 1;
ELSE
v_grade_txt := 'F';
v_sum_d := v_sum_d + rec.finalgrade; v_co_d := v_co_d + 1;
END IF;

DBMS_OUTPUT.PUT_LINE(
LPAD(v_stt, 3) || ' | '

|| RPAD(rec.ho_ten, 20) || ' | '
|| LPAD(NVL(TO_CHAR(rec.finalgrade),'NULL'), 7) || ' | '
|| v_grade_txt
);
END LOOP;

-- In footer bao cao
DBMS_OUTPUT.PUT_LINE(RPAD('-',50,'-'));
DBMS_OUTPUT.PUT_LINE('Tong so sinh vien : ' || v_tong);
IF v_co_d > 0 THEN
DBMS_OUTPUT.PUT_LINE('Diem trung binh lop: '
|| ROUND(v_sum_d / v_co_d, 2));
ELSE
DBMS_OUTPUT.PUT_LINE('Diem trung binh lop: Chua co diem');
END IF;
END report_class_detail;
/

-- Goi thu tuc:
BEGIN
report_class_detail(1);
END;
/

-- câu 2.5
CREATE OR REPLACE PROCEDURE sync_grade_from_enrollment
IS
v_check NUMBER;
v_dem_insert NUMBER := 0;
v_dem_update NUMBER := 0;
BEGIN
FOR rec IN (
SELECT studentid, classid, finalgrade
FROM enrollment
WHERE finalgrade IS NOT NULL
) LOOP
-- Kiem tra trong GRADE da co chua
SELECT COUNT(*) INTO v_check FROM grade
WHERE studentid = rec.studentid AND classid = rec.classid;

IF v_check = 0 THEN
-- Chua co -> INSERT moi
INSERT INTO grade
(studentid, classid, grade, createdby, createddate,
modifiedby, modifieddate)
VALUES
(rec.studentid, rec.classid, rec.finalgrade,
USER, SYSDATE, USER, SYSDATE);
v_dem_insert := v_dem_insert + 1;
ELSE
-- Da co -> UPDATE
UPDATE grade

SET grade = rec.finalgrade,
modifiedby = USER, modifieddate = SYSDATE
WHERE studentid = rec.studentid AND classid = rec.classid;
v_dem_update := v_dem_update + 1;
END IF;
END LOOP;

COMMIT;
DBMS_OUTPUT.PUT_LINE('[OK] Dong bo hoan tat!');
DBMS_OUTPUT.PUT_LINE(' So ban ghi INSERT moi : ' ||
v_dem_insert);
DBMS_OUTPUT.PUT_LINE(' So ban ghi UPDATE : ' ||
v_dem_update);
EXCEPTION
WHEN OTHERS THEN
ROLLBACK;
DBMS_OUTPUT.PUT_LINE('[LOI] ' || SQLERRM);
END sync_grade_from_enrollment;
/

BEGIN sync_grade_from_enrollment; END; /

-- câu 3.1
CREATE OR REPLACE TRIGGER trg_check_capacity
BEFORE INSERT ON enrollment
FOR EACH ROW
DECLARE
v_capacity NUMBER;
v_enrolled NUMBER;
BEGIN
-- Lay suc chua lop hoc
SELECT capacity INTO v_capacity
FROM class WHERE classid = :NEW.classid;

-- Dem so SV hien da dang ky
SELECT COUNT(*) INTO v_enrolled
FROM enrollment WHERE classid = :NEW.classid;

-- Tu choi neu lop da day
IF v_enrolled >= v_capacity THEN
RAISE_APPLICATION_ERROR(
-20010,
'LOI: Lop ' || :NEW.classid || ' da day! ('
|| v_enrolled || '/' || v_capacity || ' cho)'
);
END IF;
END trg_check_capacity;
/

-- Kiem tra trigger (dang ky vao lop da day):
INSERT INTO enrollment
(studentid, classid, enrolldate, createdby, createddate,
modifiedby, modifieddate)
VALUES (999, 1, SYSDATE, USER, SYSDATE, USER, SYSDATE);

-- câu 3.2
CREATE TABLE grade_audit_log (
log_id NUMBER GENERATED ALWAYS AS IDENTITY,
studentid NUMBER(8),
classid NUMBER(8),
grade_cu NUMBER(3),
grade_moi NUMBER(3),
nguoi_sua VARCHAR2(30),
thoi_gian DATE
);
/

CREATE OR REPLACE TRIGGER trg_grade_audit_log
AFTER UPDATE OF finalgrade ON enrollment
FOR EACH ROW
BEGIN
-- Chi ghi log khi diem THUC SU thay doi
IF (:OLD.finalgrade IS NULL AND :NEW.finalgrade IS NOT NULL)
OR (:OLD.finalgrade IS NOT NULL AND :NEW.finalgrade IS NULL)

OR (:OLD.finalgrade != :NEW.finalgrade)
THEN
INSERT INTO grade_audit_log
(studentid, classid, grade_cu, grade_moi, nguoi_sua, thoi_gian)
VALUES
(:OLD.studentid, :OLD.classid, :OLD.finalgrade,
:NEW.finalgrade, USER, SYSDATE);
END IF;
END trg_grade_audit_log;
/

-- Kiem tra trigger:
UPDATE enrollment SET finalgrade = 85
WHERE studentid = 101 AND classid = 1;
COMMIT;

SELECT * FROM grade_audit_log;

-- câu 3.3
CREATE OR REPLACE TRIGGER trg_prevent_course_delete
BEFORE DELETE ON course
FOR EACH ROW
DECLARE
v_so_lop NUMBER;
BEGIN

SELECT COUNT(*) INTO v_so_lop
FROM class WHERE courseno = :OLD.courseno;

IF v_so_lop > 0 THEN
RAISE_APPLICATION_ERROR(
-20020,
'Khong the xoa mon hoc ' || :OLD.courseno ||
' (' || :OLD.description || ') ' ||
'vi con ' || v_so_lop || ' lop hoc dang ton tai!'
);
END IF;
-- Neu v_so_lop = 0: trigger ket thuc binh thuong, Oracle tien hanh xoa
END trg_prevent_course_delete;
/

-- Kiem tra: xoa mon co lop (se bao loi)
DELETE FROM course WHERE courseno = 10;

-- Kiem tra: xoa mon khong co lop (thanh cong)
DELETE FROM course WHERE courseno = 999; -- Mon khong co lop nao
ROLLBACK;

-- câu 3.4
CREATE TABLE class_grade_summary (
classid NUMBER(8) PRIMARY KEY,
so_sv NUMBER,
diem_tb NUMBER(5,2),

diem_cao_nhat NUMBER(3),
diem_thap_nhat NUMBER(3),
cap_nhat_luc DATE
);
/

CREATE OR REPLACE TRIGGER trg_update_grade_summary
AFTER INSERT OR UPDATE OR DELETE ON enrollment
FOR EACH ROW
DECLARE
v_classid NUMBER;
v_so_sv NUMBER;
v_diem_tb NUMBER;
v_max_d NUMBER;
v_min_d NUMBER;
BEGIN
-- Lay ClassID dua tren loai su kien
IF INSERTING OR UPDATING THEN
v_classid := :NEW.classid;
ELSE -- DELETING
v_classid := :OLD.classid;
END IF;

-- Tinh lai thong ke cho lop bi anh huong
SELECT COUNT(finalgrade),
ROUND(AVG(finalgrade), 2),
MAX(finalgrade),
MIN(finalgrade)
INTO v_so_sv, v_diem_tb, v_max_d, v_min_d
FROM enrollment

WHERE classid = v_classid AND finalgrade IS NOT NULL;

-- MERGE INTO cap nhat hoac them moi
MERGE INTO class_grade_summary cgs
USING (SELECT v_classid AS cid FROM DUAL) src
ON (cgs.classid = src.cid)
WHEN MATCHED THEN
UPDATE SET
so_sv = v_so_sv,
diem_tb = v_diem_tb,
diem_cao_nhat = v_max_d,
diem_thap_nhat = v_min_d,
cap_nhat_luc = SYSDATE
WHEN NOT MATCHED THEN
INSERT (classid, so_sv, diem_tb, diem_cao_nhat, diem_thap_nhat,
cap_nhat_luc)
VALUES (v_classid, v_so_sv, v_diem_tb, v_max_d, v_min_d,
SYSDATE);
END trg_update_grade_summary;
/

-- Kiem tra trigger:
UPDATE enrollment SET finalgrade = 90 WHERE studentid=101 AND
classid=1;
COMMIT;
SELECT * FROM class_grade_summary WHERE classid = 1;

-- câu 4.1
-- bước 1: Tạo view vw_instructor_workload:
CREATE OR REPLACE VIEW vw_instructor_workload AS
SELECT i.instructorid,
i.firstname || ' ' || i.lastname AS ho_ten,
COUNT(DISTINCT cl.classid) AS so_lop,
COUNT(e.studentid) AS tong_sv,
ROUND(AVG(e.finalgrade), 2) AS diem_tb_chung,
CASE
WHEN COUNT(DISTINCT cl.classid) >= 3 THEN 'Ban nhieu'
WHEN COUNT(DISTINCT cl.classid) = 2 THEN 'Binh thuong'
ELSE 'Nhe nhang'
END AS muc_ban
FROM instructor i
LEFT JOIN class cl ON i.instructorid = cl.instructorid
LEFT JOIN enrollment e ON cl.classid = e.classid
GROUP BY i.instructorid, i.firstname, i.lastname
ORDER BY so_lop DESC;

SELECT * FROM vw_instructor_workload;
--Bước 2: Thủ tục print_system_report:
CREATE OR REPLACE PROCEDURE print_system_report
IS
v_so_mon NUMBER;
v_so_lop NUMBER;

v_so_sv NUMBER;
v_so_gv NUMBER;
BEGIN
-- Lay so lieu tong the
SELECT COUNT(*) INTO v_so_mon FROM course;
SELECT COUNT(*) INTO v_so_lop FROM class;
SELECT COUNT(*) INTO v_so_sv FROM student;
SELECT COUNT(*) INTO v_so_gv FROM instructor;

-- In header

DBMS_OUTPUT.PUT_LINE('==================================
==========');
DBMS_OUTPUT.PUT_LINE(' BAO CAO TOAN HE THONG QUAN LY
KHOA HOC');
DBMS_OUTPUT.PUT_LINE('==================================
==========');
DBMS_OUTPUT.PUT_LINE('Tong so mon hoc : ' || v_so_mon);
DBMS_OUTPUT.PUT_LINE('Tong so lop hoc : ' || v_so_lop);
DBMS_OUTPUT.PUT_LINE('Tong so sinh vien: ' || v_so_sv);
DBMS_OUTPUT.PUT_LINE('Tong so giao vien: ' || v_so_gv);
DBMS_OUTPUT.PUT_LINE(RPAD('-',50,'-'));

-- Phan 1: Thong ke giao vien (dung view vw_instructor_workload)
DBMS_OUTPUT.PUT_LINE('THONG KE GIAO VIEN:');
FOR rec IN (SELECT * FROM vw_instructor_workload) LOOP
DBMS_OUTPUT.PUT_LINE(
' ' || RPAD(rec.ho_ten, 25)
|| ' | ' || LPAD(rec.so_lop, 2) || ' lop'
|| ' | ' || LPAD(rec.tong_sv, 3) || ' SV'
|| ' | DTB: ' || NVL(TO_CHAR(rec.diem_tb_chung),'--')

|| ' | ' || rec.muc_ban
);
END LOOP;
DBMS_OUTPUT.PUT_LINE(RPAD('-',50,'-'));

-- Phan 2: Top 3 mon hoc (dung view vw_top_courses)
DBMS_OUTPUT.PUT_LINE('TOP 3 MON HOC DUOC DANG KY
NHIEU NHAT:');
FOR rec IN (SELECT * FROM vw_top_courses WHERE hang <= 3) LOOP
DBMS_OUTPUT.PUT_LINE(
' ' || rec.hang || '. '
|| RPAD(rec.description, 30)
|| ' - ' || rec.tong_dk || ' luot dang ky'
);
END LOOP;
DBMS_OUTPUT.PUT_LINE('==================================
==========');
END print_system_report;
/

-- Chay bao cao:
SET SERVEROUTPUT ON SIZE 1000000;
BEGIN print_system_report; END;
/