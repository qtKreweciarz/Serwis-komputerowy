-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 06, 2026 at 10:13 PM
-- Wersja serwera: 10.4.32-MariaDB
-- Wersja PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `projekt`
--

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `dostepnosc_pracownikow`
--

CREATE TABLE `dostepnosc_pracownikow` (
  `id` int(11) NOT NULL,
  `pracownik_id` int(11) NOT NULL,
  `dzien_tygodnia` tinyint(4) NOT NULL,
  `godzina_od` time NOT NULL,
  `godzina_do` time NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `dostepnosc_pracownikow`
--

INSERT INTO `dostepnosc_pracownikow` (`id`, `pracownik_id`, `dzien_tygodnia`, `godzina_od`, `godzina_do`) VALUES
(1, 1, 1, '09:00:00', '17:00:00'),
(2, 1, 2, '09:00:00', '17:00:00'),
(3, 1, 3, '09:00:00', '17:00:00');

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `historia_statusow_rezerwacji`
--

CREATE TABLE `historia_statusow_rezerwacji` (
  `id` int(11) NOT NULL,
  `rezerwacja_id` int(11) NOT NULL,
  `status_poprzedni` enum('oczekujaca','potwierdzona','zrealizowana','anulowana') DEFAULT NULL,
  `status_nowy` enum('oczekujaca','potwierdzona','zrealizowana','anulowana') NOT NULL,
  `zmienione_przez` int(11) NOT NULL,
  `data_zmiany` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `historia_statusow_rezerwacji`
--

INSERT INTO `historia_statusow_rezerwacji` (`id`, `rezerwacja_id`, `status_poprzedni`, `status_nowy`, `zmienione_przez`, `data_zmiany`) VALUES
(1, 1, 'oczekujaca', 'potwierdzona', 1, '2026-09-08 17:10:00'),
(2, 2, NULL, 'oczekujaca', 16, '2026-11-21 23:12:55');

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `kategorie_uslug`
--

CREATE TABLE `kategorie_uslug` (
  `id` int(11) NOT NULL,
  `nazwa` varchar(100) NOT NULL,
  `opis` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `kategorie_uslug`
--

INSERT INTO `kategorie_uslug` (`id`, `nazwa`, `opis`) VALUES
(1, 'Naprawa sprzętu', 'Naprawy komputerów, laptopów i podzespołów'),
(2, 'Diagnostyka', 'Diagnoza usterek sprzętowych i programowych'),
(3, 'Instalacja i konfiguracja', 'Instalacja systemów, sterowników i oprogramowania'),
(4, 'Czyszczenie techniczne / serwisowe', 'Pielęgnacja i konserwacja maszyn oraz urządzeń');

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `log_administracyjny`
--

CREATE TABLE `log_administracyjny` (
  `id` int(11) NOT NULL,
  `admin_id` int(11) NOT NULL,
  `akcja` varchar(100) NOT NULL,
  `opis` text DEFAULT NULL,
  `data_utworzenia` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `log_administracyjny`
--

INSERT INTO `log_administracyjny` (`id`, `admin_id`, `akcja`, `opis`, `data_utworzenia`) VALUES
(1, 1, 'zmiana_statusu_rezerwacji', 'Potwierdzono rezerwację #1', '2026-09-08 17:10:00'),
(2, 10, 'dodanie_kategorii', 'Dodano kategorię #4 „Czyszczenie techniczne / serwisowe”', '2026-11-04 21:46:05'),
(3, 10, 'dezaktywacja_uslugi', 'Dezaktywowano usługę #3 „Diagnostyka komputera”', '2026-11-04 21:46:43'),
(4, 10, 'aktywacja_uslugi', 'Aktywowano usługę #3 „Diagnostyka komputera”', '2026-11-05 09:39:06'),
(5, 10, 'zmiana_statusu', 'Zmiana statusu rezerwacji #1 na potwierdzona', '2026-11-05 13:40:37'),
(6, 10, 'zmiana_statusu', 'Zmiana statusu rezerwacji #1 na zrealizowana', '2026-11-05 13:40:41'),
(7, 11, 'przypisanie_uslug', 'Pracownik #1 Marek Zieliński: przypisano usług: 3', '2026-11-06 10:03:05');

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `user_id` int(11) NOT NULL,
  `token_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `created_at` datetime NOT NULL,
  `expires_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `pracownicy`
--

CREATE TABLE `pracownicy` (
  `id` int(11) NOT NULL,
  `uzytkownik_id` int(11) NOT NULL,
  `opis` text DEFAULT NULL,
  `aktywny` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pracownicy`
--

INSERT INTO `pracownicy` (`id`, `uzytkownik_id`, `opis`, `aktywny`) VALUES
(1, 2, 'Technik komputerowy z 5 letnim doświadczeniem', 1),
(2, 15, 'Serwisant komputerowy', 1);

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `pracownicy_uslugi`
--

CREATE TABLE `pracownicy_uslugi` (
  `pracownik_id` int(11) NOT NULL,
  `usluga_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pracownicy_uslugi`
--

INSERT INTO `pracownicy_uslugi` (`pracownik_id`, `usluga_id`) VALUES
(1, 1),
(1, 2),
(1, 3);

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `proby_logowania`
--

CREATE TABLE `proby_logowania` (
  `id` int(11) NOT NULL,
  `email` varchar(100) NOT NULL,
  `ip` varchar(45) NOT NULL,
  `data_proby` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `proby_logowania`
--

INSERT INTO `proby_logowania` (`id`, `email`, `ip`, `data_proby`) VALUES
(1, 'ignacystrus@gmail.com', '109.125.254.5', '2026-10-15 19:53:11'),
(2, 'ignacystrus1@gmail.com', '109.125.254.5', '2026-10-15 19:53:21'),
(3, 'ignacystrus1@gmail.com', '109.125.254.5', '2026-10-15 19:53:27'),
(4, 'ignacystrus1@gmail.com', '109.125.254.5', '2026-10-15 19:54:21'),
(5, 'ignacystrus1@gmail.com', '109.125.254.5', '2026-10-15 19:54:32'),
(6, 'sdfdsfdsfdsfdsfdsfdsfsdfdsf@asdsadsads.pl', '109.125.254.47', '2026-10-17 15:32:21'),
(7, 'sdfdsfdsfasdsadsadsadsadsadsadsadsadsaddsfdsfdsfdsfsdfdsf@asdsadsads.pl', '109.125.254.47', '2026-10-17 15:32:28'),
(8, 'sdfdsfdsfasdsadsadasdsadsdsadsadsadsaddasdasdsadawfqfawfeq34f2sadsadsadsadsadsadsadsaddsfdsfdsfdsfsd', '109.125.254.47', '2026-10-17 15:32:34'),
(9, 'sdfdsfdsfasdsadsdfsfsffsfsadfsfasdfdddddddddddddddddddddssssssssssssssssssssssssssssssssssssssssssss', '109.125.254.47', '2026-10-17 15:32:44'),
(10, 'sdfdsfdsfasdsadsdddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddfffffffffff', '109.125.254.47', '2026-10-17 15:33:04'),
(11, 'sdfdsfdsasdfasdfasdfasdfsadfsadfsadfsadfsfsdfsfsafsdfsafsfsafsfsfsfsafsfsffasdsadsdddddddddddddddddd', '109.125.254.47', '2026-10-17 15:33:22'),
(14, 'kreweta@gmail.com', '188.146.6.56', '2026-11-09 12:13:54');

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `rezerwacje`
--

CREATE TABLE `rezerwacje` (
  `id` int(11) NOT NULL,
  `klient_id` int(11) NOT NULL,
  `pracownik_id` int(11) NOT NULL,
  `usluga_id` int(11) NOT NULL,
  `data_rezerwacji` date NOT NULL,
  `godzina_od` time NOT NULL,
  `godzina_do` time NOT NULL,
  `status` enum('oczekujaca','potwierdzona','zrealizowana','anulowana') NOT NULL DEFAULT 'oczekujaca',
  `komentarz` text DEFAULT NULL,
  `data_utworzenia` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rezerwacje`
--

INSERT INTO `rezerwacje` (`id`, `klient_id`, `pracownik_id`, `usluga_id`, `data_rezerwacji`, `godzina_od`, `godzina_do`, `status`, `komentarz`, `data_utworzenia`) VALUES
(1, 3, 1, 1, '2026-09-30', '10:00:00', '10:45:00', 'zrealizowana', 'brak uwag', '2026-09-08 17:03:55'),
(2, 16, 1, 3, '2027-05-10', '12:30:00', '13:00:00', 'oczekujaca', 'NYGA', '2026-11-21 23:12:55');

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `urlopy_pracownikow`
--

CREATE TABLE `urlopy_pracownikow` (
  `id` int(11) NOT NULL,
  `pracownik_id` int(11) NOT NULL,
  `data_od` date NOT NULL,
  `data_do` date NOT NULL,
  `powod` varchar(255) DEFAULT NULL,
  `data_utworzenia` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `urlopy_pracownikow`
--

INSERT INTO `urlopy_pracownikow` (`id`, `pracownik_id`, `data_od`, `data_do`, `powod`, `data_utworzenia`) VALUES
(1, 1, '2026-12-23', '2026-12-31', 'Urlop świąteczny', '2026-09-14 17:44:11');

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `uslugi`
--

CREATE TABLE `uslugi` (
  `id` int(11) NOT NULL,
  `kategoria_id` int(11) NOT NULL,
  `nazwa` varchar(100) NOT NULL,
  `opis` text DEFAULT NULL,
  `czas_trwania` int(11) NOT NULL,
  `cena` decimal(10,2) NOT NULL,
  `aktywna` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `uslugi`
--

INSERT INTO `uslugi` (`id`, `kategoria_id`, `nazwa`, `opis`, `czas_trwania`, `cena`, `aktywna`) VALUES
(1, 1, 'Wymiana dysku SSD', 'Montaż nowego dysku i przeniesienie danych', 45, 100.00, 1),
(2, 1, 'Czyszczenie laptopa z kurzu', 'Czyszczenie wnętrza i wymiana pasty termicznej', 60, 80.00, 1),
(3, 2, 'Diagnostyka komputera', 'Pełna diagnoza sprzętu i systemu', 30, 50.00, 1),
(4, 3, 'Instalacja systemu Windows', 'Czysta instalacja systemu z aktualizacjami', 90, 120.00, 1);

-- --------------------------------------------------------

--
-- Struktura tabeli dla tabeli `uzytkownicy`
--

CREATE TABLE `uzytkownicy` (
  `id` int(11) NOT NULL,
  `imie` varchar(50) NOT NULL,
  `nazwisko` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `haslo` varchar(255) NOT NULL,
  `telefon` varchar(20) DEFAULT NULL,
  `rola` enum('klient','pracownik','admin') NOT NULL DEFAULT 'klient',
  `aktywny` tinyint(1) NOT NULL DEFAULT 1,
  `data_utworzenia` timestamp NOT NULL DEFAULT current_timestamp(),
  `ostatnia_aktywnosc` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `uzytkownicy`
--

INSERT INTO `uzytkownicy` (`id`, `imie`, `nazwisko`, `email`, `haslo`, `telefon`, `rola`, `aktywny`, `data_utworzenia`, `ostatnia_aktywnosc`) VALUES
(1, 'Jan', 'Kowalski', 'admin@test.pl', '$2y$10$wu8D70JB8QC.xSlR2m.yueOzi3PzOQhGzXM7ioktTGhT03PFK4TvC', '111222333', 'admin', 1, '2026-09-08 17:03:55', NULL),
(2, 'Marek', 'Zieliński', 'pracownik@test.pl', '$2y$10$wu8D70JB8QC.xSlR2m.yueOzi3PzOQhGzXM7ioktTGhT03PFK4TvC', '222333444', 'pracownik', 1, '2026-09-08 17:03:55', NULL),
(3, 'Piotr', 'Wiśniewski', 'klient@test.pl', '$2y$10$wu8D70JB8QC.xSlR2m.yueOzi3PzOQhGzXM7ioktTGhT03PFK4TvC', '333444555', 'klient', 1, '2026-09-08 17:03:55', NULL),
(5, 'Igancy', 'Strus', 'ignacystrus@gmail.com', '$2y$10$9L4W2/8n0xoDJc2u8H64DuMx.k38rAEohPWvQldhNHYHr2lAZ/aYO', '321 313 314', 'klient', 1, '2026-10-12 08:00:25', NULL),
(6, 'Ignac', 'Szmelc', 'igracystrus1@gmail.com', '$2y$10$65GU8wzL99/bQkDe99eeZ.K/JzL/0S5UNn57VwRtjyBpu8YLIwrcy', '', 'klient', 1, '2026-10-15 09:40:51', NULL),
(7, 'Ignacy', 'Strus', 'iwonka123@gmail.com', '$2y$10$uxB9caGaw1lop88wLctqRuQ/UV0Apm4HYJ9ohFSivBwU/9BcTUXnC', '999999999', 'klient', 0, '2026-10-15 10:02:11', '2026-10-16 14:35:12'),
(8, 'Igancy', 'Struscwl', 'ignacystrus2@gmail.com', '$2y$10$ayv2JGsEMicjEl8gWpzrJOGrYbiSJfaqrb8he00wDw9dOfkPhQL6y', NULL, 'klient', 1, '2026-10-15 19:55:12', NULL),
(9, 'aaaaaa', 'aaa', 'aaa@aaa.pl', '$2y$10$VZnUvet8xEl9SWvtxUlPCuw9sVptL8DxcGp2MVXYC/WkLYR48tKJi', '213123123', 'klient', 0, '2026-10-17 15:19:28', '2026-10-17 17:29:03'),
(10, 'Bonifacy', 'Kleszcz', 'bonifacykleszcz@gmail.com', '$2y$10$cpPTXbJsSSYkaj/8WgDVZ.bPpKI0RKiUYpUy0NQd.icB5D5Ka31AW', NULL, 'admin', 1, '2026-11-03 17:04:37', NULL),
(11, 'Admin', 'Admin', 'admin@gmail.com', '$2y$10$LzGgTsUWkNjupLqxViNGK.Hsm.XTm6O8/.NDkZBZj7XWYrdMOHQ9m', '676767676', 'admin', 1, '2026-11-06 07:06:20', NULL),
(12, 'ignac', 'Strus', 'ignac@gmail.com', '$2y$10$aJhmRKGBoD4zkJ3JMsgvSOWhlhd4HHR/aiMjlkzM/lorKYrFxwH6y', '', 'klient', 1, '2026-11-06 07:07:20', NULL),
(13, 'Iwonka', 'Strus', 'dziwka@gmail.com', '$2y$10$oMgUpNOisRHtCH4p.P/RDOUYPSH8LkozQKPaxHq5hnF4N2zZK4qj6', '696969670', 'klient', 1, '2026-11-06 07:17:35', NULL),
(14, 'Wojtek', 'Vojtas', 'wojtek@wojtek.wojtek', '$2y$10$GPhNxw5Bc5hEcn3.OJBZmu4NKhBF3iFM79r3Uq0sbhB/YBCrH/izO', '694202137', 'klient', 1, '2026-11-09 12:14:59', NULL),
(15, 'jacek', 'marek', 'pracownik@pracownik.com', '$2y$10$4Ayri5OCLaDengyTg9aPIO8GdNSGiQbLsfOnr4LrDVgqzWrWlfT6C', NULL, 'pracownik', 1, '2026-11-19 21:36:03', '2026-11-19 22:37:22'),
(16, 'nyga', 'nyga', 'nyga@nyga.com', '$2y$10$153CxhglnIPcZCWNErAOh.6ZTFxwl7s1mkRBm44NVS9r9jFbkxT6.', '123456789', 'klient', 1, '2026-11-21 23:11:57', '2026-11-22 00:12:05'),
(17, 'Bab', 'MOP', 'a@gmail.com', '$2y$10$tzlzxL0GAHRidSqrHYzvw.rRhAFzdAY3ltbo.znD3SSybnBeSrC1a', NULL, 'klient', 1, '2026-11-26 21:38:19', '2026-11-26 22:38:31');

--
-- Indeksy dla zrzutów tabel
--

--
-- Indeksy dla tabeli `dostepnosc_pracownikow`
--
ALTER TABLE `dostepnosc_pracownikow`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_pracownik_dzien` (`pracownik_id`,`dzien_tygodnia`),
  ADD KEY `pracownik_id` (`pracownik_id`);

--
-- Indeksy dla tabeli `historia_statusow_rezerwacji`
--
ALTER TABLE `historia_statusow_rezerwacji`
  ADD PRIMARY KEY (`id`),
  ADD KEY `rezerwacja_id` (`rezerwacja_id`),
  ADD KEY `zmienione_przez` (`zmienione_przez`);

--
-- Indeksy dla tabeli `kategorie_uslug`
--
ALTER TABLE `kategorie_uslug`
  ADD PRIMARY KEY (`id`);

--
-- Indeksy dla tabeli `log_administracyjny`
--
ALTER TABLE `log_administracyjny`
  ADD PRIMARY KEY (`id`),
  ADD KEY `admin_id` (`admin_id`);

--
-- Indeksy dla tabeli `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `token_hash` (`token_hash`),
  ADD KEY `idx_password_reset_expires` (`expires_at`);

--
-- Indeksy dla tabeli `pracownicy`
--
ALTER TABLE `pracownicy`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_uzytkownik_id` (`uzytkownik_id`),
  ADD KEY `uzytkownik_id` (`uzytkownik_id`);

--
-- Indeksy dla tabeli `pracownicy_uslugi`
--
ALTER TABLE `pracownicy_uslugi`
  ADD PRIMARY KEY (`pracownik_id`,`usluga_id`),
  ADD KEY `usluga_id` (`usluga_id`);

--
-- Indeksy dla tabeli `proby_logowania`
--
ALTER TABLE `proby_logowania`
  ADD PRIMARY KEY (`id`),
  ADD KEY `email` (`email`,`data_proby`);

--
-- Indeksy dla tabeli `rezerwacje`
--
ALTER TABLE `rezerwacje`
  ADD PRIMARY KEY (`id`),
  ADD KEY `klient_id` (`klient_id`),
  ADD KEY `pracownik_id` (`pracownik_id`),
  ADD KEY `usluga_id` (`usluga_id`),
  ADD KEY `idx_pracownik_data` (`pracownik_id`,`data_rezerwacji`),
  ADD KEY `idx_klient_status` (`klient_id`,`status`);

--
-- Indeksy dla tabeli `urlopy_pracownikow`
--
ALTER TABLE `urlopy_pracownikow`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pracownik_id` (`pracownik_id`);

--
-- Indeksy dla tabeli `uslugi`
--
ALTER TABLE `uslugi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `kategoria_id` (`kategoria_id`),
  ADD KEY `idx_kategoria_aktywna` (`kategoria_id`,`aktywna`);

--
-- Indeksy dla tabeli `uzytkownicy`
--
ALTER TABLE `uzytkownicy`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `dostepnosc_pracownikow`
--
ALTER TABLE `dostepnosc_pracownikow`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `historia_statusow_rezerwacji`
--
ALTER TABLE `historia_statusow_rezerwacji`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `kategorie_uslug`
--
ALTER TABLE `kategorie_uslug`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `log_administracyjny`
--
ALTER TABLE `log_administracyjny`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `pracownicy`
--
ALTER TABLE `pracownicy`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `proby_logowania`
--
ALTER TABLE `proby_logowania`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `rezerwacje`
--
ALTER TABLE `rezerwacje`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `urlopy_pracownikow`
--
ALTER TABLE `urlopy_pracownikow`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `uslugi`
--
ALTER TABLE `uslugi`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `uzytkownicy`
--
ALTER TABLE `uzytkownicy`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `dostepnosc_pracownikow`
--
ALTER TABLE `dostepnosc_pracownikow`
  ADD CONSTRAINT `dostepnosc_pracownikow_ibfk_1` FOREIGN KEY (`pracownik_id`) REFERENCES `pracownicy` (`id`);

--
-- Constraints for table `historia_statusow_rezerwacji`
--
ALTER TABLE `historia_statusow_rezerwacji`
  ADD CONSTRAINT `historia_statusow_ibfk_1` FOREIGN KEY (`rezerwacja_id`) REFERENCES `rezerwacje` (`id`),
  ADD CONSTRAINT `historia_statusow_ibfk_2` FOREIGN KEY (`zmienione_przez`) REFERENCES `uzytkownicy` (`id`);

--
-- Constraints for table `log_administracyjny`
--
ALTER TABLE `log_administracyjny`
  ADD CONSTRAINT `log_administracyjny_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `uzytkownicy` (`id`);

--
-- Constraints for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD CONSTRAINT `fk_password_reset_user` FOREIGN KEY (`user_id`) REFERENCES `uzytkownicy` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `pracownicy`
--
ALTER TABLE `pracownicy`
  ADD CONSTRAINT `pracownicy_ibfk_1` FOREIGN KEY (`uzytkownik_id`) REFERENCES `uzytkownicy` (`id`);

--
-- Constraints for table `pracownicy_uslugi`
--
ALTER TABLE `pracownicy_uslugi`
  ADD CONSTRAINT `pracownicy_uslugi_ibfk_1` FOREIGN KEY (`pracownik_id`) REFERENCES `pracownicy` (`id`),
  ADD CONSTRAINT `pracownicy_uslugi_ibfk_2` FOREIGN KEY (`usluga_id`) REFERENCES `uslugi` (`id`);

--
-- Constraints for table `rezerwacje`
--
ALTER TABLE `rezerwacje`
  ADD CONSTRAINT `rezerwacje_ibfk_1` FOREIGN KEY (`klient_id`) REFERENCES `uzytkownicy` (`id`),
  ADD CONSTRAINT `rezerwacje_ibfk_2` FOREIGN KEY (`pracownik_id`) REFERENCES `pracownicy` (`id`),
  ADD CONSTRAINT `rezerwacje_ibfk_3` FOREIGN KEY (`usluga_id`) REFERENCES `uslugi` (`id`);

--
-- Constraints for table `urlopy_pracownikow`
--
ALTER TABLE `urlopy_pracownikow`
  ADD CONSTRAINT `urlopy_pracownikow_ibfk_1` FOREIGN KEY (`pracownik_id`) REFERENCES `pracownicy` (`id`);

--
-- Constraints for table `uslugi`
--
ALTER TABLE `uslugi`
  ADD CONSTRAINT `uslugi_ibfk_1` FOREIGN KEY (`kategoria_id`) REFERENCES `kategorie_uslug` (`id`);

--
-- Funkcja, wyzwalacze i widok raportowy
--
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

CREATE VIEW `widok_rezerwacje_szczegoly` AS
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

COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
