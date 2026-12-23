package guiColorChooser;
import java.awt.*;
import java.awt.event.*;
import javax.swing.*;

public class Gui extends JFrame{
	private JButton b;
	private Color color = (Color.WHITE);
	private JPanel panel;
	
	public Gui(){
		super("The TITLE");
		panel = new JPanel();
		panel.setBackground(color);

		b=new JButton("Choose a color");
		add(b);
		b.addActionListener(
			new ActionListener(){
				public void actionPerformed(ActionEvent e){
			        color=JColorChooser.showDialog(null,"Choose your color", color);
			        if(color==null)
			        	color=(Color.WHITE);
			        panel.setBackground(color);
				}
			}
		);
		
		add(panel,BorderLayout.CENTER);
		add(b,BorderLayout.SOUTH);
		setSize(425,150);
		setVisible(true);
		
	}
}
