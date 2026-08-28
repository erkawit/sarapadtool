/*
 Navicat Premium Data Transfer

 Source Server         : localhost
 Source Server Type    : MySQL
 Source Server Version : 100432 (10.4.32-MariaDB)
 Source Host           : localhost:3306
 Source Schema         : sarapadtool_db

 Target Server Type    : MySQL
 Target Server Version : 100432 (10.4.32-MariaDB)
 File Encoding         : 65001

 Date: 23/03/2026 13:43:06
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for activity_logs
-- ----------------------------
DROP TABLE IF EXISTS `activity_logs`;
CREATE TABLE `activity_logs`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NULL DEFAULT NULL,
  `action` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `input_size` bigint NULL DEFAULT 0,
  `output_size` bigint NULL DEFAULT 0,
  `status` enum('success','failed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'success',
  `details` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `user_agent` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of activity_logs
-- ----------------------------

-- ----------------------------
-- Table structure for bug_reports
-- ----------------------------
DROP TABLE IF EXISTS `bug_reports`;
CREATE TABLE `bug_reports`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NULL DEFAULT NULL,
  `subject` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `problem_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `details` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `image_path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of bug_reports
-- ----------------------------
INSERT INTO `bug_reports` VALUES (1, 1, 'พบปัญหาดาวน์โหลดไฟล์จากการแปลง PDF เป็น Images ไม่ได้', 'ปัญหาระบบ (PDF to Image)', 'เมื่อทำการแปลง PDF เป็นไฟล์ภาพแล้ว ดาวน์โหลดไม่ได้ ขึ้น error ตามภาพประกอบที่แนบนี้', NULL, 'resolved', '2026-02-20 16:21:49');

-- ----------------------------
-- Table structure for download_history
-- ----------------------------
DROP TABLE IF EXISTS `download_history`;
CREATE TABLE `download_history`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `video_title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `youtube_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `resolution` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `file_type` enum('Video','Audio') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NULL DEFAULT current_timestamp,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of download_history
-- ----------------------------

-- ----------------------------
-- Table structure for files
-- ----------------------------
DROP TABLE IF EXISTS `files`;
CREATE TABLE `files`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NULL DEFAULT NULL,
  `filename` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `filepath` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_size` bigint NOT NULL,
  `file_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `module` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp,
  `expires_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  CONSTRAINT `files_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of files
-- ----------------------------

-- ----------------------------
-- Table structure for login_history
-- ----------------------------
DROP TABLE IF EXISTS `login_history`;
CREATE TABLE `login_history`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NULL DEFAULT NULL,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `user_agent` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `login_method` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'email',
  `status` enum('success','failed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'success',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user`(`user_id` ASC) USING BTREE,
  INDEX `idx_ip`(`ip_address` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 55 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of login_history
-- ----------------------------
INSERT INTO `login_history` VALUES (1, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 21:54:15');
INSERT INTO `login_history` VALUES (2, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 23:32:40');
INSERT INTO `login_history` VALUES (3, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 23:48:28');
INSERT INTO `login_history` VALUES (4, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 23:53:40');
INSERT INTO `login_history` VALUES (5, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 17:59:27');
INSERT INTO `login_history` VALUES (6, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 18:38:28');
INSERT INTO `login_history` VALUES (7, 2, 'erkawit.2099@gmail.com', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 19:48:27');
INSERT INTO `login_history` VALUES (8, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 19:50:13');
INSERT INTO `login_history` VALUES (9, 2, 'erkawit', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 20:05:47');
INSERT INTO `login_history` VALUES (25, 2, 'erkawit', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 00:29:50');
INSERT INTO `login_history` VALUES (26, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 00:36:51');
INSERT INTO `login_history` VALUES (27, 2, 'erkawit', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 00:37:12');
INSERT INTO `login_history` VALUES (28, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 00:37:37');
INSERT INTO `login_history` VALUES (29, 1, 'admin', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 06:59:09');
INSERT INTO `login_history` VALUES (30, 1, 'admin', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 08:14:09');
INSERT INTO `login_history` VALUES (31, 1, 'admin', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 08:14:22');
INSERT INTO `login_history` VALUES (32, 1, 'admin', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 08:15:12');
INSERT INTO `login_history` VALUES (33, NULL, 'Takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 08:48:54');
INSERT INTO `login_history` VALUES (34, NULL, 'Takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 08:48:59');
INSERT INTO `login_history` VALUES (35, 6, 'takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 08:49:36');
INSERT INTO `login_history` VALUES (36, NULL, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 08:53:30');
INSERT INTO `login_history` VALUES (37, NULL, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 08:53:46');
INSERT INTO `login_history` VALUES (38, NULL, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 08:55:04');
INSERT INTO `login_history` VALUES (39, 6, 'Takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 08:55:09');
INSERT INTO `login_history` VALUES (40, NULL, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 08:57:09');
INSERT INTO `login_history` VALUES (41, NULL, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 08:59:01');
INSERT INTO `login_history` VALUES (42, 6, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 09:04:34');
INSERT INTO `login_history` VALUES (43, 6, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 09:05:33');
INSERT INTO `login_history` VALUES (44, 6, 'Takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 09:05:46');
INSERT INTO `login_history` VALUES (45, 1, 'admin', '49.237.35.102', 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Mobile Safari/537.36', 'email', 'success', '2026-02-19 09:40:39');
INSERT INTO `login_history` VALUES (46, 7, 'nothing_508@live.com', '49.0.68.9', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 10:43:19');
INSERT INTO `login_history` VALUES (47, 7, 'sklb2012', '49.0.68.9', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 10:43:35');
INSERT INTO `login_history` VALUES (48, NULL, 'Boyb54914@gmail.com', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36 Edg/145.0.0.0', 'email', 'failed', '2026-02-19 11:17:23');
INSERT INTO `login_history` VALUES (49, NULL, 'night', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36 Edg/145.0.0.0', 'email', 'failed', '2026-02-19 11:17:32');
INSERT INTO `login_history` VALUES (50, NULL, '0841261969', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36 Edg/145.0.0.0', 'email', 'failed', '2026-02-19 11:17:50');
INSERT INTO `login_history` VALUES (51, 6, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 11:24:10');
INSERT INTO `login_history` VALUES (52, 1, 'admin', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-26 11:46:21');
INSERT INTO `login_history` VALUES (53, 1, 'admin', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-26 11:47:00');
INSERT INTO `login_history` VALUES (54, 1, 'admin', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-26 11:47:15');

-- ----------------------------
-- Table structure for pdf_documents
-- ----------------------------
DROP TABLE IF EXISTS `pdf_documents`;
CREATE TABLE `pdf_documents`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `doc_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `original_file_path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pdf_documents
-- ----------------------------
INSERT INTO `pdf_documents` VALUES (1, '_ขอซื้อ(เครดิต).pdf', 'uploads/pdf_originals/doc_6995ef46ac2948.67819637.pdf', '2026-02-19 07:56:38');

-- ----------------------------
-- Table structure for pdf_revisions
-- ----------------------------
DROP TABLE IF EXISTS `pdf_revisions`;
CREATE TABLE `pdf_revisions`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `doc_id` int NOT NULL,
  `revision_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `editor_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `doc_id`(`doc_id` ASC) USING BTREE,
  CONSTRAINT `pdf_revisions_ibfk_1` FOREIGN KEY (`doc_id`) REFERENCES `pdf_documents` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of pdf_revisions
-- ----------------------------
INSERT INTO `pdf_revisions` VALUES (1, 1, 'Rev 18/2/2569 23:56:51', '{\"1\":[{\"id\":\"1771433805911\",\"text\":\"\\u0e2b\\u0e01\\u0e14\\u0e1f\\u0e2b\\u0e01\\u0e14\\u0e1f\\u0e2b\\u0e01\\u0e14}\",\"x\":162.57,\"y\":222.50999999999982,\"size\":24,\"color\":\"#000000\",\"font\":\"NotoSansThai\",\"bold\":false,\"italic\":false,\"isReplacement\":true,\"originalRect\":{\"x\":108.38,\"y\":677.5,\"w\":62.914320000000004,\"h\":15.96}}]}', '2026-02-19 07:56:53');

-- ----------------------------
-- Table structure for short_urls
-- ----------------------------
DROP TABLE IF EXISTS `short_urls`;
CREATE TABLE `short_urls`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NULL DEFAULT NULL,
  `original_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `short_code` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `clicks` int NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `short_code`(`short_code` ASC) USING BTREE,
  INDEX `user_id`(`user_id` ASC) USING BTREE,
  CONSTRAINT `short_urls_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of short_urls
-- ----------------------------
INSERT INTO `short_urls` VALUES (1, NULL, 'https://1drv.ms/u/c/df795e721d8d1e15/ESWAMdbJEvZEpIoOglrpuFUBsvdrY6JcHXQttt3pwgI1Ag', '35f0c7', 0, '2026-02-17 18:56:34');

-- ----------------------------
-- Table structure for temp_files
-- ----------------------------
DROP TABLE IF EXISTS `temp_files`;
CREATE TABLE `temp_files`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NULL DEFAULT NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tool_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `original_filename` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `stored_filename` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `file_size` bigint NULL DEFAULT 0,
  `file_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `output_filename` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `output_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `output_size` bigint NULL DEFAULT 0,
  `status` enum('uploaded','processing','downloaded','expired','deleted') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'uploaded',
  `uploaded_at` timestamp NOT NULL DEFAULT current_timestamp,
  `downloaded_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_expires`(`expires_at` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_tool`(`tool_name` ASC) USING BTREE,
  INDEX `idx_ip`(`ip_address` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of temp_files
-- ----------------------------
INSERT INTO `temp_files` VALUES (1, NULL, '::1', 'pdf2img', 'test.pdf', NULL, 1024, NULL, NULL, NULL, 0, 'deleted', '2026-02-17 21:58:09', '2026-02-17 21:58:26', '2026-02-18 21:58:26', '2026-02-18 22:05:21');
INSERT INTO `temp_files` VALUES (2, NULL, '::1', 'qrcode', 'QR: Hello World', NULL, 11, NULL, 'qrcode.png', NULL, 3923, 'deleted', '2026-02-17 22:13:54', '2026-02-17 22:13:54', '2026-02-18 22:13:54', '2026-02-19 11:37:07');
INSERT INTO `temp_files` VALUES (3, 1, '::1', 'video2audio', '[NIGHT CROWS] New Class Cannon  Class Preview - WEMADE Global (1080p, h264).mp4', NULL, 29546344, NULL, '[NIGHT CROWS] New Class Cannon  Class Preview - WEMADE Global (1080p, h264).mp3', NULL, 1235699, 'expired', '2026-02-18 17:59:37', NULL, NULL, '2026-02-26 12:01:11');
INSERT INTO `temp_files` VALUES (4, 1, '::1', 'pdfwatermark', 'ทะเบียนบ้านอิงดาว.pdf', NULL, 502279, NULL, 'ทะเบียนบ้านอิงดาว_watermarked.pdf', NULL, 505199, 'expired', '2026-02-18 18:20:56', NULL, NULL, '2026-02-26 12:01:11');
INSERT INTO `temp_files` VALUES (5, 1, '::1', 'pdfwatermark', 'ทะเบียนบ้านอิงดาว.pdf', NULL, 502279, NULL, 'ทะเบียนบ้านอิงดาว_watermarked.pdf', NULL, 505185, 'expired', '2026-02-18 18:26:49', NULL, NULL, '2026-02-26 12:01:11');
INSERT INTO `temp_files` VALUES (6, 1, '::1', 'jpg2pdf', '2.png', NULL, 11880078, NULL, 'images_2026-02-18.pdf', NULL, 6987594, 'expired', '2026-02-18 18:29:48', NULL, NULL, '2026-02-26 12:01:11');
INSERT INTO `temp_files` VALUES (7, 1, '::1', 'qrcode', 'QR: https://sarapadtool....', NULL, 26, NULL, 'qrcode.png', NULL, 4733, 'deleted', '2026-02-18 20:10:55', '2026-02-18 20:10:58', '2026-02-19 20:10:58', '2026-02-26 12:01:11');
INSERT INTO `temp_files` VALUES (8, 6, '183.88.215.154', 'qrcode', 'QR: https://drive.google...', NULL, 82, NULL, 'qrcode.png', NULL, 7280, 'deleted', '2026-02-19 11:37:07', '2026-02-19 11:37:08', '2026-02-20 11:37:08', '2026-02-26 12:01:11');
INSERT INTO `temp_files` VALUES (9, 1, '::1', 'pdfdpi', 'ผบE21-69_300dpi.pdf', 'hist_699fd9ad8d4551.76632204.pdf', 131590, NULL, 'ผบE21-69_300dpi.pdf', 'uploads/hist_699fd9ad8d4551.76632204.pdf', 131590, 'deleted', '2026-02-26 12:27:09', '2026-02-26 12:27:09', '2026-02-27 12:27:09', '2026-03-04 15:37:47');
INSERT INTO `temp_files` VALUES (10, 1, '::1', 'pdfmergesplit', 'ผบE2579.68_edited.pdf', 'hist_69a7ef69693a21.00692048.pdf', 401926, NULL, 'ผบE2579.68_edited.pdf', 'uploads/hist_69a7ef69693a21.00692048.pdf', 401926, 'deleted', '2026-03-04 15:38:01', '2026-03-04 15:38:01', '2026-03-05 15:38:01', '2026-03-19 11:17:13');
INSERT INTO `temp_files` VALUES (11, 1, '::1', 'pdf_upgrade', 'ผบE2579.68_edited_v2.0.pdf', 'hist_69a7ef89dd6fc2.41932582.pdf', 401978, NULL, 'ผบE2579.68_edited_v2.0.pdf', 'uploads/hist_69a7ef89dd6fc2.41932582.pdf', 401978, 'deleted', '2026-03-04 15:38:33', '2026-03-04 15:38:33', '2026-03-05 15:38:33', '2026-03-19 11:17:13');
INSERT INTO `temp_files` VALUES (12, 1, '::1', 'video2audio', 'เพลงเต้น.mp4', NULL, 3750994, NULL, 'เพลงเต้น.mp3', 'uploads/69bb78db7f83f_1773893851_เพลงเต้น.mp3', 5551299, 'uploaded', '2026-03-19 11:17:34', NULL, NULL, NULL);
INSERT INTO `temp_files` VALUES (13, 1, '::1', 'video2audio', 'เพลงเต้น.mp4', NULL, 3750994, NULL, 'เพลงเต้น.mp3', 'uploads/69bb796a95e7d_1773893994_เพลงเต้น.mp3', 5551299, 'uploaded', '2026-03-19 11:19:57', NULL, NULL, NULL);
INSERT INTO `temp_files` VALUES (14, 1, '::1', 'video2audio', 'เพลงเต้น 3 เพลง.mp4', NULL, 4387765, NULL, 'เพลงเต้น 3 เพลง.mp3', 'uploads/69bba9d17e68f_1773906385_เพลงเต้น 3 เพลง.mp3', 6489123, 'uploaded', '2026-03-19 14:46:29', NULL, NULL, NULL);
INSERT INTO `temp_files` VALUES (15, 1, '::1', 'video2audio', 'เพลงเต้น 3 เพลง.mp4', NULL, 4501232, NULL, 'เพลงเต้น 3 เพลง.mp3', 'uploads/69bcc15f50040_1773977951_เพลงเต้น 3 เพลง.mp3', 6660963, 'uploaded', '2026-03-20 10:39:15', NULL, NULL, NULL);

-- ----------------------------
-- Table structure for tool_stats
-- ----------------------------
DROP TABLE IF EXISTS `tool_stats`;
CREATE TABLE `tool_stats`  (
  `tool_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `view_count` bigint NULL DEFAULT 0,
  `usage_count` bigint NULL DEFAULT 0,
  `last_updated` timestamp NOT NULL DEFAULT current_timestamp ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`tool_name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of tool_stats
-- ----------------------------
INSERT INTO `tool_stats` VALUES ('barcode', 2, 0, '2026-02-18 19:57:33');
INSERT INTO `tool_stats` VALUES ('pdf2img', 1, 0, '2026-02-18 18:24:59');
INSERT INTO `tool_stats` VALUES ('qrcode', 538, 0, '2026-02-19 11:54:08');
INSERT INTO `tool_stats` VALUES ('resize', 1, 0, '2026-02-17 23:32:29');
INSERT INTO `tool_stats` VALUES ('shorten', 0, 0, '2026-02-17 22:15:21');
INSERT INTO `tool_stats` VALUES ('zip', 1, 0, '2026-02-17 22:23:46');

-- ----------------------------
-- Table structure for usage_tracking
-- ----------------------------
DROP TABLE IF EXISTS `usage_tracking`;
CREATE TABLE `usage_tracking`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int NULL DEFAULT NULL,
  `tool_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_ip_tool`(`ip_address` ASC, `tool_name` ASC) USING BTREE,
  INDEX `idx_user_tool`(`user_id` ASC, `tool_name` ASC) USING BTREE,
  INDEX `idx_tool_name`(`tool_name` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 45 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of usage_tracking
-- ----------------------------
INSERT INTO `usage_tracking` VALUES (1, '::1', NULL, 'zip', '2026-02-17 21:35:54');
INSERT INTO `usage_tracking` VALUES (2, '::1', NULL, 'qrcode', '2026-02-17 22:03:38');
INSERT INTO `usage_tracking` VALUES (3, '::1', NULL, 'qrcode', '2026-02-17 22:13:50');
INSERT INTO `usage_tracking` VALUES (4, '::1', NULL, 'qrcode', '2026-02-17 22:19:54');
INSERT INTO `usage_tracking` VALUES (5, '::1', 1, 'qrscan', '2026-02-18 00:03:56');
INSERT INTO `usage_tracking` VALUES (6, '::1', 1, 'video2audio', '2026-02-18 17:16:40');
INSERT INTO `usage_tracking` VALUES (7, '::1', 1, 'video2audio', '2026-02-18 17:26:40');
INSERT INTO `usage_tracking` VALUES (8, '::1', 1, 'video2audio', '2026-02-18 17:59:36');
INSERT INTO `usage_tracking` VALUES (9, '::1', 1, 'pdfwatermark', '2026-02-18 18:14:00');
INSERT INTO `usage_tracking` VALUES (10, '::1', 1, 'pdfmerge', '2026-02-18 18:17:50');
INSERT INTO `usage_tracking` VALUES (11, '::1', 1, 'pdfwatermark', '2026-02-18 18:20:56');
INSERT INTO `usage_tracking` VALUES (12, '::1', 1, 'pdfwatermark', '2026-02-18 18:26:49');
INSERT INTO `usage_tracking` VALUES (13, '::1', 1, 'jpg2pdf', '2026-02-18 18:29:41');
INSERT INTO `usage_tracking` VALUES (14, '::1', 1, 'qrcode', '2026-02-18 20:10:52');
INSERT INTO `usage_tracking` VALUES (15, '::1', 1, 'qrscan', '2026-02-18 20:11:37');
INSERT INTO `usage_tracking` VALUES (16, '::1', 1, 'qrscan', '2026-02-18 20:22:29');
INSERT INTO `usage_tracking` VALUES (32, '183.88.215.154', 6, 'qrcode', '2026-02-19 11:32:55');
INSERT INTO `usage_tracking` VALUES (33, '183.88.215.154', 6, 'qrcode', '2026-02-19 11:34:39');
INSERT INTO `usage_tracking` VALUES (34, '183.88.215.139', 1, 'qrscan', '2026-02-19 13:35:34');
INSERT INTO `usage_tracking` VALUES (35, '183.88.215.139', 1, 'qrscan', '2026-02-19 13:36:14');
INSERT INTO `usage_tracking` VALUES (36, '183.88.215.139', 1, 'qrscan', '2026-02-19 13:36:23');
INSERT INTO `usage_tracking` VALUES (37, '183.88.215.139', 1, 'barcodescan', '2026-02-19 13:37:07');
INSERT INTO `usage_tracking` VALUES (38, '::1', 1, 'pdfdpi', '2026-02-26 12:27:09');
INSERT INTO `usage_tracking` VALUES (39, '::1', 1, 'pdfsplit', '2026-03-04 15:38:01');
INSERT INTO `usage_tracking` VALUES (40, '::1', 1, 'pdf_upgrade', '2026-03-04 15:38:33');
INSERT INTO `usage_tracking` VALUES (41, '::1', 1, 'video2audio', '2026-03-19 11:17:29');
INSERT INTO `usage_tracking` VALUES (42, '::1', 1, 'video2audio', '2026-03-19 11:19:54');
INSERT INTO `usage_tracking` VALUES (43, '::1', 1, 'video2audio', '2026-03-19 14:46:25');
INSERT INTO `usage_tracking` VALUES (44, '::1', 1, 'video2audio', '2026-03-20 10:39:10');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` int NOT NULL AUTO_INCREMENT,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `password_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `full_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `avatar` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `role` enum('guest','user','admin') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'user',
  `storage_used` bigint NULL DEFAULT 0,
  `max_storage` bigint NULL DEFAULT 31457280,
  `provider` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'email',
  `social_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp ON UPDATE CURRENT_TIMESTAMP,
  `can_use_ytdl` tinyint(1) NULL DEFAULT 0,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `email`(`email` ASC) USING BTREE,
  UNIQUE INDEX `username`(`username` ASC) USING BTREE,
  INDEX `idx_username`(`username` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, 'admin', 'admin', '$2y$12$6Y82JUKQtlTczyhw9tfA.uA7AIVWI8HEG4AxIJTlPFJ3Rjkfg8xmi', 'Administrator', NULL, 'admin', 0, 0, 'email', NULL, '2026-02-17 20:15:10', '2026-02-26 11:47:15', 1);
INSERT INTO `users` VALUES (2, 'erkawit.2099@gmail.com', 'erkawit', '$2y$12$8PC9NQGYh2K9eHEIC3dfYuTWEs3s6PvOjTd4cmmdvVLnU7UpCsof6', 'นายเอกวิทย์ ลาดล้าย', NULL, 'user', 0, 0, 'email', NULL, '2026-02-18 19:48:27', '2026-02-19 08:16:28', 1);
INSERT INTO `users` VALUES (6, 'takachida9@gmail.com', 'kob007', '$2y$12$R0qtpo.2f4Rjsf29OfYvwuw8XMEW45QwWT5XYUV9BIbjr0Day0HJK', 'นายปรเมศวร์ ศรีอ้วน', NULL, 'user', 0, 0, 'email', NULL, '2026-02-19 08:49:36', '2026-02-19 11:24:10', 0);
INSERT INTO `users` VALUES (7, 'nothing_508@live.com', 'sklb2012', '$2y$12$SCLhgmJUFgNYzGGi2vjv2ubXB5kvkUN3OZO.3eQur4rjVN4C8/uUS', 'Nattawut Cheemun', NULL, 'user', 0, 0, 'email', NULL, '2026-02-19 10:43:19', '2026-02-19 13:21:38', 0);

SET FOREIGN_KEY_CHECKS = 1;
