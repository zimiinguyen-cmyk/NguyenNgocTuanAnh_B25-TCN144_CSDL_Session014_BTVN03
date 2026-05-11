CREATE DATABASE SS14_B3;
USE SS14_B3;

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE medicines (
    medicine_id INT PRIMARY KEY,
    medicine_name VARCHAR(100),
    stock INT,
    price DECIMAL(10,2)
);

INSERT INTO patients VALUES
(1, 'Nguyen Van A', 0);

INSERT INTO medicines VALUES
(101, 'Paracetamol', 5, 10000);

DELIMITER $$

CREATE PROCEDURE dispense_medicine (
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_total DECIMAL(10,2);

    START TRANSACTION;

    SELECT stock, price
    INTO v_stock, v_price
    FROM medicines
    WHERE medicine_id = p_medicine_id;

    IF v_stock < p_quantity THEN

        ROLLBACK;

        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';

    ELSE

        UPDATE medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        SET v_total = p_quantity * v_price;

        UPDATE patients
        SET debt = debt + v_total
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Đã cấp phát thành công';

    END IF;

END$$

DELIMITER ;

CALL dispense_medicine(1, 101, 3, @msg);

SELECT @msg;

SELECT * FROM medicines;
SELECT * FROM patients;

CALL dispense_medicine(1, 101, 10, @msg);

SELECT @msg;

SELECT * FROM medicines;
SELECT * FROM patients;