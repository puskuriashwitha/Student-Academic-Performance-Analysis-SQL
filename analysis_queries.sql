-- Project: Student Academic Performance Analysis using SQL
-- Run after student_database.sql in MySQL 8.0+

USE student_academic_db;

-- 1. Display all students with their department (INNER JOIN)
SELECT s.student_id, s.student_name, d.department_name
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
ORDER BY s.student_id;

-- 2. Show every department and its students, including departments with no students (LEFT JOIN)
SELECT d.department_name, s.student_name
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
ORDER BY d.department_name, s.student_name;

-- 3. Student-wise course and marks report (multiple JOINs)
SELECT s.student_name, c.course_name, e.semester,
       m.internal_marks, m.external_marks,
       (m.internal_marks + m.external_marks) AS total_marks
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
ORDER BY s.student_name, c.course_name;

-- 4. Department-wise student count (GROUP BY)
SELECT d.department_name, COUNT(s.student_id) AS student_count
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name;

-- 5. Departments having at least two students (HAVING)
SELECT d.department_name, COUNT(s.student_id) AS student_count
FROM departments d
JOIN students s ON d.department_id = s.department_id
GROUP BY d.department_id, d.department_name
HAVING COUNT(s.student_id) >= 2;

-- 6. Students scoring above the overall average total marks (subquery)
SELECT s.student_name, c.course_name,
       (m.internal_marks + m.external_marks) AS total_marks
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
WHERE (m.internal_marks + m.external_marks) >
      (SELECT AVG(internal_marks + external_marks) FROM marks);

-- 7. Find the highest scoring student in each course (correlated subquery)
SELECT c.course_name, s.student_name,
       (m.internal_marks + m.external_marks) AS total_marks
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
JOIN students s ON e.student_id = s.student_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
WHERE (m.internal_marks + m.external_marks) = (
    SELECT MAX(m2.internal_marks + m2.external_marks)
    FROM enrollments e2
    JOIN marks m2 ON e2.enrollment_id = m2.enrollment_id
    WHERE e2.course_id = c.course_id
);

-- 8. Grade classification using CASE
SELECT s.student_name, c.course_name,
       (m.internal_marks + m.external_marks) AS total_marks,
       CASE
           WHEN (m.internal_marks + m.external_marks) >= 85 THEN 'A'
           WHEN (m.internal_marks + m.external_marks) >= 70 THEN 'B'
           WHEN (m.internal_marks + m.external_marks) >= 50 THEN 'C'
           ELSE 'Needs Improvement'
       END AS performance_grade
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
ORDER BY total_marks DESC;

-- 9. Course-wise average, maximum and minimum marks (aggregate functions)
SELECT c.course_name,
       ROUND(AVG(m.internal_marks + m.external_marks), 2) AS average_marks,
       MAX(m.internal_marks + m.external_marks) AS highest_marks,
       MIN(m.internal_marks + m.external_marks) AS lowest_marks
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
JOIN marks m ON e.enrollment_id = m.enrollment_id
GROUP BY c.course_id, c.course_name
ORDER BY average_marks DESC;

-- 10. Use string and date functions
SELECT UPPER(student_name) AS student_name_upper,
       LENGTH(student_name) AS name_length,
       TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE()) AS age
FROM students;

-- 11. Create a reusable view for student performance
CREATE OR REPLACE VIEW student_performance_summary AS
SELECT s.student_id, s.student_name, d.department_name,
       c.course_name, e.semester,
       (m.internal_marks + m.external_marks) AS total_marks
FROM students s
JOIN departments d ON s.department_id = d.department_id
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN marks m ON e.enrollment_id = m.enrollment_id;

-- 12. Query the view
SELECT * FROM student_performance_summary
ORDER BY total_marks DESC;

-- 13. Window function: rank students by total marks within each course
SELECT course_name, student_name, total_marks,
       DENSE_RANK() OVER (
           PARTITION BY course_name ORDER BY total_marks DESC
       ) AS course_rank
FROM student_performance_summary;

-- 14. CTE: department-wise average performance
WITH department_average AS (
    SELECT department_name, ROUND(AVG(total_marks), 2) AS avg_marks
    FROM student_performance_summary
    GROUP BY department_name
)
SELECT department_name, avg_marks
FROM department_average
WHERE avg_marks >= 60
ORDER BY avg_marks DESC;
