<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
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

// Stock metrics
$stockCols = getTableColumns($con, 'stock');
$sQtyCol = findColumn($stockCols, ['stock_quantity', 'quantity', 'qty']) ?? 'stock_quantity';

$totalProducts = 0;
$totalStockUnits = 0;
$lowStockCount = 0;

if ($res = mysqli_query($con, "SELECT COUNT(*) AS cnt, COALESCE(SUM(`$sQtyCol`), 0) AS units FROM `stock`")) {
    $row = mysqli_fetch_assoc($res);
    $totalProducts = intval($row['cnt']);
    $totalStockUnits = intval($row['units']);
}

if ($res = mysqli_query($con, "SELECT COUNT(*) AS low_cnt FROM `stock` WHERE `$sQtyCol` <= 5")) {
    $row = mysqli_fetch_assoc($res);
    $lowStockCount = intval($row['low_cnt']);
}

// Order & revenue metrics
$orderCols = getTableColumns($con, 'orders');
$oIdCol = findColumn($orderCols, ['order_id', 'orderid', 'id']) ?? $orderCols[0];
$oTotalCol = findColumn($orderCols, ['total_amount', 'total', 'amount', 'order_total', 'total_price', 'grand_total']);
$oStatusCol = findColumn($orderCols, ['status', 'order_status']);
$oDateCol = findColumn($orderCols, ['order_date', 'created_on', 'created_at', 'date']);

$totalOrders = 0;
$totalRevenue = 0.0;

if ($res = mysqli_query($con, "SELECT COUNT(*) AS cnt FROM `orders`")) {
    $row = mysqli_fetch_assoc($res);
    $totalOrders = intval($row['cnt']);
}

if ($oTotalCol) {
    if ($res = mysqli_query($con, "SELECT COALESCE(SUM(`$oTotalCol`), 0) AS rev FROM `orders`")) {
        $row = mysqli_fetch_assoc($res);
        $totalRevenue = floatval($row['rev']);
    }
} else {
    if ($res = mysqli_query($con, "SELECT COALESCE(SUM(quantity * price), 0) AS rev FROM `order_items`")) {
        $row = mysqli_fetch_assoc($res);
        $totalRevenue = floatval($row['rev']);
    }
}

// Latest 5 orders
$recentOrders = [];
if ($res = mysqli_query($con, "SELECT * FROM `orders` ORDER BY `$oIdCol` DESC LIMIT 5")) {
    while ($row = mysqli_fetch_assoc($res)) {
        $recentOrders[] = [
            "order_id" => $row[$oIdCol],
            "total_amount" => $oTotalCol ? floatval($row[$oTotalCol]) : 0,
            "status" => ($oStatusCol && !empty($row[$oStatusCol])) ? $row[$oStatusCol] : "Sold",
            "order_date" => ($oDateCol && !empty($row[$oDateCol])) ? $row[$oDateCol] : "Recent",
        ];
    }
}

echo json_encode([
    "success" => 1,
    "stats" => [
        "total_products" => $totalProducts,
        "total_stock_units" => $totalStockUnits,
        "low_stock_count" => $lowStockCount,
        "total_orders" => $totalOrders,
        "total_revenue" => $totalRevenue,
    ],
    "recent_orders" => $recentOrders,
]);

mysqli_close($con);
?>