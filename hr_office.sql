-- HR OFFICE PROJECT — COMPLETE SQL QUESTIONS + SOLUTIONS

-- TABLE USED

========================================

-- public.hr_office_cleaned


-- Employees + Departments + Projects already merged into ONE table.

========================================

-- 01 — BASIC EMPLOYEE DETAILS
  ===============================

-- Q1. Display all employees names, gender, and salary.

SELECT DISTINCT
    emp_id,
    name,
    gender,
    salary
FROM public.hr_office_cleaned
ORDER BY emp_id;

---

-- Q2. Show all employees whose salary is greater than ₹50,000.

SELECT DISTINCT
    emp_id,
    name,
    salary
FROM public.hr_office_cleaned
WHERE salary > 50000
ORDER BY salary DESC;

---

-- Q3. List employees who belong to the dept_2 or dept_7 department.

SELECT DISTINCT
    emp_id,
    name,
    dept_name,
    department_id
FROM public.hr_office_cleaned
WHERE dept_name IN ('Dept_2', 'Dept_7')
ORDER BY dept_name, name;

---

-- Q4. Display all unique project names.

SELECT DISTINCT
    project_id,
    project_name
FROM public.hr_office_cleaned
ORDER BY project_name;

---

-- Q5. Show employees whose joining_date is before 2020.

SELECT DISTINCT
    emp_id,
    name,
    hire_date,
    dept_name
FROM public.hr_office_cleaned
WHERE hire_date < DATE '2020-01-01'
ORDER BY hire_date;

---
========================================

-- 02 — DEPARTMENT ANALYSIS --
   ==========================

-- Q6. Find the employee count per department.

SELECT
    dept_name,
    COUNT(DISTINCT emp_id) AS total_employees
FROM public.hr_office_cleaned
GROUP BY dept_name
ORDER BY total_employees DESC;

---

-- Q7. Find the average salary per department.


SELECT
    dept_name,
    ROUND(AVG(salary), 2) AS average_salary
FROM (
    SELECT DISTINCT
        department_id,
        dept_name,
        emp_id,
        salary
    FROM public.hr_office_cleaned
) employees
GROUP BY dept_name
ORDER BY average_salary DESC;


---

-- Q8. Find the employee with the highest salary.

SELECT DISTINCT
    emp_id,
    name,
    dept_name,
    salary
FROM public.hr_office_cleaned
ORDER BY salary DESC
LIMIT 1;


---

-- Q9. Find the department that has the lowest number of employees.

SELECT
    dept_name,
    COUNT(DISTINCT emp_id) AS total_employees
FROM public.hr_office_cleaned
GROUP BY dept_name
ORDER BY total_employees ASC
LIMIT 1;

---

-- Q10. Calculate the total salary expense per department.

SELECT
    dept_name,
    ROUND(SUM(salary), 2) AS total_salary_expense
FROM (
    SELECT DISTINCT
        department_id,
        dept_name,
        emp_id,
        salary
    FROM public.hr_office_cleaned
) employees
GROUP BY dept_name
ORDER BY total_salary_expense DESC;

---

-- Q11. Find the department with the highest average salary.

SELECT
    dept_name,
    ROUND(AVG(salary), 2) AS average_salary
FROM (
    SELECT DISTINCT
        department_id,
        dept_name,
        emp_id,
        salary
    FROM public.hr_office_cleaned
) employees
GROUP BY dept_name
ORDER BY average_salary DESC
LIMIT 1;

---

-- Q12. Identify the project with the maximum number of assigned employees.

SELECT
    project_id,
    project_name,
    COUNT(DISTINCT emp_id) AS assigned_employees
FROM public.hr_office_cleaned
GROUP BY project_id, project_name
ORDER BY assigned_employees DESC
LIMIT 1;

---

========================================

-- 03 — HR ANALYSIS
  ====================

-- Q13. Show the male and female count per department.


SELECT
    dept_name,
    COUNT(DISTINCT emp_id)
        FILTER (WHERE gender = 'Male') AS male_count,
        COUNT(DISTINCT emp_id)
        FILTER (WHERE gender = 'Female') AS female_count
FROM public.hr_office_cleaned
GROUP BY dept_name
ORDER BY dept_name;


---

-- Q14. List which employees are working on which projects.

SELECT DISTINCT
    emp_id,
    name,
    project_id,
    project_name
FROM public.hr_office_cleaned
ORDER BY emp_id, project_id;


---

-- Q15. Find the department with the highest average experience.


SELECT
    dept_name,
    ROUND(
        AVG(
            EXTRACT(
                YEAR FROM AGE(CURRENT_DATE, hire_date)
            )
        ), 2
    ) AS average_experience_years
FROM (
    SELECT DISTINCT
        department_id,
        dept_name,
        emp_id,
        hire_date
    FROM public.hr_office_cleaned
) employees
GROUP BY dept_name
ORDER BY average_experience_years DESC
LIMIT 1;

---

-- Q16. Show the employee with the earliest joining_date in each department.


