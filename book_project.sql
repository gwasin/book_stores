--- Create TABLE ----

DROP TABLE IF EXISTS book;
CREATE TABLE books(
			isbn VARCHAR(50) PRIMARY KEY,
		    book_title VARCHAR(80),
		    category VARCHAR(30),
		    rental_price DECIMAL(10,2),
			status VARCHAR(10),
			author VARCHAR(30),
			publisher VARCHAR(30)
);

DROP TABLE IF EXISTS branch;
CREATE TABLE branch
(
            branch_id VARCHAR(10) PRIMARY KEY,
            manager_id VARCHAR(10),
            branch_address VARCHAR(30),
            contact_no VARCHAR(15)
);

DROP TABLE IF EXISTS employees;
CREATE TABLE employees
(
            emp_id VARCHAR(10) PRIMARY KEY,
            emp_name VARCHAR(30),
            position VARCHAR(30),
            salary DECIMAL(10,2),
            branch_id VARCHAR(10),
            FOREIGN KEY (branch_id) REFERENCES  branch(branch_id)
);

DROP TABLE IF EXISTS members;
CREATE TABLE members
(
            member_id VARCHAR(10) PRIMARY KEY,
            member_name VARCHAR(30),
            member_address VARCHAR(30),
            reg_date DATE
);

DROP TABLE IF EXISTS issued_status;
CREATE TABLE issued_status
(
            issued_id VARCHAR(10) PRIMARY KEY,
            issued_member_id VARCHAR(30),
            issued_book_name VARCHAR(80),
            issued_date DATE,
            issued_book_isbn VARCHAR(50),
            issued_emp_id VARCHAR(10),
            FOREIGN KEY (issued_member_id) REFERENCES members(member_id),
            FOREIGN KEY (issued_emp_id) REFERENCES employees(emp_id),
            FOREIGN KEY (issued_book_isbn) REFERENCES books(isbn) 
);

DROP TABLE IF EXISTS return_status;
CREATE TABLE return_status
(
            return_id VARCHAR(10) PRIMARY KEY,
            issued_id VARCHAR(30),
            return_book_name VARCHAR(80),
            return_date DATE,
            return_book_isbn VARCHAR(50),
            FOREIGN KEY (return_book_isbn) REFERENCES books(isbn)
);

CREATE TABLE book_count
as
SELECT  isbn,
		book_title,
		COUNT(ist.issued_id) as no_issued
FROM issued_status as ist
JOIN books as b
ON ist.issued_book_isbn = b.isbn
GROUP BY 1,2

--- Task 1. Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"

INSERT INTO books(isbn, book_title, category, rental_price, status, author, publisher)
VALUES('78-1-60129-456-2','To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')
SELECT isbn FROM books
WHERE isbn = '78-1-60129-456-2';

--- Task 2. Update an Existing Member's Address

UPDATE members
SET member_address = '125 Oak St'
WHERE member_id = 'C103';
SELECT * FROM members

--- Task 3.Delete a Record from the Issued Status Table Delete the record with issued_id = 'IS121'

DELETE FROM issued_status
WHERE issued_id = 'IS121';
SELECT * FROM issued_status

--- Task 4. List Members Who Have Issued More Than One Book

SELECT issued_emp_id,
	   COUNT(*)	   
FROM issued_status
GROUP BY 1
HAVING COUNT(*) >= 1

--- Task 5. Find Total Rental Income by Category

SELECT b.category,
	   SUM(b.rental_price) as income,
	   COUNT(*)
FROM books as b
JOIN issued_status as ist
ON b.isbn = ist.issued_book_isbn
GROUP BY 1

--- Task 6. Find members who is register < 180 days

SELECT *
FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';

--- Task 7. List Employees with Their Branch Manager's Name and their branch details

SELECT e1.emp_id,
	   e1.emp_name,
	   e1.position,
	   e1.salary,
	   b.*,
	   e2.emp_name as manager
FROM employees as e1
JOIN branch as b
ON e1.branch_id = b.branch_id
JOIN employees as e2
ON e2.emp_id = b.manager_id

--- Task 8. Find Employees with the Most Book Issues Processed

SELECT e.emp_id,
	   e.emp_name,
	   b.*,
	   COUNT(ist.issued_id) as no_book
FROM employees as e
JOIN issued_status as ist
ON e.emp_id = ist.issued_emp_id
JOIN branch as b
ON b.branch_id = e.branch_id
GROUP BY 1,2,3

--- Task 9. Retrieve the List of Books Not Yet Returned

SELECT * FROM books as b
LEFT JOIN
return_status as rs
ON rs.issued_id = b.isbn
WHERE rs.return_id IS NULL;

--- Task 10. Create a Table of Active Members

WITH recent_issued_members AS (
    SELECT DISTINCT issued_member_id
    FROM issued_status
    WHERE issued_date >= CURRENT_DATE - INTERVAL '50 month'
)
SELECT *
FROM members
WHERE member_id IN (SELECT issued_member_id FROM recent_issued_members);

