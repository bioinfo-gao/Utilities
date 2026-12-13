<?php
// Start session management
session_start();
// Create a cart array if needed
if (empty($_SESSION['cart13'])) $_SESSION['cart13'] = array();
    require_once('database.php');
    // Get products for selected category
    $query = "SELECT * FROM products";
    $products = $db->query($query);
	
	// Include cart functions
require_once('cart.php');
?>

<!doctype html>
<html lang="en">
<head>
<title>Blake Smith Hennery</title>
<meta charset="utf-8">
<link rel="stylesheet" href="format2.css">
</head>
<body>
<div id="wrapper">
  <div id="header">
    <h1 id="title" class="title">Blake Smith Hennery</h1>
    </div> <!-- end of logo -->
  <div id="nav">
    <ul>
	 <li><a href="index.html">Home</a></li>
     <li><a href="products.html">Products</a></li>
     <li><a href="order.html"> Place Order</a></li>
     <li><a href="contact.html">Contact</a></li>
     <li><a href="comments.html">Comments</a></li>
     <li><a href="walnut_creek.html">Walnut Creek</a></li>
	</ul> 
   </div> <!-- end of nav -->
  <div id="content"> 
   	<h2> Order Hens/Eggs From Blake Smith Hennery, Ltd.</h2>
            <form action="test1.php" method="post" id="order_form"> 
			<table>
                <tr>
                    <th>Product Name</th>
					<th>Product Code</th>
                    <th class="right">Price($)</th>
					<th>amount</th>
                    <th>&nbsp;</th>
                </tr>
				<?php $i=0; ?>
                <?php foreach ($products as $product) : ?>
                <tr>
                    <td><?php echo $product['productName']; ?></td>
					<td align="right"><?php echo $product['productCode']; ?></td>
                    <td class="right" align="right"><?php echo $product['listPrice']; ?></td>
					<?php  $i++;?>
					<td><input type="number" name="$i"."name"  min="0" step="1"></td>   		
                </tr>
			    <?php endforeach; ?>
			</table>	<br>
		<label for="first_name"> <strong>Type Your First Name: </strong></label>
		<fieldset id="first_name">
			<input type="text" name="first_name"  />
		</fieldset>
		<label for="last_name"> <strong>Type Your Last Name:</strong></label>
		<fieldset id="last_name">
			<input type="text" name="last_name"/>
		</fieldset>
		<label for="phone"> <strong>Type Your phone number (including area code):</strong></label>
		<fieldset id="phone">
			<input type="text" name="phone" />
		</fieldset>
		<label for="Email"> <strong> Type Your Email:</strong></label>
		<fieldset id="Email">
			<input type="text" name="email"/>
		</fieldset>
        <label for="address"> <strong> Please Type Your Addree here:</strong></label>
        <fieldset id="address">
			<textarea name="address" cols="70" rows="4"/></textarea>
		</fieldset>		
			<input type="submit"> <input type="reset">
			</form>
        <div id="footer">Copyright &copy;  Blake Smith Hennery, Ltd. 2012
   </div><!-- end of footer -->
  </div> <!-- end of wrapper -->
</body>
</html>


