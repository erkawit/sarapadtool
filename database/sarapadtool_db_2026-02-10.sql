# ************************************************************
# Sequel Ace SQL dump
# Version 20096
#
# https://sequel-ace.com/
# https://github.com/Sequel-Ace/Sequel-Ace
#
# Host: localhost (MySQL 5.5.5-10.4.28-MariaDB)
# Database: sarapadtool_db
# Generation Time: 2026-02-18 03:45:36 +0000
# ************************************************************


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
SET NAMES utf8mb4;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE='NO_AUTO_VALUE_ON_ZERO', SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


# Dump of table activity_logs
# ------------------------------------------------------------

DROP TABLE IF EXISTS `activity_logs`;

CREATE TABLE `activity_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `input_size` bigint(20) DEFAULT 0,
  `output_size` bigint(20) DEFAULT 0,
  `status` enum('success','failed') DEFAULT 'success',
  `details` text DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;



# Dump of table files
# ------------------------------------------------------------

DROP TABLE IF EXISTS `files`;

CREATE TABLE `files` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `filename` varchar(255) NOT NULL,
  `filepath` varchar(255) NOT NULL,
  `file_size` bigint(20) NOT NULL,
  `file_type` varchar(50) DEFAULT NULL,
  `module` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `expires_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `files_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;



# Dump of table login_history
# ------------------------------------------------------------

DROP TABLE IF EXISTS `login_history`;

CREATE TABLE `login_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(500) DEFAULT NULL,
  `login_method` varchar(20) DEFAULT 'email',
  `status` enum('success','failed') DEFAULT 'success',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_ip` (`ip_address`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

LOCK TABLES `login_history` WRITE;
/*!40000 ALTER TABLE `login_history` DISABLE KEYS */;

INSERT INTO `login_history` (`id`, `user_id`, `email`, `ip_address`, `user_agent`, `login_method`, `status`, `created_at`)
VALUES
	(1,1,'admin','::1','Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36','email','success','2026-02-17 13:54:15'),
	(2,1,'admin','::1','Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36','email','success','2026-02-17 15:32:40'),
	(3,1,'admin','::1','Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36','email','success','2026-02-17 15:48:28'),
	(4,1,'admin','::1','Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36','email','success','2026-02-17 15:53:40'),
	(5,1,'admin','::1','Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36','email','success','2026-02-18 09:59:27'),
	(6,1,'admin','::1','Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36','email','success','2026-02-18 10:38:28');

/*!40000 ALTER TABLE `login_history` ENABLE KEYS */;
UNLOCK TABLES;


# Dump of table short_urls
# ------------------------------------------------------------

DROP TABLE IF EXISTS `short_urls`;

CREATE TABLE `short_urls` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `original_url` text NOT NULL,
  `short_code` varchar(10) NOT NULL,
  `clicks` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `short_code` (`short_code`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `short_urls_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

LOCK TABLES `short_urls` WRITE;
/*!40000 ALTER TABLE `short_urls` DISABLE KEYS */;

INSERT INTO `short_urls` (`id`, `user_id`, `original_url`, `short_code`, `clicks`, `created_at`)
VALUES
	(1,NULL,'https://1drv.ms/u/c/df795e721d8d1e15/ESWAMdbJEvZEpIoOglrpuFUBsvdrY6JcHXQttt3pwgI1Ag','35f0c7',0,'2026-02-17 10:56:34');

/*!40000 ALTER TABLE `short_urls` ENABLE KEYS */;
UNLOCK TABLES;


# Dump of table temp_files
# ------------------------------------------------------------

DROP TABLE IF EXISTS `temp_files`;

CREATE TABLE `temp_files` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `ip_address` varchar(45) NOT NULL,
  `tool_name` varchar(50) NOT NULL,
  `original_filename` varchar(255) NOT NULL,
  `stored_filename` varchar(255) DEFAULT NULL,
  `file_size` bigint(20) DEFAULT 0,
  `file_path` varchar(500) DEFAULT NULL,
  `output_filename` varchar(255) DEFAULT NULL,
  `output_path` varchar(500) DEFAULT NULL,
  `output_size` bigint(20) DEFAULT 0,
  `status` enum('uploaded','processing','downloaded','expired','deleted') DEFAULT 'uploaded',
  `uploaded_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `downloaded_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_expires` (`expires_at`),
  KEY `idx_status` (`status`),
  KEY `idx_tool` (`tool_name`),
  KEY `idx_ip` (`ip_address`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

LOCK TABLES `temp_files` WRITE;
/*!40000 ALTER TABLE `temp_files` DISABLE KEYS */;

INSERT INTO `temp_files` (`id`, `user_id`, `ip_address`, `tool_name`, `original_filename`, `stored_filename`, `file_size`, `file_path`, `output_filename`, `output_path`, `output_size`, `status`, `uploaded_at`, `downloaded_at`, `expires_at`, `deleted_at`)
VALUES
	(1,NULL,'::1','pdf2img','test.pdf',NULL,1024,NULL,NULL,NULL,0,'downloaded','2026-02-17 13:58:09','2026-02-17 13:58:26','2026-02-18 13:58:26',NULL),
	(2,NULL,'::1','qrcode','QR: Hello World',NULL,11,NULL,'qrcode.png',NULL,3923,'downloaded','2026-02-17 14:13:54','2026-02-17 14:13:54','2026-02-18 14:13:54',NULL),
	(3,1,'::1','video2audio','[NIGHT CROWS] New Class Cannon  Class Preview - WEMADE Global (1080p, h264).mp4',NULL,29546344,NULL,'[NIGHT CROWS] New Class Cannon  Class Preview - WEMADE Global (1080p, h264).mp3',NULL,1235699,'uploaded','2026-02-18 09:59:37',NULL,NULL,NULL),
	(4,1,'::1','pdfwatermark','ทะเบียนบ้านอิงดาว.pdf',NULL,502279,NULL,'ทะเบียนบ้านอิงดาว_watermarked.pdf',NULL,505199,'uploaded','2026-02-18 10:20:56',NULL,NULL,NULL),
	(5,1,'::1','pdfwatermark','ทะเบียนบ้านอิงดาว.pdf',NULL,502279,NULL,'ทะเบียนบ้านอิงดาว_watermarked.pdf',NULL,505185,'uploaded','2026-02-18 10:26:49',NULL,NULL,NULL),
	(6,1,'::1','jpg2pdf','2.png',NULL,11880078,NULL,'images_2026-02-18.pdf',NULL,6987594,'uploaded','2026-02-18 10:29:48',NULL,NULL,NULL);

/*!40000 ALTER TABLE `temp_files` ENABLE KEYS */;
UNLOCK TABLES;


# Dump of table tool_stats
# ------------------------------------------------------------

DROP TABLE IF EXISTS `tool_stats`;

CREATE TABLE `tool_stats` (
  `tool_name` varchar(50) NOT NULL,
  `view_count` bigint(20) DEFAULT 0,
  `usage_count` bigint(20) DEFAULT 0,
  `last_updated` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`tool_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

