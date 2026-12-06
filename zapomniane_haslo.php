<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}
require_once 'db.php';

if (empty($_SESSION['csrf_reset'])) {
    $_SESSION['csrf_reset'] = bin2hex(random_bytes(32));
}

$message = '';
$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $csrf = $_POST['csrf_reset'] ?? '';
    if (!is_string($csrf) || !hash_equals($_SESSION['csrf_reset'], $csrf)) {
        $error = 'Formularz wygasł. Odśwież stronę i spróbuj ponownie.';
    } else {
        $email = strtolower(trim(is_string($_POST['email'] ?? null) ? $_POST['email'] : ''));

        if (filter_var($email, FILTER_VALIDATE_EMAIL) && strlen($email) <= 100) {
            $stmt = $pdo->prepare(
                'SELECT id, imie, nazwisko FROM uzytkownicy WHERE email = ? AND aktywny = 1 LIMIT 1'
            );
            $stmt->execute([$email]);
            $user = $stmt->fetch();

            if ($user) {
                $plainToken = bin2hex(random_bytes(32));
                $tokenHash = hash('sha256', $plainToken);

                try {
                    $pdo->beginTransaction();
                    $pdo->prepare('DELETE FROM password_reset_tokens WHERE user_id = ?')
                        ->execute([(int)$user['id']]);
                    $pdo->prepare(
                        'INSERT INTO password_reset_tokens (user_id, token_hash, created_at, expires_at)
                         VALUES (?, ?, NOW(), DATE_ADD(NOW(), INTERVAL 60 MINUTE))'
                    )->execute([(int)$user['id'], $tokenHash]);
                    $pdo->commit();

                    require_once 'mail_helper.php';
                    $link = rtrim(APP_BASE_URL, '/') . '/reset_hasla.php?token=' . rawurlencode($plainToken);
                    wyslij_email_reset_hasla(
                        $email,
                        trim($user['imie'] . ' ' . $user['nazwisko']),
                        $link
                    );
                } catch (Throwable $e) {
                    if ($pdo->inTransaction()) {
                        $pdo->rollBack();
                    }
                    error_log('zapomniane_haslo.php: ' . $e->getMessage());

                    if ($tokenHash !== '') {
                        try {
                            $pdo->prepare(
                                'DELETE FROM password_reset_tokens WHERE user_id = ? AND token_hash = ?'
                            )->execute([(int)$user['id'], $tokenHash]);
                        } catch (PDOException $cleanupError) {
                            error_log('zapomniane_haslo.php cleanup: ' . $cleanupError->getMessage());
                        }
                    }
                }
            }
        }

        $message = 'Jeśli aktywne konto o podanym adresie istnieje, instrukcja resetu zostanie wysłana na ten adres.';
    }
}

require_once 'header.php';
?>

<div class="row justify-content-center mt-5">
    <div class="col-md-5">
        <div class="card shadow-sm border-0">
            <div class="card-body p-4">
                <h2 class="text-center mb-4 fw-bold">Nie pamiętasz hasła?</h2>

                <?php if ($message !== ''): ?>
                    <div class="alert alert-success" role="status"><?= htmlspecialchars($message) ?></div>
                <?php endif; ?>
                <?php if ($error !== ''): ?>
                    <div class="alert alert-danger" role="alert"><?= htmlspecialchars($error) ?></div>
                <?php endif; ?>

                <form method="post" action="zapomniane_haslo.php">
                    <input type="hidden" name="csrf_reset" value="<?= htmlspecialchars($_SESSION['csrf_reset']) ?>">
                    <div class="mb-3">
                        <label for="email" class="form-label">Adres e-mail</label>
                        <input type="email" class="form-control" id="email" name="email" maxlength="100" required>
                    </div>
                    <button type="submit" class="btn btn-primary w-100">Wyślij link resetujący</button>
                </form>

                <div class="text-center mt-3">
                    <a href="login.php">Wróć do logowania</a>
                </div>
            </div>
        </div>
    </div>
</div>

<?php require_once 'footer.php'; ?>
