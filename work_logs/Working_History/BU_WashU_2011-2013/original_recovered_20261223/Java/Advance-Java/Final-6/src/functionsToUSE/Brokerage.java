package functionsToUSE;
import java.sql.*;
import javax.swing.JFrame;

public class Brokerage extends JFrame {
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "cs";
	private static String DB_PASSWORD = "REDACTED";

	public static void main(String[] args) {
		try {
			Class.forName(JDBC_DRIVER);
			Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
			Statement stmt = con.createStatement();
	
			//Clear old transaction information in memory
			String clearTableStatement = "delete from TRANSACTIONS";
			try {
				stmt.executeUpdate(clearTableStatement);
			}catch (Exception e1)	{
				System.out.println("Clearing old transaction information in memory");
			}
			
			//try to insert new transactions information (check the transaction type and the account holder name)
			String sql = "insert into TRANSACTIONS (Account_ID,Transaction_Type,Amount) values ('Zhen', 'Deposit','85.69')";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			sql = "insert into TRANSACTIONS (Account_ID,Transaction_Type,Amount) values ('TestA', 'Deposit','1800.00')";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			sql = "insert into TRANSACTIONS (Account_ID,Transaction_Type,Amount) values ('John', 'Deposit','2895.50')";
			try {
				stmt.executeUpdate(sql);
			}catch (Exception e1)	{
				System.out.println("mistakes in the information, check the name and/or transaction type");
			}
			sql = "insert into TRANSACTIONS (Account_ID,Transaction_Type,Amount) values ('John', 'Withdraw','3899.0')";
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
				System.out.printf("Transaction_ID =%2d, Account_ID =%8s, Transaction_Type =%8s, Amount = $%9.2f\n",	
					rs1.getInt("Transaction_ID"), rs1.getString("Account_ID"), rs1.getString("Transaction_Type"), rs1.getBigDecimal("Amount") );
			}
			System.out.println("\n");
			
			//fetch account information of certain account holder and print it
			System.out.println("Now printting the account balance of account holder--Zhen: \n");
			sql = "Select * from Account_Balance where Account_ID='Zhen'";
			ResultSet rs2 = stmt.executeQuery(sql);
			while (rs2.next())			{
				System.out.printf("Account_ID =%8s, Accumulated_Balance = $%9.2f\n",
						rs2.getString("Account_ID"), rs2.getBigDecimal("Accumulated_Balance"));
			}
			System.out.println("\n");
			
			//fetch account information of all account holders and print it
			System.out.println("Now printting the account balance of all account holders: \n");
			sql = "Select * from Account_Balance";
			ResultSet rs3 = stmt.executeQuery(sql);
			while (rs3.next())			{
				System.out.printf("Account_ID =%8s, Accumulated_Balance = $%9.2f\n",
						rs3.getString("Account_ID"), rs3.getBigDecimal("Accumulated_Balance"));
			}
			System.out.println("\n");
			
			stmt.close();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
}