WITH employees AS (
    SELECT DISTINCT
        department_id,
        dept_name,
        emp_id,
        name,
        hire_date
    FROM public.hr_office_cleaned
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY department_id
            ORDER BY hire_date ASC, emp_id
        ) AS rn
    FROM employees)
SELECT
    dept_name,
    emp_id,
    name,
    hire_date
FROM ranked
WHERE rn = 1
ORDER BY dept_name;


---

-- Q17. Find employees whose salary is above the department's average salary.

WITH department_average AS (
    SELECT
        department_id,
        AVG(salary) AS avg_salary
    FROM (
        SELECT DISTINCT
            department_id,
            emp_id,
            salary
        FROM public.hr_office_cleaned
    ) employees
    GROUP BY department_id
)
SELECT DISTINCT
    h.emp_id,
    h.name,
    h.dept_name,
    h.salary,
    ROUND(d.avg_salary, 2) AS department_avg_salary
FROM public.hr_office_cleaned h
JOIN department_average d
    ON h.department_id = d.department_id

WHERE h.salary > d.avg_salary

ORDER BY h.dept_name, h.salary DESC;

---

-- Q18. List employees who joined in the last 3 years.


SELECT DISTINCT
    emp_id,
    name,
    dept_name,
    hire_date
FROM public.hr_office_cleaned
WHERE hire_date >= CURRENT_DATE - INTERVAL '3 years'
ORDER BY hire_date DESC;

---

-- Q19. Using a window function, display the top 3 highest-paid employees per department.

WITH employees AS (
    SELECT DISTINCT
        department_id,
        dept_name,
        emp_id,
        name,
        salary
    FROM public.hr_office_cleaned
),
ranked AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY department_id
            ORDER BY salary DESC
        ) AS salary_rank
    FROM employees
)SELECT
    dept_name,
    emp_id,
    name,
    salary,
    salary_rank
FROM ranked
WHERE salary_rank <= 3
ORDER BY dept_name, salary_rank, salary DESC;


---

-- 04 — ADVANCED HR ANALYSIS

========================================

-- Q20. Identify departments whose total salary expense exceeds ₹500,000.

SELECT
    dept_name,
    ROUND(SUM(salary), 2) AS total_salary_expense
FROM (
    SELECT DISTINCT
        department_id,
        dept_name,
        emp_id,
        salary
    FROM public.hr_office_cleaned
) employees
GROUP BY dept_name
HAVING SUM(salary) > 500000
ORDER BY total_salary_expense DESC;

---

-- Q21. Show employees who have worked on more than 2 projects.

SELECT
    emp_id,
    name,
    COUNT(DISTINCT project_id) AS project_count
FROM public.hr_office_cleaned
GROUP BY emp_id, name
HAVING COUNT(DISTINCT project_id) > 2
ORDER BY project_count DESC;


---

-- Q22. Find the youngest employee in each department.

WITH employees AS (
    SELECT DISTINCT
        department_id,
        dept_name,
        emp_id,
        name,
        hire_date
    FROM public.hr_office_cleaned
),ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY department_id
            ORDER BY hire_date DESC, emp_id
        ) AS rn
    FROM employees
)SELECT
    dept_name,
    emp_id,
    name,
    hire_date
FROM ranked
WHERE rn = 1
ORDER BY dept_name;


---


--Q23. Using a subquery, compare each employee's salary with the company average salary.

WITH employees AS (
    SELECT DISTINCT
        emp_id,
        name,
        salary
    FROM public.hr_office_cleaned
)SELECT
    emp_id,
    name,
    salary,
ROUND(
        (
            SELECT AVG(salary)
            FROM employees
        ), 2
    ) AS company_average_salary,
   CASE
        WHEN salary >
             (
                 SELECT AVG(salary)
                 FROM employees
             )
            THEN 'Above Average'
   WHEN salary <
             (
                 SELECT AVG(salary)
                 FROM employees
             )
            THEN 'Below Average'
 ELSE 'Equal to Average'
    END AS salary_comparison
FROM employees
ORDER BY salary DESC;


---

-- Q24. Find the average experience in years of employees in each project.

SELECT
    project_id,
    project_name,
ROUND(
        AVG(
            EXTRACT(
                YEAR FROM AGE(CURRENT_DATE, hire_date)
            )
        ), 2
    ) AS average_experience_years
FROM (
    SELECT DISTINCT
        project_id,
        project_name,
        emp_id,
        hire_date
    FROM public.hr_office_cleaned
) project_employees
GROUP BY project_id, project_name
ORDER BY average_experience_years DESC;

---

-- Q25. Which department performs best based on salary, projects, and employee count?

WITH department_metrics AS (
   SELECT
        department_id,
        dept_name,
        COUNT(DISTINCT emp_id) AS employee_count,
        COUNT(DISTINCT project_id) AS project_count,
        ROUND(
            AVG(salary), 2
        ) AS average_salary
      FROM public.hr_office_cleaned
     GROUP BY
        department_id,
        dept_name
),ranked AS (
     SELECT
        *,
        RANK() OVER (
            ORDER BY average_salary DESC
        ) AS salary_rank,
RANK() OVER (
            ORDER BY project_count DESC
        ) AS project_rank,
        RANK() OVER (
            ORDER BY employee_count DESC
        ) AS employee_rank
 FROM department_metrics
)SELECT
    dept_name,
    employee_count,
    project_count,
    average_salary,
    salary_rank,
    project_rank,
    employee_rank,
  salary_rank
    + project_rank
    + employee_rank AS total_rank_score
