-- Kampus sample data
-- This sample file is intended for a fresh/empty Kampus database.
USE kampus;

-- 1. Add a university
INSERT INTO universities (name)
VALUES ('Nile University');

-- 2. Add sample club representative accounts
-- Every demo account logs in with the password: Kampus123
INSERT INTO users
(university_id, full_name, email, password_hash, role)
VALUES
(1, 'Ahmed Hassan', 'ahmed@example.com', 'scrypt:32768:8:1$BSvVrxrmCsJK15Qj$f2d2c5e6e40c2e79aa377c40a7d40239f64e97665d60285fbef84d447a7d5efcb87773d211d416000cfcbc89fe67b5b93262dc62a865e76d202c72d53758680d', 'club_representative'),
(1, 'Mariam Ali', 'mariam@example.com', 'scrypt:32768:8:1$BSvVrxrmCsJK15Qj$f2d2c5e6e40c2e79aa377c40a7d40239f64e97665d60285fbef84d447a7d5efcb87773d211d416000cfcbc89fe67b5b93262dc62a865e76d202c72d53758680d', 'club_representative'),
(1, 'Omar Khaled', 'omar@example.com', 'scrypt:32768:8:1$BSvVrxrmCsJK15Qj$f2d2c5e6e40c2e79aa377c40a7d40239f64e97665d60285fbef84d447a7d5efcb87773d211d416000cfcbc89fe67b5b93262dc62a865e76d202c72d53758680d', 'club_representative'),
(1, 'Nour Samir', 'nour@example.com', 'scrypt:32768:8:1$BSvVrxrmCsJK15Qj$f2d2c5e6e40c2e79aa377c40a7d40239f64e97665d60285fbef84d447a7d5efcb87773d211d416000cfcbc89fe67b5b93262dc62a865e76d202c72d53758680d', 'club_representative');

-- 3. Add sample clubs
INSERT INTO clubs
(university_id, name, description, approval_status)
VALUES
(1, 'Student Union Club', 'Organizes student activities and university events.', 'approved'),
(1, 'RPM Club', 'A student club for gaming and technology activities.', 'approved'),
(1, 'Eagles Club', 'A club for student talent and creative activities.', 'approved'),
(1, 'IEEE Club', 'A student community focused on engineering and technology.', 'approved'),
(1, 'Music Club', 'Organizes music events and student performances.', 'approved');

-- 4. Connect representatives to clubs
INSERT INTO club_members (club_id, user_id, club_role)
VALUES
(1, 1, 'President'),
(2, 2, 'President'),
(3, 3, 'President'),
(4, 4, 'President');

-- 5. Add event categories
INSERT INTO categories (name)
VALUES
('University Activities'),
('Gaming'),
('Arts and Talent'),
('Technology'),
('Music');

-- 6. Add sample events
INSERT INTO events
(club_id, category_id, created_by, title, description,
 event_date, end_date, location, capacity, price, status)
VALUES
(
    1, 1, 1,
    'University Welcome Day',
    'Join us for a fun university welcome event with activities and entertainment.',
    '2027-01-10 10:00:00',
    '2027-01-10 15:00:00',
    'University Main Hall',
    200, 0.00, 'published'
),
(
    2, 2, 2,
    'Gaming Tournament',
    'Compete with other students in an exciting gaming tournament.',
    '2027-01-15 12:00:00',
    '2027-01-15 17:00:00',
    'Student Activities Building',
    100, 0.00, 'published'
),
(
    3, 3, 3,
    'Eagles Talent Show',
    'Showcase your talents and enjoy performances from fellow students.',
    '2027-01-20 17:00:00',
    '2027-01-20 20:00:00',
    'University Auditorium',
    150, 0.00, 'published'
),
(
    4, 4, 4,
    'IEEE Tech Day',
    'Explore technology, engineering, innovation, and exciting technical projects.',
    '2027-01-25 09:00:00',
    '2027-01-25 16:00:00',
    'Engineering Faculty',
    120, 0.00, 'published'
),
(
    5, 5, 1,
    'Music Night',
    'Enjoy an evening of live music and performances by talented students.',
    '2027-01-28 18:00:00',
    '2027-01-28 21:00:00',
    'University Open Theatre',
    180, 0.00, 'published'
);

-- 7. A demo student (password: Kampus123)
INSERT INTO users
(university_id, full_name, email, password_hash, role, student_id)
VALUES
(1, 'Sara Ali', 'student@example.com', 'scrypt:32768:8:1$BSvVrxrmCsJK15Qj$f2d2c5e6e40c2e79aa377c40a7d40239f64e97665d60285fbef84d447a7d5efcb87773d211d416000cfcbc89fe67b5b93262dc62a865e76d202c72d53758680d', 'student', '202601248');
