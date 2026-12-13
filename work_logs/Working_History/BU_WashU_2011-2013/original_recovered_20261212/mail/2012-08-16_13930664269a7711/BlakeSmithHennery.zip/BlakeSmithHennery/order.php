<?php
    require_once('database.php');
    // Get category ID
    if(!isset($category_id)) {
        $category_id = $_GET['category_id'];
        if (!isset($category_id)) {
            $category_id = 1;
        }
    }
    // Get name for current category
    $query = "SELECT * FROM categories
              WHERE categoryID = $category_id";
    $category = $db->query($query);
    $category = $category->fetch();
    $category_name = $category['categoryName'];

    // Get all categories
    $query = 'SELECT * FROM categories
              ORDER BY categoryID';
    $categories = $db->query($query);

    // Get products for selected category
    $query = "SELECT * FROM products
              WHERE categoryID = $category_id
              ORDER BY productID";
    $products = $db->query($query);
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
            <form action="delete_product.php" method="post" id="delete_product_form"> 
			<table>
                <tr>
                    <th>Code</th>
                    <th>Name</th>
                    <th class="right">Price</th>
					<th>amount</th>
                    <th>&nbsp;</th>
                </tr>
                <?php foreach ($products as $product) : ?>
                <tr>
                    <td><?php echo $product['productCode']; ?></td>
                    <td><?php echo $product['productName']; ?></td>
                    <td class="right"><?php echo $product['listPrice']; ?></td>
                    <td><input type="number" name="order_number" min="0" step="1"></td>                    
                </tr>
			    <?php endforeach; ?>
			</table>
			<input type="submit"> <input type="reset">
			</form>
        <div id="footer">Copyright &copy;  Blake Smith Hennery, Ltd. 2012
   </div><!-- end of footer -->
  </div> <!-- end of wrapper -->
</body>
</html>


