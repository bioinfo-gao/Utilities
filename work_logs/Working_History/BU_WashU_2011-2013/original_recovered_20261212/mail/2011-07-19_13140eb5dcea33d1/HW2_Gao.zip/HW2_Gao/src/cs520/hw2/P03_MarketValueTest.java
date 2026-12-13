package cs520.hw2;
/*
 * Tests processing of company information
 */
 
import javax.swing.JOptionPane;
public class P03_MarketValueTest
{  
   public static void main(String[] args)
   {  
      String name;
      double stockPrice;
      int numberOfShares;
      String input;
      
      //First company
      P02_MartketValue company1 = new P02_MartketValue();
      
      input = JOptionPane.showInputDialog("Enter First Company name");
      name = input;
      company1.setName(name);
         
      input = JOptionPane.showInputDialog("Enter stock price of the company");
      stockPrice = Double.parseDouble(input);
      company1.setStockPrice(stockPrice);
      
      input = JOptionPane.showInputDialog("Enter number of shares");
      numberOfShares = Integer.parseInt(input);
      company1.setNumberOfShares(numberOfShares);
      //print 
      company1.printMarketValue();
      
      //Second company
      P02_MartketValue company2 = new P02_MartketValue();
      
      input = JOptionPane.showInputDialog("Enter Second Company name");
      name = input;
      company2.setName(name);
         
      input = JOptionPane.showInputDialog("Enter stock price of the company");
      stockPrice = Double.parseDouble(input);
      company2.setStockPrice(stockPrice);
      
      input = JOptionPane.showInputDialog("Enter number of shares");
      numberOfShares = Integer.parseInt(input);
      company2.setNumberOfShares(numberOfShares);
      //print
      company2.printMarketValue();
      
      //compare the market value of the two company
      if (company1.getMarketvalue() > company2.getMarketvalue()) {
    	  JOptionPane.showMessageDialog(null,"The market value of " + company1.getName() + " is larger than " + company2.getName() 
    		         + "\n The difference is $" + (company1.getMarketvalue() - company2.getMarketvalue()) );  
      }	else if (company1.getMarketvalue() == company2.getMarketvalue()) {
	    	  JOptionPane.showMessageDialog(null,"The market value of " + company1.getName() + " is the same as " + company2.getName() 
	    		         + "\n The difference is $" + (company1.getMarketvalue() - company2.getMarketvalue()) );  
	  } else {
    	  JOptionPane.showMessageDialog(null,
 		         "The market value of " + company2.getName() + " is larger than " + company1.getName() 
 		         + "\n The difference is $" + (company2.getMarketvalue() - company1.getMarketvalue()) );  
      }
      
   }
}
