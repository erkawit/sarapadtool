-- phpMyAdmin SQL Dump
-- version 4.9.0.1
-- https://www.phpmyadmin.net/
--
-- Host: sql201.infinityfree.com
-- Generation Time: Feb 18, 2026 at 04:27 AM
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
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
