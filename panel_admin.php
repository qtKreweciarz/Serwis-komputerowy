<?php
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}
require_once 'db.php';

// 1. BEZPIECZEŃSTWO: Kontrola sesji i ról
if (!isset($_SESSION['uzytkownik_id']) || ($_SESSION['rola'] ?? '') !== 'admin') {
    header("Location: login.php");
    exit();
}

$currentAdminId = (int)$_SESSION['uzytkownik_id'];
$adminCheck = $pdo->prepare(
    "SELECT 1 FROM uzytkownicy WHERE id = ? AND rola = 'admin' AND aktywny = 1"
);
$adminCheck->execute([$currentAdminId]);
if (!$adminCheck->fetchColumn()) {
    $_SESSION = [];
    session_destroy();
    header('Location: login.php');
    exit;
}

if (empty($_SESSION['csrf_admin_users'])) {
    $_SESSION['csrf_admin_users'] = bin2hex(random_bytes(32));
}
$csrfToken = $_SESSION['csrf_admin_users'];

$message = "";
$error = "";

// Określenie aktywnej zakładki na podstawie URL
$activeTab = $_GET['tab'] ?? 'reservations';
$przekierowania = [
    'reservations' => 'admin_rezerwacje.php',
    'employees'    => 'admin_pracownicy.php',
    'services'     => 'admin_uslugi.php',
];
if (is_string($activeTab) && isset($przekierowania[$activeTab])) {
    header('Location: ' . $przekierowania[$activeTab]);
    exit();
}
$activeTab = 'users';

