<?php
$username = getenv('DB_USER');
$password = getenv('DB_PASS');
// Format: //host:port/service_name
$connection_string = "//" . getenv('DB_HOST') . ":" . getenv('DB_PORT') . "/" . getenv('DB_SERVICE_NAME');

$conn = oci_connect($username, $password, $connection_string);
?>

<h2>ga-rehire - Oracle DB Connection Test</h2>    


<?php




if (!$conn) {
    $e = oci_error();
    trigger_error(htmlentities($e['message'], ENT_QUOTES), E_USER_ERROR);
} else {
    echo "Connected to Oracle Database successfully!";
    oci_close($conn);
}
?>

