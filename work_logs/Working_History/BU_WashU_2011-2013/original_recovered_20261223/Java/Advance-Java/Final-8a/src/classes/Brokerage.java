package classes;
import java.awt.*;
import java.awt.event.*;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.sql.*;

import javax.swing.*;

public class Brokerage extends JFrame implements ActionListener {
	private static String JDBC_DRIVER = "com.mysql.jdbc.Driver";
	private static String DB_URL = "jdbc:mysql://localhost:3306/cs565";
	private static String DB_Account_IDNAME = "cs";
	private static String DB_PASSWORD = "REDACTED";
    public static final int WIDTH = 800;
    public static final int HEIGHT = 800;
    final JFrame frame = new JFrame("Centered");
    
    public static void main(String[] args) {
    	Brokerage gui = new Brokerage( );
        gui.setVisible(true);
    }

    public Brokerage( )  {
        super("Brokerage functions");
        setSize(WIDTH, HEIGHT);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        JMenu Menu = new JMenu("Please choose the procedure you want to perform");

        JMenuItem LoadChoice = new JMenuItem("Load the initial data ﬁle");
        LoadChoice.addActionListener(this);
        Menu.add(LoadChoice);
        JMenuItem whiteChoice = new JMenuItem("Add a New customer");
        whiteChoice.addActionListener(this);
        Menu.add(whiteChoice);
        JMenuItem blueChoice = new JMenuItem("List all Customers");
        blueChoice.addActionListener(this);
        Menu.add(blueChoice);
        JMenuItem redChoice = new JMenuItem("Save As");
        redChoice.addActionListener(this);
        Menu.add(redChoice);

        JMenuBar bar = new JMenuBar( );
        bar.add(Menu);
        setJMenuBar(bar);
    }

    public void actionPerformed(ActionEvent e)    {
        String buttonString = e.getActionCommand( );

        if (buttonString.equals("Load the initial data ﬁle"))
        	createFileChooser(frame);
        /*else if (buttonString.equals("Add a New customer"))
            whitePanel.setBackground(Color.WHITE);
        else if (buttonString.equals("List all Customers"))
            bluePanel.setBackground(Color.BLUE);
        else if (buttonString.equals("Save As"))
            bluePanel.setBackground(Color.BLUE);*/
        else
            System.out.println("Unexpected error.");
    }
    
    private static void createFileChooser(final JFrame frame) {
		String filename = File.separator+"tmp";
		JFileChooser fileChooser = new JFileChooser(new File(filename));
		// pop up an "Open File" file chooser dialog
		int returnVal=fileChooser.showOpenDialog(frame);
		System.out.println("File to open: " + fileChooser.getSelectedFile());
	    File file=fileChooser.getSelectedFile();
	    try ( BufferedReader in = new BufferedReader(new FileReader(file)))  { 
	        String line = in.readLine();
	         // Read and display the file.  
	        if (line==null);
	        while(line != null){
			  line = in.readLine();
			  System.out.println(line);
			  System.out.println();
			 
			  
			  String arr[]= line.split(" ");
              //String type = arr[2];
              //System.out.println(type);
              /*if(type.equals("Deposit")){
	              try {
		              Class.forName(JDBC_DRIVER);
		  			  Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
		  			  Statement stmt = con.createStatement();
		              
		              String sql = "insert into TRANSACTIONS (CustomerId,Transaction_Type,Amount) values ('Zhen', 'Deposit','85.69')";
		  			  try {
		  				  stmt.executeUpdate(sql);
		  			   }catch (Exception e1)	{
		  				System.out.println("mistakes in the information, check the name and/or transaction type");
		  			   }
	                  stmt.close();
					} catch (Exception e) {
						e.printStackTrace();
					}
		 	    } else if (type.equals("Deposit")){
		 	    	try {
			              Class.forName(JDBC_DRIVER);
			  			  Connection con = DriverManager.getConnection(DB_URL, DB_Account_IDNAME, DB_PASSWORD);			
			  			  Statement stmt = con.createStatement();
			              
			              String sql = "insert into TRANSACTIONS (CustomerId,Transaction_Type,Amount) values ('Zhen', 'Deposit','85.69')";
			  			  try {
			  				  stmt.executeUpdate(sql);
			  			   }catch (Exception e1)	{
			  				System.out.println("mistakes in the information, check the name and/or transaction type");
			  			   }
		                  stmt.close();
						} catch (Exception e) {
							e.printStackTrace();
						}
	            }  */
	        }
	       in.close();
	    }catch(IOException e) { 
	      System.out.println("I/O Error: " + e); 
	    } 
		
		
	}
    
	// get the line of Transaction 
	//Use Hashtable or HashMap to do an efficient lookup if a Customer exists or not
	public void processTransaction(String line) {
	
	}
	
  	// get the line of Transaction 
	//Use Hashtable or HashMap to do an efficient lookup if a Customer exists or not
	public double computeRevenue(int day) {
		
		return day;
	}
	
	public void addANewCustomer(String line) {
    	Account c = new Account("Elsa", "Elsa_Evo", 1, 18555);
    	System.out.println(c);
    	c.addToAccountTable();
	}
	
}