// Obsługa zmian użytkowników wyłącznie przez POST z tokenem CSRF.
if ($_SERVER['REQUEST_METHOD'] === 'POST' && (isset($_POST['user_action']) || isset($_POST['update_user']))) {
    $postedToken = $_POST['csrf_admin_users'] ?? '';
    if (!is_string($postedToken) || !hash_equals($csrfToken, $postedToken)) {
        $error = 'Nieprawidłowy token bezpieczeństwa. Odśwież stronę i spróbuj ponownie.';
    } else {
        $targetUserId = filter_var($_POST['user_id'] ?? null, FILTER_VALIDATE_INT);
        $targetUserId = $targetUserId === false ? 0 : (int)$targetUserId;
        $targetStmt = $pdo->prepare('SELECT id, rola FROM uzytkownicy WHERE id = ?');
        $targetStmt->execute([$targetUserId]);
        $targetUser = $targetStmt->fetch();

        if (!$targetUser || $targetUser['rola'] === 'admin') {
            $error = 'Nie znaleziono użytkownika albo operacja na koncie administratora jest niedozwolona.';
        } elseif (isset($_POST['user_action'])) {
            $action = is_string($_POST['user_action']) ? $_POST['user_action'] : '';
            if ($action === 'activate' || $action === 'deactivate') {
                $active = $action === 'activate' ? 1 : 0;
                $pdo->prepare('UPDATE uzytkownicy SET aktywny = ? WHERE id = ?')
                    ->execute([$active, $targetUserId]);
                $message = $active ? 'Konto zostało aktywowane.' : 'Konto zostało zablokowane.';
            } elseif ($action === 'delete') {
                $staffStmt = $pdo->prepare('SELECT id FROM pracownicy WHERE uzytkownik_id = ?');
                $staffStmt->execute([$targetUserId]);
                $staffId = $staffStmt->fetchColumn();

                $references = $pdo->prepare(
                    'SELECT
                        (SELECT COUNT(*) FROM rezerwacje WHERE klient_id = ?)
                        + (SELECT COUNT(*) FROM historia_statusow_rezerwacji WHERE zmienione_przez = ?)
                        + (SELECT COUNT(*) FROM rezerwacje WHERE pracownik_id = ?)'
                );
                $references->execute([$targetUserId, $targetUserId, (int)$staffId]);

                if ((int)$references->fetchColumn() > 0) {
                    $error = 'Nie można usunąć użytkownika powiązanego z rezerwacjami lub historią. Zablokuj konto zamiast je usuwać.';
                } else {
                    $pdo->beginTransaction();
                    if ($staffId) {
                        $pdo->prepare('DELETE FROM pracownicy_uslugi WHERE pracownik_id = ?')->execute([(int)$staffId]);
                        $pdo->prepare('DELETE FROM dostepnosc_pracownikow WHERE pracownik_id = ?')->execute([(int)$staffId]);
                        $pdo->prepare('DELETE FROM urlopy_pracownikow WHERE pracownik_id = ?')->execute([(int)$staffId]);
                        $pdo->prepare('DELETE FROM pracownicy WHERE id = ?')->execute([(int)$staffId]);
                    }
                    $pdo->prepare('DELETE FROM uzytkownicy WHERE id = ?')->execute([$targetUserId]);
                    $pdo->commit();
                    $message = 'Użytkownik został usunięty.';
                }
            } else {
                $error = 'Nieznana operacja użytkownika.';
            }
        } else {
            $imie = trim(is_string($_POST['imie'] ?? null) ? $_POST['imie'] : '');
            $nazwisko = trim(is_string($_POST['nazwisko'] ?? null) ? $_POST['nazwisko'] : '');
            $email = strtolower(trim(is_string($_POST['email'] ?? null) ? $_POST['email'] : ''));
            $telefon = trim(is_string($_POST['telefon'] ?? null) ? $_POST['telefon'] : '');
            $rola = is_string($_POST['rola'] ?? null) ? $_POST['rola'] : '';
            $noweHaslo = is_string($_POST['nowe_haslo'] ?? null) ? $_POST['nowe_haslo'] : '';
            $telefonBaza = null;
            $błędy = [];

            if (!preg_match("/^\\p{L}[\\p{L} '\\-]{1,49}$/u", $imie) ||
                !preg_match("/^\\p{L}[\\p{L} '\\-]{1,49}$/u", $nazwisko)) {
                $błędy[] = 'Podaj poprawne imię i nazwisko (2–50 znaków).';
            }
            if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 100) {
                $błędy[] = 'Podaj poprawny adres e-mail (maksymalnie 100 znaków).';
            }
            if (!in_array($rola, ['klient', 'pracownik'], true)) {
                $błędy[] = 'Nieprawidłowa rola użytkownika.';
            }
            if ($noweHaslo !== '' && strlen($noweHaslo) < 8) {
                $błędy[] = 'Nowe hasło musi mieć co najmniej 8 znaków.';
            }
            if ($telefon !== '') {
                $telefonBaza = str_replace([' ', '-'], '', $telefon);
                if (!preg_match('/^(\\+48)?[0-9]{9}$/', $telefonBaza)) {
                    $błędy[] = 'Podaj poprawny numer telefonu.';
                }
            }

            if ($błędy) {
                $error = implode(' ', $błędy);
            } else {
                try {
                    $pdo->beginTransaction();
                    $lockedStmt = $pdo->prepare('SELECT rola FROM uzytkownicy WHERE id = ? FOR UPDATE');
                    $lockedStmt->execute([$targetUserId]);
                    $oldRole = $lockedStmt->fetchColumn();

                    if (!$oldRole || $oldRole === 'admin') {
                        throw new RuntimeException('Nie można edytować konta administratora.');
                    }

                    if ($oldRole === 'pracownik' && $rola === 'klient') {
                        $staffStmt = $pdo->prepare('SELECT id FROM pracownicy WHERE uzytkownik_id = ?');
                        $staffStmt->execute([$targetUserId]);
                        $staffId = $staffStmt->fetchColumn();
                        if ($staffId) {
                            $bookings = $pdo->prepare('SELECT COUNT(*) FROM rezerwacje WHERE pracownik_id = ?');
                            $bookings->execute([(int)$staffId]);
                            if ((int)$bookings->fetchColumn() > 0) {
                                throw new RuntimeException('Pracownik ma historię rezerwacji; zamiast zmiany roli dezaktywuj jego konto.');
                            }
                            $pdo->prepare('DELETE FROM pracownicy_uslugi WHERE pracownik_id = ?')->execute([(int)$staffId]);
                            $pdo->prepare('DELETE FROM dostepnosc_pracownikow WHERE pracownik_id = ?')->execute([(int)$staffId]);
                            $pdo->prepare('DELETE FROM urlopy_pracownikow WHERE pracownik_id = ?')->execute([(int)$staffId]);
                            $pdo->prepare('DELETE FROM pracownicy WHERE id = ?')->execute([(int)$staffId]);
                        }
                    }

                    $sql = 'UPDATE uzytkownicy SET imie = ?, nazwisko = ?, email = ?, telefon = ?, rola = ?';
                    $params = [$imie, $nazwisko, $email, $telefonBaza, $rola];
                    if ($noweHaslo !== '') {
                        $sql .= ', haslo = ?';
                        $params[] = password_hash($noweHaslo, PASSWORD_DEFAULT);
                    }
                    $sql .= ' WHERE id = ?';
                    $params[] = $targetUserId;
                    $pdo->prepare($sql)->execute($params);

                    if ($rola === 'pracownik' && $oldRole !== 'pracownik') {
                        $pdo->prepare(
                            "INSERT INTO pracownicy (uzytkownik_id, opis, aktywny)
                             VALUES (?, 'Technik / Pracownik serwisu', 1)"
                        )->execute([$targetUserId]);
                    }

                    $pdo->commit();
                    $message = 'Dane użytkownika zostały zaktualizowane.';
                } catch (Throwable $e) {
                    if ($pdo->inTransaction()) {
                        $pdo->rollBack();
                    }
                    if ($e instanceof PDOException) {
                        error_log('panel_admin.php: ' . $e->getMessage());
                        $error = (string)($e->errorInfo[1] ?? '') === '1062'
                            ? 'Ten adres e-mail jest już używany.'
                            : 'Nie udało się zaktualizować użytkownika.';
                    } else {
                        $error = $e->getMessage();
                    }
                }
            }
        }
    }

    header('Location: panel_admin.php?tab=users&msg=' . urlencode($message) . '&err=' . urlencode($error));
    exit();
}

