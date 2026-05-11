USE RikkeiClinicDB;

-- PHAN A: PHAN TICH

-- Dau vao:
-- p_patient_id
-- p_medicine_id
-- p_quantity

-- Dau ra:
-- p_message

-- Loai tham so:
-- IN: nhan du lieu
-- OUT: tra thong bao trang thai


-- PHAN B: TAO PROCEDURE

DROP PROCEDURE IF EXISTS ProcessMedicine;

DELIMITER //

CREATE PROCEDURE ProcessMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(100)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_total DECIMAL(18,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Loi: Co loi he thong';
    END;

    START TRANSACTION;

    -- Lay ton kho va gia thuoc
    SELECT stock, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    -- Kiem tra ton kho
    IF v_stock < p_quantity THEN
        ROLLBACK;
        SET p_message = 'Loi: So luong ton kho khong du';

    ELSE

        -- Tru kho
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        -- Tinh tien
        SET v_total = v_price * p_quantity;

        -- Cong cong no
        UPDATE Patient_Invoices
        SET total_due = total_due + v_total
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Da cap phat thanh cong';

    END IF;

END //

DELIMITER ;


-- KIEM THU 1: CAP PHAT HOP LE
-- Thuoc 1 con 100

CALL ProcessMedicine(1,1,5,@msg);
SELECT @msg;

SELECT * FROM Medicines WHERE medicine_id = 1;
SELECT * FROM Patient_Invoices WHERE patient_id = 1;



-- KIEM THU 2: VUOT TON KHO
-- Thuoc 2 chi con 5

CALL ProcessMedicine(1,2,10,@msg);
SELECT @msg;

SELECT * FROM Medicines WHERE medicine_id = 2;
SELECT * FROM Patient_Invoices WHERE patient_id = 1;