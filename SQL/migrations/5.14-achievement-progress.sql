-- Run after schema 5.13. Replace table names with the configured prefix if needed.
-- Back up achievements and schema_revision before applying this migration.
SET SESSION lock_wait_timeout = 10;
ALTER TABLE `achievements` MODIFY `value` MEDIUMTEXT NULL;
INSERT INTO `schema_revision` (`major`, `minor`) VALUES (5, 14);
