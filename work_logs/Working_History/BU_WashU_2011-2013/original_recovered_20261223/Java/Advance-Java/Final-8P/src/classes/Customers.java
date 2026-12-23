package classes;
  
import java.io.*;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.StringTokenizer;

public class Customers<T> {
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "cs";
	private static String DB_PASSWORD = "REDACTED";
    
	@SuppressWarnings({ "unused", "unchecked" })
	public ArrayList<T1> getLines() {
	     
	    try {
      	    Class.forName(JDBC_DRIVER);
  		    Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
  		    Statement stmt = con.createStatement();
            java.lang.String sql;
            sql= "select * into outfile 'd:/data1.csv' from Account";
            stmt.executeQuery(sql);
  	    } catch (Exception e) {  
           e.printStackTrace();  
        } 
	
	    ArrayList<T1> lines; 
		int row = 0;
		 try{ 
			 File file = new File("c:/data1.csv");
		 	 if(file.exists()){
				System.out.println("File Exists");
			    BufferedReader bufRdr;
				bufRdr = new BufferedReader(new FileReader(file));
				String line = null;
				while((line = bufRdr.readLine()) != null){
					StringTokenizer st = new StringTokenizer(line,",");
					int col = 0;
					ArrayList<String> items;
					while (st.hasMoreTokens()){
						String g = (String) st.nextToken();
						System.out.print(g+"\t");
						items.add(g);
						col++;
					}
					lines.add(items);
				}
			}
		 }catch(Exception e)	{
	         System.out.println("The following error accurred"+e);
	     }
		return lines;
	}
}
