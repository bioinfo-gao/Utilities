package databases12;
import java.math.BigDecimal;
import java.sql.*;

public class StockQuotes {
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "cs";
	private static String DB_PASSWORD = "REDACTED";
	static String stockSymbol;

	// get the current price of the given stock
	public static double getStockPrice(String sSymbol) {
		
		stockSymbol=sSymbol;
		String sql;	
		ResultSet rs;
		double currentPrice = 0;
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
			sql = "insert into StockQuotes (StockSymbol, CurrentStockPrice) values ('"+stockSymbol+"', 100.00*'"+factor+"')";
			stmt.executeUpdate(sql);
			
			sql = "Select * from StockQuotes where stockSymbol = '"+stockSymbol+"' ";
			rs = stmt.executeQuery(sql);
			
			while (rs.next())			{
				currentPrice= rs.getDouble("CurrentStockPrice");
			}
			stmt.close();
      				
		} catch (Exception e) {
			e.printStackTrace();
		}
		 return currentPrice;	
	}     
		

	
	
}
