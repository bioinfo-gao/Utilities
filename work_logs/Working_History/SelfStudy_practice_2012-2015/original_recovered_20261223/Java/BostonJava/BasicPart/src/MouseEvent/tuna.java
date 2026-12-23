package MouseEvent;
import java.awt.*;
import java.awt.event.*;

import javax.swing.*;

public class tuna extends JFrame{
	private JPanel mousepanel;
	private JLabel statusbar;
	
	public tuna(){
		super("The TITLE");
		
		mousepanel=new JPanel();
		mousepanel.setBackground(Color.WHITE);
		add(mousepanel, BorderLayout.CENTER);
		
		statusbar=new JLabel("default");
		add(statusbar,BorderLayout.SOUTH);
		
		HandlerClass handler= new HandlerClass();
		mousepanel.addMouseListener(handler);
		mousepanel.addMouseMotionListener(handler);
	}
	
	private class HandlerClass implements MouseListener, MouseMotionListener{
		public void mouseClicked(MouseEvent e){
			statusbar.setText(String.format("Cliked at %d %d", e.getX(), e.getY()));
		}
		public void mousePressed(MouseEvent e){
			statusbar.setText("you pressed the mouse");
		}
		public void mouseReleased(MouseEvent e){
			statusbar.setText("You released the mouse");
		}
		public void mouseEntered(MouseEvent e){
			statusbar.setText("You centered the area");
			mousepanel.setBackground(Color.RED);
		}
		public void mouseExited(MouseEvent e) {
			statusbar.setText("You left the area");
			mousepanel.setBackground(Color.BLUE);
		}
		public void mouseDragged(MouseEvent e) {
			statusbar.setText("You dragging the mouse");
			
		}
		public void mouseMoved(MouseEvent e) {
			statusbar.setText("You moved the mouse");
			
		}
	}

}
