/* =====================================================
   PROJECT: Smart Employee & Payroll Management System
   TECHNOLOGY: MySQL
   DESCRIPTION:
   Manages employees, departments, attendance, payroll
   using tables, joins, subqueries, procedures, triggers,
   and views.
   ===================================================== */


/* =========================
   DATABASE CREATION
   ========================= */
CREATE DATABASE smart_company_db;
USE smart_company_db;


/* =========================
   TABLE CREATION
   ========================= */

-- Departments table
CREATE TABLE departments (
    dept_id INT PRIMARY KEY AUTO_INCREMENT,
    dept_name VARCHAR(50) UNIQUE NOT NULL
);

-- Employees table
CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    salary DECIMAL(10,2),
    role VARCHAR(30),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- Attendance table
CREATE TABLE attendance (
    att_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT,
    att_date DATE,
    status ENUM('PRESENT','ABSENT'),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- Payroll table
CREATE TABLE payroll (
    payroll_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT,
    pay_month VARCHAR(20),
    net_salary DECIMAL(10,2),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- Audit log table
CREATE TABLE audit_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    action VARCHAR(100),
    action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


/* =========================
   SAMPLE DATA INSERTION
   ========================= */

INSERT INTO departments (dept_name) VALUES
('HR'),
('IT'),
('Finance'),
('Operations');

INSERT INTO employees (emp_name, email, salary, role, dept_id) VALUES
('Arun', 'arun@company.com', 45000, 'Developer', 2),
('Priya', 'priya@company.com', 55000, 'Manager', 1),
('Kumar', 'kumar@company.com', 40000, 'Accountant', 3),
('Divya', 'divya@company.com', 35000, 'HR Executive', 1);

INSERT INTO attendance (emp_id, att_date, status) VALUES
(1, '2025-01-01', 'PRESENT'),
(2, '2025-01-01', 'PRESENT'),
(3, '2025-01-01', 'ABSENT'),
(4, '2025-01-01', 'PRESENT');


/* =========================
   JOINS
   ========================= */

-- Employee with department
SELECT e.emp_name, e.role, d.dept_name
FROM employees e
INNER JOIN departments d
ON e.dept_id = d.dept_id;


/* =========================
   SUBQUERIES
   ========================= */

-- Employees earning more than average salary
SELECT emp_name, salary
FROM employees
WHERE salary > (
    SELECT AVG(salary) FROM employees
);


/* =========================
   STORED PROCEDURES
   ========================= */

DELIMITER $$

-- Procedure to calculate payroll
CREATE PROCEDURE calculate_payroll(
    IN empId INT,
    IN monthName VARCHAR(20)
)
BEGIN
    DECLARE empSalary DECIMAL(10,2);

    SELECT salary INTO empSalary
    FROM employees
    WHERE emp_id = empId;

    INSERT INTO payroll (emp_id, pay_month, net_salary)
    VALUES (empId, monthName, empSalary);
END$$

DELIMITER ;


/* =========================
   TRIGGERS
   ========================= */

DELIMITER $$

-- Prevent negative salary
CREATE TRIGGER prevent_negative_salary
BEFORE INSERT ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary must be greater than zero';
    END IF;
END$$

-- Audit log after employee insert
CREATE TRIGGER employee_audit_log
AFTER INSERT ON employees
FOR EACH ROW
BEGIN
    INSERT INTO audit_log(action)
    VALUES ('New employee added');
END$$

DELIMITER ;


/* =========================
   VIEWS
   ========================= */

CREATE VIEW employee_full_details AS
SELECT e.emp_name, e.email, e.role, e.salary, d.dept_name
FROM employees e
JOIN departments d
ON e.dept_id = d.dept_id;


/* =========================
   REPORT QUERIES
   ========================= */

-- Payroll report
SELECT e.emp_name, p.pay_month, p.net_salary
FROM payroll p
JOIN employees e
ON p.emp_id = e.emp_id;

-- Attendance report
SELECT e.emp_name, a.att_date, a.status
FROM attendance a
JOIN employees e
ON a.emp_id = e.emp_id;
