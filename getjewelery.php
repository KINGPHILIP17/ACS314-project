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
    die(json_encode(["success" => 0, "error" => mysqli_connect_error()]));
}

$flag = [
    'success' => 0,
    'data' => [],
];

if ($res = mysqli_query($con, "SELECT * FROM stock")) {
    $flag['success'] = 1;
    while ($row = mysqli_fetch_assoc($res)) {
        $flag['data'][] = $row;
    }
} else {
    $flag['error'] = mysqli_error($con);
}

echo json_encode($flag);
mysqli_close($con);
?>