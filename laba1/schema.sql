-- Database schema for Department Information Resources System

CREATE DATABASE IF NOT EXISTS department_resources;
USE department_resources;

-- Table 1: Departments
CREATE TABLE IF NOT EXISTS departments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table 2: Authors
CREATE TABLE IF NOT EXISTS authors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE,
    department_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL,
    INDEX idx_email (email),
    INDEX idx_department (department_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table 3: Resource Types
CREATE TABLE IF NOT EXISTS resource_types (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table 4: Resources (main table)
CREATE TABLE IF NOT EXISTS resources (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    author_id INT,
    annotation TEXT,
    type_id INT,
    purpose TEXT,
    open_date DATE,
    usage_period_days INT,
    conditions TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (author_id) REFERENCES authors(id) ON DELETE SET NULL,
    FOREIGN KEY (type_id) REFERENCES resource_types(id) ON DELETE SET NULL,
    INDEX idx_name (name),
    INDEX idx_author (author_id),
    INDEX idx_type (type_id),
    INDEX idx_open_date (open_date),
    FULLTEXT idx_search (name, annotation, purpose)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table 5: Network Addresses
CREATE TABLE IF NOT EXISTS network_addresses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    resource_id INT NOT NULL,
    url VARCHAR(500) NOT NULL,
    protocol VARCHAR(20) DEFAULT 'http',
    is_primary BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE,
    INDEX idx_resource (resource_id),
    INDEX idx_url (url(255))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table 6: Users
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    role VARCHAR(50) DEFAULT 'user',
    department_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL,
    INDEX idx_email (email),
    INDEX idx_department (department_id),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table 7: Resource Users (many-to-many relationship)
CREATE TABLE IF NOT EXISTS resource_users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    resource_id INT NOT NULL,
    user_id INT NOT NULL,
    access_granted_date DATE NOT NULL,
    access_level VARCHAR(50) DEFAULT 'read',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_resource_user (resource_id, user_id),
    INDEX idx_resource (resource_id),
    INDEX idx_user (user_id),
    INDEX idx_granted_date (access_granted_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table 8: Usage Statistics
CREATE TABLE IF NOT EXISTS usage_statistics (
    id INT AUTO_INCREMENT PRIMARY KEY,
    resource_id INT NOT NULL,
    user_id INT,
    access_date DATETIME NOT NULL,
    duration_minutes INT DEFAULT 0,
    action_type VARCHAR(50) DEFAULT 'view',
    ip_address VARCHAR(45),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_resource (resource_id),
    INDEX idx_user (user_id),
    INDEX idx_access_date (access_date),
    INDEX idx_action_type (action_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert sample data
INSERT INTO departments (name, code) VALUES
    ('Computer Science', 'CS'),
    ('Mathematics', 'MATH'),
    ('Physics', 'PHYS')
ON DUPLICATE KEY UPDATE name=VALUES(name);

INSERT INTO resource_types (name, description) VALUES
    ('Database', 'Database resources and datasets'),
    ('API', 'Application Programming Interface'),
    ('Library', 'Software libraries and frameworks'),
    ('Documentation', 'Technical documentation and guides'),
    ('Dataset', 'Research datasets')
ON DUPLICATE KEY UPDATE description=VALUES(description);