// 4-6. Pracownicy i rezerwacje są obsługiwane w osobnych stronach: admin_pracownicy.php i admin_rezerwacje.php

// Komunikaty z URL
if (isset($_GET['msg'])) $message = $_GET['msg'];
if (isset($_GET['err'])) $error = $_GET['err'];

// Statystyki
$countClients = $pdo->query("SELECT COUNT(*) FROM uzytkownicy WHERE rola = 'klient'")->fetchColumn();
$countEmployees = $pdo->query("SELECT COUNT(*) FROM uzytkownicy WHERE rola = 'pracownik'")->fetchColumn();
$countServices = $pdo->query("SELECT COUNT(*) FROM uslugi")->fetchColumn();
$countReservations = $pdo->query("SELECT COUNT(*) FROM rezerwacje")->fetchColumn();

// Pobieranie danych
$users = $pdo->query("SELECT * FROM uzytkownicy ORDER BY id DESC")->fetchAll();


require_once 'header.php';
?>

<div class="container my-4">
    <div class="mb-3">
        <h2>Panel Administratora</h2>
    </div>
    <hr>

    <?php if ($message): ?>
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <?= htmlspecialchars($message) ?>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <?php endif; ?>
    <?php if ($error): ?>
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <?= htmlspecialchars($error) ?>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <?php endif; ?>

    <!-- STATYSTYKI -->
    <div class="row text-center mb-4">
        <div class="col-md-3 mb-2">
            <div class="card bg-primary text-white p-2">
                <small>Klienci</small>
                <div class="fs-4 fw-bold"><?= $countClients ?></div>
            </div>
        </div>
        <div class="col-md-3 mb-2">
            <div class="card bg-secondary text-white p-2">
                <small>Pracownicy</small>
                <div class="fs-4 fw-bold"><?= $countEmployees ?></div>
            </div>
        </div>
        <div class="col-md-3 mb-2">
            <div class="card bg-info text-white p-2">
                <small>Usługi</small>
                <div class="fs-4 fw-bold"><?= $countServices ?></div>
            </div>
        </div>
        <div class="col-md-3 mb-2">
            <div class="card bg-dark text-white p-2">
                <small>Rezerwacje</small>
                <div class="fs-4 fw-bold"><?= $countReservations ?></div>
            </div>
        </div>
    </div>

    <!-- NAWIGACJA W ZAKŁADKACH -->
    <ul class="nav nav-tabs nav-fill mb-4" id="adminTabs" role="tablist">
        <li class="nav-item" role="presentation">
            <a class="nav-link fw-bold" href="admin_rezerwacje.php">📅 Rezerwacje</a>
        </li>
        <li class="nav-item" role="presentation">
            <button class="nav-link <?= $activeTab === 'users' ? 'active' : '' ?> fw-bold" id="users-tab" data-bs-toggle="tab" data-bs-target="#tab-users" type="button" role="tab">👥 Użytkownicy</button>
        </li>
        <li class="nav-item" role="presentation">
            <a class="nav-link fw-bold" href="admin_uslugi.php">🛠️ Usługi</a>
        </li>
        <li class="nav-item" role="presentation">
            <a class="nav-link fw-bold" href="admin_kategorie.php">🗂️ Kategorie</a>
        </li>
        <li class="nav-item" role="presentation">
            <a class="nav-link fw-bold" href="admin_pracownicy.php">👨‍🔧 Pracownicy</a>
        </li>
    </ul>

    <div class="tab-content" id="adminTabsContent">
        
        <!-- ZAKŁADKA 2: UŻYTKOWNICY -->
        <div class="tab-pane fade <?= $activeTab === 'users' ? 'show active' : '' ?>" id="tab-users" role="tabpanel">
            <h4 class="mb-3">Zarządzanie kontami użytkowników</h4>
            <div class="table-responsive">
                <table class="table table-hover align-middle">
                    <thead class="table-dark">
                        <tr>
                            <th>ID</th><th>Imię i Nazwisko</th><th>E-mail</th><th>Rola</th><th>Status</th><th>Akcje</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($users as $u): ?>
                            <tr>
                                <td><?= $u['id'] ?></td>
                                <td><?= htmlspecialchars($u['imie'] . ' ' . $u['nazwisko']) ?></td>
                                <td><?= htmlspecialchars($u['email']) ?></td>
                                <td><span class="badge bg-dark"><?= $u['rola'] ?></span></td>
                                <td>
                                    <?= $u['aktywny'] ? '<span class="badge bg-success">Aktywny</span>' : '<span class="badge bg-danger">Zablokowany</span>' ?>
                                </td>
                                <td>
                                    <?php if ($u['rola'] === 'admin'): ?>
                                        <span class="badge bg-warning text-dark">Ochrona Admina</span>
                                    <?php else: ?>
                                        <button class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#editUserModal<?= $u['id'] ?>">Edytuj</button>

                                        <?php if ($u['aktywny']): ?>
                                            <form method="post" action="panel_admin.php?tab=users" class="d-inline">
                                                <input type="hidden" name="csrf_admin_users" value="<?= htmlspecialchars($csrfToken) ?>">
                                                <input type="hidden" name="user_id" value="<?= (int)$u['id'] ?>">
                                                <input type="hidden" name="user_action" value="deactivate">
                                                <button type="submit" class="btn btn-sm btn-outline-warning">Zablokuj</button>
                                            </form>
                                        <?php else: ?>
                                            <form method="post" action="panel_admin.php?tab=users" class="d-inline">
                                                <input type="hidden" name="csrf_admin_users" value="<?= htmlspecialchars($csrfToken) ?>">
                                                <input type="hidden" name="user_id" value="<?= (int)$u['id'] ?>">
                                                <input type="hidden" name="user_action" value="activate">
                                                <button type="submit" class="btn btn-sm btn-outline-success">Aktywuj</button>
                                            </form>
                                        <?php endif; ?>
                                        <form method="post" action="panel_admin.php?tab=users" class="d-inline" onsubmit="return confirm('Usunąć konto użytkownika?')">
                                            <input type="hidden" name="csrf_admin_users" value="<?= htmlspecialchars($csrfToken) ?>">
                                            <input type="hidden" name="user_id" value="<?= (int)$u['id'] ?>">
                                            <input type="hidden" name="user_action" value="delete">
                                            <button type="submit" class="btn btn-sm btn-outline-danger">Usuń</button>
                                        </form>
                                    <?php endif; ?>
                                </td>
                            </tr>

                            <!-- MODAL EDYCJI UŻYTKOWNIKA -->
                            <?php if ($u['rola'] !== 'admin'): ?>
                            <div class="modal fade" id="editUserModal<?= $u['id'] ?>" tabindex="-1">
                                <div class="modal-dialog">
                                    <div class="modal-content">
                                        <form method="post" action="panel_admin.php?tab=users">
                                            <input type="hidden" name="csrf_admin_users" value="<?= htmlspecialchars($csrfToken) ?>">
                                            <div class="modal-header">
                                                <h5 class="modal-title">Edycja użytkownika: #<?= $u['id'] ?></h5>
                                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                            </div>
                                            <div class="modal-body">
                                                <input type="hidden" name="user_id" value="<?= $u['id'] ?>">
                                                <div class="mb-2">
                                                    <label class="form-label">Imię</label>
                                                    <input type="text" name="imie" class="form-control" value="<?= htmlspecialchars($u['imie']) ?>" required>
                                                </div>
                                                <div class="mb-2">
                                                    <label class="form-label">Nazwisko</label>
                                                    <input type="text" name="nazwisko" class="form-control" value="<?= htmlspecialchars($u['nazwisko']) ?>" required>
                                                </div>
                                                <div class="mb-2">
                                                    <label class="form-label">E-mail</label>
                                                    <input type="email" name="email" class="form-control" value="<?= htmlspecialchars($u['email']) ?>" required>
                                                </div>
                                                <div class="mb-2">
                                                    <label class="form-label">Telefon</label>
                                                    <input type="text" name="telefon" class="form-control" value="<?= htmlspecialchars($u['telefon'] ?? '') ?>">
                                                </div>
                                                <div class="mb-2">
                                                    <label class="form-label">Rola</label>
                                                    <select name="rola" class="form-select">
                                                        <option value="klient" <?= $u['rola'] === 'klient' ? 'selected' : '' ?>>klient</option>
                                                        <option value="pracownik" <?= $u['rola'] === 'pracownik' ? 'selected' : '' ?>>pracownik</option>
                                                    </select>
                                                </div>
                                                <div class="mb-2">
                                                    <label class="form-label">Nowe hasło (zostaw puste, aby nie zmieniać)</label>
                                                    <input type="password" name="nowe_haslo" class="form-control" placeholder="Wpisz nowe hasło...">
                                                </div>
                                            </div>
                                            <div class="modal-footer">
                                                <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Anuluj</button>
                                                <button type="submit" name="update_user" class="btn btn-primary btn-sm">Zapisz zmiany</button>
                                            </div>
                                        </form>
                                    </div>
                                </div>
                            </div>
                            <?php endif; ?>

                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>

    </div>
</div>

<?php require_once 'footer.php'; ?>