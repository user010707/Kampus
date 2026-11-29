CREATE DATABASE IF NOT EXISTS eventhive;

USE eventhive;

CREATE TABLE IF NOT EXISTS events (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    event_date DATETIME NOT NULL,
    location VARCHAR(200),
    club_name VARCHAR(100),
    capacity INT,
    image_url VARCHAR(500)
);
