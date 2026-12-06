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

$input = json_decode(file_get_contents("php://input"), true);
$userid = intval($input['userid'] ?? $_GET['userid'] ?? 0);

$orderCols = getTableColumns($con, 'orders');
$oIdCol = findColumn($orderCols, ['order_id', 'orderid', 'id']) ?? $orderCols[0];
$oUserCol = findColumn($orderCols, ['userid', 'user_id', 'customer_id']);
$oTotalCol = findColumn($orderCols, ['total_amount', 'total', 'amount', 'order_total', 'total_price', 'grand_total']);
$oStatusCol = findColumn($orderCols, ['status', 'order_status']);
$oDateCol = findColumn($orderCols, ['order_date', 'created_on', 'created_at', 'date']);

// Fetch purchased item names per user from order_items + stock
$stockCols = getTableColumns($con, 'stock');
$sIdCol = findColumn($stockCols, ['stock_id', 'stockid', 'product_id', 'id']);
$sNameCol = findColumn($stockCols, ['stock_name', 'name', 'product_name']);

$recentItemNames = [];
if ($sIdCol && $sNameCol) {
    $itemQuery = "SELECT oi.userid, oi.quantity, s.`$sNameCol` AS item_name
                  FROM `order_items` oi
                  LEFT JOIN `stock` s ON oi.product_id = s.`$sIdCol`
                  ORDER BY oi.orderitem_id DESC";
    if ($itemRes = mysqli_query($con, $itemQuery)) {
        while ($r = mysqli_fetch_assoc($itemRes)) {
            $uid = intval($r['userid']);
            $label = ($r['item_name'] ?? 'Jewelery Item') . " (x" . intval($r['quantity']) . ")";
            $recentItemNames[$uid][] = $label;
        }
    }
}

$sql = "SELECT * FROM `orders`";
if ($userid > 0 && $oUserCol) {
    $sql .= " WHERE `$oUserCol` = $userid";
}
$sql .= " ORDER BY `$oIdCol` DESC";

$orders = [];
if ($res = mysqli_query($con, $sql)) {
    while ($row = mysqli_fetch_assoc($res)) {
        $uid = $oUserCol ? intval($row[$oUserCol]) : 0;
        $orderId = $row[$oIdCol];
        $itemSummary = !empty($recentItemNames[$uid])
            ? implode(", ", array_slice($recentItemNames[$uid], 0, 3))
            : "Jewelery Order #$orderId";

        $orders[] = [
            "order_id" => $orderId,
            "userid" => $uid,
            "item_name" => $itemSummary,
            "total_amount" => $oTotalCol ? floatval($row[$oTotalCol]) : 0,
            "status" => ($oStatusCol && !empty($row[$oStatusCol])) ? $row[$oStatusCol] : "Sold",
            "order_date" => ($oDateCol && !empty($row[$oDateCol])) ? $row[$oDateCol] : "Recent",
        ];
    }
}

echo json_encode([
    "success" => 1,
    "data" => $orders
]);

mysqli_close($con);
?>