FROM ranked
ORDER BY total_rank_score ASC;


---

-- Q26. Which gender has a higher average salary overall?

SELECT
    gender,
    ROUND(AVG(salary), 2) AS average_salary
FROM (
    SELECT DISTINCT
        emp_id,
        gender,
        salary
    FROM public.hr_office_cleaned
) employees
GROUP BY gender
ORDER BY average_salary DESC;


---

-- Q27. Which project has the highest employee engagement?

SELECT
    project_id,
    project_name,
    COUNT(DISTINCT emp_id) AS engaged_employees,
    ROUND(AVG(hours_worked), 2) AS average_hours_worked,
    ROUND(AVG(performance_rating), 2) AS average_performance_rating
FROM public.hr_office_cleaned
GROUP BY
    project_id,
    project_name
ORDER BY
    engaged_employees DESC,
    average_hours_worked DESC,
    average_performance_rating DESC
LIMIT 1;

---
========================================

-- 05 — BUSINESS INSIGHTS
  ===========================

  
-- Q28. What is the relationship between experience and salary?

SELECT
    EXTRACT(
        YEAR FROM AGE(CURRENT_DATE, hire_date)
    ) AS experience_years,
    ROUND(AVG(salary), 2) AS average_salary
FROM (
    SELECT DISTINCT
        emp_id,
        hire_date,
        salary
    FROM public.hr_office_cleaned
) employees
GROUP BY experience_years
ORDER BY experience_years;


---

-- Q29. Which department shows the best employee retention based on joining_date?

SELECT
    dept_name,
    ROUND(
        AVG(
            EXTRACT(
                YEAR FROM AGE(CURRENT_DATE, hire_date)
            )
        ), 2
    ) AS average_tenure_years
FROM (
    SELECT DISTINCT
        department_id,
        dept_name,
        emp_id,
        hire_date
    FROM public.hr_office_cleaned
) employees
GROUP BY dept_name
ORDER BY average_tenure_years DESC
LIMIT 1;

--  Q30. In which year was the highest hiring done?


SELECT
    hire_year,
    COUNT(DISTINCT emp_id) AS total_hired
FROM public.hr_office_cleaned
GROUP BY hire_year
ORDER BY total_hired DESC
LIMIT 1;

---


-- Q31. What is the salary vs experience trend across employees?

SELECT
    EXTRACT(
        YEAR FROM AGE(CURRENT_DATE, hire_date)
    ) AS experience_years,
 ROUND(AVG(salary), 2) AS average_salary
FROM (
    SELECT DISTINCT
        emp_id,
        hire_date,
        salary
    FROM public.hr_office_cleaned
) employees
GROUP BY experience_years
ORDER BY experience_years;


---

========================================

--  TABLEAU DASHBOARD QUERY
  =============================

-- Q32. Show average salary per department in a pie chart.

SELECT
    dept_name,
    ROUND(AVG(salary), 2) AS average_salary
FROM (
    SELECT DISTINCT
        department_id,
        dept_name,
        emp_id,
        salary
    FROM public.hr_office_cleaned
) employees
GROUP BY dept_name
ORDER BY average_salary DESC;


-- Tableau

Use:

Dimension → dept_name
Measure   → average_salary
Chart     → Pie


---
-- COMPLETE HR SQL SKILL MAP

========================================

| Skill             | Questions                  |
| ----------------- | -------------------------- |
| SELECT            | Q1–Q5                      |
| WHERE             | Q2, Q3, Q5, Q18            |
| DISTINCT          | Q1, Q4, Q8, Q14            |
| GROUP BY          | Q6–Q7, Q9–Q13              |
| COUNT(DISTINCT)   | Q6, Q12, Q13, Q21, Q30     |
| AVG / SUM         | Q7, Q10, Q11, Q20, Q26     |
| HAVING            | Q20, Q21                   |
| Date Functions    | Q5, Q15, Q18, Q24, Q28–Q31 |
| Subquery          | Q17, Q23                   |
| CTE               | Q16, Q17, Q23, Q25         |
| CASE              | Q23                        |
| ROW_NUMBER        | Q16, Q22                   |
| DENSE_RANK        | Q19                        |
| Window Functions  | Q16, Q19, Q25              |
| Business Analysis | Q25, Q27–Q31               |
| Tableau           | Q32                        |

-- FINAL PROJECT FLOW

========================================


HR CSV FILES
      ↓
PYTHON + PANDAS
      ↓
CLEANING
      ↓
MERGING
      ↓
hr_office_cleaned.csv
      ↓
POSTGRESQL
      ↓
SQL BUSINESS QUESTIONS
      ↓
BUSINESS INSIGHTS
      ↓
TABLEAU
      ↓
HR DASHBOARD
 
