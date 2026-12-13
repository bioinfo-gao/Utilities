<html>
<head>
	<meta http-equiv="content-type" content="text/html; charset=utf-8" />
	<title>Contact Information submission</title>
</head>
<body>
<?php 
// validate first name
    if(empty($_POST['first_name'])){
        echo '<p><strong>The first name cannot be blank!</strong></p>';
    } elseif(is_numeric($_POST['first_name'])){
        echo '<p><strong>The first name cannot be numbers!</strong></p>';
    } else{
	    $first_name = $_POST['first_name'];
	    echo '<p>Thanks for providing your first name!</p>';
	}

// validate last name
    if(empty($_POST['last_name'])){
        echo '<p><strong>The last name cannot be blank!</strong></p>';
    } elseif(is_numeric($_POST['last_name'])){
        echo '<p><strong>The last name cannot be numbers!</strong></p>';
    } else{
	    $last_name = $_POST['last_name'];
	    echo '<p>Thanks for providing your last name!</p>';
	}

	// validate a phone number
    if(empty($_POST['phone'])){
        echo '<p><strong>The phone number cannot be blank!</strong></p>';
    } else{
	    $phone = $_POST['phone'];
		if(!preg_match("/^([1])?(-|.)?[0-9]{3}(-|.)?[0-9]{3}(-|.)?[0-9]{4}$/i", $phone) ) {
        echo '<p><strong>Please enter a valid phone number!</strong></p>';
		}else{
	    echo '<p>Thanks for providing your phone number!</p>';
	    }
    }
	
// validate an email address
	if(isset($_POST['email']) && !empty($_POST['email'])){
		$email = $_POST['email'];
		if( !preg_match("/^[_a-z0-9-]+(.[_a-z0-9-]+)*@[a-z0-9-]+(.[a-z0-9-]+)*(.[a-z]{2,3})$/i", $email) ) {
            echo '<p><strong>You have entered an invalid email address</strong></p>';
			exit();
		}else{
			echo '<p>Thanks for providing Email!';
			exit();
		}
	}else{
		echo '<p><strong>No email address was provided.</strong></p>';
	}
	
	// validate Email content
    if(empty($_POST['email_content'])){
        echo '<p><strong>The email content cannot be blank!</strong></p>';
    }
?>
</body>
</html>
