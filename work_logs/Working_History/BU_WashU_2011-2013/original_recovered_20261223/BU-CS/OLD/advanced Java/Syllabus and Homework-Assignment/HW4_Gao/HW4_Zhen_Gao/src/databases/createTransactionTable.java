package databases;
import java.sql.*;

public class createTransactionTable {
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "root";
	private static String DB_PASSWORD = "REDACTED";

	public static void main(String[] args) {
		try {
			Class.forName(JDBC_DRIVER);
			Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
			Statement stmt = con.createStatement();
	
			//drop the transaction table if it exist already
			String sqlDropStatement = "DROP TABLE TRANSACTIONS";
			try {
				stmt.executeUpdate(sqlDropStatement);
			}catch (Exception e1)	{
				System.out.println("Trying to drop TRANSACTIONs Table...");
			}
			
			//create the transaction table that refer to account holder information
			String sqlCreateStatement = "CREATE TABLE TRANSACTIONS " +	"(Transaction_ID integer auto_increment primary key," 
			    + "Account_ID varchar(32), FOREIGN KEY(Account_ID) REFERENCES Account_Balance(Account_ID), " 
				+ "Transaction_Type varchar(10), " + " Amount decimal(10, 2)) ENGINE=INNODB";
			stmt.executeUpdate(sqlCreateStatement);
								
			// create the trigger to allow only withdraw and deposit transaction type
			String ChkStatement ="CREATE TRIGGER type_check BEFORE INSERT ON TRANSACTIONS " 
			    +"FOR EACH ROW "
				+"BEGIN "
			        +"DECLARE msg varchar(255); "
		            +"IF (NEW.Transaction_Type)<>'Deposit' and NEW.Transaction_Type <> 'Withdraw' "
	                +"THEN "
	                    +"SET msg = concat(cast(new.Transaction_Type as char), 'is illegal, only Deposit or Withdraw allowed'); "
	                    +"SIGNAL sqlstate '45000' SET message_text = msg; "
		            +"END IF; "
			    +"END";
			stmt.executeUpdate(ChkStatement);
			
			// create the trigger to update the current account balance information
			String updateBalanceStatement ="CREATE TRIGGER Balance_update after INSERT ON TRANSACTIONS " 
			    +"FOR EACH ROW "
				+"BEGIN "
		            +"IF (NEW.Transaction_Type)='Deposit'  "
	                +"THEN "
	                    +"update Account_Balance " 
	                    +"SET Accumulated_Balance = Accumulated_Balance + NEW.Amount where Account_ID = NEW.Account_ID; "
		            +"END IF; "
		            +"IF (NEW.Transaction_Type)='Withdraw'  "
	                +"THEN "
	                    +"update Account_Balance " 
	                    +"SET Accumulated_Balance = Accumulated_Balance - NEW.Amount where Account_ID = NEW.Account_ID; "
		            +"END IF; "
			    +"END"; 
			stmt.executeUpdate(updateBalanceStatement);
			
			stmt.close();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
}
