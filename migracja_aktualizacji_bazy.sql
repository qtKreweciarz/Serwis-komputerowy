-- Uruchom po wybraniu istniejącej bazy projektu w phpMyAdmin.
-- Migracja jest bezpieczna do ponownego wykonania.

SET @kolumna_aktywnosc_istnieje := (
  SELECT COUNT(*)
  FROM INFORMATION_SCHEMA.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'uzytkownicy'
    AND COLUMN_NAME = 'ostatnia_aktywnosc'
);

SET @sql_migracji := IF(
  @kolumna_aktywnosc_istnieje = 0,
  'ALTER TABLE `uzytkownicy` ADD COLUMN `ostatnia_aktywnosc` DATETIME DEFAULT NULL',
  'SELECT 1'
);
PREPARE migracja_stmt FROM @sql_migracji;
EXECUTE migracja_stmt;
DEALLOCATE PREPARE migracja_stmt;

CREATE TABLE IF NOT EXISTS `password_reset_tokens` (
  `user_id` int(11) NOT NULL,
  `token_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `created_at` datetime NOT NULL,
  `expires_at` datetime NOT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `token_hash` (`token_hash`),
  KEY `idx_password_reset_expires` (`expires_at`),
  CONSTRAINT `fk_password_reset_user`
    FOREIGN KEY (`user_id`) REFERENCES `uzytkownicy` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
