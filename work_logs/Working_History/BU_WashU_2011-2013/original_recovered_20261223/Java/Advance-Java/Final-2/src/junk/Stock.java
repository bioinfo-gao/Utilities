package junk;
import java.sql.*;

public class Stock {
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "cs";
	private static String DB_PASSWORD = "REDACTED";

	public static void main(String[] args) {
		try {
			Class.forName(JDBC_DRIVER);
			Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
			Statement stmt = con.createStatement();
			//drop the StockQuotes table if it exist already.
			String sqlDropStatement = "DROP TABLE StockQuotes";
			try {
				stmt.executeUpdate(sqlDropStatement);
			}catch (Exception e1)	{
				System.out.println("Trying to drop StockQuotes Table...");
			}
			
			//create the StockQuotes table
			String sqlCreateStatement = "CREATE TABLE StockQuotes " + "(S1 varchar(16) primary key, " +
					" CurrentStockPrice  decimal(6, 2))ENGINE=INNODB";
			stmt.executeUpdate(sqlCreateStatement);
						
			//insert the StockQuotes holder information with initial balance  
			String sql = "insert into StockQuotes (S1, CurrentStockPrice) " +
					"values ('AAA', '0.00')";
			stmt.executeUpdate(sql);
			sql = "insert into StockQuotes (S1,  CurrentStockPrice) " +
					"values ('BBB', '18.00')";
			stmt.executeUpdate(sql);
			sql = "insert into StockQuotes (S1,  CurrentStockPrice) " +
					"values ('CCC', '218.090')";
			stmt.executeUpdate(sql);
			sql = "insert into StockQuotes (S1,  CurrentStockPrice) " +
					"values ('DDD', '0.00')";
			stmt.executeUpdate(sql);
		
			//show the StockQuotes holder information with current account balance
			sql = "Select * from Account";
			ResultSet rs = stmt.executeQuery(sql);
			while (rs.next())			{
				System.out.printf("S1 =%8s, CurrentStockPrice = $%6.2f\n",
						rs.getString("S1"), rs.getBigDecimal("CurrentStockPrice"));
			}
			stmt.close();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
}
