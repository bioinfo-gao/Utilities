package guiEventHandler;
import java.awt.FlowLayout;
import java.awt.event.ActionListener;
import java.awt.event.ActionEvent;
import javax.swing.JFrame;
import javax.swing.JTextField;
import javax.swing.JPasswordField;
import javax.swing.JOptionPane;

public class tuna extends JFrame{
	private JTextField item1;
	private JTextField item2;
	private JTextField item3;
	private JPasswordField passwordfield;
	
	public tuna(){
		super("The TITLE");
		setLayout(new FlowLayout());
		
		item1=new JTextField(10);
		add(item1);
		item2=new JTextField("Enter text here");
		add(item2);
		item3=new JTextField("Uneditable", 20);
		item3.setEditable(false);
		add(item3);
		
		passwordfield=new JPasswordField("Enter passwrod here");
		add(passwordfield);
		
		thehandler handler= new thehandler();
		item1.addActionListener(handler);
		item2.addActionListener(handler);
		item3.addActionListener(handler);
		passwordfield.addActionListener(handler);
	}
	
	private class thehandler implements ActionListener{
		public void actionPerformed(ActionEvent e){
			String string= "";
			if(e.getSource()==item1) 
				string=String.format("field 1 %s",e.getActionCommand());
			else if(e.getSource()==item2) 
				string=String.format("field 2 %s",e.getActionCommand());
			else if(e.getSource()==item3) 
				string=String.format("field 3 %s",e.getActionCommand());
			else if(e.getSource()==passwordfield) 
				string=String.format("textfieldfiled is  %s",e.getActionCommand());
			
			JOptionPane.showMessageDialog(null, string);
			
		}
	}

}
