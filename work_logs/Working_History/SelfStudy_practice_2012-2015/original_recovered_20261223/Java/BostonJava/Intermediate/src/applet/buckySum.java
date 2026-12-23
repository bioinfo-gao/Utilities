package applet;
import java.awt.*;
import javax.swing.*;

public class buckySum extends JApplet {
	
	String fn= JOptionPane.showInputDialog("Enter the 1st number");
	String sn= JOptionPane.showInputDialog("Enter the 2nd number");
	
	double n1 = Double.parseDouble(fn);
	double n2 = Double.parseDouble(sn);
	
	private double sum = n1+n2;
	
	public void paint(Graphics g) {
		super.paint(g);
		g.drawString("The sum is " + sum, 25, 25);
	}
	

}
