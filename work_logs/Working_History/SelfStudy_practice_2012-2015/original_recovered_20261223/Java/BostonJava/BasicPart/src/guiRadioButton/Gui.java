package guiRadioButton;
import java.awt.*;
import java.awt.event.*;
import javax.swing.*;

public class Gui extends JFrame{
	private JTextField tf;
	private Font pf;
	private Font bf;
	private Font itf;
	private Font bif;
	private JRadioButton pb;
	private JRadioButton bb;
	private JRadioButton ib;
	private JRadioButton bib;
	private ButtonGroup group;
	
	public Gui(){
		super("The TITLE");
		setLayout(new FlowLayout());
		
		tf=new JTextField("tf sentence", 20);
		add(tf);
		pb= new JRadioButton("plain", true);
		bb= new JRadioButton("bold");  //may also set to false
		ib= new JRadioButton("italic");
		bib= new JRadioButton("bold and italic");
		
		add(pb);
		add(bb);
		add(ib);
		add(bib);
		
		group =new ButtonGroup();
		group.add(pb);
		group.add(bb);
		group.add(ib);
		group.add(bib);
		
		pf = new Font("Serif", Font.PLAIN, 28);
		itf = new Font("Serif", Font.ITALIC, 28);
		bf = new Font("Serif", Font.BOLD, 28);
		bif = new Font("Serif", Font.BOLD + Font.ITALIC, 28);
		tf.setFont(pf);
			
		pb.addItemListener(new HandlerClass(pf));
		bb.addItemListener(new HandlerClass(bf));
		ib.addItemListener(new HandlerClass(itf));
		bib.addItemListener(new HandlerClass(bif));
		
	}
	
	private class HandlerClass implements ItemListener{ // ItemListener vs ActionListener
		private Font font;
		
		public HandlerClass(Font f){
			font =f ;
		}
		//set the font from the passed in font
		public void itemStateChanged(ItemEvent e){
			tf.setFont(font);
		}
	}

}
