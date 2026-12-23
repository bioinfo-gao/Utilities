var report = function(){
document.getElementByID("result").innerHTML=
celsius + "\xb0C =" + fahrenheit+ "\xb0F";
};

document.getElementByID("f_to_c").onclick= function(){
   var f = document.getElementByID("temperature").value;
   report((f-32)/1.8, f);
};

document.getElementByID("c_to_f").onclick= function(){
   var c = document.getElementByID("temperature").value;
   report(c, 1.8*c+32);
};
