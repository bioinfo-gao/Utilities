package functionsToUSE;

import javax.swing.*;
import java.awt.*;
import java.awt.event.*;

/**
<applet code="JComboBoxDemo" width=400 height=200>
</applet>
 */
public class JComboBoxDemo extends JApplet  {
	JLabel jlab;
	ImageIcon france, germany, italy, japan;
	JComboBox<String> jcb;
	String[] flags ={"France", "Germany", "Italy", "Japan"};
	
    public void init() {
    	try{
    		SwingUtilities.invokeAndWait(
    		    new Runnable(){
    		    	public void run(){
    		    		makeGUI();
    		    	}
    		    }
			);
    	} catch (Exception exc ){
    		 System.out.println("Unanticipated Error" + exc);
    	}
        
    }

    public void makeGUI() {
    	setLayout(new FlowLayout());
        jcb = new JComboBox<String>(flags);
        add(jcb);
        jcb.addActionListener(new ActionListener(){
	        public void actionPerformed(ActionEvent ae) {
                String s = (String) jcb.getSelectedItem();			
				jlab.setIcon(new ImageIcon(s + ".gif"));
			}
        });
        
        jlab = new JLabel(new ImageIcon("france.gif"));
        add(jlab);
    }
}
