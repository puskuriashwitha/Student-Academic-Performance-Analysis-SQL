-- Project: Student Academic Performance Analysis using SQL
-- Database: MySQL 8.0+
-- Run this file in MySQL Workbench or another MySQL 8.0+ client.

CREATE DATABASE IF NOT EXISTS student_academic_db;
USE student_academic_db;

DROP VIEW IF EXISTS student_performance_summary;
DROP TABLE IF EXISTS marks;
DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(80) NOT NULL,
    email VARCHAR(120) UNIQUE,
    gender VARCHAR(10),
    date_of_birth DATE,
    department_id INT NOT NULL,
    admission_date DATE,
    CONSTRAINT fk_student_department
        FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    credits INT NOT NULL,
    department_id INT NOT NULL,
    CONSTRAINT fk_course_department
        FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    semester VARCHAR(20) NOT NULL,
    enrollment_date DATE,
    CONSTRAINT fk_enrollment_student
        FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_enrollment_course
        FOREIGN KEY (course_id) REFERENCES courses(course_id),
    CONSTRAINT uq_student_course_semester
        UNIQUE (student_id, course_id, semester)
);

CREATE TABLE marks (
    mark_id INT PRIMARY KEY,
    enrollment_id INT NOT NULL UNIQUE,
    internal_marks DECIMAL(5,2) NOT NULL,
    external_marks DECIMAL(5,2) NOT NULL,
    CONSTRAINT fk_marks_enrollment
        FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id)
);

INSERT INTO departments VALUES
(1, 'Computer Science'),
(2, 'Electronics'),
(3, 'Information Technology'),
(4, 'Mechanical');

INSERT INTO students VALUES
(101, 'Aarav', 'aarav@example.com', 'Male', '2004-03-12', 1, '2022-08-10'),
(102, 'Ananya', 'ananya@example.com', 'Female', '2004-07-21', 1, '2022-08-10'),
(103, 'Rohan', 'rohan@example.com', 'Male', '2003-11-05', 2, '2022-08-11'),
(104, 'Meera', 'meera@example.com', 'Female', '2004-01-18', 3, '2022-08-12'),
(105, 'Karthik', 'karthik@example.com', 'Male', '2003-09-30', 1, '2022-08-10'),
(106, 'Diya', 'diya@example.com', 'Female', '2004-05-14', 2, '2022-08-11'),
(107, 'Ishaan', 'ishaan@example.com', 'Male', '2003-12-02', 3, '2022-08-12'),
(108, 'Sana', 'sana@example.com', 'Female', '2004-02-25', 4, '2022-08-13');

INSERT INTO courses VALUES
(201, 'Database Management Systems', 4, 1),
(202, 'Java Programming', 4, 1),
(203, 'Digital Electronics', 3, 2),
(204, 'Web Technologies', 3, 3),
(205, 'Data Analytics', 4, 3),
(206, 'Engineering Mechanics', 3, 4);

INSERT INTO enrollments VALUES
(301,101,201,'Semester 4','2024-01-10'),
(302,101,202,'Semester 4','2024-01-10'),
(303,102,201,'Semester 4','2024-01-10'),
(304,102,202,'Semester 4','2024-01-10'),
(305,103,203,'Semester 4','2024-01-11'),
(306,104,204,'Semester 4','2024-01-11'),
(307,104,205,'Semester 4','2024-01-11'),
(308,105,201,'Semester 4','2024-01-10'),
(309,105,202,'Semester 4','2024-01-10'),
(310,106,203,'Semester 4','2024-01-11'),
(311,107,204,'Semester 4','2024-01-11'),
(312,107,205,'Semester 4','2024-01-11'),
(313,108,206,'Semester 4','2024-01-12');

INSERT INTO marks VALUES
(401,301,27,61),
(402,302,25,58),
(403,303,29,65),
(404,304,28,63),
(405,305,22,49),
(406,306,26,60),
(407,307,30,66),
(408,308,18,42),
(409,309,20,45),
(410,310,24,55),
(411,311,23,52),
(412,312,27,59),
(413,313,19,44);
