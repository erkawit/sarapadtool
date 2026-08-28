<?php
require_once __DIR__ . '/../db_config.php';

try {
    // 1. pdf_documents
    $sql1 = "CREATE TABLE IF NOT EXISTS pdf_documents (
        id INT AUTO_INCREMENT PRIMARY KEY,
        doc_name VARCHAR(255) NOT NULL,
        original_file_path VARCHAR(255) NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;";
    $pdo->exec($sql1);

    // 2. pdf_revisions
    $sql2 = "CREATE TABLE IF NOT EXISTS pdf_revisions (
        id INT AUTO_INCREMENT PRIMARY KEY,
        doc_id INT NOT NULL,
        revision_name VARCHAR(255) NOT NULL,
        editor_data JSON NOT NULL,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (doc_id) REFERENCES pdf_documents(id) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;";
    $pdo->exec($sql2);

    echo "Tables created successfully.";
} catch (PDOException $e) {
    echo "Error creating tables: " . $e->getMessage();
}
