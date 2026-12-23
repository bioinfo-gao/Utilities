package Graphics;
import javax.swing.JFrame;

public class apple {

	public static void main(String[] args) {
	    JFrame f = new JFrame("Title");
	    f.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
	    Gui bucky = new Gui();
	    f.add(bucky);
	    f.setSize(500, 500);
	    f.setVisible(true);
	}

}
