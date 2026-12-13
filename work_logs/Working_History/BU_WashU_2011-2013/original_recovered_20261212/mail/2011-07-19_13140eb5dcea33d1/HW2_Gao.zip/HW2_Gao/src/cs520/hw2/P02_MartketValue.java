package cs520.hw2;
/**
 * Defines Company Market Value class
 */
 
import javax.swing.JOptionPane;
public class P02_MartketValue
{     
   //Company data
   private String 	name;   
   private double 	stockPrice;
   private int 		numberOfShares;
      
   //setter methods change the field values
   public void setName(String input)
   { 
      name = input;     
   }
   public void setStockPrice(double value)
   {
      stockPrice = value;
   }
   public void setNumberOfShares(int number)
   {
      numberOfShares = number;
   }
         
   //getter methods  
   public String getName()
   {
      return name;
   }
   public double getStockPrice()
   {
      return stockPrice;
   }    
      public double getNumberOfShares()
   {
      return numberOfShares;
   }  
      
   //methods get market value
   public double getMarketvalue()
   {
      return numberOfShares*stockPrice;
   }
   //methods print market value
   public void printMarketValue()
   {
      JOptionPane.showMessageDialog(null,
         "The " + getName() + " has the market value of $ " + getMarketvalue());  
   }
}