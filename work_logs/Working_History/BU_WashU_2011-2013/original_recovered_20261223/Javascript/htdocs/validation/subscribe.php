<html>
<head>
	<meta http-equiv="content-type" content="text/html; charset=utf-8" />
	<title>Subscribe</title>
</head>
<body>

<?php
    if(empty($_POST['first_name'])){
    echo '<p><strong>The first name cannot be blank!</strong></p>';
    } elseif(is_numeric($_POST['first_name'])){
    echo '<p><strong>The first name cannot be numbers!</strong></p>';
    } else{
	echo '<p>Thanks for providing your first name!</p>';
	}
?>

<?php
	if(isset($_POST['email']) && !empty($_POST['email'])){
		$email = $_POST['email'];
		if(is_string($email)){
			$has_at = strpos($email, '@');
			$has_dot = strpos($email, '.');
			if($has_at === false || $has_dot === false){
				echo '<p><strong>Improperly formatted email.</strong></p>';
				exit();
			}
			echo '<p>Thanks for providing Email!';
		}else{
			echo '<p><strong>The email address was invalid.</strong></p>';
			exit();
		}
	}else{
		echo '<p><strong>No email address was provided.</strong></p>';
	}
?>


</body>
</html>