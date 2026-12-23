package classes;
import java.awt.Color;
import java.awt.GridLayout;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.sql.*;

import javax.swing.JFrame;
import javax.swing.JMenu;
import javax.swing.JMenuBar;
import javax.swing.JMenuItem;
import javax.swing.JPanel;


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
    	Account c = new Account("Zhen", "Zhen_Gao", 1, 18555);
    	System.out.println(c);
    	c.addToAccountTable();
	}
	
   public static void main(String[] args) {
    	Account c = new Account("Zhen", "Zhen_Gao", 1, 18555);
    	System.out.println(c);
    	c.addToAccountTable();
    }

	


public class Brokerage extends JFrame implements ActionListener
{
    public static final int WIDTH = 800;
    public static final int HEIGHT = 800;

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


        JMenu colorMenu = new JMenu("Please choose the procedure you want to perform");

        JMenuItem redChoice = new JMenuItem("Load the initial data ﬁle ");
        redChoice.addActionListener(this);
        colorMenu.add(redChoice);

        JMenuItem whiteChoice = new JMenuItem("Add a New customer ");
        whiteChoice.addActionListener(this);
        colorMenu.add(whiteChoice);

        JMenuItem blueChoice = new JMenuItem("List all Customers ");
        blueChoice.addActionListener(this);
        colorMenu.add(blueChoice);

        JMenuItem redChoice = new JMenuItem("Save all data back to a text ﬁle ");
        redChoice.addActionListener(this);
        colorMenu.add(redChoice);

        
        
        
        JMenuBar bar = new JMenuBar( );
        bar.add(colorMenu);
        setJMenuBar(bar);
    }

    public void actionPerformed(ActionEvent e)
    {
        String buttonString = e.getActionCommand( );

        if (buttonString.equals("Red"))
             redPanel.setBackground(Color.RED);
        else if (buttonString.equals("White"))
            whitePanel.setBackground(Color.WHITE);
        else if (buttonString.equals("Blue"))
            bluePanel.setBackground(Color.BLUE);
        else
            System.out.println("Unexpected error.");
    }
}
