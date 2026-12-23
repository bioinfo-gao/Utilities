package junk;
import java.sql.*;

public class Stock4 {
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "cs";
	private static String DB_PASSWORD = "REDACTED";

	public static void main(String[] args) {
		try {
			Class.forName(JDBC_DRIVER);
			Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
			Statement stmt = con.createStatement();
	
			//drop the StockHistory table if it exist already.
			String sqlDropStatement = "DROP TABLE StockHistory";
			try {
				stmt.executeUpdate(sqlDropStatement);
			}catch (Exception e1)	{
				System.out.println("Trying to drop StockHistory Table...");
			}
			
			String sqlCreateStatement = "CREATE TABLE StockHistory " + "(StockSymbol varchar(8) primary key," 
					+ " SDate integer, CurrentStockPrice decimal(6, 2))ENGINE=INNODB";
			stmt.executeUpdate(sqlCreateStatement);
					
			//create theStockHistory balance table
			String sql= 
					//"DROP FUNCTION IF EXISTS simpleproc$  " +
					"CREATE CREATE PROCEDURE simpleproc (OUT param1 INT) " +
					"BEGIN " +
					
					"END";
			stmt.executeUpdate(sql);
			stmt.close();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
}