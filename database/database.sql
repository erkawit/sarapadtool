-- Database Schema for SarapadTool

CREATE DATABASE IF NOT EXISTS sarapadtool_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sarapadtool_db;

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NULL, -- Null if social login
    full_name VARCHAR(100),
    avatar VARCHAR(500) NULL,
    role ENUM('guest', 'user', 'admin') DEFAULT 'user',
    storage_used BIGINT DEFAULT 0, -- In bytes
    max_storage BIGINT DEFAULT 31457280, -- 30MB for users by default
    provider VARCHAR(50) DEFAULT 'email', -- email, google
    social_id VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. Files Table (for persistent storage or temporary tracking)
CREATE TABLE IF NOT EXISTS files (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    filename VARCHAR(255) NOT NULL,
    filepath VARCHAR(255) NOT NULL,
    file_size BIGINT NOT NULL,
    file_type VARCHAR(50), -- image/jpeg, application/pdf
    module VARCHAR(50), -- qrcode, resize, etc.
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NULL, -- for auto-deletion
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- 3. URL Shortener Table
CREATE TABLE IF NOT EXISTS short_urls (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    original_url TEXT NOT NULL,
    short_code VARCHAR(10) NOT NULL UNIQUE,
    clicks INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- 4. Activity Logs Table
CREATE TABLE IF NOT EXISTS activity_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(100) NOT NULL, -- e.g., "Convert PDF to JPG"
    input_size BIGINT DEFAULT 0,
    output_size BIGINT DEFAULT 0,
    status ENUM('success', 'failed') DEFAULT 'success',
    details TEXT,
    ip_address VARCHAR(45),
    user_agent VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. Usage Tracking Table (for IP-based guest limits)
CREATE TABLE IF NOT EXISTS usage_tracking (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ip_address VARCHAR(45) NOT NULL,
    user_id INT NULL,
    tool_name VARCHAR(50) NOT NULL, -- qrcode, barcode, pdf2img, resize, etc.
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_ip_tool (ip_address, tool_name),
    INDEX idx_user_tool (user_id, tool_name)
);

-- 6. Login History Table (for tracking all access)
CREATE TABLE IF NOT EXISTS login_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    email VARCHAR(255),
    ip_address VARCHAR(45),
    user_agent VARCHAR(500),
    login_method VARCHAR(20) DEFAULT 'email', -- email, google
    status ENUM('success', 'failed') DEFAULT 'success',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user (user_id),
    INDEX idx_ip (ip_address)
);

-- 7. Temporary Files Table (for auto-cleanup after 24 hours)
CREATE TABLE IF NOT EXISTS temp_files (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT DEFAULT NULL,
    ip_address VARCHAR(45) NOT NULL,
    tool_name VARCHAR(50) NOT NULL,                -- qrcode, pdf2img, resize, zip, etc.
    original_filename VARCHAR(255) NOT NULL,        -- Original uploaded filename
    stored_filename VARCHAR(255) DEFAULT NULL,      -- Server-side stored filename (if saved)
    file_size BIGINT DEFAULT 0,                     -- File size in bytes
    file_path VARCHAR(500) DEFAULT NULL,            -- Server path to the file (if saved)
    output_filename VARCHAR(255) DEFAULT NULL,      -- Generated output filename
    output_path VARCHAR(500) DEFAULT NULL,          -- Server path to generated output
    output_size BIGINT DEFAULT 0,                   -- Output file size
    status ENUM('uploaded', 'processing', 'downloaded', 'expired', 'deleted') DEFAULT 'uploaded',
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    downloaded_at TIMESTAMP NULL DEFAULT NULL,      -- When user downloaded the result
    expires_at TIMESTAMP NULL DEFAULT NULL,         -- When file should be auto-deleted (downloaded_at + 24h)
    deleted_at TIMESTAMP NULL DEFAULT NULL,         -- When file was actually deleted
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_expires (expires_at),
    INDEX idx_status (status),
    INDEX idx_tool (tool_name),
    INDEX idx_ip (ip_address)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Add avatar and provider columns if not exists (for upgrades)
-- ALTER TABLE users ADD COLUMN IF NOT EXISTS avatar VARCHAR(500) NULL AFTER full_name;
-- ALTER TABLE users ADD COLUMN IF NOT EXISTS provider VARCHAR(50) DEFAULT 'email' AFTER max_storage;
-- ALTER TABLE users ADD COLUMN IF NOT EXISTS social_id VARCHAR(255) AFTER provider;
