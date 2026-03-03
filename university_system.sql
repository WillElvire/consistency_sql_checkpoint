-- University Information System - Schema + Sample Data + Queries

-- Step 1 & 2: Schema Design and Table Creation

CREATE TABLE Students (
  student_id INT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  email      VARCHAR(150) NOT NULL UNIQUE,
  age        INT NOT NULL CHECK (age > 17)
);

CREATE TABLE Instructors (
  instructor_id INT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  department    VARCHAR(100) NOT NULL
);

CREATE TABLE Courses (
  course_id     INT PRIMARY KEY,
  title         VARCHAR(150) NOT NULL UNIQUE,
  credits       TINYINT NOT NULL CHECK (credits BETWEEN 1 AND 10),
  instructor_id INT NOT NULL,
  CONSTRAINT fk_courses_instructor
    FOREIGN KEY (instructor_id) REFERENCES Instructors(instructor_id)
);

CREATE TABLE Enrollments (
  student_id INT NOT NULL,
  course_id  INT NOT NULL,
  grade      VARCHAR(2),
  CONSTRAINT pk_enrollments PRIMARY KEY (student_id, course_id),
  CONSTRAINT fk_enroll_student
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
  CONSTRAINT fk_enroll_course
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

-- Step 3: Insert Sample Data

-- Students
INSERT INTO Students (student_id, name, email, age) VALUES
  (1, 'Alice Ben Ali',  'alice@example.com', 20),
  (2, 'Bob Trabelsi',   'bob@example.com',   22),
  (3, 'Chiraz Mansour', 'chiraz@example.com', 19);

-- Instructors
INSERT INTO Instructors (instructor_id, name, department) VALUES
  (10, 'Dr. Karim',  'Computer Science'),
  (11, 'Dr. Nadia',  'Information Systems'),
  (12, 'Dr. Sami',   'Mathematics');

-- Courses (note: Database Systems is taught by instructor 11)
INSERT INTO Courses (course_id, title, credits, instructor_id) VALUES
  (100, 'Database Systems', 3, 11),
  (101, 'Algorithms',       4, 10),
  (102, 'Operating Systems',3, 10);

-- Enrollments (4 records, mixing students/courses)
INSERT INTO Enrollments (student_id, course_id, grade) VALUES
  (1, 100, 'A'),   -- Alice in Database Systems
  (1, 101, 'B'),   -- Alice in Algorithms
  (2, 100, 'B+'),  -- Bob in Database Systems
  (3, 102, 'A-');  -- Chiraz in Operating Systems


-- Step 4: Queries

-- 1) Retrieve all students enrolled in the course "Database Systems".
SELECT s.student_id, s.name, s.email, s.age
FROM Students s
JOIN Enrollments e ON e.student_id = s.student_id
JOIN Courses c ON c.course_id = e.course_id
WHERE c.title = 'Database Systems';

-- 2) List all courses along with the names of their instructors.
SELECT c.course_id, c.title, c.credits, i.name AS instructor_name, i.department
FROM Courses c
JOIN Instructors i ON c.instructor_id = i.instructor_id;

-- 3) Find students who are not enrolled in any course.
SELECT s.student_id, s.name, s.email, s.age
FROM Students s
LEFT JOIN Enrollments e ON e.student_id = s.student_id
WHERE e.course_id IS NULL;

-- 4) Update the email address of a student (example: student_id = 1).
UPDATE Students
SET email = 'alice.new@example.com'
WHERE student_id = 1;

-- 5) Delete a course by its ID (example: course_id = 102).
DELETE FROM Courses
WHERE course_id = 102;
