<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}
require_once 'db.php';

if (empty($_SESSION['csrf_reset'])) {
    $_SESSION['csrf_reset'] = bin2hex(random_bytes(32));
}

$plainToken = $_SERVER['REQUEST_METHOD'] === 'POST'
    ? ($_POST['token'] ?? '')
    : ($_GET['token'] ?? '');
$error = '';
$tokenValid = is_string($plainToken) && preg_match('/^[a-f0-9]{64}$/', $plainToken) === 1;

if (!$tokenValid) {
    $error = 'Link resetujący jest nieprawidłowy lub wygasł.';
} elseif ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $csrf = $_POST['csrf_reset'] ?? '';
    $password = is_string($_POST['password'] ?? null) ? $_POST['password'] : '';
    $confirm = is_string($_POST['confirm_password'] ?? null) ? $_POST['confirm_password'] : '';

    if (!is_string($csrf) || !hash_equals($_SESSION['csrf_reset'], $csrf)) {
        $error = 'Formularz wygasł. Odśwież stronę i spróbuj ponownie.';
    } elseif (strlen($password) < 8) {
        $error = 'Hasło musi mieć co najmniej 8 znaków.';
    } elseif ($password !== $confirm) {
        $error = 'Podane hasła nie są identyczne.';
    } else {
        try {
            $pdo->beginTransaction();
            $stmt = $pdo->prepare(
                'SELECT t.user_id
                 FROM password_reset_tokens t
                 JOIN uzytkownicy u ON u.id = t.user_id
                 WHERE t.token_hash = ? AND t.expires_at > NOW() AND u.aktywny = 1
                 LIMIT 1 FOR UPDATE'
            );
            $stmt->execute([hash('sha256', $plainToken)]);
            $userId = $stmt->fetchColumn();

            if (!$userId) {
                $pdo->rollBack();
                $error = 'Link resetujący jest nieprawidłowy lub wygasł.';
            } else {
                $pdo->prepare('UPDATE uzytkownicy SET haslo = ? WHERE id = ?')
                    ->execute([password_hash($password, PASSWORD_DEFAULT), (int)$userId]);
                $pdo->prepare('DELETE FROM password_reset_tokens WHERE user_id = ?')
                    ->execute([(int)$userId]);
                $pdo->commit();

                session_regenerate_id(true);
                $_SESSION['reset_password_success'] = true;
                header('Location: login.php');
                exit;
            }
        } catch (PDOException $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }
            error_log('reset_hasla.php: ' . $e->getMessage());
            $error = 'Nie udało się zmienić hasła. Spróbuj ponownie później.';
        }
    }
} else {
    $stmt = $pdo->prepare(
        'SELECT 1 FROM password_reset_tokens t
         JOIN uzytkownicy u ON u.id = t.user_id
         WHERE t.token_hash = ? AND t.expires_at > NOW() AND u.aktywny = 1
         LIMIT 1'
    );
    $stmt->execute([hash('sha256', $plainToken)]);
    if (!$stmt->fetchColumn()) {
        $tokenValid = false;
        $error = 'Link resetujący jest nieprawidłowy lub wygasł.';
    }
}

require_once 'header.php';
?>

<div class="row justify-content-center mt-5">
    <div class="col-md-5">
        <div class="card shadow-sm border-0">
            <div class="card-body p-4">
                <h2 class="text-center mb-4 fw-bold">Ustaw nowe hasło</h2>

                <?php if ($error !== ''): ?>
                    <div class="alert alert-danger" role="alert"><?= htmlspecialchars($error) ?></div>
                <?php endif; ?>

                <?php if ($tokenValid): ?>
                    <form method="post" action="reset_hasla.php">
                        <input type="hidden" name="token" value="<?= htmlspecialchars($plainToken) ?>">
                        <input type="hidden" name="csrf_reset" value="<?= htmlspecialchars($_SESSION['csrf_reset']) ?>">
                        <div class="mb-3">
                            <label for="password" class="form-label">Nowe hasło</label>
                            <input type="password" class="form-control" id="password" name="password" minlength="8" required>
                        </div>
                        <div class="mb-3">
                            <label for="confirm_password" class="form-label">Powtórz nowe hasło</label>
                            <input type="password" class="form-control" id="confirm_password" name="confirm_password" minlength="8" required>
                        </div>
                        <button type="submit" class="btn btn-primary w-100">Zmień hasło</button>
                    </form>
                <?php else: ?>
                    <a class="btn btn-outline-primary w-100" href="zapomniane_haslo.php">Poproś o nowy link</a>
                <?php endif; ?>
            </div>
        </div>
    </div>
</div>

<?php require_once 'footer.php'; ?>
