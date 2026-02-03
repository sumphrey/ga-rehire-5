<?php
// Check if extension is loaded
if (!extension_loaded('oci8')) {
    die("Error: OCI8 extension is NOT loaded. Check 'php -m'.");
}

echo "OCI8 extension is loaded successfully!<br>";

// Replace with your actual credentials
$user = 'your_username';
$pass = 'your_password';
$connection_string = 'localhost:1521/xe'; // Host:Port/Service_Name

$conn = oci_connect($user, $pass, $connection_string);

if (!$conn) {
    $e = oci_error();
    echo "Connection failed: " . htmlentities($e['message']);
} else {
    echo "Congratulations! You are connected to Oracle.";
    oci_close($conn);
}
?>