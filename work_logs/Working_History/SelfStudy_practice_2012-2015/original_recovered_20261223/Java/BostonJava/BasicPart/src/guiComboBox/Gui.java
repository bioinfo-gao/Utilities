package guiComboBox;
import java.awt.*;
import java.awt.event.*;
import javax.swing.*;

public class Gui extends JFrame{
	
	private JComboBox box;
	private JLabel picture;
	private static String[] filename={"a.png","x.png"};
	private Icon[] pics = {new ImageIcon(getClass().getResource(filename[0])), new ImageIcon(getClass().getResource(filename[1]))};
	
	public Gui(){
		super("The TITLE");
		setLayout(new FlowLayout());
		
		box=new JComboBox(filename);
		add(box);
		picture=new JLabel(pics[0]);
		add(picture);
		
		box.addItemListener(
				new ItemListener(){ 
					public void itemStateChanged(ItemEvent e){
						if(e.getStateChange()==ItemEvent.SELECTED)
							picture.setIcon(pics[box.getSelectedIndex()]);
		            }
				}
		);

	}

}
