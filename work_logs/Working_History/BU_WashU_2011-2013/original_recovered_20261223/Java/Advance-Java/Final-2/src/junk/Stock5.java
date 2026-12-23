package junk;
import java.sql.*;

public class Stock5 {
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
			
			//create theStockHistory balance table
			String sqlCreateStatement = "CREATE TABLE StockHistory " + "(StockSymbol varchar(8) primary key," 
			+ " SDate integer, CurrentStockPrice decimal(6, 2))ENGINE=INNODB";
			stmt.executeUpdate(sqlCreateStatement);
						
			//insert theStockHistory holder information with initial balance  
			String sql;
			//int i =0;
			
			/*sql="declare i integer";
			stmt.executeUpdate(sql);*/
			
			int i=0;
			
			sql= "insert into StockHistory (StockSymbol, SDate, CurrentStockPrice) " +
  			 	     "values ('AAA', @i, 100.00)"; //random double between 0 to 100
			stmt.executeUpdate(sql);
			
			sql="update StockHistory set @i = 4";
			stmt.executeUpdate(sql);
			sql= "insert into StockHistory (StockSymbol, SDate, CurrentStockPrice) " +
 			 	     "values ('AAA', @i, 100.00)"; //random double between 0 to 100
			stmt.executeUpdate(sql);
			
			/*for (int i =0; i<5; i++){
			    sql= "insert into StockHistory (StockSymbol, SDate, CurrentStockPrice) " +
		 	     "values ('AAA', i, 100.00*Math.random())"; //random double between 0 to 100
			}*/
			
			sql = "insert into StockHistory (StockSymbol, SDate, CurrentStockPrice) " +
					"values ('BBB', @i, '18.00')";
			stmt.executeUpdate(sql);
			sql = "insert into StockHistory (StockSymbol, SDate, CurrentStockPrice) " +
					"values ('CCC', @i,'218.09')";
			stmt.executeUpdate(sql);
			sql = "insert into StockHistory (StockSymbol, SDate, CurrentStockPrice) " +
					"values ('DDD', @i,'650.00')";
			stmt.executeUpdate(sql);
			
		
		
			//show theStockHistory holder information with currentStockHistory balance
			sql = "Select * from StockHistory";
			ResultSet rs = stmt.executeQuery(sql);
			while (rs.next())			{
				System.out.printf("StockSymbol =%8s, SDate = %4d, CurrentStockPrice = $%6.2f\n",
						rs.getString("StockSymbol"), rs.getInt("SDate"), rs.getBigDecimal("CurrentStockPrice"));
			}
			stmt.close();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
}
