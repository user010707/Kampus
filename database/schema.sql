CREATE DATABASE IF NOT EXISTS kampus;
USE kampus;

CREATE TABLE universities (
    university_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    university_id INT NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('student', 'club_representative') NOT NULL,
    student_id VARCHAR(20) UNIQUE NULL,
    FOREIGN KEY (university_id) REFERENCES universities(university_id)
);

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE clubs (
    club_id INT AUTO_INCREMENT PRIMARY KEY,
    university_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    approval_status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    category_id INT NULL,
    contact_email VARCHAR(100) NULL,
    social_link VARCHAR(150) NULL,
    founded_year INT NULL,
    FOREIGN KEY (university_id) REFERENCES universities(university_id),
    CONSTRAINT fk_clubs_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE club_members (
    club_id INT NOT NULL,
    user_id INT NOT NULL,
    club_role VARCHAR(50) DEFAULT 'Representative',
    PRIMARY KEY (club_id, user_id),
    FOREIGN KEY (club_id) REFERENCES clubs(club_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE events (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    club_id INT NOT NULL,
    category_id INT,
    created_by INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    event_date DATETIME NOT NULL,
    end_date DATETIME,
    location VARCHAR(150),
    capacity INT,
    price DECIMAL(8,2) DEFAULT 0,
    status ENUM('draft', 'published', 'cancelled', 'completed') DEFAULT 'draft',
    FOREIGN KEY (club_id) REFERENCES clubs(club_id),
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (created_by) REFERENCES users(user_id)
);

CREATE TABLE registrations (
    registration_id INT AUTO_INCREMENT PRIMARY KEY,
    event_id INT NOT NULL,
    user_id INT NOT NULL,
    ticket_code VARCHAR(50) NOT NULL UNIQUE,
    registration_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('confirmed', 'cancelled') DEFAULT 'confirmed',
    UNIQUE (event_id, user_id),
    FOREIGN KEY (event_id) REFERENCES events(event_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE attendance (
    attendance_id INT AUTO_INCREMENT PRIMARY KEY,
    registration_id INT NOT NULL UNIQUE,
    check_in_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    checked_in_by INT,
    FOREIGN KEY (registration_id) REFERENCES registrations(registration_id),
    FOREIGN KEY (checked_in_by) REFERENCES users(user_id)
);

CREATE TABLE saved_events (
    user_id INT NOT NULL,
    event_id INT NOT NULL,
    saved_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, event_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (event_id) REFERENCES events(event_id)
);

CREATE TABLE club_followers (
    user_id INT NOT NULL,
    club_id INT NOT NULL,
    follow_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, club_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (club_id) REFERENCES clubs(club_id)
);

CREATE TABLE notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    event_id INT,
    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (event_id) REFERENCES events(event_id)
);

CREATE TABLE notification_preferences (
    user_id INT PRIMARY KEY,
    event_reminders BOOLEAN DEFAULT TRUE,
    event_updates BOOLEAN DEFAULT TRUE,
    club_updates BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE password_reset_tokens (
    reset_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    token VARCHAR(255) NOT NULL,
    expires_at DATETIME NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE event_change_logs (
    change_id INT AUTO_INCREMENT PRIMARY KEY,
    event_id INT NOT NULL,
    changed_by INT NOT NULL,
    change_description VARCHAR(255) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (event_id) REFERENCES events(event_id),
    FOREIGN KEY (changed_by) REFERENCES users(user_id)
);

-- Example categories
INSERT INTO categories (name) VALUES
('Technology'),
('Arts'),
('Social'),
('Sports'),
('Career');
