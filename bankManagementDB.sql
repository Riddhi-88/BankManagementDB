USE bankmanagment;

CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    dob DATE NOT NULL,
    address VARCHAR(255) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);


-- Branch Table
CREATE TABLE Branch (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    branch_city VARCHAR(100) NOT NULL,
    IFSC_code VARCHAR(15) UNIQUE NOT NULL
);

CREATE TABLE Account (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    account_type ENUM('Savings','Current','FD') NOT NULL,
    balance DECIMAL(12,2) DEFAULT 0 CHECK(balance >= 0),
    FOREIGN KEY(customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE,
    FOREIGN KEY(branch_id) REFERENCES Branch(branch_id) ON DELETE CASCADE
);


-- Transaction Table
CREATE TABLE Transaction (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    trans_type ENUM('Deposit','Withdrawal','Transfer') NOT NULL,
    amount DECIMAL(12,2) CHECK(amount > 0),
    trans_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(account_id) REFERENCES Account(account_id) ON DELETE CASCADE
);

-- Loan Table
CREATE TABLE Loan (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    loan_amount DECIMAL(12,2) CHECK(loan_amount > 0),
    loan_type ENUM('Home','Car','Education','Personal'),
    interest_rate DECIMAL(5,2) CHECK(interest_rate > 0),
    FOREIGN KEY(customer_id) REFERENCES Customer(customer_id) ON DELETE CASCADE,
    FOREIGN KEY(branch_id) REFERENCES Branch(branch_id) ON DELETE CASCADE
);

-- Customers
INSERT INTO Customer (name, dob, address, phone, email) VALUES
('Amit Sharma','1990-05-12','Delhi','9876543210','amit@gmail.com'),
('Rohit Singh','1985-09-23','Mumbai','9876501234','rohit@gmail.com'),
('Sneha Verma','1992-12-01','Bangalore','9823456789','sneha@gmail.com'),
('Priya Patel','1995-07-15','Ahmedabad','9812345678','priya@gmail.com'),
('Karan Mehta','1988-03-10','Pune','9801234567','karan@gmail.com');

-- Branches
INSERT INTO Branch (branch_name, branch_city, IFSC_code) VALUES
('Connaught Place','Delhi','IFSC001'),
('Andheri','Mumbai','IFSC002'),
('MG Road','Bangalore','IFSC003'),
('Navrangpura','Ahmedabad','IFSC004'),
('Shivajinagar','Pune','IFSC005');

-- Accounts
INSERT INTO Account (customer_id, branch_id, account_type, balance) VALUES
(1,1,'Savings',50000),
(2,2,'Current',150000),
(3,3,'Savings',30000),
(4,4,'FD',200000),
(5,5,'Savings',100000);

-- Transactions
INSERT INTO Transaction (account_id, trans_type, amount) VALUES
(1,'Deposit',2000),
(1,'Withdrawal',1000),
(2,'Deposit',5000),
(3,'Withdrawal',2000),
(5,'Deposit',10000);

-- Loans
INSERT INTO Loan (customer_id, branch_id, loan_amount, loan_type, interest_rate) VALUES
(1,1,500000,'Home',7.5),
(2,2,300000,'Car',8.0),
(3,3,200000,'Education',6.5),
(4,4,150000,'Personal',12.0),
(5,5,1000000,'Home',7.0);

SHOW TABLES;
DESCRIBE Customer;
SELECT * FROM Customer;
SELECT * FROM account;
SELECT * FROM branch;
SELECT * FROM loan;


-- executing subqueries


-- Customers with their account details
SELECT c.name, a.account_id, a.account_type, a.balance
FROM Customer c
JOIN Account a ON c.customer_id = a.customer_id;

-- Customers with loans and branch info
SELECT c.name, l.loan_type, l.loan_amount, b.branch_name
FROM Customer c
JOIN Loan l ON c.customer_id = l.customer_id
JOIN Branch b ON l.branch_id = b.branch_id;

-- subqueries

-- Customers having balance greater than average balance
SELECT name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id FROM Account
    WHERE balance > (SELECT AVG(balance) FROM Account)
);

-- Customer with maximum loan amount
SELECT name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id FROM Loan
    WHERE loan_amount = (SELECT MAX(loan_amount) FROM Loan)
);

-- Aggregate function

-- Total balance branch-wise
SELECT b.branch_name, SUM(a.balance) AS total_balance
FROM Branch b
JOIN Account a ON b.branch_id = a.branch_id
GROUP BY b.branch_name;

-- Count loans by type
SELECT loan_type, COUNT(*) AS total_loans
FROM Loan
GROUP BY loan_type;

-- Average interest rate by loan type
SELECT loan_type, AVG(interest_rate) AS avg_interest
FROM Loan
GROUP BY loan_type;

-- DML operations

-- Update: Add interest to a fixed deposit account
UPDATE Account
SET balance = balance * 1.05
WHERE account_type = 'FD' AND account_id > 0;

-- Delete: Remove a specific transaction
DELETE FROM Transaction
WHERE transaction_id = 2;

-- Update: Change branch city
UPDATE Branch
SET branch_city = 'New Delhi'
WHERE branch_id = 1;

-- Delete: Remove a customer (cascade deletes accounts & loans)
DELETE FROM Customer
WHERE customer_id = 5;