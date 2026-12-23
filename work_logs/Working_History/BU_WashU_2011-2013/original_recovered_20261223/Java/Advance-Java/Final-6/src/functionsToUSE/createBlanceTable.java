package functionsToUSE;
import java.sql.*;

public class createBlanceTable {
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "cs";
	private static String DB_PASSWORD = "REDACTED";

	public static void main(String[] args) {
		try {
			Class.forName(JDBC_DRIVER);
			Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
			Statement stmt = con.createStatement();
	
			//drop the account balance table if it exist already.
			String sqlDropStatement = "DROP TABLE Account_Balance";
			try {
				stmt.executeUpdate(sqlDropStatement);
			}catch (Exception e1)	{
				System.out.println("Trying to drop Account_Balance Table...");
			}
			
			//create the account balance table
			String sqlCreateStatement = "CREATE TABLE Account_Balance " + "(Account_ID varchar(32) primary key," 
			    + " Accumulated_Balance decimal(10, 2))ENGINE=INNODB";
			stmt.executeUpdate(sqlCreateStatement);
						
			//insert the account holder information with initial balance  
			String sql = "insert into Account_Balance (Account_ID,Accumulated_Balance) values ('Zhen', '0.00')";
			stmt.executeUpdate(sql);
			sql = "insert into Account_Balance (Account_ID,Accumulated_Balance) values ('Peter', '0.00')";
			stmt.executeUpdate(sql);
			sql = "insert into Account_Balance (Account_ID,Accumulated_Balance) values ('TestA', '0.00')";
			stmt.executeUpdate(sql);
			sql = "insert into Account_Balance (Account_ID,Accumulated_Balance) values ('John', '3899.0')";
			stmt.executeUpdate(sql);
		
			//show the account holder information with current account balance
			sql = "Select * from Account_Balance";
			ResultSet rs = stmt.executeQuery(sql);
			while (rs.next())			{
				System.out.printf("Account_ID =%8s, Accumulated_Balance = $%9.2f\n",
						rs.getString("Account_ID"), rs.getBigDecimal("Accumulated_Balance"));
			}
			stmt.close();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
}
