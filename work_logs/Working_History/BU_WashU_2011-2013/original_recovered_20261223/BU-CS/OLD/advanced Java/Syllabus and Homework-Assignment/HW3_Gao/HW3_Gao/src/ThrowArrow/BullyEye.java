package ThrowArrow;
/**
 * The Gao's Bully Eye with while loop
 */
import javax.swing.JButton;
import javax.swing.JFrame;
import javax.swing.JPanel;
import java.awt.BorderLayout;
import java.awt.Color;
import java.awt.FlowLayout;
import java.awt.Font;
import java.awt.Graphics;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.util.*;

@SuppressWarnings("serial")
public class BullyEye extends JFrame implements ActionListener {
	int centerX, centerY, outermostRadius, ringWidth;
	int randomX, randomY, pointX, pointY;
	int count=0, score=0;	
	double distance;
	boolean currentThrow; 
	private JButton throwButton,resetButton;
		
	public BullyEye() 		{      // Constructor	
	    super("Gao's Bully Eye");  // Window title
	    centerX=300;
	    centerY=300;
	    outermostRadius=200;
	    ringWidth=40;
	   
	    JPanel controlAndInfomrationPanel = new JPanel( );
	    controlAndInfomrationPanel.setLayout(new FlowLayout());
		
		throwButton = new JButton("Throw");		                // Create the throw button
		throwButton.addActionListener( this );		            // Register the event handler
		resetButton = new JButton("Reset");		                // Create the reset button
		resetButton.addActionListener( this );		            // Register the event handler
		controlAndInfomrationPanel.add(throwButton);			// Add the buttons
		controlAndInfomrationPanel.add(resetButton);	
	    add(controlAndInfomrationPanel,BorderLayout.SOUTH);
	}
	// The drawings in the graphics context
	public void paint( Graphics g ) 	{
	    super.paint(g);		                                    // Call the paint method of the JFrame
	    g.setColor(Color.LIGHT_GRAY);		
	    int currentRadius = outermostRadius;
	    int counter =0;
	    //Use the while loop to draw the rounds
	    while (currentRadius>0){
		    if (counter % 2 == 0) {
			     g.setColor(Color.BLUE);	
		    }else{
			     g.setColor(Color.PINK);	
		    }	
	        g.fillOval(centerX-currentRadius,centerY-currentRadius, 2*currentRadius, 2*currentRadius);
		    currentRadius -= ringWidth;
            counter++;
        }
	    g.setColor(Color.BLACK);	
	    g.drawRect(centerX-outermostRadius, centerY-outermostRadius, 2*outermostRadius, 2*outermostRadius);
		g.setFont(new Font("Times", Font.PLAIN, 18));
		g.drawString("Throw : " + count + " and score : " + score, 10, 580); // Display the total count and total score
	   
		g.setColor(Color.RED);	
		// Display the total throw history and the current throw
		if (currentThrow==true){ 
			point thepoint = new point(pointX, pointY);
			ArrayList<point>  totalPointsList = point.addpoints(thepoint);			
			for (point pi: totalPointsList){
		       	g.fillOval(pi.getX()-5, pi.getY()-5, 10, 10);
		    } 
			g.setColor(Color.BLACK);	
		    g.fillOval(pointX-5,pointY-5, 10, 10);
		    int xpoints[] = {pointX, pointX-8, pointX+8 };
		    int ypoints[] = {pointY, pointY-50, pointY-50};
		    int npoints = 3;
		    g.fillPolygon(xpoints, ypoints,npoints);
		} 
		
		if (currentThrow==false){
			point.removeAll();
		}
	}
    // Event Handling Code
	public void actionPerformed( ActionEvent e ) {
		
		if (e.getSource() == throwButton) 	{
			 currentThrow= true;
		     randomX = (int) ((Math.random()*(2*outermostRadius+2))%(2*outermostRadius+1));
			 randomY = (int) ((Math.random()*(2*outermostRadius+2))%(2*outermostRadius+1));
			 count ++;
			 pointX=centerX-outermostRadius + randomX ;
	         pointY=centerY-outermostRadius + randomY ;
	         distance = Math.sqrt((pointX-centerX)*(pointX-centerX) + (pointY-centerY)*(pointY-centerY));
	         
     		 if (distance<=40)
	             score += 100;
	         else if (distance<=80)
	        	 score += 50;
	         else if (distance<=120)
	        	 score += 25;
	         else if (distance<=160)
	        	 score += 10;  
	         else if (distance<=200)
		         score += 5;
	         else
	        	 score -= 20;
		}else if (e.getSource() == resetButton) {
			 count=0;
			 score=0;
			 currentThrow= false;
		}
		repaint();
	}

	// The main method
	public static void main(String[] args) 
	{
		BullyEye app = new BullyEye();
		app.setSize(600,600);
		app.setVisible(true);
	 	app.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE );
	}
}