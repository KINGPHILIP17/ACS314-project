<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require 'connectjewelery.php';

if (empty($con)) {
    http_response_code(500);
    echo json_encode(["success" => 0, "message" => "Database connection failed"]);
    exit();
}

function getTableColumns($con, $table) {
    $cols = [];
    $res = mysqli_query($con, "SHOW COLUMNS FROM `$table`");
    if ($res) {
        while ($row = mysqli_fetch_assoc($res)) {
            $cols[] = $row['Field'];
        }
    }
    return $cols;
}

function findColumn($columns, $candidates) {
    foreach ($candidates as $candidate) {
        if (in_array($candidate, $columns, true)) {
            return $candidate;
        }
    }
    return null;
}

$input = json_decode(file_get_contents("php://input"), true);
$name = trim($input['name'] ?? '');
$email = trim($input['email'] ?? '');
$phone = trim($input['phone'] ?? '');
$password = trim($input['password'] ?? '');

if (in_array('', [$name, $email, $phone, $password], true)) {
    http_response_code(400);
    echo json_encode(["success" => 0, "message" => "All fields are required"]);
    exit();
}

$userCols = getTableColumns($con, 'users');
$nameCol = findColumn($userCols, ['username', 'name', 'full_name', 'fullname', 'user_name']);
$emailCol = findColumn($userCols, ['email', 'user_email', 'email_address']);
$phoneCol = findColumn($userCols, ['phone', 'phone_number', 'phonenumber', 'user_phone', 'mobile']);
$passCol = findColumn($userCols, ['password', 'user_password', 'pass']);

if (!$passCol) {
    http_response_code(500);
    echo json_encode([
        "success" => 0,
        "message" => "Missing password column in users table: " . implode(", ", $userCols)
    ]);
    exit();
}

if (!$nameCol && !$emailCol) {
    http_response_code(500);
    echo json_encode([
        "success" => 0,
        "message" => "Missing name/email column in users table: " . implode(", ", $userCols)
    ]);
    exit();
}

$checkCol = $emailCol ?? $nameCol;
$checkVal = $emailCol ? $email : $name;

$checkStmt = $con->prepare("SELECT 1 FROM `users` WHERE `$checkCol` = ? LIMIT 1");
$checkStmt->bind_param("s", $checkVal);
$checkStmt->execute();
$checkStmt->store_result();

if ($checkStmt->num_rows > 0) {
    $checkStmt->close();
    http_response_code(409);
    echo json_encode(["success" => 0, "message" => "An account with those details already exists"]);
    exit();
}
$checkStmt->close();

$insCols = [];
$placeholders = [];
$types = "";
$params = [];

if ($nameCol) {
    $insCols[] = "`$nameCol`";
    $placeholders[] = "?";
    $types .= "s";
    $params[] = $name;
}
if ($emailCol) {
    $insCols[] = "`$emailCol`";
    $placeholders[] = "?";
    $types .= "s";
    $params[] = $email;
}
if ($phoneCol) {
    $insCols[] = "`$phoneCol`";
    $placeholders[] = "?";
    $types .= "s";
    $params[] = $phone;
}

$insCols[] = "`$passCol`";
$placeholders[] = "?";
$types .= "s";
$params[] = $password;

$sql = "INSERT INTO `users` (" . implode(", ", $insCols) . ") VALUES (" . implode(", ", $placeholders) . ")";
$stmt = $con->prepare($sql);
$stmt->bind_param($types, ...$params);

if ($stmt->execute()) {
    echo json_encode([
        "success" => 1,
        "message" => "Account registered successfully"
    ]);
} else {
    http_response_code(500);
    echo json_encode([
        "success" => 0,
        "message" => "Registration failed: " . $stmt->error
    ]);
}

$stmt->close();
mysqli_close($con);
?>