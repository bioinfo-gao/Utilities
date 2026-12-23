package classes;
import java.awt.*;
import java.awt.event.*;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.sql.*;
import javax.swing.*;

public class Brokerage extends JFrame implements ActionListener
{
    public static final int WIDTH = 800;
    public static final int HEIGHT = 800;
    final JFrame frame = new JFrame("Centered");
    
    public static void main(String[] args)
    {
    	Brokerage gui = new Brokerage( );
        gui.setVisible(true);
    }

    public Brokerage( )
    {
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

    public void actionPerformed(ActionEvent e)
    {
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
	        while(line != null){
			  line = in.readLine();
			  System.out.println(line);
			  System.out.println();
			}
	 	} catch(IOException e) { 
	      System.out.println("I/O Error: " + e); 
	    } 
		// pop up an "Save File" file chooser dialog
		fileChooser.showSaveDialog(frame);
		System.out.println("File to save: " + fileChooser.getSelectedFile());
		
		/*///
		JFileChooser filechooser = new JFileChooser();
		int returnVal = filechooser.showOpenDialog(null); //replace null with your swing container
		File file;
		if(returnVal == JFileChooser.APPROVE_OPTION)     
		  file = filechooser.getSelectedFile();    
		try{
		JTextArea text = new JTextArea();
		BufferedReader in = new BufferedReader(new FileReader(file));
		
			String line = in.readLine();
			while(line != null){
			  text.append(line + "\n");
			  line = in.readLine();
			  System.out.println(line);
			  System.out.println();
			}
		}catch (Exception e1)	{
			System.out.println("file read error");
		}*/
		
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
