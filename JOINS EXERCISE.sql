CREATE DATABASE IF NOT EXISTS join_practice;
USE join_practice;
CREATE TABLE departments (
department_id INT PRIMARY KEY,
department_name VARCHAR(50),
location VARCHAR(50)
);
CREATE TABLE employees (
employee_id INT PRIMARY KEY,
employee_name VARCHAR(50),
department_id INT,
salary DECIMAL(10,2),
manager_id INT,
FOREIGN KEY (department_id)
REFERENCES departments(department_id),
FOREIGN KEY (manager_id)
REFERENCES employees(employee_id)
);
INSERT INTO departments (department_id, department_name, location) VALUES
(10, 'IT', 'Noida'),
(20, 'HR', 'Delhi'),
(30, 'Sales', 'Noida'),
(40, 'Finance', 'Delhi'),
(50, 'Marketing', 'Gurugram');

INSERT INTO employees (employee_id, employee_name, department_id, salary, manager_id) VALUES
(101, 'Amit', 10, 65000, NULL),
(102, 'Neha', 10, 50000, 101),
(103, 'Ravi', 20, 45000, NULL),
(104, 'Priya', 20, 55000, 103),
(105, 'Karan', 30, 40000, NULL),
(106, 'Simran', NULL, 35000, 101),
(107, 'Anjali', 10, 65000, 101),
(108, 'Vikram', NULL, 42000, NULL);

select * from departments;
select * from employees;

-- HR wants employees who belong to a department. Display their names and department names.
SELECT 
    e.employee_name,
    d.department_name
FROM employees e
INNER JOIN departments d
ON e.department_id = d.department_id;

-- HR wants every employee, including those without a department.
select
     e.employee_name,
     d.department_name
from employees e
left join departments d
on e.department_id = d.department_id;     

-- Management wants every department, including empty departments, with employee names.
SELECT
    d.department_name,
    e.employee_name
FROM employees e
RIGHT JOIN departments d
ON e.department_id = d.department_id;

-- Find employees who have not been assigned any department.
SELECT e.employee_name
FROM employees e
LEFT JOIN departments d
ON e.department_id = d.department_id
WHERE d.department_id IS NULL;

-- Find departments that have no employees.
SELECT d.department_name
FROM departments d
LEFT JOIN employees e
ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;

-- Find employees working in Noida-based departments.
SELECT
    e.employee_name,
    d.department_name,
    d.location
FROM employees e
INNER JOIN departments d
ON e.department_id = d.department_id
WHERE d.location = 'Noida';

-- Find IT employees earning more than 55,000.
SELECT
    e.employee_name,
    e.salary,
    d.department_name
FROM employees e
INNER JOIN departments d
ON e.department_id = d.department_id
WHERE d.department_name = 'IT'
AND e.salary > 55000;

-- Show employee names, department names and salaries, highest salary first.
SELECT
    e.employee_name,
    d.department_name,
    e.salary
FROM employees e
INNER JOIN departments d
ON e.department_id = d.department_id
ORDER BY e.salary DESC;

-- Display every possible employee-department pairing for a planning exercise.
select 
      e.employee_name,
      d.department_name
from employees e
cross join departments d;  

-- Show all employees and departments, including unmatched records on both sides.
select 
      e.employee_name,
	  d.department_name
from employees e
left join departments d
on e.department_id = d.department_id

union

select 
      e.employee_name,
      d.department_name
from employees e
right join departments d
on e.department_id = d.department_id;

-- Count employees in each department, including empty departments.
select 
      d.department_name,
      count(e.employee_id) as total_employees
from departments d
left join employees e
on e.department_id = d.department_id
group by d.department_id, d.department_name;      
      
-- Calculate each department’s total salary expense, showing zero for empty departments.
SELECT
    d.department_name,
    SUM(e.salary) AS total_salary
FROM departments d
LEFT JOIN employees e
ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name; 

SELECT
    d.department_name,
    CASE
        WHEN SUM(e.salary) IS NULL THEN 0
        ELSE SUM(e.salary)
    END AS total_salary
FROM departments d
LEFT JOIN employees e
ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;     

-- Find departments with at least two employees.
select
      d.department_name,
      count(e.employee_id) as total_employees
from departments d
inner join employees e
on d.department_id = e.department_id
group by d.department_id, d.department_name
having count(e.employee_id) >=2;  

-- Find the average salary for each department with employees.
select 
      d.department_name,
      avg(e.salary) as average_salary
from departments d
inner join employees e
on d.department_id = e.department_id
group by d.department_id, d.department_name; 

-- Find the highest-paid employee(s) in each department, including ties.
select
      e.employee_name,
      d.department_name,
      e.salary
from employees e
inner join departments d
on e.department_id = d.department_id
where e.salary = (
       select max(e2.salary)
       from employees e2
       where e2.department_id = e.department_id
);       

-- Find employees earning more than their department average.       
SELECT
    e.employee_name,
    d.department_name,
    e.salary
FROM employees e
INNER JOIN departments d
ON e.department_id = d.department_id
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.department_id = e.department_id
);

-- Display every employee with their manager name, including employees without a manager.
select
      e.employee_name,
      e.employee_name as manager_name
from employees e
left join employees m
on e.manager_id = m.employee_id;      

-- Find pairs of employees working in the same department without duplicate or reversed pairs.
select
    e1.employee_name as employee1,
    e2.employee_name as employee2,
    e1.department_id
from employees e1
inner join employees e2
on e1.department_id = e2.department_id
and e1.employee_id < e2.employee_id;

-- Show all departments and only employees earning over 50,000, retaining departments with no qualifying employee.
select
    d.department_name,
    e.employee_name,
    e.salary
from departments d
left join employees e
on d.department_id = e.department_id
and e.salary > 50000;

-- Find managers with at least two direct reports.
select
    m.employee_name AS manager_name,
    count(e.employee_id) AS total_employees
from employees e
inner join employees m
on e.manager_id = m.employee_id
group by m.employee_id, m.employee_name
having count(e.employee_id) >= 2;