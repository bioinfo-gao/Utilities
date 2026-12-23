package databases11;
import java.sql.*;

public class StockQuotes {
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "cs";
	private static String DB_PASSWORD = "REDACTED";

	// get the current price of the given stock
	public static double getStockPrice(String stockSymbol) {
		String sql;	
		ResultSet rs;
		
		try {
			Class.forName(JDBC_DRIVER);
			Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
			Statement stmt = con.createStatement();
			
			String clearTableStatement = "delete from StockQuotes";
			try {
				stmt.executeUpdate(clearTableStatement);
			}catch (Exception e1)	{
				System.out.println("Clearing old transaction information in memory");
			}
							
			//insert data to the StockQuotes  
			double factor;
			factor=Math.random()*2.0;
			sql = "insert into StockQuotes (StockSymbol, CurrentStockPrice) values ('AAA', 100.00*'"+factor+"')";
			stmt.executeUpdate(sql);
			sql = "insert into StockQuotes (StockSymbol,  CurrentStockPrice) values ('BBB', 18.00*'"+factor+"')";
			stmt.executeUpdate(sql);
			sql = "insert into StockQuotes (StockSymbol,  CurrentStockPrice) values ('CCC', 218.09*'"+factor+"')";
			stmt.executeUpdate(sql);
			sql = "insert into StockQuotes (StockSymbol,  CurrentStockPrice) values ('DDD', 650.00*'"+factor+"')";
			stmt.executeUpdate(sql);
			
			
			sql = "Select * from StockQuotes where stockSymbol = '"+stockSymbol+"' ";
			rs = stmt.executeQuery(sql);
			while (rs.next())			{
				System.out.printf("StockSymbol =%8s, CurrentStockPrice = $%6.2f\n",
						rs.getString("StockSymbol"), rs.getBigDecimal("CurrentStockPrice"));
			}
			
			stmt.close();
								
		} catch (Exception e) {
			e.printStackTrace();
		}
		
		
		return 1;
	}
		
  	// get the price of the given stock in the end of the date 
	public double getStockPrice(String stockSymbol, int day) {
	
		return 1;
	}
	
	
}
