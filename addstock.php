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

if (!isset($con) || !$con) {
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
$name = trim($input['stock_name'] ?? '');
$price = floatval($input['stock_price'] ?? 0);
$quantity = intval($input['stock_quantity'] ?? 0);
$image = trim($input['stock_image'] ?? '');

if ($name === '' || $price <= 0 || $quantity < 0) {
    http_response_code(400);
    echo json_encode(["success" => 0, "message" => "Enter a valid name, price, and quantity"]);
    exit();
}

$stockCols = getTableColumns($con, 'stock');
$nameCol = findColumn($stockCols, ['stock_name', 'name', 'product_name']);
$priceCol = findColumn($stockCols, ['stock_price', 'price', 'unit_price']);
$qtyCol = findColumn($stockCols, ['stock_quantity', 'quantity', 'qty']);
$imgCol = findColumn($stockCols, ['stock_image', 'image', 'photo', 'jewelery_image']);

if (!$nameCol || !$priceCol || !$qtyCol) {
    http_response_code(500);
    echo json_encode(["success" => 0, "message" => "Missing required columns in stock table"]);
    exit();
}

if ($imgCol) {
    $stmt = $con->prepare("INSERT INTO `stock` (`$nameCol`, `$priceCol`, `$qtyCol`, `$imgCol`) VALUES (?, ?, ?, ?)");
    $stmt->bind_param("sdis", $name, $price, $quantity, $image);
} else {
    $stmt = $con->prepare("INSERT INTO `stock` (`$nameCol`, `$priceCol`, `$qtyCol`) VALUES (?, ?, ?)");
    $stmt->bind_param("sdi", $name, $price, $quantity);
}

if ($stmt->execute()) {
    echo json_encode([
        "success" => 1,
        "message" => "$name added to stock"
    ]);
} else {
    http_response_code(500);
    echo json_encode([
        "success" => 0,
        "message" => "Failed to add stock: " . $stmt->error
    ]);
}

$stmt->close();
mysqli_close($con);
?>