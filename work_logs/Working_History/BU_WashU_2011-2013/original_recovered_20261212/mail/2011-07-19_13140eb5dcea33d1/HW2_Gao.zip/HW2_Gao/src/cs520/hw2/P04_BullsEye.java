package cs520.hw2;
/**
 * The Gao's Bully Eye
 */
 
import javax.swing.JFrame;
import java.awt.Color;
import java.awt.Graphics;

@SuppressWarnings("serial")
public class P04_BullsEye extends JFrame 
{
	int centerX, centerY, outermostRadius, ringWidth;	
	// Constructor		
	public P04_BullsEye() 
	{
	super("Gao's Bully Eye");  // Window title
	centerX=150;
	centerY=150;
	outermostRadius=100;
	ringWidth=22;
	}

	// The drawings in the graphics context
	public void paint( Graphics g ) 
	{
	// Call the paint method of the JFrame
	super.paint(g);				
	//Set 1st Radius and Draw a round
	int currentRadius=outermostRadius;
		g.setColor(Color.BLUE);
	g.fillOval(centerX-currentRadius,centerY-currentRadius,2*currentRadius, 2*currentRadius);
	
	//Set 2nd Radius and Draw a round
	currentRadius -= ringWidth;
		g.setColor(Color.PINK);
	g.fillOval(centerX-currentRadius,centerY-currentRadius,2*currentRadius, 2*currentRadius);
	
	//Set 3rd Radius and Draw a round
	currentRadius -= ringWidth;
		g.setColor(Color.BLUE);
	g.fillOval(centerX-currentRadius,centerY-currentRadius,2*currentRadius, 2*currentRadius);
	//Set 4th Radius and Draw a round
	currentRadius -= ringWidth;
		g.setColor(Color.PINK);
	g.fillOval(centerX-currentRadius,centerY-currentRadius,2*currentRadius, 2*currentRadius);
			
	//Set 5th Radius and Draw a round
	currentRadius-=ringWidth;
		g.setColor(Color.BLUE);
	g.fillOval(centerX-currentRadius,centerY-currentRadius,2*currentRadius, 2*currentRadius);
	}
	// The main method
	public static void main(String[] args) 
	{
		P04_BullsEye app = new P04_BullsEye();
		// Set the size and the visibility
		app.setSize(300,300);
		app.setVisible(true);
		// Exit on close is clicked
	 	app.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE );
	}
}
