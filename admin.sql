-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Sep 14, 2025 at 12:12 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `admin`
--

-- --------------------------------------------------------

--
-- Table structure for table `admins`
--

CREATE TABLE `admins` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `admins`
--

INSERT INTO `admins` (`id`, `name`, `email`, `password`, `created_at`, `updated_at`) VALUES
(1, 'Angella Mae Tamondong', 'me@gmail.com', '$2y$12$FU73RuapD0ovIfzs0HXVHOz6FOMxfMusIlsocQ1cBilMauJR0ZmBK', '2025-04-16 00:49:02', '2025-04-16 00:49:02'),
(3, 'John Lloyd Romero', 'jl@gmail.com', '$2y$12$RQIjLMfE88b5jrJagO9a4.3dHSUPvmlpN5e4ZFCJAdOQe1HfPtE/e', '2025-05-08 05:55:27', '2025-05-08 05:55:27');

-- --------------------------------------------------------

--
-- Table structure for table `announcement`
--

CREATE TABLE `announcement` (
  `id` int(11) NOT NULL,
  `title` varchar(255) DEFAULT NULL,
  `place` varchar(255) DEFAULT NULL,
  `start_time` datetime DEFAULT NULL,
  `end_time` datetime DEFAULT NULL,
  `posted_on` datetime DEFAULT NULL,
  `barangay_name` varchar(255) DEFAULT NULL,
  `event_date` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `location` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `announcement`
--

INSERT INTO `announcement` (`id`, `title`, `place`, `start_time`, `end_time`, `posted_on`, `barangay_name`, `event_date`, `created_at`, `updated_at`, `location`) VALUES
(105, 'Bible Study', 'Barangay Hall', '2025-08-05 20:47:00', '2025-08-05 21:45:00', '2025-08-05 14:45:42', 'Balaya', '2025-08-05 00:00:00', '2025-08-05 20:45:42', '2025-08-05 20:45:42', NULL),
(107, 'Try', 'fsdf', '2025-08-05 22:07:00', '2025-08-05 22:10:00', '2025-08-05 16:05:34', 'Pangoloan', '2025-08-05 00:00:00', '2025-08-05 22:05:34', '2025-08-05 22:05:34', NULL),
(108, 'Meeting', 'CC', '2025-08-05 22:25:00', '2025-08-05 22:30:00', '2025-08-05 16:25:55', 'Pangoloan', '2025-08-05 00:00:00', '2025-08-05 22:25:55', '2025-08-05 22:25:55', NULL),
(109, 'Meeting', 'CC', '2025-08-06 20:32:00', '2025-08-06 20:34:00', '2025-08-06 14:29:36', 'Balaya', '2025-08-06 00:00:00', '2025-08-06 20:29:36', '2025-08-06 20:29:36', NULL),
(110, 'Free check up', 'Barangay Hall', '2025-08-10 22:00:00', '2025-08-10 22:20:00', '2025-08-10 15:58:14', 'Pangoloan', '2025-08-10 00:00:00', '2025-08-10 21:58:14', '2025-08-10 21:58:14', NULL),
(111, 'Meeting', 'Barangay Hall', '2025-08-10 23:15:00', '2025-08-10 23:30:00', '2025-08-10 17:12:09', 'Balaya', '2025-08-10 00:00:00', '2025-08-10 23:12:09', '2025-08-10 23:12:09', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `announcements`
--

CREATE TABLE `announcements` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `title` varchar(255) NOT NULL,
  `body` text NOT NULL,
  `location` varchar(255) NOT NULL,
  `event_date` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `start_time` datetime DEFAULT NULL,
  `end_time` datetime DEFAULT NULL,
  `target_audience` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `announcements`
--

INSERT INTO `announcements` (`id`, `title`, `body`, `location`, `event_date`, `created_at`, `updated_at`, `start_time`, `end_time`, `target_audience`) VALUES
(2, 'Meeting', 'Please Attend', 'Munisipyo', NULL, '2025-09-13 09:50:11', '2025-09-13 09:50:11', '2025-09-14 01:50:00', '2025-09-15 01:50:00', 'all'),
(3, 'Orientation', 'Important', 'Munisipyo', NULL, '2025-09-13 09:58:50', '2025-09-13 09:58:50', '2025-09-14 01:58:00', '2025-09-15 01:58:00', 'all'),
(4, 'Seminar', 'Important', 'Arenas Complex', NULL, '2025-09-13 10:00:00', '2025-09-13 10:00:00', '2025-09-15 01:59:00', '2025-09-15 01:59:00', 'all'),
(6, 'ee', 'eee', 'ee', NULL, '2025-09-13 21:33:36', '2025-09-13 21:33:36', '2025-09-14 01:33:00', '2025-09-14 13:33:00', 'presidents');

-- --------------------------------------------------------

--
-- Table structure for table `assistances`
--

CREATE TABLE `assistances` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `type` enum('benefit','privilege','discount') NOT NULL,
  `benefit_name` varchar(255) DEFAULT NULL,
  `program` varchar(255) DEFAULT NULL,
  `date_granted` date DEFAULT NULL,
  `date_expiry` date DEFAULT NULL,
  `privilege_name` varchar(255) DEFAULT NULL,
  `privilege_description` text DEFAULT NULL,
  `validity_period` varchar(255) DEFAULT NULL,
  `discount_name` varchar(255) DEFAULT NULL,
  `discount_rate` varchar(255) DEFAULT NULL,
  `date_of_transaction` date DEFAULT NULL,
  `establishment` varchar(255) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `assistances`
--

INSERT INTO `assistances` (`id`, `type`, `benefit_name`, `program`, `date_granted`, `date_expiry`, `privilege_name`, `privilege_description`, `validity_period`, `discount_name`, `discount_rate`, `date_of_transaction`, `establishment`, `status`, `created_at`, `updated_at`) VALUES
(1, 'benefit', 'PhilHealth Coverage', 'LTFRB', '2025-09-13', '2025-09-20', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'active', '2025-09-13 19:59:32', '2025-09-14 00:03:18'),
(2, 'discount', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Medicinee', '20% + VAT Exempt', '2025-09-14', 'All mercury drugs', 'active', '2025-09-13 20:00:28', '2025-09-13 22:39:42'),
(4, 'privilege', NULL, NULL, NULL, NULL, 'Accessible facilities', 'Hey ako itoo', 'Lifetime (with valid PWD ID).', NULL, NULL, NULL, NULL, 'active', '2025-09-13 22:41:57', '2025-09-13 23:58:18'),
(8, 'benefit', 'Social Pension', 'Monthly cash assistance from DSWD', '2025-09-14', '2025-09-29', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'active', '2025-09-14 00:06:44', '2025-09-14 00:06:44'),
(9, 'privilege', NULL, NULL, NULL, NULL, 'Priority Seating', 'Reserved seats in buses, jeepneys, and trains', 'Lifetime (with valid PWD ID)', NULL, NULL, NULL, NULL, 'active', '2025-09-14 00:07:30', '2025-09-14 00:07:30'),
(10, 'discount', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Public Transport Fare', '20% + VAT Exempt', NULL, 'Victory Liner', 'active', '2025-09-14 00:08:11', '2025-09-14 00:08:11');

-- --------------------------------------------------------

--
-- Table structure for table `attendance`
--

CREATE TABLE `attendance` (
  `id` int(11) NOT NULL,
  `announcement_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `status` enum('present','absent','late','pending') DEFAULT 'pending',
  `attended_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `recorded_by` int(11) DEFAULT NULL COMMENT 'User ID who recorded this attendance',
  `notes` text DEFAULT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `first_name` varchar(100) DEFAULT NULL,
  `middle_name` varchar(100) DEFAULT NULL,
  `barangay_name` varchar(255) DEFAULT NULL,
  `time_in` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `attendance`
--

INSERT INTO `attendance` (`id`, `announcement_id`, `user_id`, `status`, `attended_at`, `recorded_by`, `notes`, `last_name`, `first_name`, `middle_name`, `barangay_name`, `time_in`) VALUES
(1, 33, 11, 'present', '2025-05-03 14:43:09', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(2, 33, 12, 'present', '2025-05-03 14:43:09', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(3, 34, 11, 'present', '2025-05-03 15:24:50', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(4, 34, 12, 'present', '2025-05-03 15:24:50', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(5, 34, 13, 'present', '2025-05-03 15:24:50', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(6, 34, 14, 'present', '2025-05-03 15:24:50', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(7, 35, 11, 'present', '2025-05-04 02:05:41', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(8, 35, 12, 'present', '2025-05-04 02:05:41', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(9, 35, 13, 'present', '2025-05-04 02:05:41', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(10, 35, 14, 'present', '2025-05-04 02:05:41', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(11, 36, 11, 'present', '2025-05-04 02:38:35', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(12, 36, 12, 'present', '2025-05-04 02:38:35', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(13, 36, 13, 'present', '2025-05-04 02:38:35', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(14, 36, 14, 'present', '2025-05-04 02:38:35', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(19, 38, 12, 'present', '2025-05-04 03:08:05', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(20, 38, 13, 'present', '2025-05-04 03:08:05', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(21, 41, 11, 'present', '2025-05-04 04:04:33', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(22, 41, 13, 'present', '2025-05-04 04:04:33', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(23, 41, 14, 'present', '2025-05-04 04:04:33', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(24, 42, 11, 'present', '2025-05-04 07:49:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(25, 42, 12, 'present', '2025-05-04 07:49:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(26, 42, 13, 'present', '2025-05-04 07:49:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(27, 42, 14, 'present', '2025-05-04 07:49:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(28, 42, 15, 'present', '2025-05-04 07:49:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(29, 43, 11, 'present', '2025-05-04 08:10:43', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(30, 43, 12, 'present', '2025-05-04 08:10:43', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(31, 43, 13, 'present', '2025-05-04 08:10:43', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(36, 44, 11, 'present', '2025-05-04 08:49:33', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(37, 45, 11, 'present', '2025-05-04 10:40:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(38, 45, 12, 'present', '2025-05-04 10:40:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(39, 45, 13, 'present', '2025-05-04 10:40:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(40, 45, 14, 'present', '2025-05-04 10:40:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(41, 45, 15, 'present', '2025-05-04 10:40:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(42, 46, 11, 'present', '2025-05-04 11:30:36', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(43, 46, 12, 'present', '2025-05-04 11:30:36', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(44, 46, 13, 'present', '2025-05-04 11:30:36', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(45, 47, 16, 'present', '2025-05-04 12:32:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(46, 47, 15, 'present', '2025-05-04 12:32:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(47, 47, 14, 'present', '2025-05-04 12:32:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(48, 47, 13, 'present', '2025-05-04 12:32:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(49, 48, 11, 'present', '2025-05-04 13:27:32', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(50, 48, 12, 'present', '2025-05-04 13:27:32', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(51, 49, 19, 'present', '2025-05-04 15:36:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(52, 49, 20, 'present', '2025-05-04 15:36:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(53, 49, 18, 'present', '2025-05-04 15:36:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(54, 50, 11, 'present', '2025-05-05 02:02:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(55, 50, 12, 'present', '2025-05-05 02:02:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(56, 50, 13, 'present', '2025-05-05 02:02:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(57, 50, 14, 'present', '2025-05-05 02:02:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(58, 50, 15, 'present', '2025-05-05 02:02:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(59, 51, 11, 'present', '2025-05-05 14:35:43', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(60, 51, 12, 'present', '2025-05-05 14:35:43', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(61, 52, 11, 'present', '2025-05-05 15:11:25', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(62, 52, 12, 'present', '2025-05-05 15:11:25', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(63, 52, 16, 'present', '2025-05-05 15:11:25', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(64, 53, 11, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(65, 53, 12, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(66, 53, 13, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(67, 53, 14, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(68, 53, 17, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(69, 53, 16, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(70, 53, 15, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(71, 53, 18, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(72, 53, 19, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 11, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 12, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 13, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 15, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 16, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 17, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 18, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 19, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 20, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 21, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 14, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 11, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 12, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 13, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 14, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 15, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 16, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 17, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 18, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 19, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 20, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 21, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 11, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 12, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 13, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 14, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 21, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 20, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 19, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 18, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 17, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 16, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 12, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 13, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 11, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 14, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 15, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 16, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 17, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 18, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 19, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 20, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 21, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 22, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 85, 11, 'present', '2025-05-07 16:00:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 85, 12, 'present', '2025-05-07 16:00:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 85, 13, 'present', '2025-05-07 16:00:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 85, 17, 'present', '2025-05-07 16:00:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 85, 16, 'present', '2025-05-07 16:00:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 85, 15, 'present', '2025-05-07 16:00:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 11, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 12, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 13, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 14, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 15, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 16, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 17, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 18, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 19, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 20, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 86, 21, 'present', '2025-05-08 02:31:47', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(1, 33, 11, 'present', '2025-05-03 14:43:09', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(2, 33, 12, 'present', '2025-05-03 14:43:09', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(3, 34, 11, 'present', '2025-05-03 15:24:50', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(4, 34, 12, 'present', '2025-05-03 15:24:50', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(5, 34, 13, 'present', '2025-05-03 15:24:50', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(6, 34, 14, 'present', '2025-05-03 15:24:50', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(7, 35, 11, 'present', '2025-05-04 02:05:41', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(8, 35, 12, 'present', '2025-05-04 02:05:41', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(9, 35, 13, 'present', '2025-05-04 02:05:41', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(10, 35, 14, 'present', '2025-05-04 02:05:41', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(11, 36, 11, 'present', '2025-05-04 02:38:35', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(12, 36, 12, 'present', '2025-05-04 02:38:35', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(13, 36, 13, 'present', '2025-05-04 02:38:35', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(14, 36, 14, 'present', '2025-05-04 02:38:35', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(19, 38, 12, 'present', '2025-05-04 03:08:05', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(20, 38, 13, 'present', '2025-05-04 03:08:05', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(21, 41, 11, 'present', '2025-05-04 04:04:33', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(22, 41, 13, 'present', '2025-05-04 04:04:33', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(23, 41, 14, 'present', '2025-05-04 04:04:33', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(24, 42, 11, 'present', '2025-05-04 07:49:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(25, 42, 12, 'present', '2025-05-04 07:49:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(26, 42, 13, 'present', '2025-05-04 07:49:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(27, 42, 14, 'present', '2025-05-04 07:49:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(28, 42, 15, 'present', '2025-05-04 07:49:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(29, 43, 11, 'present', '2025-05-04 08:10:43', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(30, 43, 12, 'present', '2025-05-04 08:10:43', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(31, 43, 13, 'present', '2025-05-04 08:10:43', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(36, 44, 11, 'present', '2025-05-04 08:49:33', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(37, 45, 11, 'present', '2025-05-04 10:40:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(38, 45, 12, 'present', '2025-05-04 10:40:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(39, 45, 13, 'present', '2025-05-04 10:40:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(40, 45, 14, 'present', '2025-05-04 10:40:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(41, 45, 15, 'present', '2025-05-04 10:40:00', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(42, 46, 11, 'present', '2025-05-04 11:30:36', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(43, 46, 12, 'present', '2025-05-04 11:30:36', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(44, 46, 13, 'present', '2025-05-04 11:30:36', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(45, 47, 16, 'present', '2025-05-04 12:32:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(46, 47, 15, 'present', '2025-05-04 12:32:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(47, 47, 14, 'present', '2025-05-04 12:32:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(48, 47, 13, 'present', '2025-05-04 12:32:28', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(49, 48, 11, 'present', '2025-05-04 13:27:32', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(50, 48, 12, 'present', '2025-05-04 13:27:32', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(51, 49, 19, 'present', '2025-05-04 15:36:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(52, 49, 20, 'present', '2025-05-04 15:36:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(53, 49, 18, 'present', '2025-05-04 15:36:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(54, 50, 11, 'present', '2025-05-05 02:02:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(55, 50, 12, 'present', '2025-05-05 02:02:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(56, 50, 13, 'present', '2025-05-05 02:02:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(57, 50, 14, 'present', '2025-05-05 02:02:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(58, 50, 15, 'present', '2025-05-05 02:02:45', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(59, 51, 11, 'present', '2025-05-05 14:35:43', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(60, 51, 12, 'present', '2025-05-05 14:35:43', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(61, 52, 11, 'present', '2025-05-05 15:11:25', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(62, 52, 12, 'present', '2025-05-05 15:11:25', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(63, 52, 16, 'present', '2025-05-05 15:11:25', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(64, 53, 11, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(65, 53, 12, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(66, 53, 13, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(67, 53, 14, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(68, 53, 17, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(69, 53, 16, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(70, 53, 15, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(71, 53, 18, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(72, 53, 19, 'present', '2025-05-05 15:42:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 11, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 12, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 13, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 15, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 16, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 17, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 18, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 19, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 20, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 21, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 76, 14, 'present', '2025-05-07 04:42:39', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 11, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 12, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 13, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 14, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 15, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 16, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 17, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 18, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 19, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 20, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 75, 21, 'present', '2025-05-07 04:43:10', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 11, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 12, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 13, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 14, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 21, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 20, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 19, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 18, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 17, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 77, 16, 'present', '2025-05-07 12:11:17', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 12, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 13, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 11, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 14, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 15, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 16, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 17, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 18, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 19, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 20, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 21, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 78, 22, 'present', '2025-05-07 12:57:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 88, 11, 'present', '2025-05-13 14:01:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 88, 12, 'present', '2025-05-13 14:01:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 88, 13, 'present', '2025-05-13 14:01:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 88, 14, 'present', '2025-05-13 14:01:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 88, 15, 'present', '2025-05-13 14:01:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 88, 16, 'present', '2025-05-13 14:01:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 88, 17, 'present', '2025-05-13 14:01:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 88, 18, 'present', '2025-05-13 14:01:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 88, 19, 'present', '2025-05-13 14:01:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 88, 21, 'present', '2025-05-13 14:01:21', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 11, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 12, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 13, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 14, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 15, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 16, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 17, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 18, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 19, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 20, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 21, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 22, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 26, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 89, 27, 'present', '2025-05-14 11:24:29', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 11, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 12, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 13, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 14, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 15, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 16, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 18, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 17, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 20, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 21, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 22, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 19, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 92, 27, 'present', '2025-05-14 12:49:56', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 93, 11, 'present', '2025-05-15 04:30:51', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 93, 12, 'present', '2025-05-15 04:30:51', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 93, 13, 'present', '2025-05-15 04:30:51', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 93, 14, 'present', '2025-05-15 04:30:51', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 93, 15, 'present', '2025-05-15 04:30:51', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 93, 16, 'present', '2025-05-15 04:30:51', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 93, 18, 'present', '2025-05-15 04:30:51', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 94, 11, 'present', '2025-05-15 08:50:08', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 94, 12, 'present', '2025-05-15 08:50:08', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 94, 13, 'present', '2025-05-15 08:50:08', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 94, 14, 'present', '2025-05-15 08:50:08', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 94, 15, 'present', '2025-05-15 08:50:08', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 94, 16, 'present', '2025-05-15 08:50:08', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 94, 19, 'present', '2025-05-15 08:50:08', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 94, 18, 'present', '2025-05-15 08:50:08', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 94, 17, 'present', '2025-05-15 08:50:08', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 94, 27, 'present', '2025-05-15 08:50:08', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 11, 'present', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 12, 'absent', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 13, 'absent', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 14, 'absent', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 15, 'absent', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 16, 'absent', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 17, 'absent', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 18, 'absent', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 19, 'absent', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 20, 'absent', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 21, 'present', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 22, 'present', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 26, 'present', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 27, 'present', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 28, 'late', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 97, 29, 'absent', '2025-07-03 13:48:18', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 11, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 12, 'late', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 13, 'absent', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 14, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 15, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 16, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 17, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 18, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 19, 'late', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 20, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 21, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 22, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 26, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 27, 'present', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 28, 'late', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 98, 29, 'absent', '2025-07-04 12:53:22', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 99, 30, 'late', '2025-07-11 14:47:52', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 99, 31, 'late', '2025-07-11 14:47:52', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 100, 30, 'present', '2025-07-11 14:51:02', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 100, 31, 'late', '2025-07-11 14:51:02', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 103, 36, 'late', '2025-08-05 07:43:50', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 103, 46, 'absent', '2025-08-05 07:43:50', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 103, 50, 'late', '2025-08-05 07:43:50', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 103, 51, 'present', '2025-08-05 07:43:50', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 102, 48, 'present', '2025-08-05 07:46:25', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 102, 49, 'present', '2025-08-05 07:46:25', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 101, 36, 'late', '2025-08-05 09:14:59', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 101, 50, 'absent', '2025-08-05 09:14:59', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 101, 51, 'late', '2025-08-05 09:14:59', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 104, 49, 'absent', '2025-08-05 09:16:09', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 106, 36, 'present', '2025-08-05 13:47:32', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 106, 50, 'absent', '2025-08-05 13:47:32', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 106, 51, 'late', '2025-08-05 13:47:32', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 105, 53, 'present', '2025-08-06 12:28:48', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 105, 55, 'absent', '2025-08-06 12:28:48', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 110, 36, 'present', '2025-08-15 14:35:33', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 110, 50, 'late', '2025-08-15 14:35:33', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 110, 51, 'absent', '2025-08-15 14:35:33', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 110, 65, 'late', '2025-08-15 14:35:33', 1, NULL, NULL, NULL, NULL, NULL, NULL),
(0, 112, 30, 'present', '2025-09-13 23:06:04', 1, NULL, 'Gores', 'Paul', 'Arthur', 'Pangoloan', '12:05 PM'),
(0, 112, 31, 'absent', '2025-09-13 23:06:04', 1, NULL, 'Rosario', 'Ryan', 'Pidlaoan', 'Pangoloan', NULL),
(0, 112, 32, 'present', '2025-09-13 23:06:04', 1, NULL, 'Tamondong', 'Angella', 'Dacasin', 'Pangoloan', '12:00 PM'),
(0, 112, 33, 'absent', '2025-09-13 23:06:04', 1, NULL, 'Dejero', 'Jovan', 'Pidlaoan', 'Pangoloan', NULL),
(0, 1, 30, 'present', '2025-09-13 23:39:02', 1, NULL, 'Gores', 'Paul', 'Arthur', 'Pangoloan', '1:00 PM'),
(0, 1, 31, 'present', '2025-09-13 23:39:02', 1, NULL, 'Rosario', 'Ryan', 'Pidlaoan', 'Pangoloan', '1:00 PM'),
(0, 1, 32, 'present', '2025-09-13 23:39:02', 1, NULL, 'Tamondong', 'Angella', 'Dacasin', 'Pangoloan', '1:00 PM'),
(0, 1, 33, 'absent', '2025-09-13 23:39:02', 1, NULL, 'Dejero', 'Jovan', 'Pidlaoan', 'Pangoloan', NULL),
(0, 1, 40, 'present', '2025-09-13 23:39:02', 1, NULL, 'Parayaoan', 'Harvy', 'Marcos', 'Pangoloan', '1:30 PM');

-- --------------------------------------------------------

--
-- Table structure for table `attendances`
--

CREATE TABLE `attendances` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `announcement_id` bigint(20) UNSIGNED NOT NULL,
  `admin_id` bigint(20) UNSIGNED NOT NULL,
  `member_id` bigint(20) UNSIGNED NOT NULL,
  `barangay_name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `first_name` varchar(255) NOT NULL,
  `middle_name` varchar(255) DEFAULT NULL,
  `last_name` varchar(255) NOT NULL,
  `status` enum('present','late','absent') NOT NULL DEFAULT 'present',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `attendances`
--

INSERT INTO `attendances` (`id`, `announcement_id`, `admin_id`, `member_id`, `barangay_name`, `email`, `first_name`, `middle_name`, `last_name`, `status`, `created_at`, `updated_at`) VALUES
(7, 2, 1, 34, 'Anggatel', 'john@gmail.com', 'John', 'Perez', 'Soriano', 'present', '2025-09-13 09:58:05', '2025-09-13 09:58:05'),
(8, 2, 1, 35, 'Pangoloan', 'manong@gmail.com', 'Manong', 'Rosario', 'Bandong', 'present', '2025-09-13 09:58:05', '2025-09-13 09:58:05'),
(9, 3, 1, 34, 'Anggatel', 'john@gmail.com', 'John', 'Perez', 'Soriano', 'absent', '2025-09-13 09:59:03', '2025-09-13 09:59:03'),
(10, 3, 1, 35, 'Pangoloan', 'manong@gmail.com', 'Manong', 'Rosario', 'Bandong', 'present', '2025-09-13 09:59:03', '2025-09-13 09:59:03'),
(13, 4, 1, 34, 'Anggatel', 'john@gmail.com', 'John', 'Perez', 'Soriano', 'present', '2025-09-13 10:00:29', '2025-09-13 10:00:29'),
(14, 4, 1, 35, 'Pangoloan', 'manong@gmail.com', 'Manong', 'Rosario', 'Bandong', 'present', '2025-09-13 10:00:29', '2025-09-13 10:00:29');

-- --------------------------------------------------------

--
-- Table structure for table `attendance_records`
--

CREATE TABLE `attendance_records` (
  `id` int(11) NOT NULL,
  `announcement_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `status` enum('present','absent') DEFAULT 'present',
  `time_recorded` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `charity_requests`
--

CREATE TABLE `charity_requests` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `member_id` bigint(20) UNSIGNED NOT NULL,
  `president_id` bigint(20) UNSIGNED NOT NULL,
  `request_type` varchar(100) NOT NULL,
  `category` varchar(100) NOT NULL,
  `sub_category` varchar(100) DEFAULT NULL,
  `details` text DEFAULT NULL,
  `description` text DEFAULT NULL,
  `status` varchar(50) NOT NULL DEFAULT 'pending',
  `status_detail` varchar(255) DEFAULT NULL,
  `endorsed_by_president` tinyint(1) DEFAULT 0,
  `rejected_by_president` tinyint(1) DEFAULT 0,
  `endorsed_by_admin` tinyint(1) DEFAULT 0,
  `rejected_by_admin` tinyint(1) DEFAULT 0,
  `remarks` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `charity_requests`
--

INSERT INTO `charity_requests` (`id`, `member_id`, `president_id`, `request_type`, `category`, `sub_category`, `details`, `description`, `status`, `status_detail`, `endorsed_by_president`, `rejected_by_president`, `endorsed_by_admin`, `rejected_by_admin`, `remarks`, `created_at`, `updated_at`) VALUES
(1, 30, 35, 'Medical Assistance', 'Hospitalization', 'Diabetes', 'I need assistance', 'Category: Hospitalization\nSub-Category: Diabetes\nDetails: I need assistance', 'approved', 'Endorsed by President: Manong Rosario Bandong', 35, 0, 1, 0, 'Valid ID\r\nDoctor\'s Prescription\r\nMedical Certificate', '2025-09-13 17:43:59', '2025-09-13 22:19:52');

-- --------------------------------------------------------

--
-- Table structure for table `disability_statistics`
--

CREATE TABLE `disability_statistics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `barangay_name` varchar(100) NOT NULL,
  `president` varchar(100) NOT NULL,
  `Visual` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Count for Visual disability',
  `Hearing` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Count for Hearing disability',
  `Mobility` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Count for Mobility disability',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `disability_statistics`
--

INSERT INTO `disability_statistics` (`id`, `barangay_name`, `president`, `Visual`, `Hearing`, `Mobility`, `created_at`, `updated_at`) VALUES
(35, 'Pangoloan', '', 2, 4, 7, '2025-05-08 20:52:05', '2025-05-14 17:41:03'),
(36, 'Bacnar', '', 1, 2, 3, '2025-05-13 18:21:38', '2025-05-14 17:39:43'),
(37, 'Mestizo Norte', '', 1, 2, 3, '2025-05-14 17:38:05', '2025-05-14 17:38:05'),
(38, 'Manzon', '', 1, 2, 3, '2025-05-14 17:40:08', '2025-05-14 17:40:08');

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2025_04_15_131417_create_announcements_table', 1),
(5, '2025_04_15_142441_add_location_to_announcements_table', 1),
(6, '2025_04_15_160312_update_location_column_in_announcements_table', 1),
(7, '2025_04_24_071004_drop_user_foreign_key_from_reports', 2),
(8, '2025_04_24_073726_remove_user_id_from_reports_table', 3),
(9, '2025_04_24_074010_add_admin_id_to_reports_table', 4),
(10, '2025_04_27_074520_drop_disability_statistics_table', 4),
(11, '2025_04_27_074702_create_disability_statistics_table', 4),
(12, '2025_05_01_045526_add_president_to_barangays_table', 5),
(13, '2025_09_13_151526_add_start_end_time_to_announcements_table', 6),
(14, '2025_04_18_052530_add_barangay_name_to_reports_table', 7);

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `abilities` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`abilities`)),
  `expires_at` timestamp NULL DEFAULT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `name`, `token`, `abilities`, `expires_at`, `tokenable_id`, `tokenable_type`, `created_at`, `updated_at`) VALUES
(1, 'admin-token', '0809f6a325bb3e2361cfdf649d3264ca6fefdd84b9e6d4069839941e11ec6d82', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 06:54:22', '2025-05-07 06:54:22'),
(2, 'admin-token', '7e6d0fcce56256c0ca77a15401941f068b40cffcf6c35d05b18d3bda16599a96', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 06:55:20', '2025-05-07 06:55:20'),
(3, 'admin-token', 'd39e21d9142dca707d48a22f856b251ea10e85074768c223558469163fdf26e8', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 07:00:42', '2025-05-07 07:00:42'),
(4, 'admin-token', 'eeb4b165bb4c720362272f6f9c9b5d968b51d34f0fca9e1a18c3018e959b6222', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 07:01:57', '2025-05-07 07:01:57'),
(5, 'admin-token', '63ee981d2e64298ad33eb9f70fa9a58a2f43d4bffa2d93510b433e42162d438e', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 07:03:07', '2025-05-07 07:03:07'),
(6, 'admin-token', '21122810859dbe7983cf4d4403a1f3cbbf22d01475035e9f96c5fdf46a0fa805', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 07:03:45', '2025-05-07 07:03:45'),
(7, 'admin-token', 'f871f29314e48833ddb9058f4ce3f0139d71979041d3e13f3ebbf3a981f2918d', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 07:05:13', '2025-05-07 07:05:13'),
(8, 'admin-token', '58fb343e03a3f56590569ed22dd4a5b680b94c7b86d5e965c532f941722d3484', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 07:05:24', '2025-05-07 07:05:24'),
(9, 'admin-token', '11d97253bfe8bc494aae89c9ebf80a4ad85a47692ee230684ab36a31116e0f70', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 07:07:30', '2025-05-07 07:07:30'),
(10, 'admin-token', '5a579c49e7f5620b5433c59bfee72e7367b6becdb606388c4c99acc067215550', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 07:07:48', '2025-05-07 07:07:48'),
(11, 'admin-token', 'b0f52b1fd9fed818d99822911be85fe88fc2104b93f5841ecffc3beefbeae290', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-07 07:15:11', '2025-05-07 07:15:11'),
(12, 'admin-token', 'f154db131eff692abbdf362f7b1db973a6fbe0ea3df69c614750037927a92c12', '[\"*\"]', NULL, 1, 'App\\Models\\Admin', '2025-05-08 02:32:50', '2025-05-08 02:32:50'),
(13, 'Admin Token', '8d658648b33e9aef87e581f5431f66faab0cb8b9503dd12ae064a14506bc8bf9', '[\"*\"]', NULL, 3, 'App\\Models\\Admin', '2025-05-08 05:55:56', '2025-05-08 05:55:56'),
(14, 'Admin Token', '1063fd73ce426c87a04ba10666c65089b70c09705949d1db4fac60ee8c0fc602', '[\"*\"]', NULL, 3, 'App\\Models\\Admin', '2025-05-08 05:58:04', '2025-05-08 05:58:04'),
(15, 'Admin Token', '711dae8ffc84aa43b4bae154ca3aafa93a402592a68b18517e344c55cd98acf9', '[\"*\"]', NULL, 3, 'App\\Models\\Admin', '2025-05-08 05:58:12', '2025-05-08 05:58:12');

-- --------------------------------------------------------

--
-- Table structure for table `presidents`
--

CREATE TABLE `presidents` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `first_name` varchar(255) NOT NULL,
  `middle_name` varchar(255) DEFAULT NULL,
  `last_name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `role` varchar(255) NOT NULL DEFAULT 'president',
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `barangay_name` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `presidents`
--

INSERT INTO `presidents` (`id`, `first_name`, `middle_name`, `last_name`, `email`, `role`, `password`, `created_at`, `updated_at`, `barangay_name`) VALUES
(6, 'Manong', 'Rosario', 'Bandong', 'manong@gmail.com', 'president', '$2y$12$9jDb2h0ORyJ8nfgZ4A3MCeAwxNHZcDI/Z/53V2vxgpiXk/o.EiyRq', '2025-07-21 21:37:15', '2025-07-21 21:37:15', 'Pangoloan');

-- --------------------------------------------------------

--
-- Table structure for table `pwd_members`
--

CREATE TABLE `pwd_members` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `barangay_name` bigint(20) UNSIGNED NOT NULL,
  `full_name` varchar(255) NOT NULL,
  `age` int(11) NOT NULL,
  `disability_type` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('nYdvPJx0gDaIFaNJTqS58O13zggqfi5icZPOe5t1', 1, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36 Edg/140.0.0.0', 'YTo1OntzOjY6Il90b2tlbiI7czo0MDoibW1TdmNTS0k3blEydEF3Q0ZYVENGZ2dtcTZTd2hvRTVCQ2JvU2g2cyI7czozOiJ1cmwiO2E6MTp7czo4OiJpbnRlbmRlZCI7czozMDoiaHR0cDovLzEyNy4wLjAuMTo4MDAwL2JlbmVmaXRzIjt9czo5OiJfcHJldmlvdXMiO2E6MTp7czozOiJ1cmwiO3M6MzA6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMC9iZW5lZml0cyI7fXM6NjoiX2ZsYXNoIjthOjI6e3M6Mzoib2xkIjthOjA6e31zOjM6Im5ldyI7YTowOnt9fXM6NTA6ImxvZ2luX3dlYl81OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjtpOjE7fQ==', 1757837292);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `first_name` varchar(100) DEFAULT NULL,
  `middle_name` varchar(100) DEFAULT NULL,
  `sex` varchar(10) DEFAULT NULL,
  `birthdate` date DEFAULT NULL,
  `civil_status` varchar(50) DEFAULT NULL,
  `disability_type` varchar(100) DEFAULT NULL,
  `disability_cause` varchar(255) DEFAULT NULL,
  `residence_address` text DEFAULT NULL,
  `contact_details` varchar(100) DEFAULT NULL,
  `educational_attainment` varchar(100) DEFAULT NULL,
  `employment_status` varchar(100) DEFAULT NULL,
  `occupation` varchar(100) DEFAULT NULL,
  `id_reference_number` varchar(100) DEFAULT NULL,
  `registration_date` date DEFAULT NULL,
  `email` varchar(100) NOT NULL,
  `barangay_name` varchar(255) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `role` varchar(50) NOT NULL DEFAULT 'member',
  `is_archived` tinyint(1) DEFAULT 0,
  `archived_at` datetime DEFAULT NULL,
  `profile_picture` varchar(255) DEFAULT NULL,
  `barangay_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `last_name`, `first_name`, `middle_name`, `sex`, `birthdate`, `civil_status`, `disability_type`, `disability_cause`, `residence_address`, `contact_details`, `educational_attainment`, `employment_status`, `occupation`, `id_reference_number`, `registration_date`, `email`, `barangay_name`, `password`, `created_at`, `role`, `is_archived`, `archived_at`, `profile_picture`, `barangay_id`) VALUES
(30, 'Gores', 'Paul', 'Arthur', 'Male', '2005-02-24', 'Single', 'Deaf', 'Injury', '052 Barangay Pangoloan San Carlos City, Pangasinan', '09756359073', 'Junior High School', 'Employed', 'Managers', '09123456788653', '2025-06-07', 'paul@gmail.com', 'Pangoloan', '$2y$10$73/9ZLeW9SFN36zwR.MWUeK91CuRC5Y1pnIThr0lbdLeYupnea2TK', '2025-07-09 09:26:30', 'member', 0, NULL, NULL, NULL),
(31, 'Rosario', 'Ryan', 'Pidlaoan', 'Male', '2004-02-29', 'Single', 'Mental Disability', 'Autism', '051 Barangay Panoloan San Carlos City, Pangasinan', '09157359073', 'Junior High School', 'Unemployed', 'Farmers', '923384642854263546', '2025-07-11', 'ryan@gmail.com', 'Pangoloan', '$2y$10$wRAzXybVCMk1P3o7kWhceu4NjlK8TdwvJfiVk1n/UVIbgcrrMJJTO', '2025-07-11 12:32:10', 'member', 0, NULL, NULL, NULL),
(32, 'Tamondong', 'Angella', 'Dacasin', 'Female', '2004-07-14', 'Married', 'Visual Disability', 'Injury', '234 Barangay gamataSan carlos City Pangasinan', '09873426245', 'Elementary', 'Employed', 'Farmer', '4756362493164923765', '2025-07-14', 'angella@gmail.com', 'Pangoloan', '$2y$10$BXhjnJ7gIK.XatcskQjZ0uS4gx3PRfbp/BdcIfgPXJeV7mYAwYYYu', '2025-07-14 12:49:44', 'member', 0, NULL, NULL, NULL),
(33, 'Dejero', 'Jovan', 'Pidlaoan', 'Male', '2004-12-02', 'Single', 'Mental Disability', 'Cerebral Palsy', '056 Barangay Palaya San Carlos City Pangasinan', '09394576871', 'Senior High School', 'Employed', 'Farmers', '948385739485394', '2025-07-14', 'jovan@gmail.com', 'Pangoloan', '$2y$10$LJpPoqqKB4.i6aZvdeW4quf3NlBMA5n4jmJaWpGnpGfjyTpBL2hDK', '2025-07-14 13:21:11', 'member', 0, NULL, NULL, NULL),
(34, 'Soriano', 'John', 'Perez', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'john@gmail.com', 'Anggatel', '$2y$12$CoCfBGYMXLAlPzkL8l1DCOoRn0X63sVJMTBW7YnZWjGxwIZUI8WHu', '2025-09-13 15:33:52', 'president', 0, NULL, NULL, NULL),
(35, 'Bandong', 'Manong', 'Rosario', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'manong@gmail.com', 'Pangoloan', '$2y$12$nrLNtjNA/ZoOYLdrRvZwMOxCaIgSzRNqojqSVI99eWHOZOIGN3CK6', '2025-09-13 15:49:08', 'president', 0, NULL, NULL, NULL),
(40, 'Parayaoan', 'Harvy', 'Marcos', 'Male', '2009-09-14', 'Single', 'Psychosocial Disability', 'Down Syndrome', 'Barangay Pangoloan SCCP', '0923847565644', 'Junior High School', 'Unemployed', 'Plant and Machine Operators and Assemblers', '1223234344567', '2025-09-14', 'harvy@gmail.com', 'Pangoloan', '$2y$10$Ic7fx0hPt6aQZGQ4iGmzz.R4To7Ig4FxflylQULOCtGYzzTb8sFEa', '2025-09-14 05:08:13', 'member', 0, NULL, NULL, NULL),
(41, 'Ramos', 'Noli', 'Sanchez', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'noli@gmail.com', 'Gamata', '$2y$12$z0LC4HLHkQ6CL0PP7h0q5uO98Mu.ZC5215n1c3R2NW6h97wE8gS8y', '2025-09-14 07:15:59', 'president', 0, NULL, NULL, NULL);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admins`
--
ALTER TABLE `admins`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `admins_email_unique` (`email`);

--
-- Indexes for table `announcement`
--
ALTER TABLE `announcement`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `announcements`
--
ALTER TABLE `announcements`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `assistances`
--
ALTER TABLE `assistances`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `attendances`
--
ALTER TABLE `attendances`
  ADD PRIMARY KEY (`id`),
  ADD KEY `attendances_announcement_id_foreign` (`announcement_id`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`);

--
-- Indexes for table `charity_requests`
--
ALTER TABLE `charity_requests`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `disability_statistics`
--
ALTER TABLE `disability_statistics`
  ADD PRIMARY KEY (`id`),
  ADD KEY `disability_statistics_barangay_name_president_index` (`barangay_name`,`president`),
  ADD KEY `disability_statistics_barangay_name_index` (`barangay_name`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD KEY `personal_access_tokens_tokenable_id_foreign` (`tokenable_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `announcement`
--
ALTER TABLE `announcement`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=113;

--
-- AUTO_INCREMENT for table `announcements`
--
ALTER TABLE `announcements`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `assistances`
--
ALTER TABLE `assistances`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `attendances`
--
ALTER TABLE `attendances`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `charity_requests`
--
ALTER TABLE `charity_requests`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `disability_statistics`
--
ALTER TABLE `disability_statistics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=39;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `attendances`
--
ALTER TABLE `attendances`
  ADD CONSTRAINT `attendances_announcement_id_foreign` FOREIGN KEY (`announcement_id`) REFERENCES `announcements` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
