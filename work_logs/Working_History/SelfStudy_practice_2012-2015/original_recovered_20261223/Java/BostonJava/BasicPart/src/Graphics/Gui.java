package Graphics;
import java.awt.*;
import java.awt.event.*;
import javax.swing.*;

public class Gui extends JPanel{
	
	public void paintComponent (Graphics g){
		super.paintComponent(g);
		this.setBackground(Color.WHITE);
		
		g.setColor(Color.BLUE);
		g.fillRect(25,25,100, 30);
		
		g.setColor(new Color(192,81,215));
		g.fillRect(25,65,100, 30);
		
		g.setColor(Color.RED);
		g.drawString("this is a sample string", 25,125);
		
		g.setColor(Color.RED);
		g.drawLine(25,155,  75, 205  );
		
		g.setColor(Color.CYAN);
		g.drawString("this is a sample string", 25,125);
		
		g.setColor(Color.BLUE);
		g.fillOval(25,205,75, 255);
		
		g.setColor(Color.GREEN);
		g.fill3DRect(25,265,75, 255, true);
	}

}
