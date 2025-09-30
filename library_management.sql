CREATE DATABASE IF NOT EXISTS `library_management`;
USE `library_management`;

CREATE TABLE `authors` (
  `author_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `first_name` VARCHAR(100) NOT NULL,
  `last_name` VARCHAR(100) NOT NULL,
  `birth_date` DATE NULL,
  `bio` TEXT NULL,
  PRIMARY KEY (`author_id`),
  INDEX (`last_name`, `first_name`)
);

CREATE TABLE `publishers` (
  `publisher_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(255) NOT NULL,
  `address` VARCHAR(500) NULL,
  `website` VARCHAR(255) NULL,
  PRIMARY KEY (`publisher_id`),
  UNIQUE KEY `uq_publisher_name` (`name`)
);

CREATE TABLE `categories` (
  `category_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(150) NOT NULL,
  `description` TEXT NULL,
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `uq_category_name` (`name`)
);

CREATE TABLE `books` (
  `book_id` INT NOT NULL AUTO_INCREMENT,
  `isbn` VARCHAR(20) NULL,
  `title` VARCHAR(500) NOT NULL,
  `publisher_id` INT UNSIGNED NULL,
  `publication_year` YEAR NULL,
  `category_id` INT NULL,
  `language` VARCHAR(50) DEFAULT 'English',
  `summary` TEXT NULL,
  `total_pages` INT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`book_id`),
  UNIQUE KEY `uq_books_isbn` (`isbn`),
  INDEX (`title`),
  CONSTRAINT `fk_books_publisher` FOREIGN KEY (`publisher_id`) REFERENCES `publishers`(`publisher_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_books_category` FOREIGN KEY (`category_id`) REFERENCES `categories`(`category_id`) ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE `book_authors` (
  `book_id` INT NOT NULL,
  `author_id` INT NOT NULL,
  `author_order` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (`book_id`, `author_id`),
  CONSTRAINT `fk_ba_book` FOREIGN KEY (`book_id`) REFERENCES `books`(`book_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ba_author` FOREIGN KEY (`author_id`) REFERENCES `authors`(`author_id`) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE `book_copies` (
  `copy_id` INT NOT NULL AUTO_INCREMENT,
  `book_id` INT NOT NULL,
  `barcode` VARCHAR(100) NULL,
  `acquisition_date` DATE NULL,
  `status` ENUM('available','on_loan','reserved','lost','maintenance') NOT NULL DEFAULT 'available',
  `location` VARCHAR(200) NULL,
  PRIMARY KEY (`copy_id`),
  UNIQUE KEY `uq_copy_barcode` (`barcode`),
  INDEX (`book_id`),
  CONSTRAINT `fk_copy_book` FOREIGN KEY (`book_id`) REFERENCES `books`(`book_id`) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE `members` (
  `member_id` INT NOT NULL AUTO_INCREMENT,
  `membership_no` VARCHAR(50) NOT NULL,
  `first_name` VARCHAR(150) NOT NULL,
  `last_name` VARCHAR(150) NOT NULL,
  `email` VARCHAR(255) NULL,
  `phone` VARCHAR(50) NULL,
  `address` VARCHAR(500) NULL,
  `joined_date` DATE NOT NULL DEFAULT (CURRENT_DATE),
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`member_id`),
  UNIQUE KEY `uq_members_membership_no` (`membership_no`),
  UNIQUE KEY `uq_members_email` (`email`)
);

CREATE TABLE `staff` (
  `staff_id` INT NOT NULL AUTO_INCREMENT,
  `employee_no` VARCHAR(50) NOT NULL,
  `first_name` VARCHAR(150) NOT NULL,
  `last_name` VARCHAR(150) NOT NULL,
  `email` VARCHAR(255) NULL,
  `phone` VARCHAR(50) NULL,
  `role` VARCHAR(100) NULL,
  `hire_date` DATE NULL,
  PRIMARY KEY (`staff_id`),
  UNIQUE KEY `uq_staff_employee_no` (`employee_no`),
  UNIQUE KEY `uq_staff_email` (`email`)
);

CREATE TABLE `loans` (
  `loan_id` INT NOT NULL AUTO_INCREMENT,
  `copy_id` INT NOT NULL,
  `member_id` INT NOT NULL,
  `staff_id` INT NULL,
  `loan_date` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `due_date` DATETIME NOT NULL,
  `return_date` DATETIME NULL,
  `status` ENUM('active','returned','overdue','lost') NOT NULL DEFAULT 'active',
  PRIMARY KEY (`loan_id`),
  INDEX (`copy_id`),
  INDEX (`member_id`),
  CONSTRAINT `fk_loans_copy` FOREIGN KEY (`copy_id`) REFERENCES `book_copies`(`copy_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_loans_member` FOREIGN KEY (`member_id`) REFERENCES `members`(`member_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_loans_staff` FOREIGN KEY (`staff_id`) REFERENCES `staff`(`staff_id`) ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE `reservations` (
  `reservation_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `member_id` INT UNSIGNED NOT NULL,
  `book_id` INT UNSIGNED NULL,
  `copy_id` INT UNSIGNED NULL,
  `reserved_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` DATETIME NULL,
  `status` ENUM('active','fulfilled','cancelled','expired') NOT NULL DEFAULT 'active',
  PRIMARY KEY (`reservation_id`),
  INDEX (`member_id`),
  INDEX (`book_id`),
  INDEX (`copy_id`),
  CONSTRAINT `fk_res_member` FOREIGN KEY (`member_id`) REFERENCES `members`(`member_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_res_book` FOREIGN KEY (`book_id`) REFERENCES `books`(`book_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_res_copy` FOREIGN KEY (`copy_id`) REFERENCES `book_copies`(`copy_id`) ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE `fines` (
  `fine_id` INT NOT NULL AUTO_INCREMENT,
  `loan_id` INT NOT NULL,
  `amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `paid` TINYINT(1) NOT NULL DEFAULT 0,
  `issued_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `paid_at` DATETIME NULL,
  PRIMARY KEY (`fine_id`),
  CONSTRAINT `fk_fines_loan` FOREIGN KEY (`loan_id`) REFERENCES `loans`(`loan_id`) ON DELETE CASCADE ON UPDATE CASCADE
);

DELIMITER $$

CREATE TRIGGER `trg_before_loan_insert` BEFORE INSERT ON `loans`
FOR EACH ROW
BEGIN
  DECLARE cur_status ENUM('available','on_loan','reserved','lost','maintenance');
  SELECT `status` INTO cur_status FROM `book_copies` WHERE `copy_id` = NEW.copy_id FOR UPDATE;
  IF cur_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book copy does not exist.';
  END IF;
  IF cur_status = 'on_loan' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book copy is already on loan.';
  END IF;
  IF cur_status = 'lost' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Book copy is reported lost and cannot be loaned.';
  END IF;
  UPDATE `book_copies` SET `status` = 'on_loan' WHERE `copy_id` = NEW.copy_id;
END$$

CREATE TRIGGER `trg_after_loan_update` AFTER UPDATE ON `loans`
FOR EACH ROW
BEGIN
  IF OLD.status <> 'returned' AND NEW.status = 'returned' THEN
    UPDATE `book_copies` bc
    LEFT JOIN `reservations` r ON r.copy_id = bc.copy_id AND r.status = 'active'
    SET bc.status = CASE WHEN r.reservation_id IS NOT NULL THEN 'reserved' ELSE 'available' END
    WHERE bc.copy_id = NEW.copy_id;
  END IF;
  IF OLD.status <> 'lost' AND NEW.status = 'lost' THEN
    UPDATE `book_copies` SET `status` = 'lost' WHERE `copy_id` = NEW.copy_id;
  END IF;
END$$

DELIMITER ;

CREATE OR REPLACE VIEW `current_loans` AS
SELECT l.loan_id, l.copy_id, b.title, m.member_id, m.first_name, m.last_name, l.loan_date, l.due_date, l.status
FROM loans l
JOIN book_copies bc ON l.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.status = 'active';

CREATE INDEX `idx_books_title` ON `books` (`title`(100));
CREATE INDEX `idx_members_name` ON `members` (`last_name`, `first_name`);
CREATE INDEX `idx_bookcopies_book` ON `book_copies` (`book_id`);
CREATE INDEX `idx_loans_member` ON `loans` (`member_id`);

DELIMITER $$
CREATE PROCEDURE `register_member`(
  IN p_membership_no VARCHAR(50),
  IN p_first_name VARCHAR(150),
  IN p_last_name VARCHAR(150),
  IN p_email VARCHAR(255),
  IN p_phone VARCHAR(50),
  IN p_address VARCHAR(500)
)
BEGIN
  INSERT INTO `members` (`membership_no`,`first_name`,`last_name`,`email`,`phone`,`address`)
  VALUES (p_membership_no, p_first_name, p_last_name, p_email, p_phone, p_address);
END$$
DELIMITER ;
