-- Run in FEEDBACK_DATABASE. Replace SS13_ with FEEDBACK_TABLEPREFIX (or remove it).
-- Optional addon: enable SQL_ENABLED and SQL_DONATORS after creating this table.
-- ckey is normalized by BYOND: SmiLeYcom becomes smileycom.
CREATE TABLE IF NOT EXISTS `SS13_donator` (
  `ckey` VARCHAR(32) NOT NULL,
  `role` ENUM('sub', 'sponsor') NOT NULL,
  `manager` VARCHAR(255) NOT NULL DEFAULT '',
  `manager_id` VARCHAR(255) NOT NULL DEFAULT '',
  `date_added` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_modified` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`ckey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
