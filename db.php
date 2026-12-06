<?php
require_once 'config.php';

// Dane są w pliku konfiguracyjnym, co zapewnia bezpieczeństwo i łatwość zmiany
try {
    $pdo = new PDO("mysql:host=" . DB_HOST . ";dbname=" . DB_NAME . ";charset=utf8mb4", DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
    ]);
} catch (PDOException $e) {
    error_log('Błąd połączenia z bazą danych: ' . $e->getMessage());
    http_response_code(500);
    die('Nie udało się połączyć z bazą danych. Spróbuj ponownie później.');
}
?>