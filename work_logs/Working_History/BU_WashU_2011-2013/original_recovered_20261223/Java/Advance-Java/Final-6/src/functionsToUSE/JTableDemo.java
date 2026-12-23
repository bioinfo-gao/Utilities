package functionsToUSE;
import javax.swing.*;
import java.awt.*;


/**
<applet code="JTableDemo" width=400 height=200>
</applet>
 */
public class JTableDemo extends JApplet  {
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
    	String[] colHeads ={"Name", "Extension", "ID#"};
        Object[][] data =   {
    		{"Gail","4569","123"},
    		{"Ken","7566","125"},
    		{"Zhen","849","124"},
    		{"Peter","9949","126"},
    		{"TestA","47569","127"},
    		{"Helen","48569","128"}
        };
        JTable table = new JTable(data, colHeads);
        JScrollPane jsp = new JScrollPane(table);
        add(jsp);
    }
}
