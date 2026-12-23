package guiCheckBox;
import java.awt.*;
import java.awt.event.*;
import javax.swing.*;

public class Gui extends JFrame{
	private JTextField tf;
	private JCheckBox boldbox;
	private JCheckBox italicbox;
	
	public Gui(){
		super("The TITLE");
		setLayout(new FlowLayout());
		
		tf=new JTextField("tf sentence", 20);
		tf.setFont(new Font("Serif", Font.PLAIN, 28));
		add(tf);
		boldbox= new JCheckBox("bold");
		italicbox= new JCheckBox("italic");
		add(boldbox);
		add(italicbox);
		
		HandlerClass handler= new HandlerClass();
		boldbox.addItemListener(handler);
		italicbox.addItemListener(handler);
	
	}
	
	private class HandlerClass implements ItemListener{ // ItemListener vs ActionListener
		public void itemStateChanged(ItemEvent e){
			Font font = null;
			if(boldbox.isSelected()&&italicbox.isSelected()) 
				font = new Font("Serif", Font.BOLD + Font.ITALIC, 28);
			else if(boldbox.isSelected()) 
				font = new Font("Serif", Font.BOLD, 28);
			else if(italicbox.isSelected()) 
				font = new Font("Serif", Font.BOLD + Font.ITALIC, 28);
			else  
				font = new Font("Serif", Font.PLAIN, 28);
			tf.setFont(font);
		}
	}

}
