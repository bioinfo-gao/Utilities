package databases11;
import java.sql.*;

public class usingOfTheApplication {
		
  	// get the line of Transaction 
	//Use Hashtable or HashMap to do an efficient lookup if a Customer exists or not
	public void processTransaction(String line) {
	
	}
	
  	// get the line of Transaction 
	//Use Hashtable or HashMap to do an efficient lookup if a Customer exists or not
	public double computeRevenue(int day) {
		
		return day;
	}
	
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "cs";
	private static String DB_PASSWORD = "REDACTED";

	public static void main(String[] args) {
		try {
			Class.forName(JDBC_DRIVER);
			Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
			Statement stmt = con.createStatement();
			String sql;
			//Clear old transaction information in memory
			String clearTableStatement = "delete from TRANSACTIONS";
			try {
				stmt.executeUpdate(clearTableStatement);
			}catch (Exception e1)	{
				System.out.println("Clearing old transaction information in memory");
			}
			
			//try to insert new transactions information (check the transaction type and the account holder name)
			sql = "insert into TRANSACTIONS (CustomerId,Transaction_Type,PriceOrDepositAmount) values ('Zhen', 'Deposit','85.69')";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			sql = "insert into TRANSACTIONS (CustomerId,Transaction_Type,PriceOrDepositAmount) values ('TestA', 'Deposit','1800.00')";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			sql = "insert into TRANSACTIONS (CustomerId,Transaction_Type,PriceOrDepositAmount) values ('John', 'Deposit','2895.50')";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			sql = "insert into TRANSACTIONS (CustomerId,Transaction_Type,PriceOrDepositAmount) values ('John', 'Deposit','3899.0')";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			
			
			sql = "insert into TRANSACTIONS (CustomerId,Transaction_Type,StockSymbol, Quantity) " +
					"values ('Zhen', 'Deposit','AAA',26)";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			sql = "insert into TRANSACTIONS (CustomerId,Transaction_Type,StockSymbol, Quantity)" +
					" values ('TestA', 'Deposit','BBB',85,'1800.00')";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			sql = "insert into TRANSACTIONS (CustomerId,Transaction_Type,StockSymbol, Quantity)" +
					" values ('John', 'Deposit','CCC',89.5,'2895.50')";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			sql = "insert into TRANSACTIONS (CustomerId,Transaction_Type,StockSymbol, Quantity) " +
					"values ('John', 'Deposit','DDD',12.5,'3899.0')";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			
			
						
			//fetch transaction information and print it
			System.out.println("Now printting the transactions of this time:\n");
			sql = "Select * from TRANSACTIONS";
			ResultSet rs1 = stmt.executeQuery(sql);
			while (rs1.next())			{
				System.out.printf("Transaction_ID =%2d, CustomerId =%8s, Transaction_Type =%8s, PriceOrDepositAmount = $%9.2f\n",	
					rs1.getInt("Transaction_ID"), rs1.getString("CustomerId"), rs1.getString("Transaction_Type"), rs1.getBigDecimal("PriceOrDepositAmount") );
			}
			System.out.println("\n");
			
			//fetch account information of certain account holder and print it
			System.out.println("Now printting the account balance of account holder--Zhen: \n");
			sql = "Select * from Account where CustomerId='Zhen'";
			ResultSet rs2 = stmt.executeQuery(sql);
			while (rs2.next())			{
				System.out.printf("CustomerId =%8s, Accumulated_Balance = $%9.2f\n",
						rs2.getString("CustomerId"), rs2.getBigDecimal("Accumulated_Balance"));
			}
			System.out.println("\n");
			
			//fetch account information of all account holders and print it
			System.out.println("Now printting the account balance of all account holders: \n");
			sql = "Select * from Account";
			ResultSet rs3 = stmt.executeQuery(sql);
			while (rs3.next())			{
				System.out.printf("CustomerId =%8s, Accumulated_Balance = $%9.2f\n",
						rs3.getString("CustomerId"), rs3.getBigDecimal("Accumulated_Balance"));
			}
			System.out.println("\n");
			
			stmt.close();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
	
	
	
	
}
