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
$userid = intval($input['userid'] ?? 1);
$total_amount = floatval($input['total_amount'] ?? 0);
$items = $input['items'] ?? [];

if (empty($items)) {
    http_response_code(400);
    echo json_encode(["success" => 0, "message" => "Your cart is empty"]);
    exit();
}

mysqli_begin_transaction($con);

try {
    // 1. Insert into orders
    $orderCols = getTableColumns($con, 'orders');
    $oUserCol = findColumn($orderCols, ['userid', 'user_id', 'customer_id']);
    $oTotalCol = findColumn($orderCols, ['total_amount', 'total', 'amount', 'order_total', 'total_price', 'grand_total']);
    $oStatusCol = findColumn($orderCols, ['status', 'order_status']);
    $oDateCol = findColumn($orderCols, ['order_date', 'created_on', 'created_at', 'date']);

    $insCols = [];
    $insVals = [];
    $types = "";
    $params = [];

    if ($oUserCol) {
        $insCols[] = "`$oUserCol`";
        $insVals[] = "?";
        $types .= "i";
        $params[] = $userid;
    }
    if ($oTotalCol) {
        $insCols[] = "`$oTotalCol`";
        $insVals[] = "?";
        $types .= "d";
        $params[] = $total_amount;
    }
    if ($oStatusCol) {
        $insCols[] = "`$oStatusCol`";
        $insVals[] = "?";
        $types .= "s";
        $params[] = "Sold";
    }
    if ($oDateCol) {
        $insCols[] = "`$oDateCol`";
        $insVals[] = "NOW()";
    }

    if (empty($insCols)) {
        throw new Exception("No matching columns in orders table: " . implode(", ", $orderCols));
    }

    $sqlOrder = "INSERT INTO `orders` (" . implode(", ", $insCols) . ") VALUES (" . implode(", ", $insVals) . ")";
    $stmt = $con->prepare($sqlOrder);
    if (!empty($params)) {
        $stmt->bind_param($types, ...$params);
    }
    $stmt->execute();
    $order_id = $con->insert_id;
    $stmt->close();

    // 2. Insert each cart item into order_items (matches userid + product_id schema)
    $oiCols = getTableColumns($con, 'order_items');
    $oiOrderCol = findColumn($oiCols, ['order_id', 'orderid']);
    $oiUserCol = findColumn($oiCols, ['userid', 'user_id', 'customer_id']);
    $oiStockCol = findColumn($oiCols, ['product_id', 'stock_id', 'stockid', 'item_id', 'jewelery_id']);
    $oiQtyCol = findColumn($oiCols, ['quantity', 'qty', 'order_quantity', 'stock_quantity']);
    $oiPriceCol = findColumn($oiCols, ['price', 'unit_price', 'stock_price', 'amount', 'item_price', 'subtotal']);

    if (!$oiStockCol || !$oiQtyCol || (!$oiOrderCol && !$oiUserCol)) {
        throw new Exception("Missing required columns in order_items: " . implode(", ", $oiCols));
    }

    $itemInsCols = [];
    $itemPlaceholders = [];
    $itemTypes = "";

    if ($oiOrderCol) {
        $itemInsCols[] = "`$oiOrderCol`";
        $itemPlaceholders[] = "?";
        $itemTypes .= "i";
    }
    if ($oiUserCol) {
        $itemInsCols[] = "`$oiUserCol`";
        $itemPlaceholders[] = "?";
        $itemTypes .= "i";
    }

    $itemInsCols[] = "`$oiStockCol`";
    $itemPlaceholders[] = "?";
    $itemTypes .= "i";

    $itemInsCols[] = "`$oiQtyCol`";
    $itemPlaceholders[] = "?";
    $itemTypes .= "i";

    if ($oiPriceCol) {
        $itemInsCols[] = "`$oiPriceCol`";
        $itemPlaceholders[] = "?";
        $itemTypes .= "d";
    }

    $sqlItem = "INSERT INTO `order_items` (" . implode(", ", $itemInsCols) . ") VALUES (" . implode(", ", $itemPlaceholders) . ")";
    $itemStmt = $con->prepare($sqlItem);

    // 3. Deduct purchased quantity from stock
    $stockCols = getTableColumns($con, 'stock');
    $sIdCol = findColumn($stockCols, ['stock_id', 'stockid', 'product_id', 'id']);
    $sQtyCol = findColumn($stockCols, ['stock_quantity', 'quantity', 'qty']);
    $stockStmt = ($sIdCol && $sQtyCol)
        ? $con->prepare("UPDATE `stock` SET `$sQtyCol` = `$sQtyCol` - ? WHERE `$sIdCol` = ? AND `$sQtyCol` >= ?")
        : null;

    foreach ($items as $item) {
        $stock_id = intval($item['stock_id']);
        $qty = intval($item['quantity']);
        $price = floatval($item['price']);

        $itemParams = [];
        if ($oiOrderCol) {
            $itemParams[] = $order_id;
        }
        if ($oiUserCol) {
            $itemParams[] = $userid;
        }
        $itemParams[] = $stock_id;
        $itemParams[] = $qty;
        if ($oiPriceCol) {
            $itemParams[] = in_array($oiPriceCol, ['subtotal', 'total', 'amount'], true) ? ($price * $qty) : $price;
        }

        $itemStmt->bind_param($itemTypes, ...$itemParams);
        $itemStmt->execute();

        if ($stockStmt) {
            $stockStmt->bind_param("iii", $qty, $stock_id, $qty);
            $stockStmt->execute();
        }
    }

    $itemStmt->close();
    if ($stockStmt) {
        $stockStmt->close();
    }

    mysqli_commit($con);

    echo json_encode([
        "success" => 1,
        "message" => "Order #$order_id placed successfully",
        "order_id" => $order_id
    ]);
} catch (Exception $e) {
    mysqli_rollback($con);
    http_response_code(500);
    echo json_encode([
        "success" => 0,
        "message" => "Checkout failed: " . $e->getMessage()
    ]);
}

mysqli_close($con);
?>