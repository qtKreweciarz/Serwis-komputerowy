<?php
require_once __DIR__ . '/vendor/autoload.php';

use PHPMailer\PHPMailer\PHPMailer;

function wyslij_email_reset_hasla(string $email, string $name, string $link): void
{
    if (SMTP_HOST === '' || SMTP_USERNAME === '' || SMTP_PASSWORD === '' || SMTP_FROM_EMAIL === '') {
        throw new RuntimeException('Brak wymaganej konfiguracji SMTP w config.php.');
    }

    $mail = new PHPMailer(true);
    $mail->isSMTP();
    $mail->Host = SMTP_HOST;
    $mail->SMTPAuth = true;
    $mail->Username = SMTP_USERNAME;
    $mail->Password = SMTP_PASSWORD;
    $mail->Port = SMTP_PORT;
    $mail->CharSet = 'UTF-8';
    $mail->Timeout = 15;

    if (strtolower(SMTP_ENCRYPTION) === 'ssl') {
        $mail->SMTPSecure = PHPMailer::ENCRYPTION_SMTPS;
    } elseif (strtolower(SMTP_ENCRYPTION) === 'tls') {
        $mail->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
    } elseif (SMTP_ENCRYPTION !== '') {
        throw new RuntimeException('Nieobsługiwane szyfrowanie SMTP.');
    }

    $mail->setFrom(SMTP_FROM_EMAIL, SMTP_FROM_NAME);
    $mail->addAddress($email, $name);
    $mail->Subject = 'Reset hasła - Serwis komputerowy';
    $mail->isHTML(true);

    $safeName = htmlspecialchars($name, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    $safeLink = htmlspecialchars($link, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    $mail->Body = '<p>Cześć ' . $safeName . ',</p>'
        . '<p>Użyj poniższego linku, aby ustawić nowe hasło:</p>'
        . '<p><a href="' . $safeLink . '">Ustaw nowe hasło</a></p>'
        . '<p>Link jest jednorazowy i wygaśnie po 60 minutach. '
        . 'Jeśli nie prosiłeś o zmianę hasła, zignoruj tę wiadomość.</p>';
    $mail->AltBody = 'Link do jednorazowej zmiany hasła (ważny 60 minut): ' . $link;
    $mail->send();
}