LOCK TABLES `tool_stats` WRITE;
/*!40000 ALTER TABLE `tool_stats` DISABLE KEYS */;

INSERT INTO `tool_stats` (`tool_name`, `view_count`, `usage_count`, `last_updated`)
VALUES
	('barcode',0,0,'2026-02-17 14:15:21'),
	('pdf2img',1,0,'2026-02-18 10:24:59'),
	('qrcode',460,0,'2026-02-18 10:44:07'),
	('resize',1,0,'2026-02-17 15:32:29'),
	('shorten',0,0,'2026-02-17 14:15:21'),
	('zip',1,0,'2026-02-17 14:23:46');

/*!40000 ALTER TABLE `tool_stats` ENABLE KEYS */;
UNLOCK TABLES;


# Dump of table usage_tracking
# ------------------------------------------------------------

DROP TABLE IF EXISTS `usage_tracking`;

CREATE TABLE `usage_tracking` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `ip_address` varchar(45) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `tool_name` varchar(50) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_ip_tool` (`ip_address`,`tool_name`),
  KEY `idx_user_tool` (`user_id`,`tool_name`),
  KEY `idx_tool_name` (`tool_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

LOCK TABLES `usage_tracking` WRITE;
/*!40000 ALTER TABLE `usage_tracking` DISABLE KEYS */;

INSERT INTO `usage_tracking` (`id`, `ip_address`, `user_id`, `tool_name`, `created_at`)
VALUES
	(1,'::1',NULL,'zip','2026-02-17 13:35:54'),
	(2,'::1',NULL,'qrcode','2026-02-17 14:03:38'),
	(3,'::1',NULL,'qrcode','2026-02-17 14:13:50'),
	(4,'::1',NULL,'qrcode','2026-02-17 14:19:54'),
	(5,'::1',1,'qrscan','2026-02-17 16:03:56'),
	(6,'::1',1,'video2audio','2026-02-18 09:16:40'),
	(7,'::1',1,'video2audio','2026-02-18 09:26:40'),
	(8,'::1',1,'video2audio','2026-02-18 09:59:36'),
	(9,'::1',1,'pdfwatermark','2026-02-18 10:14:00'),
	(10,'::1',1,'pdfmerge','2026-02-18 10:17:50'),
	(11,'::1',1,'pdfwatermark','2026-02-18 10:20:56'),
	(12,'::1',1,'pdfwatermark','2026-02-18 10:26:49'),
	(13,'::1',1,'jpg2pdf','2026-02-18 10:29:41');

/*!40000 ALTER TABLE `usage_tracking` ENABLE KEYS */;
UNLOCK TABLES;


# Dump of table users
# ------------------------------------------------------------

DROP TABLE IF EXISTS `users`;

CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) DEFAULT NULL,
  `full_name` varchar(100) DEFAULT NULL,
  `avatar` varchar(500) DEFAULT NULL,
  `role` enum('guest','user','admin') DEFAULT 'user',
  `storage_used` bigint(20) DEFAULT 0,
  `max_storage` bigint(20) DEFAULT 31457280,
  `provider` varchar(50) DEFAULT 'email',
  `social_id` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;

INSERT INTO `users` (`id`, `email`, `password_hash`, `full_name`, `avatar`, `role`, `storage_used`, `max_storage`, `provider`, `social_id`, `created_at`, `updated_at`)
VALUES
	(1,'admin','$2y$12$zoHfXMlAj6YbUpKI9SfpkObdbunv97TFnTjRy1lj0xcK..cM8sjhq','Administrator',NULL,'admin',0,0,'email',NULL,'2026-02-17 12:15:10','2026-02-18 10:38:28');

/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;



/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
