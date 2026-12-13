<?php
    $dsn = 'mysql:host=localhost;dbname=my_guitar_shop1';
    $username = 'mgs_user';
    $password = 'REDACTED';

    try {
        $db = new PDO($dsn, $username, $password);
		echo '<p> You have connected to the database successfully! </p>';
    } catch (PDOException $e) {
        $error_message = $e->getMessage();
        include('database_error.php');
        exit();
    }
?>