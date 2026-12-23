package databases12;
import java.sql.*;
import java.util.ArrayList;
import java.util.Collection;

public class Account {
	String CustomerName;
	int CustomerId;
	double InitialDeposit;
	
	public Account(String CustomerName, int CustomerId , double InitialDeposit){
		this.CustomerName = CustomerName;
		this.CustomerName = CustomerName;
		this.InitialDeposit = InitialDeposit;
	}
	// get and set name

	public void setName(String name){ 
	    this.CustomerName = name;   
	}
	public String getName()	{
	    return CustomerName;
	}
	
	//check if the customer has that many shares of that stock to sell.  
	public boolean isValidSell (double quantity, double stockPrice) {
		
		
		return false;	
	}  
	
	//check if enough funds are available to buy
	public boolean isValidbuy (double quantity, double stockPrice) {
		return false;
        
	}
	
	public void buy(String stockSymbol, double quantity, int day) {
		
	}
    
    public void sell(String stockSymbol, double quantity, int day) {
		
	}
    
    public void deposit(String stockSymbol, double quantity, int day) {
		
	}
    
    public double getCashValue(int day) {
    	
  		return 1;
  	}
    
    public double getStockValue(int day) {
    	
		return 1;
	}
    
    
}
