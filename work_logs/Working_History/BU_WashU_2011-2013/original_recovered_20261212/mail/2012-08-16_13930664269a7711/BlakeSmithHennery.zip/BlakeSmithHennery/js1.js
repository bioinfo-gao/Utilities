.wrappedElement {
    border: 1px solid red;
    background-color: cyan;
}
img.wrappedElement {
    border-color: brown;
    border-width: 4px;
}
div.wrappedElement {
    padding: 5;
}
$("document").ready(function() {
    $("img").addClass("wrappedElement");
});

$(function(){
    $("#hideButton").click(function (){$("img").hide();});
    $("#showButton").click(function (){$("img").show();});
    $("#evenButton").click(function (){$("img:odd").hide("slow");        
            $("img:even").show("slow");});
    $("#oddButton").click(function (){$("img:even").hide("slow");         
            $("img:odd").show("slow");}); 
 $("#moveLeft").click(function 
            (){$("img:first").insertAfter($("img:last"));});
$("#moveRight").click(function 
            (){$("img:last").insertBefore($("img:first"));});
});
