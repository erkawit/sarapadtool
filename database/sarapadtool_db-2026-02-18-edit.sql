-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Feb 18, 2026 at 10:45 AM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `sarapadtool_db`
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
(1, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 06:54:15'),
(2, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 08:32:40'),
(3, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 08:48:28'),
(4, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-17 08:53:40'),
(5, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 02:59:27'),
(6, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 03:38:28'),
(7, 2, 'erkawit.2099@gmail.com', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 04:48:27'),
(8, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 04:50:13'),
(9, 2, 'erkawit', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 05:05:47'),
(25, 2, 'erkawit', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 09:29:50'),
(26, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 09:36:51'),
(27, 2, 'erkawit', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 09:37:12'),
(28, 1, 'admin', '::1', 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36', 'email', 'success', '2026-02-18 09:37:37');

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
(1, NULL, 'https://1drv.ms/u/c/df795e721d8d1e15/ESWAMdbJEvZEpIoOglrpuFUBsvdrY6JcHXQttt3pwgI1Ag', '35f0c7', 0, '2026-02-17 03:56:34');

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
(1, NULL, '::1', 'pdf2img', 'test.pdf', NULL, 1024, NULL, NULL, NULL, 0, 'deleted', '2026-02-17 06:58:09', '2026-02-17 06:58:26', '2026-02-18 06:58:26', '2026-02-18 07:05:21'),
(2, NULL, '::1', 'qrcode', 'QR: Hello World', NULL, 11, NULL, 'qrcode.png', NULL, 3923, 'downloaded', '2026-02-17 07:13:54', '2026-02-17 07:13:54', '2026-02-18 07:13:54', NULL),
(3, 1, '::1', 'video2audio', '[NIGHT CROWS] New Class Cannon  Class Preview - WEMADE Global (1080p, h264).mp4', NULL, 29546344, NULL, '[NIGHT CROWS] New Class Cannon  Class Preview - WEMADE Global (1080p, h264).mp3', NULL, 1235699, 'uploaded', '2026-02-18 02:59:37', NULL, NULL, NULL),
(4, 1, '::1', 'pdfwatermark', 'ทะเบียนบ้านอิงดาว.pdf', NULL, 502279, NULL, 'ทะเบียนบ้านอิงดาว_watermarked.pdf', NULL, 505199, 'uploaded', '2026-02-18 03:20:56', NULL, NULL, NULL),
(5, 1, '::1', 'pdfwatermark', 'ทะเบียนบ้านอิงดาว.pdf', NULL, 502279, NULL, 'ทะเบียนบ้านอิงดาว_watermarked.pdf', NULL, 505185, 'uploaded', '2026-02-18 03:26:49', NULL, NULL, NULL),
(6, 1, '::1', 'jpg2pdf', '2.png', NULL, 11880078, NULL, 'images_2026-02-18.pdf', NULL, 6987594, 'uploaded', '2026-02-18 03:29:48', NULL, NULL, NULL),
(7, 1, '::1', 'qrcode', 'QR: https://sarapadtool....', NULL, 26, NULL, 'qrcode.png', NULL, 4733, 'downloaded', '2026-02-18 05:10:55', '2026-02-18 05:10:58', '2026-02-19 05:10:58', NULL);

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
('barcode', 2, 0, '2026-02-18 04:57:33'),
('pdf2img', 1, 0, '2026-02-18 03:24:59'),
('qrcode', 463, 0, '2026-02-18 05:10:58'),
('resize', 1, 0, '2026-02-17 08:32:29'),
('shorten', 0, 0, '2026-02-17 07:15:21'),
('zip', 1, 0, '2026-02-17 07:23:46');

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
(1, '::1', NULL, 'zip', '2026-02-17 06:35:54'),
(2, '::1', NULL, 'qrcode', '2026-02-17 07:03:38'),
(3, '::1', NULL, 'qrcode', '2026-02-17 07:13:50'),
(4, '::1', NULL, 'qrcode', '2026-02-17 07:19:54'),
(5, '::1', 1, 'qrscan', '2026-02-17 09:03:56'),
(6, '::1', 1, 'video2audio', '2026-02-18 02:16:40'),
(7, '::1', 1, 'video2audio', '2026-02-18 02:26:40'),
(8, '::1', 1, 'video2audio', '2026-02-18 02:59:36'),
(9, '::1', 1, 'pdfwatermark', '2026-02-18 03:14:00'),
(10, '::1', 1, 'pdfmerge', '2026-02-18 03:17:50'),
(11, '::1', 1, 'pdfwatermark', '2026-02-18 03:20:56'),
(12, '::1', 1, 'pdfwatermark', '2026-02-18 03:26:49'),
(13, '::1', 1, 'jpg2pdf', '2026-02-18 03:29:41'),
(14, '::1', 1, 'qrcode', '2026-02-18 05:10:52'),
(15, '::1', 1, 'qrscan', '2026-02-18 05:11:37'),
(16, '::1', 1, 'qrscan', '2026-02-18 05:22:29');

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `email`, `username`, `password_hash`, `full_name`, `avatar`, `role`, `storage_used`, `max_storage`, `provider`, `social_id`, `created_at`, `updated_at`, `can_use_ytdl`) VALUES
(1, 'admin', 'admin', '$2y$12$zoHfXMlAj6YbUpKI9SfpkObdbunv97TFnTjRy1lj0xcK..cM8sjhq', 'Administrator', NULL, 'admin', 0, 0, 'email', NULL, '2026-02-17 05:15:10', '2026-02-18 09:37:37', 1),
(2, 'erkawit.2099@gmail.com', 'erkawit', '$2y$12$8PC9NQGYh2K9eHEIC3dfYuTWEs3s6PvOjTd4cmmdvVLnU7UpCsof6', 'นายเอกวิทย์ ลาดล้าย', NULL, 'user', 0, 0, 'email', NULL, '2026-02-18 04:48:27', '2026-02-18 09:37:12', 0);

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
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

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
