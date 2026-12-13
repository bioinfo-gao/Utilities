package cs520.hw3.part1;

/**
 * The Gao's Bully Eye with while loop
 */
 
import javax.swing.JFrame;
import java.awt.Color;
import java.awt.Graphics;

@SuppressWarnings("serial")
public class BullsEye extends JFrame 
{
	int centerX, centerY, outermostRadius, ringWidth;	
	// Constructor		
	public BullsEye() 
	{
	super("Gao's Bully Eye with \"while\" ");  // Window title
	centerX=150;
	centerY=150;
	outermostRadius=100;
	ringWidth=12;
	}

	// The drawings in the graphics context
	public void paint( Graphics g ) 
	{
	// Call the paint method of the JFrame
	super.paint(g);				
	int currentRadius=outermostRadius;
	int counter =0;
	//Use the while loop to draw the rounds
	while (currentRadius>0){
		if (counter % 2 == 0) 
		{
			g.setColor(Color.BLUE);	
		}
		else 
		{
			g.setColor(Color.PINK);	
		}	
						
	g.fillOval(centerX-currentRadius,centerY-currentRadius,2*currentRadius, 2*currentRadius);
	
	currentRadius -= ringWidth;
    counter++;
	}
	}
	// The main method
	public static void main(String[] args) 
	{
		BullsEye app = new BullsEye();
		// Set the size and the visibility
		app.setSize(300,300);
		app.setVisible(true);
		// Exit on close is clicked
	 	app.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE );
	}
}

