<?php echo "<p>This is the beginning </p>"; echo "<p>and end of the statement.</p>" ;//this is good ?>

<html>
<head>
<title>PHP Test</title>
</head>
<body>
<a href="hello.php"> hello.php</a>
<a href="LiteralTest.php"> LiteralTest.php</a>
<span> <?php echo "<p>This is the beginning </p>"; echo "<p>and end of the statement.</p>" ; ?></span>
<span> <?php echo "<p>This is the beginning </p>";#good echo "<p>and end of the statement.</p>" ; ?></span>
<?php echo "Hello World<br>";
echo "This spans
multiple lines. The newlines will be
output as well<br>";
print "This spansmultiple lines. The newlines will be\noutput as well.";
echo "Escaping characters is done \"Like this\".";
?>
<hr>
<?php
echo "The time is &nbsp  ". date('H:i:s')."<br>"; ?>
and the date is<br>
<?php
echo date('j F Y')."<br>";?>
and the whole time is<br>
<?php
echo date('H:i:s j/F/Y');?>
<?php echo "<p>This is the beginning </p>"; echo "<p>and end of the statement.</p>" ; ?>
<?php
$nf=number_format(123456.9877,2);
echo "<hr>$nf ";
$B1=empty($nf);
if(!$B1){echo '($B1)';}

echo "The time is";
echo "<p>"+ date('H:i:s') +"<p>";
echo " and the date is ";
echo date('j F Y');
?>

<form action="display.php" method="get">
  <label> First name </label>
  <input type="text" name="first_name"><br>
  <label> Last name </label>
  <input type="text" name="last_name"><br>
  <label> &nbsp; </label>
  <input type="submit" value="Sumit your name"><br>
</form>

<a href="display.php?first_name=Joe&last_name=Murach"> displacy Joe Murach name</a>
</body>
</html>