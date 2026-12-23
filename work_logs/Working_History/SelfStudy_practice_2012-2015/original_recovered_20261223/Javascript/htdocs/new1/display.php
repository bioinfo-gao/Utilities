<?php 
$first_name=$_GET["first_name"];
$last_name=$_GET["last_name"];
 ?>
 
<html>
<head>
<title>PHP Test for display</title>
</head>
<body>
<span> <?php echo "<p>This is the beginning First Name is : ". $first_name. "</p>"; ?></span>
<span> <?php echo "<p>This is the Last Name is : ". $last_name. "</p>"; ?></span>
<hr>
<span> <?php echo "<p>This is the beginning First Name is :  $first_name </p>"; ?></span>
<span> <?php echo "<p>This is the Last Name is :  $last_name </p>"; ?></span>
</body>
</html>

