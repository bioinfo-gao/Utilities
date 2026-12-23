package guiLayout;
import java.awt.*;
import java.awt.event.*;
import javax.swing.*;

public class Layout extends JFrame{
	
	private JButton lb;
	private JButton rb;
	private JButton cb;
	private FlowLayout layout;
	private Container container;

	
	public Layout(){
		super("The TITLE");
		layout = new FlowLayout();
		container = getContentPane();
		setLayout(layout);
		
		lb=new JButton("Left");
		add(lb);
		lb.addActionListener(
				new ActionListener(){ 
					@SuppressWarnings("deprecation")
					public void actionPerformed(ActionEvent e) {
						layout.setAlignment(FlowLayout.LEFT);
						layout.layoutContainer(container);
					}
				}
		);
		
		cb=new JButton("Center");
		add(cb);
		cb.addActionListener(
				new ActionListener(){ 
					@SuppressWarnings("deprecation")
					public void actionPerformed(ActionEvent e) {
						layout.setAlignment(FlowLayout.CENTER);
						layout.layoutContainer(container);
					}
				}
		);
		
		rb=new JButton("Right");
		add(rb);
		rb.addActionListener(
				new ActionListener(){ 
					@SuppressWarnings("deprecation")
					public void actionPerformed(ActionEvent e) {
						layout.setAlignment(FlowLayout.RIGHT);
						layout.layoutContainer(container);
					}
				}
		);
	}
}
