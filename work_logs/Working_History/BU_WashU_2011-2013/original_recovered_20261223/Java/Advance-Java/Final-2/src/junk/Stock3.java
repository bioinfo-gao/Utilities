package junk;
import java.sql.*;

public class Stock3 {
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
			String sql= " DELIMITER $  " +
					"DROP FUNCTION IF EXISTS get_string_class$  " +
					"CREATE FUNCTION get_string_class(mystring VARCHAR(15)) " +
					"RETURNS VARCHAR(15) READS SQL DATA " +
					"BEGIN " +
					"DECLARE i INT; DECLARE segment VARCHAR(15); " +
					"DECLARE String_Class VARCHAR(15); " +
					"DECLARE mystringlength INT;" +
					"SET i = 2; SET mystringlength = LENGTH(mystring);" +
					"SET String_Class = NULL; WHILE i <= mystringlength DO" +
					"SET segment = LEFT(mystring, i);    SET String_Class = (SELECT String_Class FROM string_class_list WHERE String_Begins = segment); " +
					"IF (SELECT FOUND_ROWS()) = 1 THEN" +
					"RETURN String_Class;" +
					"END IF;" +
					"SET i = i + 1;" +
					"END WHILE;" +
					"RETURN String_Class;" +
					"END$" +
					"DELIMITER ";
			stmt.executeUpdate(sql);
			stmt.close();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
}