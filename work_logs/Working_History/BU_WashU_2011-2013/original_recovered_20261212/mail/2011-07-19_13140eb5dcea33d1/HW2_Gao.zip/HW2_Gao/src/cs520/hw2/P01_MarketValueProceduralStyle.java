package cs520.hw2;
/*
  * Procedural Style of company market value
 */
 
import javax.swing.JOptionPane;

public class P01_MarketValueProceduralStyle
{  
   public static void main(String[] args)
   {  
      // Variables for the first company
      String nameOfCompany1;
      double sharePriceOfCompany1;
      int shareNumberOfCompany1;

      //First  company input  
      String input;
      input = JOptionPane.showInputDialog("Enter name of the first company ");
      nameOfCompany1 = input;
      
      input = JOptionPane.showInputDialog("Enter the share price of the first company");
      sharePriceOfCompany1 = Double.parseDouble(input);
      
      input = JOptionPane.showInputDialog("Enter share numbers of the first company");
      shareNumberOfCompany1 = Integer.parseInt(input);
    
      //Computation
      double marketValue1 =  sharePriceOfCompany1* shareNumberOfCompany1;
      //Output result      
      JOptionPane.showMessageDialog(null, "The " + nameOfCompany1 + " has a market value of $" + marketValue1 );  

      // Variables for the second company
      String nameOfCompany2;
      double sharePriceOfCompany2;
      int shareNumberOfCompany2;

      //Second company input  
      input = JOptionPane.showInputDialog("Enter name of the second company");
      nameOfCompany2 = input;
      
      input = JOptionPane.showInputDialog("Enter the share price of the second company");
      sharePriceOfCompany2 = Double.parseDouble(input);
      
      input = JOptionPane.showInputDialog("Enter share numbers of the second company");
      shareNumberOfCompany2 = Integer.parseInt(input);
    
      //Computation
      double marketValue2 =  sharePriceOfCompany2* shareNumberOfCompany2;
      //Output result      
      JOptionPane.showMessageDialog(null, "The " + nameOfCompany2 + " has a market value of $" + marketValue2 );  
      
      //compare the market value
      if (marketValue1 > marketValue2) {
    	  JOptionPane.showMessageDialog(null,"The market value of " + nameOfCompany1 + " is larger than " + nameOfCompany2 
    		         + "\n The difference is $" + (marketValue1-marketValue2) );  
      }	else if (marketValue1 == marketValue2) {
	    	  JOptionPane.showMessageDialog(null,"The market value of " + nameOfCompany1 + " is the same as " + nameOfCompany2 
	    		         + "\n The difference is $" + (marketValue1-marketValue2) );  
	  } else {
    	  JOptionPane.showMessageDialog(null,
 		         "The market value of " + nameOfCompany2 + " is larger than " + nameOfCompany1 
 		         + "\n The difference is $" + (marketValue2-marketValue1) );  
      }
      
   } 
}
