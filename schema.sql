-- =============================================================================
-- schema.sql - Database Schema & Seed Data for Staff Project Portal (ICT600)
-- Database: my_db
-- =============================================================================

CREATE DATABASE IF NOT EXISTS `my_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `my_db`;

-- -----------------------------------------------------------------------------
-- 1. STAFF Table
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `staff` (
  `staff_id` INT NOT NULL AUTO_INCREMENT,
  `user_name` VARCHAR(50) NOT NULL,
  `full_name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`staff_id`),
  UNIQUE KEY `uq_staff_user_name` (`user_name`),
  UNIQUE KEY `uq_staff_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 2. CATEGORY Table (Updated with category_color & description)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `category` (
  `category_id` INT NOT NULL AUTO_INCREMENT,
  `category_name` VARCHAR(50) NOT NULL,
  `category_color` VARCHAR(20) NOT NULL DEFAULT 'secondary',
  `description` VARCHAR(255) NULL,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `uq_category_name` (`category_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Default Category Seed Data
INSERT INTO `category` (`category_name`, `category_color`, `description`) VALUES
  ('Academic', 'primary', 'Coursework, assignments, and exam preparation'),
  ('Personal', 'info', 'Personal goals, errands, and self-improvement tasks'),
  ('Work', 'warning', 'Office deliverables, meetings, and team deadlines'),
  ('Development', 'success', 'Software builds, coding tasks, and system maintenance'),
  ('Urgent', 'danger', 'High-priority tasks requiring immediate attention')
ON DUPLICATE KEY UPDATE
  `category_color` = VALUES(`category_color`),
  `description` = VALUES(`description`);

-- -----------------------------------------------------------------------------
-- 3. PROJECT Table
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `project` (
  `project_id` INT NOT NULL AUTO_INCREMENT,
  `staff_id` INT NOT NULL,
  `category_id` INT NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `project_description` TEXT NOT NULL,
  `status` ENUM('Pending', 'In Progress', 'Completed') NOT NULL DEFAULT 'Pending',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`project_id`),
  KEY `idx_project_staff` (`staff_id`),
  KEY `idx_project_category` (`category_id`),
  CONSTRAINT `fk_project_staff`
    FOREIGN KEY (`staff_id`) REFERENCES `staff` (`staff_id`)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_project_category`
    FOREIGN KEY (`category_id`) REFERENCES `category` (`category_id`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 4. TASK Table (Sub-tasks under a Project)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `task` (
  `task_id` INT NOT NULL AUTO_INCREMENT,
  `project_id` INT NOT NULL,
  `task_name` VARCHAR(255) NOT NULL,
  `is_completed` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`task_id`),
  KEY `idx_task_project` (`project_id`),
  CONSTRAINT `fk_task_project`
    FOREIGN KEY (`project_id`) REFERENCES `project` (`project_id`)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 5. ACTIVITY_LOG Table (Automated Audit Trail)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `activity_log` (
  `activity_id` INT NOT NULL AUTO_INCREMENT,
  `staff_id` INT NOT NULL,
  `activity_notes` VARCHAR(255) NOT NULL,
  `logged_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`activity_id`),
  KEY `idx_activity_staff` (`staff_id`),
  CONSTRAINT `fk_activity_staff`
    FOREIGN KEY (`staff_id`) REFERENCES `staff` (`staff_id`)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
