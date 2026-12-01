
-- Tuition Fee Database
-- Task 1: Database and Tables

DROP DATABASE IF EXISTS tuition_fee_db;

CREATE DATABASE tuition_fee_db;

USE tuition_fee_db;

-- Create Students Table
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    class VARCHAR(20) NOT NULL,
    city VARCHAR(50) NOT NULL
);

-- Create Courses Table
CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(50) NOT NULL,
    monthly_fee DECIMAL(10,2) NOT NULL
);

-- Create Payments Table
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    paid_on DATE NOT NULL,

    FOREIGN KEY (student_id)
        REFERENCES students(student_id),

    FOREIGN KEY (course_id)
        REFERENCES courses(course_id)
);

-- Display Tables
SHOW TABLES;


-- Task 2: CRUD Operations

-- Insert 5 Students
INSERT INTO students VALUES
(1, 'Aarav', '10A', 'Ahmedabad'),
(2, 'Priya', '10B', 'Surat'),
(3, 'Rahul', '10A', 'Vadodara'),
(4, 'Neha', '11A', 'Rajkot'),
(5, 'Riya', '11B', 'Ahmedabad');

-- Insert 3 Courses
INSERT INTO courses VALUES
(1, 'Python', 1500),
(2, 'Web Development', 2500),
(3, 'SQL', 800);

-- Insert 10 Payments (Two Different Months)
INSERT INTO payments
(student_id, course_id, amount, paid_on)
VALUES
(1, 1, 1500, '2026-10-05'),
(2, 2, 2500, '2026-10-08'),
(3, 3, 800, '2026-10-10'),
(4, 1, 1500, '2026-10-15'),
(5, 2, 2500, '2026-10-20'),

(1, 3, 800, '2026-11-02'),
(2, 1, 1500, '2026-11-05'),
(3, 2, 2500, '2026-11-10'),
(4, 3, 800, '2026-11-12'),
(5, 1, 1500, '2026-11-15');

-- Update Course Fee
UPDATE courses
SET monthly_fee = 1600
WHERE course_id = 1;

-- October Total: 1500 + 2500 + 800 + 1500 + 2500 = 8800
-- November Total before DELETE: 800 + 1500 + 2500 + 800 + 1500 = 7100
-- Payment ID 10 deleted: 1500
-- November Final Total: 7100 - 1500 = 5600

-- Delete One Payment
DELETE FROM payments
WHERE payment_id = 10;

-- JOIN: Student, Course and Payment Details
SELECT
    students.name AS student_name,
    courses.course_name,
    payments.amount,
    payments.paid_on
FROM payments
JOIN students
ON payments.student_id = students.student_id
JOIN courses
ON payments.course_id = courses.course_id
ORDER BY payments.paid_on;


-- Task 3: Monthly Fee Summary Stored Procedure

DELIMITER $$

CREATE PROCEDURE monthly_fee_summary(
    IN p_month INT,
    IN p_year INT
)
BEGIN

    -- Course-wise payment count and total collection
    SELECT
        courses.course_name,
        COUNT(payments.payment_id) AS number_of_payments,
        SUM(payments.amount) AS total_collected
    FROM courses
    LEFT JOIN payments
        ON courses.course_id = payments.course_id
        AND MONTH(payments.paid_on) = p_month
        AND YEAR(payments.paid_on) = p_year
    GROUP BY courses.course_id, courses.course_name;

    -- Grand Total
    SELECT
        SUM(amount) AS grand_total
    FROM payments
    WHERE MONTH(paid_on) = p_month
    AND YEAR(paid_on) = p_year;

END $$

DELIMITER ;

-- Call Procedure for October
CALL monthly_fee_summary(10, 2026);

-- Call Procedure for November
CALL monthly_fee_summary(11, 2026);
