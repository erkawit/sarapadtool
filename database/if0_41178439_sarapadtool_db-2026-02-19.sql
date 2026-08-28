-- phpMyAdmin SQL Dump
-- version 4.9.0.1
-- https://www.phpmyadmin.net/
--
-- Host: sql201.infinityfree.com
-- Generation Time: Feb 19, 2026 at 04:18 AM
-- Server version: 11.4.10-MariaDB
-- PHP Version: 7.2.22

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `if0_41178439_sarapadtool_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `activity_logs`
--

CREATE TABLE `activity_logs` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `input_size` bigint(20) DEFAULT 0,
  `output_size` bigint(20) DEFAULT 0,
  `status` enum('success','failed') DEFAULT 'success',
  `details` text DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

-- --------------------------------------------------------

--
-- Table structure for table `download_history`
--

CREATE TABLE `download_history` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `video_title` varchar(255) NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `youtube_url` text NOT NULL,
  `resolution` varchar(50) DEFAULT NULL,
  `file_type` enum('Video','Audio') NOT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

-- --------------------------------------------------------

--
-- Table structure for table `files`
--

CREATE TABLE `files` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `filename` varchar(255) NOT NULL,
  `filepath` varchar(255) NOT NULL,
  `file_size` bigint(20) NOT NULL,
  `file_type` varchar(50) DEFAULT NULL,
  `module` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `expires_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

-- --------------------------------------------------------

--
-- Table structure for table `login_history`
--

CREATE TABLE `login_history` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(500) DEFAULT NULL,
  `login_method` varchar(20) DEFAULT 'email',
  `status` enum('success','failed') DEFAULT 'success',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

--
-- Dumping data for table `login_history`
--

