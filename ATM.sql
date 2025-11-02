create database ATM;
use ATM;
CREATE TABLE account (
    acc_no INT PRIMARY KEY,
    holder_name VARCHAR(50),
    balance DECIMAL(10,2) CHECK (balance >= 0)
);
CREATE TABLE transaction_log (
    txn_id INT AUTO_INCREMENT PRIMARY KEY,
    acc_no INT,
    txn_type VARCHAR(20),
    amount DECIMAL(10,2),
    txn_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(500),
    FOREIGN KEY (acc_no) REFERENCES account(acc_no)
);


DELIMITER $$

CREATE PROCEDURE deposit_amount(IN p_acc_no INT, IN p_amount DECIMAL(10,2))
BEGIN
    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid deposit amount!';
    ELSE
        UPDATE account 
        SET balance = balance + p_amount
        WHERE acc_no = p_acc_no;

        INSERT INTO transaction_log (acc_no, txn_type, amount, status)
        VALUES (p_acc_no, 'DEPOSIT', p_amount, 'SUCCESS');
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE withdraw_amount(IN p_acc_no INT, IN p_amount DECIMAL(10,2))
BEGIN
    DECLARE current_balance DECIMAL(10,2);

    SELECT balance INTO current_balance FROM account WHERE acc_no = p_acc_no;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid withdrawal amount!';
    ELSEIF current_balance < p_amount THEN
        INSERT INTO transaction_log (acc_no, txn_type, amount, status)
        VALUES (p_acc_no, 'WITHDRAW', p_amount, 'FAILED - INSUFFICIENT BALANCE');
    ELSE
        UPDATE account 
        SET balance = balance - p_amount
        WHERE acc_no = p_acc_no;

        INSERT INTO transaction_log (acc_no, txn_type, amount, status)
        VALUES (p_acc_no, 'WITHDRAW', p_amount, 'SUCCESS');
    END IF;
END$$

DELIMITER ;


DELIMITER $$

CREATE PROCEDURE check_balance(IN p_acc_no INT)
BEGIN
    SELECT holder_name, balance
    FROM account
    WHERE acc_no = p_acc_no;
END$$

DELIMITER ;


DELIMITER $$

CREATE TRIGGER prevent_negative_balance
BEFORE UPDATE ON account
FOR EACH ROW
BEGIN
    IF NEW.balance < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transaction would result in negative balance!';
    END IF;
END$$

DELIMITER ;


INSERT INTO account VALUES (101, 'Rohan Sharma', 1000.00);
INSERT INTO account VALUES (102, 'Anjali Mehta', 500.00);
INSERT INTO account VALUES (103, 'Vikas Yadav', 2000.00);

CALL deposit_amount(101, 500);
CALL withdraw_amount(102, 700);
CALL check_balance(101);
CALL deposit_amount(101, 1000);
CALL deposit_amount(101, -200);
CALL withdraw_amount(101, 500);
CALL withdraw_amount(101, -100);
SELECT * FROM transaction_log;



