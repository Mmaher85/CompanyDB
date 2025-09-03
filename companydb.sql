CREATE DATABASE CompanyDB;
GO

USE CompanyDB;
GO

CREATE SCHEMA Sales;
GO

CREATE SEQUENCE Sales.employees_id
    AS INT
    START WITH 1
  
GO

CREATE TABLE Sales.employees (
    employee_id INT DEFAULT (NEXT VALUE FOR Sales.employees_id) PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    salary DECIMAL(8,2)
);
GO

ALTER TABLE Sales.employees
ADD hire_date DATETIME2;
GO


-- 1. Select all columns from the "employees" table
SELECT * FROM Sales.employees;
GO

-- 2. Retrieve only the "first_name" and "last_name" columns from the "employees" table
SELECT first_name, last_name FROM Sales.employees;
GO

-- 3. Retrieve "full name" as a one column from "first_name" and "last_name" columns
SELECT CONCAT(first_name, ' ', last_name) AS full_name FROM Sales.employees;
GO

-- 4. Show the average salary of all employees (Use AVG() function)
SELECT AVG(salary) AS average_salary FROM Sales.employees;
GO

-- 5. Select employees whose salary is greater than 50000
SELECT * FROM Sales.employees WHERE salary > 50000;
GO

-- 6. Retrieve employees hired in the year 2020
SELECT * FROM Sales.employees WHERE YEAR(hire_date) = 2020;
GO

-- 7. List employees whose last names start with 'S'
SELECT * FROM Sales.employees WHERE last_name LIKE 'S%';
GO

-- 8. Display the top 10 highest-paid employees
SELECT TOP 10 * FROM Sales.employees ORDER BY salary DESC;
GO

-- 9. Find employees with salaries between 40000 and 60000
SELECT * FROM Sales.employees WHERE salary BETWEEN 40000 AND 60000;
GO

-- 10. Show employees with names containing the substring 'man'
SELECT * FROM Sales.employees WHERE first_name LIKE '%man%' OR last_name LIKE '%man%';
GO

-- 11. Display employees with a NULL value in the "hire_date" column
SELECT * FROM Sales.employees WHERE hire_date IS NULL;
GO

-- 12. Select employees with a salary in the set (40000, 45000, 50000)
SELECT * FROM Sales.employees WHERE salary IN (40000, 45000, 50000);
GO

-- 13. Retrieve employees hired between '2020-01-01' and '2021-01-01'
SELECT * FROM Sales.employees WHERE hire_date BETWEEN '2020-01-01' AND '2021-01-01';
GO

-- 14. List employees with salaries in descending order
SELECT * FROM Sales.employees ORDER BY salary DESC;
GO

-- 15. Show the first 5 employees ordered by "last_name" in ascending order
SELECT TOP 5 * FROM Sales.employees ORDER BY last_name ASC;
GO

-- 16. Display employees with a salary greater than 55000 and hired in 2020
SELECT * FROM Sales.employees WHERE salary > 55000 AND YEAR(hire_date) = 2020;
GO

-- 17. Select employees whose first name is 'John' or 'Jane'
SELECT * FROM Sales.employees WHERE first_name IN ('John', 'Jane');
GO

-- 18. List employees with a salary ≤ 55000 and a hire date after '2022-01-01'
SELECT * FROM Sales.employees WHERE salary <= 55000 AND hire_date > '2022-01-01';
GO

-- 19. Retrieve employees with a salary greater than the average salary
SELECT * FROM Sales.employees 
WHERE salary > (SELECT AVG(salary) FROM Sales.employees);
GO

-- 20. Display the 3rd to 7th highest-paid employees (Use OFFSET and FETCH)
SELECT * FROM Sales.employees 
ORDER BY salary DESC
OFFSET 2 ROWS FETCH NEXT 5 ROWS ONLY;
GO

-- 21. List employees hired after '2021-01-01' in alphabetical order
SELECT * FROM Sales.employees 
WHERE hire_date > '2021-01-01'
ORDER BY first_name, last_name;
GO

-- 22. Retrieve employees with a salary > 50000 and last name not starting with 'A'
SELECT * FROM Sales.employees 
WHERE salary > 50000 AND last_name NOT LIKE 'A%';
GO

-- 23. Display employees with a salary that is not NULL
SELECT * FROM Sales.employees WHERE salary IS NOT NULL;
GO

-- 24. Show employees with names containing 'e' or 'i' and a salary > 45000
SELECT * FROM Sales.employees 
WHERE (first_name LIKE '%e%' OR first_name LIKE '%i%' 
    OR last_name LIKE '%e%' OR last_name LIKE '%i%') 
    AND salary > 45000;
GO

-- JOIN-RELATED EXERCISES

-- 25. Create a new table named "departments" with columns: department_id (INT, Primary Key), department_name (VARCHAR), manager_id (INT, references employees.employee_id)
CREATE TABLE Sales.departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(50),
    manager_id INT,
    CONSTRAINT fk_manager FOREIGN KEY (manager_id) REFERENCES Sales.employees(employee_id)
);
GO

-- 26. Assign each employee to a department by creating a "department_id" column in "employees" and making it a foreign key referencing "departments".department_id
ALTER TABLE Sales.employees
ADD department_id INT,
    CONSTRAINT fk_department FOREIGN KEY (department_id) REFERENCES Sales.departments(department_id);
GO

-- 27. Retrieve all employees with their department names (Use INNER JOIN)
SELECT e.employee_id, e.first_name, e.last_name, e.salary, e.hire_date, d.department_name
FROM Sales.employees e
INNER JOIN Sales.departments d ON e.department_id = d.department_id;
GO

-- 28. Retrieve employees who don’t belong to any department (Use LEFT JOIN and check for NULL)
SELECT e.employee_id, e.first_name, e.last_name, e.salary, e.hire_date
FROM Sales.employees e
LEFT JOIN Sales.departments d ON e.department_id = d.department_id
WHERE d.department_id IS NULL;
GO

-- 29. Show all departments and their employee count (Use JOIN and GROUP BY)
SELECT d.department_name, COUNT(e.employee_id) AS employee_count
FROM Sales.departments d
LEFT JOIN Sales.employees e ON d.department_id = e.department_id
GROUP BY d.department_name;
GO

-- 30. Retrieve the highest-paid employee in each department (Use JOIN and MAX(salary))
WITH MaxSalaryPerDept AS (
    SELECT e.department_id, MAX(e.salary) AS max_salary
    FROM Sales.employees e
    GROUP BY e.department_id
)
SELECT e.employee_id, e.first_name, e.last_name, e.salary, e.hire_date, d.department_name
FROM Sales.employees e
INNER JOIN Sales.departments d ON e.department_id = d.department_id
INNER JOIN MaxSalaryPerDept m ON e.department_id = m.department_id AND e.salary = m.max_salary;
GO