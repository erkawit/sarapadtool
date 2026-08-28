-- phpMyAdmin SQL Dump
-- version 4.9.0.1
-- https://www.phpmyadmin.net/
--
-- Host: sql201.infinityfree.com
-- Generation Time: Feb 18, 2026 at 04:26 AM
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `login_history`
--

INSERT INTO `login_history` (`id`, `user_id`, `email`, `ip_address`, `user_agent`, `login_method`, `status`, `created_at`) VALUES
(1, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 21:54:15'),
(2, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 23:32:40'),
(3, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 23:48:28'),
(4, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 23:53:40'),
(5, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 17:59:27'),
(6, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 18:38:28'),
(7, 1, 'admin', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 03:56:16'),
(8, 2, 'takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Linux; Android 16; SM-A156E Build/BP2A.250605.031.A3; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/144.0.7559.132 Mobile Safari/537.36 Line/26.1.1/IAB', 'email', 'success', '2026-02-18 04:32:58'),
(9, 3, 'montri.coj2568@gmail.com', '183.88.215.155', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 04:35:41'),
(10, NULL, 'นายมนตรี วิเชียรโรจน์กิจ', '183.88.215.155', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-18 04:35:50'),
(11, 3, 'montri.coj2568@gmail.com', '183.88.215.155', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 04:36:31'),
(12, 4, 'soda1099@gmail.com', '49.0.68.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 04:37:11'),
(13, 4, 'soda1099@gmail.com', '49.0.68.11', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 04:37:34'),
(14, 2, 'Takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 04:45:31'),
(15, 2, 'takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 04:47:40'),
(16, 1, 'admin', '183.88.215.139', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 04:56:38'),
(17, 1, 'admin', '183.88.215.139', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 05:25:44'),
(18, 2, 'Takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Linux; Android 16; SM-A156E Build/BP2A.250605.031.A3; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/144.0.7559.132 Mobile Safari/537.36 Line/26.1.1/IAB', 'email', 'success', '2026-02-18 06:04:51'),
(19, 2, 'takachida9@gmail.com', '183.88.215.154', 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Mobile Safari/537.36', 'email', 'success', '2026-02-18 06:09:14'),
(20, 5, 'auttapon.b@coj.go.th', '183.88.211.80', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 06:39:17'),
(21, 5, 'auttapon.b@coj.go.th', '183.88.211.80', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-18 06:40:19'),
(22, NULL, 'misterq', '183.88.211.80', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'failed', '2026-02-18 06:40:30'),
(23, 5, 'auttapon.b@coj.go.th', '183.88.211.80', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 06:40:56'),
(24, 1, 'admin', '183.88.215.139', 'Mozilla/5.0 (iPad; CPU OS 26_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/145.0.7632.55 Mobile/15E148 Safari/604.1', 'email', 'success', '2026-02-18 07:22:31');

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `short_urls`
--

INSERT INTO `short_urls` (`id`, `user_id`, `original_url`, `short_code`, `clicks`, `created_at`) VALUES
(1, NULL, 'https://1drv.ms/u/c/df795e721d8d1e15/ESWAMdbJEvZEpIoOglrpuFUBsvdrY6JcHXQttt3pwgI1Ag', '35f0c7', 0, '2026-02-17 18:56:34');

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `temp_files`
--

INSERT INTO `temp_files` (`id`, `user_id`, `ip_address`, `tool_name`, `original_filename`, `stored_filename`, `file_size`, `file_path`, `output_filename`, `output_path`, `output_size`, `status`, `uploaded_at`, `downloaded_at`, `expires_at`, `deleted_at`) VALUES
(1, NULL, '::1', 'pdf2img', 'test.pdf', NULL, 1024, NULL, NULL, NULL, 0, 'downloaded', '2026-02-17 21:58:09', '2026-02-17 21:58:26', '2026-02-18 21:58:26', NULL),
(2, NULL, '::1', 'qrcode', 'QR: Hello World', NULL, 11, NULL, 'qrcode.png', NULL, 3923, 'downloaded', '2026-02-17 22:13:54', '2026-02-17 22:13:54', '2026-02-18 22:13:54', NULL),
(3, 1, '::1', 'video2audio', '[NIGHT CROWS] New Class Cannon  Class Preview - WEMADE Global (1080p, h264).mp4', NULL, 29546344, NULL, '[NIGHT CROWS] New Class Cannon  Class Preview - WEMADE Global (1080p, h264).mp3', NULL, 1235699, 'uploaded', '2026-02-18 17:59:37', NULL, NULL, NULL),
(4, 1, '::1', 'pdfwatermark', 'ทะเบียนบ้านอิงดาว.pdf', NULL, 502279, NULL, 'ทะเบียนบ้านอิงดาว_watermarked.pdf', NULL, 505199, 'uploaded', '2026-02-18 18:20:56', NULL, NULL, NULL),
(5, 1, '::1', 'pdfwatermark', 'ทะเบียนบ้านอิงดาว.pdf', NULL, 502279, NULL, 'ทะเบียนบ้านอิงดาว_watermarked.pdf', NULL, 505185, 'uploaded', '2026-02-18 18:26:49', NULL, NULL, NULL),
(6, 1, '::1', 'jpg2pdf', '2.png', NULL, 11880078, NULL, 'images_2026-02-18.pdf', NULL, 6987594, 'uploaded', '2026-02-18 18:29:48', NULL, NULL, NULL),
(7, 2, '183.88.215.154', 'resize', 'ลงทะเบียนInsideCoj22-241068.jpg', NULL, 862256, NULL, 'resized.jpg', NULL, 62816, 'uploaded', '2026-02-18 04:59:00', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `tool_stats`
--

CREATE TABLE `tool_stats` (
  `tool_name` varchar(50) NOT NULL,
  `view_count` bigint(20) DEFAULT 0,
  `usage_count` bigint(20) DEFAULT 0,
  `last_updated` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `tool_stats`
--

INSERT INTO `tool_stats` (`tool_name`, `view_count`, `usage_count`, `last_updated`) VALUES
('barcode', 6, 0, '2026-02-18 06:32:36'),
('pdf2img', 5, 0, '2026-02-18 09:12:13'),
('qrcode', 504, 0, '2026-02-18 08:40:24'),
('resize', 23, 0, '2026-02-18 09:12:21'),
('shorten', 69, 0, '2026-02-18 08:53:49'),
('zip', 7, 0, '2026-02-18 08:36:08');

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `usage_tracking`
--

INSERT INTO `usage_tracking` (`id`, `ip_address`, `user_id`, `tool_name`, `created_at`) VALUES
(1, '::1', NULL, 'zip', '2026-02-17 21:35:54'),
(2, '::1', NULL, 'qrcode', '2026-02-17 22:03:38'),
(3, '::1', NULL, 'qrcode', '2026-02-17 22:13:50'),
(4, '::1', NULL, 'qrcode', '2026-02-17 22:19:54'),
(5, '::1', 1, 'qrscan', '2026-02-18 00:03:56'),
(6, '::1', 1, 'video2audio', '2026-02-18 17:16:40'),
(7, '::1', 1, 'video2audio', '2026-02-18 17:26:40'),
(8, '::1', 1, 'video2audio', '2026-02-18 17:59:36'),
(9, '::1', 1, 'pdfwatermark', '2026-02-18 18:14:00'),
(10, '::1', 1, 'pdfmerge', '2026-02-18 18:17:50'),
(11, '::1', 1, 'pdfwatermark', '2026-02-18 18:20:56'),
(12, '::1', 1, 'pdfwatermark', '2026-02-18 18:26:49'),
(13, '::1', 1, 'jpg2pdf', '2026-02-18 18:29:41'),
(14, '49.237.201.158', 1, 'qrscan', '2026-02-18 04:38:25'),
(15, '183.88.215.154', 2, 'qrcode', '2026-02-18 04:54:46'),
(16, '183.88.215.154', 2, 'qrcode', '2026-02-18 04:55:34'),
(17, '183.88.215.154', 2, 'qrcode', '2026-02-18 04:55:56'),
(18, '183.88.215.154', 2, 'resize', '2026-02-18 04:59:00'),
(19, '183.88.215.139', 1, 'qrscan', '2026-02-18 05:30:08'),
(20, '183.88.215.139', 1, 'barcodescan', '2026-02-18 05:35:30'),
(21, '183.88.215.145', NULL, 'qrscan', '2026-02-18 06:05:32'),
(22, '183.88.215.154', 2, 'barcodescan', '2026-02-18 06:09:57'),
(23, '183.88.215.154', 2, 'barcodescan', '2026-02-18 06:10:19'),
(24, '61.19.239.82', NULL, 'shorten', '2026-02-18 06:15:52'),
(25, '183.88.215.139', 1, 'qrscan', '2026-02-18 07:24:20'),
(26, '183.88.215.139', 1, 'qrscan', '2026-02-18 07:24:40'),
(27, '183.88.215.139', 1, 'shorten', '2026-02-18 08:43:00'),
(28, '183.88.215.139', 1, 'shorten', '2026-02-18 08:53:37'),
(29, '49.0.68.8', NULL, 'shorten', '2026-02-18 09:13:57'),
(30, '49.0.68.56', NULL, 'pdfsplit', '2026-02-18 09:23:54'),
(31, '49.0.68.56', NULL, 'pdfsplit', '2026-02-18 09:24:15');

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
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `email`, `username`, `password_hash`, `full_name`, `avatar`, `role`, `storage_used`, `max_storage`, `provider`, `social_id`, `created_at`, `updated_at`) VALUES
(1, 'admin@sarapadtool.com', 'admin', '$2y$12$zoHfXMlAj6YbUpKI9SfpkObdbunv97TFnTjRy1lj0xcK..cM8sjhq', 'Administrator', NULL, 'admin', 0, 0, 'email', NULL, '2026-02-17 20:15:10', '2026-02-18 07:22:31'),
(2, 'takachida9@gmail.com', NULL, '$2y$12$9Vp3QnIkPKfgoUZnS91RG.GhaHJfXVAAzbHdcT55i9voD3b9eChOy', 'นายปรเมศวร์ ศรีอ้วน', NULL, 'user', 0, 0, 'email', NULL, '2026-02-18 04:32:58', '2026-02-18 06:09:14'),
(3, 'montri.coj2568@gmail.com', NULL, '$2y$12$kVY24ZgWDty4.VBFgwHRHOpqGENa5cH8nDHfdFKiL2s.FWs2sauG2', 'นายมนตรี วิเชียรโรจน์กิจ', NULL, 'user', 0, 0, 'email', NULL, '2026-02-18 04:35:41', '2026-02-18 04:36:31'),
(4, 'soda1099@gmail.com', NULL, '$2y$12$Z9AggC7l7z0jc7zf09S1seopF.2ix1MrPu1r/AQGX7bMvWKqr.WFm', 'นายพีรพัฒน์ ด้วงคำภา', NULL, 'user', 0, 0, 'email', NULL, '2026-02-18 04:37:11', '2026-02-18 04:39:01'),
(5, 'auttapon.b@coj.go.th', NULL, '$2y$12$Qy2957wcF.nlrYgeE01LsuDfeWfKM4r5BuiP6HcyqxNnHn2THMF1a', 'มิสเตอร์คิว', NULL, 'user', 0, 0, 'email', NULL, '2026-02-18 06:39:17', '2026-02-18 07:23:21');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `activity_logs`
--
ALTER TABLE `activity_logs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `files`
--
ALTER TABLE `files`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `login_history`
--
ALTER TABLE `login_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_ip` (`ip_address`);

--
-- Indexes for table `short_urls`
--
ALTER TABLE `short_urls`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `short_code` (`short_code`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `temp_files`
--
ALTER TABLE `temp_files`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_expires` (`expires_at`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_tool` (`tool_name`),
  ADD KEY `idx_ip` (`ip_address`);

--
-- Indexes for table `tool_stats`
--
ALTER TABLE `tool_stats`
  ADD PRIMARY KEY (`tool_name`);

--
-- Indexes for table `usage_tracking`
--
ALTER TABLE `usage_tracking`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_ip_tool` (`ip_address`,`tool_name`),
  ADD KEY `idx_user_tool` (`user_id`,`tool_name`),
  ADD KEY `idx_tool_name` (`tool_name`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `username` (`username`),
  ADD KEY `idx_username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `activity_logs`
--
ALTER TABLE `activity_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `files`
--
ALTER TABLE `files`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `login_history`
--
ALTER TABLE `login_history`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT for table `short_urls`
--
ALTER TABLE `short_urls`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `temp_files`
--
ALTER TABLE `temp_files`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `usage_tracking`
--
ALTER TABLE `usage_tracking`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=32;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `files`
--
ALTER TABLE `files`
  ADD CONSTRAINT `files_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `short_urls`
--
ALTER TABLE `short_urls`
  ADD CONSTRAINT `short_urls_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
