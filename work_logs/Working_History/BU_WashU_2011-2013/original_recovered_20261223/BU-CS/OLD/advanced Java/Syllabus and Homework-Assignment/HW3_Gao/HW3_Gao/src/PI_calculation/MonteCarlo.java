package PI_calculation;
/**
 * The Gao's MonteCarlo Calculation of PI
 */
import javax.swing.JButton;
import javax.swing.JFrame;
import javax.swing.JPanel;
import javax.swing.JScrollBar; 
import java.awt.BorderLayout;
import java.awt.Color;
import java.awt.Dimension;
import java.awt.FlowLayout;
import java.awt.Font;
import java.awt.Graphics;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.awt.event.AdjustmentEvent;
import java.awt.event.AdjustmentListener;
import java.util.*;

@SuppressWarnings("serial")
public class MonteCarlo extends JFrame implements ActionListener, AdjustmentListener {
	public int centerX, centerY, Radius;
	int randomX, randomY, pointX, pointY;
	int count=0, score=0;	
	double distance;
	boolean currentThrow; 
	private JButton throwButton;
	// Constructor		
	ArrayList<point>  pointsList, innerPointsList, outerPointsList;
	private point thepoint;
	public MonteCarlo() 		{
	    super("Gao's MonteCarlo Calculation of PI");  // Window title
	    centerX=300;
	    centerY=300;
	    Radius=200;
	   
	    JPanel controlAndInfomrationPanel = new JPanel( );                  // Create the JPanel button
	    controlAndInfomrationPanel.setLayout(new FlowLayout());
		JScrollBar oneJScrollBar = new JScrollBar(JScrollBar.HORIZONTAL);   // Create the JScrollBar
		oneJScrollBar.setPreferredSize(new Dimension(300, 20));             // Set the JScrollBar size
		oneJScrollBar.setValues(1050, 50, 1000, 10050);                     // Set the JScrollBar value
	    oneJScrollBar.addAdjustmentListener(adjustmentListener);            // Register the event handler
	    
		throwButton = new JButton("Throw 1000");		        // Create the Throw 1000 button
		throwButton.addActionListener( this );		            // Register the event handler
		controlAndInfomrationPanel.add(oneJScrollBar);	
	    controlAndInfomrationPanel.add(throwButton);			// Add the buttons
	    add(controlAndInfomrationPanel,BorderLayout.SOUTH);
	}
	// The drawings in the graphics context
	public void paint( Graphics g ) 	{
	    super.paint(g);		                                    // Call the paint method of the JFrame
        g.setColor(Color.BLUE);	
        g.drawOval(centerX-Radius,centerY-Radius, 2*Radius, 2*Radius);
	    g.setColor(Color.BLACK);	
	    g.drawRect(centerX-Radius, centerY-Radius, 2*Radius, 2*Radius);
		g.setFont(new Font("Times", Font.PLAIN, 18));
		if (innerPointsList != null){
		g.drawString( ""+innerPointsList.size() + " of totoal throw " + count + " and PI : " + 4.0*innerPointsList.size()/count, 20, 70);  // Display the total count and total 
		}
		if (currentThrow==true){
		    if(innerPointsList!= null){
  		        for (point grouppoint1: innerPointsList){
				    g.setColor(Color.RED);	
		       	    g.fillOval(grouppoint1.getX()-3, grouppoint1.getY()-3, 6, 6);
		        }
		    }
		    if(outerPointsList!= null){
	            for (point grouppoint2: outerPointsList){
				    g.setColor(Color.BLACK);
		       	    g.fillOval(grouppoint2.getX()-3, grouppoint2.getY()-3, 6, 6);
	            }
	        }
		}
	}
    // Event Handling Code
	public void actionPerformed( ActionEvent e ) {
		if (e.getSource() == throwButton) 	{
			 currentThrow= true;
			 if(pointsList!= null){pointsList.clear();}
			 if(innerPointsList!= null){ innerPointsList.clear();}
			 if(outerPointsList!= null){ outerPointsList.clear();}
			 throwArrows(1000);
		}
		repaint();
	}
    AdjustmentListener adjustmentListener = new AdjustmentListener() {
	public void adjustmentValueChanged(AdjustmentEvent adjustmentEvent) {
         if(pointsList!= null){pointsList.clear();}
		 if(innerPointsList!= null){ innerPointsList.clear();}
		 if(outerPointsList!= null){ outerPointsList.clear();}
    	 throwArrows(adjustmentEvent.getValue());
    	 currentThrow= true;
    	 repaint();
      }
	};
	
	@Override
	public void adjustmentValueChanged(AdjustmentEvent e) {
	}

	public void throwArrows( int number ) {
		 for (count=0; count<number; count++){
	          randomX = (int) ((Math.random()*(2*Radius+1))%(2*Radius));
		      randomY = (int) ((Math.random()*(2*Radius+1))%(2*Radius));
 			  pointX=centerX-Radius + randomX ;
              pointY=centerY-Radius + randomY ;
              distance = Math.sqrt((pointX-centerX)*(pointX-centerX) + (pointY-centerY)*(pointY-centerY));
              thepoint = new point(pointX, pointY);
              pointsList = point.addPoints(thepoint);
              innerPointsList = point.addInnerPoints(thepoint);
              outerPointsList = point.addOuterPoints(thepoint);	
         }
	}
	
	// The main method
	public static void main(String[] args) 
	{
		MonteCarlo app = new MonteCarlo();
		app.setSize(600,600);
		app.setVisible(true);
	 	app.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE );
	}

}