INSERT INTO `login_history` (`id`, `user_id`, `email`, `ip_address`, `user_agent`, `login_method`, `status`, `created_at`) VALUES
(1, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 14:54:15'),
(2, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 16:32:40'),
(3, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 16:48:28'),
(4, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 16:53:40'),
(5, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 10:59:27'),
(6, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 11:38:28'),
(7, 2, 'erkawit.2099@gmail.com', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 12:48:27'),
(8, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 12:50:13'),
(9, 2, 'erkawit', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 13:05:47'),
(25, 2, 'erkawit', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 17:29:50'),
(26, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 17:36:51'),
(27, 2, 'erkawit', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 17:37:12'),
(28, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 17:37:37'),
(29, 1, 'admin', '::1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 23:59:09'),
(30, 1, 'admin', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 01:14:09'),
(31, 1, 'admin', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 01:14:22'),
(32, 1, 'admin', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 01:15:12'),
(33, NULL, 'Takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 01:48:54'),
(34, NULL, 'Takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 01:48:59'),
(35, 6, 'takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 01:49:36'),
(36, NULL, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 01:53:30'),
(37, NULL, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 01:53:46'),
(38, NULL, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 01:55:04'),
(39, 6, 'Takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 01:55:09'),
(40, NULL, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 01:57:09'),
(41, NULL, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-19 01:59:01'),
(42, 6, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 02:04:34'),
(43, 6, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 02:05:33'),
(44, 6, 'Takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 02:05:46'),
(45, 1, 'admin', '49.237.35.102', 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Mobile Safari/537.36', 'email', 'success', '2026-02-19 02:40:39'),
(46, 7, 'nothing_508@live.com', '49.0.68.9', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 03:43:19'),
(47, 7, 'sklb2012', '49.0.68.9', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 03:43:35'),
(48, NULL, 'Boyb54914@gmail.com', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36 Edg/145.0.0.0', 'email', 'failed', '2026-02-19 04:17:23'),
(49, NULL, 'night', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36 Edg/145.0.0.0', 'email', 'failed', '2026-02-19 04:17:32'),
(50, NULL, '0841261969', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36 Edg/145.0.0.0', 'email', 'failed', '2026-02-19 04:17:50'),
(51, 6, 'kob007', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-19 04:24:10');

-- --------------------------------------------------------

--
-- Table structure for table `pdf_documents`
--

CREATE TABLE `pdf_documents` (
  `id` int(11) NOT NULL,
  `doc_name` varchar(255) NOT NULL,
  `original_file_path` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

--
-- Dumping data for table `pdf_documents`
--

INSERT INTO `pdf_documents` (`id`, `doc_name`, `original_file_path`, `created_at`) VALUES
(1, '_ขอซื้อ(เครดิต).pdf', 'uploads/pdf_originals/doc_6995ef46ac2948.67819637.pdf', '2026-02-19 00:56:38');

-- --------------------------------------------------------

--
-- Table structure for table `pdf_revisions`
--

CREATE TABLE `pdf_revisions` (
  `id` int(11) NOT NULL,
  `doc_id` int(11) NOT NULL,
  `revision_name` varchar(255) NOT NULL,
  `editor_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

--
-- Dumping data for table `pdf_revisions`
--

INSERT INTO `pdf_revisions` (`id`, `doc_id`, `revision_name`, `editor_data`, `updated_at`) VALUES
(1, 1, 'Rev 18/2/2569 23:56:51', '{\"1\":[{\"id\":\"1771433805911\",\"text\":\"\\u0e2b\\u0e01\\u0e14\\u0e1f\\u0e2b\\u0e01\\u0e14\\u0e1f\\u0e2b\\u0e01\\u0e14}\",\"x\":162.57,\"y\":222.50999999999982,\"size\":24,\"color\":\"#000000\",\"font\":\"NotoSansThai\",\"bold\":false,\"italic\":false,\"isReplacement\":true,\"originalRect\":{\"x\":108.38,\"y\":677.5,\"w\":62.914320000000004,\"h\":15.96}}]}', '2026-02-19 00:56:53');

-- --------------------------------------------------------

--
-- Table structure for table `short_urls`
--

CREATE TABLE `short_urls` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `original_url` text NOT NULL,
  `short_code` varchar(10) NOT NULL,
  `clicks` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

--
-- Dumping data for table `short_urls`
--

INSERT INTO `short_urls` (`id`, `user_id`, `original_url`, `short_code`, `clicks`, `created_at`) VALUES
(1, NULL, 'https://1drv.ms/u/c/df795e721d8d1e15/ESWAMdbJEvZEpIoOglrpuFUBsvdrY6JcHXQttt3pwgI1Ag', '35f0c7', 0, '2026-02-17 11:56:34');

-- --------------------------------------------------------

--
-- Table structure for table `temp_files`
--

CREATE TABLE `temp_files` (
  `id` int(11) NOT NULL,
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
  `deleted_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

--
-- Dumping data for table `temp_files`
--

INSERT INTO `temp_files` (`id`, `user_id`, `ip_address`, `tool_name`, `original_filename`, `stored_filename`, `file_size`, `file_path`, `output_filename`, `output_path`, `output_size`, `status`, `uploaded_at`, `downloaded_at`, `expires_at`, `deleted_at`) VALUES
(1, NULL, '::1', 'pdf2img', 'test.pdf', NULL, 1024, NULL, NULL, NULL, 0, 'deleted', '2026-02-17 14:58:09', '2026-02-17 14:58:26', '2026-02-18 14:58:26', '2026-02-18 15:05:21'),
(2, NULL, '::1', 'qrcode', 'QR: Hello World', NULL, 11, NULL, 'qrcode.png', NULL, 3923, 'deleted', '2026-02-17 15:13:54', '2026-02-17 15:13:54', '2026-02-18 15:13:54', '2026-02-19 04:37:07'),
(3, 1, '::1', 'video2audio', '[NIGHT CROWS] New Class Cannon  Class Preview - WEMADE Global (1080p, h264).mp4', NULL, 29546344, NULL, '[NIGHT CROWS] New Class Cannon  Class Preview - WEMADE Global (1080p, h264).mp3', NULL, 1235699, 'uploaded', '2026-02-18 10:59:37', NULL, NULL, NULL),
(4, 1, '::1', 'pdfwatermark', 'ทะเบียนบ้านอิงดาว.pdf', NULL, 502279, NULL, 'ทะเบียนบ้านอิงดาว_watermarked.pdf', NULL, 505199, 'uploaded', '2026-02-18 11:20:56', NULL, NULL, NULL),
(5, 1, '::1', 'pdfwatermark', 'ทะเบียนบ้านอิงดาว.pdf', NULL, 502279, NULL, 'ทะเบียนบ้านอิงดาว_watermarked.pdf', NULL, 505185, 'uploaded', '2026-02-18 11:26:49', NULL, NULL, NULL),
(6, 1, '::1', 'jpg2pdf', '2.png', NULL, 11880078, NULL, 'images_2026-02-18.pdf', NULL, 6987594, 'uploaded', '2026-02-18 11:29:48', NULL, NULL, NULL),
(7, 1, '::1', 'qrcode', 'QR: https://sarapadtool....', NULL, 26, NULL, 'qrcode.png', NULL, 4733, 'downloaded', '2026-02-18 13:10:55', '2026-02-18 13:10:58', '2026-02-19 13:10:58', NULL),
(8, 6, '183.88.215.154', 'qrcode', 'QR: https://drive.google...', NULL, 82, NULL, 'qrcode.png', NULL, 7280, 'downloaded', '2026-02-19 04:37:07', '2026-02-19 04:37:08', '2026-02-20 04:37:08', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `tool_stats`
--

CREATE TABLE `tool_stats` (
  `tool_name` varchar(50) NOT NULL,
  `view_count` bigint(20) DEFAULT 0,
  `usage_count` bigint(20) DEFAULT 0,
  `last_updated` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

--
-- Dumping data for table `tool_stats`
--

INSERT INTO `tool_stats` (`tool_name`, `view_count`, `usage_count`, `last_updated`) VALUES
('barcode', 2, 0, '2026-02-18 12:57:33'),
('pdf2img', 1, 0, '2026-02-18 11:24:59'),
('qrcode', 538, 0, '2026-02-19 04:54:08'),
('resize', 1, 0, '2026-02-17 16:32:29'),
('shorten', 0, 0, '2026-02-17 15:15:21'),
('zip', 1, 0, '2026-02-17 15:23:46');

-- --------------------------------------------------------

--
-- Table structure for table `usage_tracking`
--

CREATE TABLE `usage_tracking` (
  `id` int(11) NOT NULL,
  `ip_address` varchar(45) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `tool_name` varchar(50) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

--
-- Dumping data for table `usage_tracking`
--

INSERT INTO `usage_tracking` (`id`, `ip_address`, `user_id`, `tool_name`, `created_at`) VALUES
(1, '::1', NULL, 'zip', '2026-02-17 14:35:54'),
(2, '::1', NULL, 'qrcode', '2026-02-17 15:03:38'),
(3, '::1', NULL, 'qrcode', '2026-02-17 15:13:50'),
(4, '::1', NULL, 'qrcode', '2026-02-17 15:19:54'),
(5, '::1', 1, 'qrscan', '2026-02-17 17:03:56'),
(6, '::1', 1, 'video2audio', '2026-02-18 10:16:40'),
(7, '::1', 1, 'video2audio', '2026-02-18 10:26:40'),
(8, '::1', 1, 'video2audio', '2026-02-18 10:59:36'),
(9, '::1', 1, 'pdfwatermark', '2026-02-18 11:14:00'),
(10, '::1', 1, 'pdfmerge', '2026-02-18 11:17:50'),
(11, '::1', 1, 'pdfwatermark', '2026-02-18 11:20:56'),
(12, '::1', 1, 'pdfwatermark', '2026-02-18 11:26:49'),
(13, '::1', 1, 'jpg2pdf', '2026-02-18 11:29:41'),
(14, '::1', 1, 'qrcode', '2026-02-18 13:10:52'),
(15, '::1', 1, 'qrscan', '2026-02-18 13:11:37'),
(16, '::1', 1, 'qrscan', '2026-02-18 13:22:29'),
(32, '183.88.215.154', 6, 'qrcode', '2026-02-19 04:32:55'),
(33, '183.88.215.154', 6, 'qrcode', '2026-02-19 04:34:39'),
(34, '183.88.215.139', 1, 'qrscan', '2026-02-19 06:35:34'),
(35, '183.88.215.139', 1, 'qrscan', '2026-02-19 06:36:14'),
(36, '183.88.215.139', 1, 'qrscan', '2026-02-19 06:36:23'),
(37, '183.88.215.139', 1, 'barcodescan', '2026-02-19 06:37:07');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `email` varchar(255) NOT NULL,
  `username` varchar(50) DEFAULT NULL,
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
  `can_use_ytdl` tinyint(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=DYNAMIC;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `email`, `username`, `password_hash`, `full_name`, `avatar`, `role`, `storage_used`, `max_storage`, `provider`, `social_id`, `created_at`, `updated_at`, `can_use_ytdl`) VALUES
(1, 'admin', 'admin', '$2y$12$6Y82JUKQtlTczyhw9tfA.uA7AIVWI8HEG4AxIJTlPFJ3Rjkfg8xmi', 'Administrator', NULL, 'admin', 0, 0, 'email', NULL, '2026-02-17 13:15:10', '2026-02-19 02:40:39', 1),
(2, 'erkawit.2099@gmail.com', 'erkawit', '$2y$12$8PC9NQGYh2K9eHEIC3dfYuTWEs3s6PvOjTd4cmmdvVLnU7UpCsof6', 'นายเอกวิทย์ ลาดล้าย', NULL, 'user', 0, 0, 'email', NULL, '2026-02-18 12:48:27', '2026-02-19 01:16:28', 1),
(6, 'takachida9@gmail.com', 'kob007', '$2y$12$R0qtpo.2f4Rjsf29OfYvwuw8XMEW45QwWT5XYUV9BIbjr0Day0HJK', 'นายปรเมศวร์ ศรีอ้วน', NULL, 'user', 0, 0, 'email', NULL, '2026-02-19 01:49:36', '2026-02-19 04:24:10', 0),
(7, 'nothing_508@live.com', 'sklb2012', '$2y$12$SCLhgmJUFgNYzGGi2vjv2ubXB5kvkUN3OZO.3eQur4rjVN4C8/uUS', 'Nattawut Cheemun', NULL, 'user', 0, 0, 'email', NULL, '2026-02-19 03:43:19', '2026-02-19 06:21:38', 0);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `activity_logs`
--
ALTER TABLE `activity_logs`
  ADD PRIMARY KEY (`id`) USING BTREE;

--
-- Indexes for table `download_history`
--
ALTER TABLE `download_history`
  ADD PRIMARY KEY (`id`) USING BTREE,
  ADD KEY `user_id` (`user_id`) USING BTREE;

--
-- Indexes for table `files`
--
ALTER TABLE `files`
  ADD PRIMARY KEY (`id`) USING BTREE,
  ADD KEY `user_id` (`user_id`) USING BTREE;

--
-- Indexes for table `login_history`
--
ALTER TABLE `login_history`
  ADD PRIMARY KEY (`id`) USING BTREE,
  ADD KEY `idx_user` (`user_id`) USING BTREE,
  ADD KEY `idx_ip` (`ip_address`) USING BTREE;

--
-- Indexes for table `pdf_documents`
--
ALTER TABLE `pdf_documents`
  ADD PRIMARY KEY (`id`) USING BTREE;

--
-- Indexes for table `pdf_revisions`
--
ALTER TABLE `pdf_revisions`
  ADD PRIMARY KEY (`id`) USING BTREE,
  ADD KEY `doc_id` (`doc_id`) USING BTREE;

--
-- Indexes for table `short_urls`
--
ALTER TABLE `short_urls`
  ADD PRIMARY KEY (`id`) USING BTREE,
  ADD UNIQUE KEY `short_code` (`short_code`) USING BTREE,
  ADD KEY `user_id` (`user_id`) USING BTREE;

--
-- Indexes for table `temp_files`
--
ALTER TABLE `temp_files`
  ADD PRIMARY KEY (`id`) USING BTREE,
  ADD KEY `idx_expires` (`expires_at`) USING BTREE,
  ADD KEY `idx_status` (`status`) USING BTREE,
  ADD KEY `idx_tool` (`tool_name`) USING BTREE,
  ADD KEY `idx_ip` (`ip_address`) USING BTREE;

--
-- Indexes for table `tool_stats`
--
ALTER TABLE `tool_stats`
  ADD PRIMARY KEY (`tool_name`) USING BTREE;

--
-- Indexes for table `usage_tracking`
--
ALTER TABLE `usage_tracking`
  ADD PRIMARY KEY (`id`) USING BTREE,
  ADD KEY `idx_ip_tool` (`ip_address`,`tool_name`) USING BTREE,
  ADD KEY `idx_user_tool` (`user_id`,`tool_name`) USING BTREE,
  ADD KEY `idx_tool_name` (`tool_name`) USING BTREE;

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`) USING BTREE,
  ADD UNIQUE KEY `email` (`email`) USING BTREE,
  ADD UNIQUE KEY `username` (`username`) USING BTREE,
  ADD KEY `idx_username` (`username`) USING BTREE;

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `activity_logs`
--
ALTER TABLE `activity_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `download_history`
--
ALTER TABLE `download_history`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `files`
--
ALTER TABLE `files`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `login_history`
--
ALTER TABLE `login_history`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=52;

--
-- AUTO_INCREMENT for table `pdf_documents`
--
ALTER TABLE `pdf_documents`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `pdf_revisions`
--
ALTER TABLE `pdf_revisions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `short_urls`
--
ALTER TABLE `short_urls`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `temp_files`
--
ALTER TABLE `temp_files`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `usage_tracking`
--
ALTER TABLE `usage_tracking`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=38;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `files`
--
ALTER TABLE `files`
  ADD CONSTRAINT `files_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `pdf_revisions`
--
ALTER TABLE `pdf_revisions`
  ADD CONSTRAINT `pdf_revisions_ibfk_1` FOREIGN KEY (`doc_id`) REFERENCES `pdf_documents` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `short_urls`
--
ALTER TABLE `short_urls`
  ADD CONSTRAINT `short_urls_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
