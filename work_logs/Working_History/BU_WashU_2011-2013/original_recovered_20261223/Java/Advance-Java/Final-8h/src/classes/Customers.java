package classes;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;
import java.io.*;  
import java.util.*;  

import com.mysql.jdbc.ResultSetMetaData;
  
@SuppressWarnings("unused")
public class Customers {  
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "cs";
	private static String DB_PASSWORD = "REDACTED";
	
    public ArrayList<String> getFileContent() {  
        ArrayList<String> LineList = new ArrayList<String>();  
     
            String item[][];  
        	try {
            	Class.forName(JDBC_DRIVER);
        		Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
        		Statement stmt = con.createStatement();
                String sql;
        		
                
                sql="select * into outfile 'd:/test.xls' from Account";
                stmt.executeQuery(sql);
                
        		/*sql = "Select * from Account";
        		ResultSet rs = stmt.executeQuery(sql); 
        		ResultSetMetaData rsmd = (ResultSetMetaData) rs.getMetaData();
        		int NumOfCol = rsmd.getColumnCount();  
        		while (rs.next()) {
        			int i=1;
        			for (int j=1; j<NumOfCol+1; j++){
        				String columnName = rsmd.getColumnName(j);
        				item[i][j] =rs.getbyIndex(j);
        				}
        			i++;
                }*/
        	} catch (Exception e) {  
                 e.printStackTrace();  
            } 
        	
        return LineList;  
    }

	
}


