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

-- Obiekty wymagane przez panel raportowania. Można uruchamiać ponownie.
DROP VIEW IF EXISTS `widok_rezerwacje_szczegoly`;
DROP TRIGGER IF EXISTS `trg_rezerwacje_bi_poprawne_godziny`;
DROP TRIGGER IF EXISTS `trg_rezerwacje_bu_poprawne_godziny`;
DROP FUNCTION IF EXISTS `fn_czas_rezerwacji_min`;

DELIMITER //
CREATE FUNCTION `fn_czas_rezerwacji_min`(`p_godzina_od` TIME, `p_godzina_do` TIME)
RETURNS INT
DETERMINISTIC
NO SQL
BEGIN
  IF `p_godzina_od` IS NULL OR `p_godzina_do` IS NULL THEN
    RETURN NULL;
  END IF;
  RETURN TIME_TO_SEC(TIMEDIFF(`p_godzina_do`, `p_godzina_od`)) DIV 60;
END//

CREATE TRIGGER `trg_rezerwacje_bi_poprawne_godziny`
BEFORE INSERT ON `rezerwacje`
FOR EACH ROW
BEGIN
  IF NEW.`godzina_od` < '00:00:00'
     OR NEW.`godzina_od` > '23:59:59'
     OR NEW.`godzina_do` < '00:00:00'
     OR NEW.`godzina_do` > '23:59:59'
     OR NEW.`godzina_do` <= NEW.`godzina_od` THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Reservation end time must be later than start time on the same day';
  END IF;
END//

CREATE TRIGGER `trg_rezerwacje_bu_poprawne_godziny`
BEFORE UPDATE ON `rezerwacje`
FOR EACH ROW
BEGIN
  IF NEW.`godzina_od` < '00:00:00'
     OR NEW.`godzina_od` > '23:59:59'
     OR NEW.`godzina_do` < '00:00:00'
     OR NEW.`godzina_do` > '23:59:59'
     OR NEW.`godzina_do` <= NEW.`godzina_od` THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Reservation end time must be later than start time on the same day';
  END IF;
END//
DELIMITER ;

CREATE OR REPLACE VIEW `widok_rezerwacje_szczegoly` AS
SELECT
  r.`id`,
  r.`klient_id`,
  r.`pracownik_id`,
  r.`usluga_id`,
  r.`data_rezerwacji`,
  r.`godzina_od`,
  r.`godzina_do`,
  r.`status`,
  r.`komentarz`,
  r.`data_utworzenia`,
  fn_czas_rezerwacji_min(r.`godzina_od`, r.`godzina_do`) AS `czas_rezerwacji_min`,
  k.`imie` AS `k_imie`,
  k.`nazwisko` AS `k_nazwisko`,
  k.`email` AS `k_email`,
  k.`telefon` AS `k_telefon`,
  pu.`imie` AS `p_imie`,
  pu.`nazwisko` AS `p_nazwisko`,
  u.`nazwa` AS `usluga`,
  u.`cena`,
  u.`czas_trwania`,
  kat.`nazwa` AS `kategoria`
FROM `rezerwacje` r
JOIN `uzytkownicy` k ON k.`id` = r.`klient_id`
JOIN `pracownicy` pr ON pr.`id` = r.`pracownik_id`
JOIN `uzytkownicy` pu ON pu.`id` = pr.`uzytkownik_id`
JOIN `uslugi` u ON u.`id` = r.`usluga_id`
JOIN `kategorie_uslug` kat ON kat.`id` = u.`kategoria_id`;
