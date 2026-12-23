package guiJMulitpleList;
import java.awt.*;
import java.awt.event.*;

import javax.swing.*;
import javax.swing.event.ListSelectionEvent;
import javax.swing.event.ListSelectionListener;

public class Gui extends JFrame{
	
	private JList leftlist;
	private JList rightlist;
	private JButton movebutton;
	private static String[] foods={"bacon","wings", "ham", "beef", "meatball"};
	
	public Gui(){
		super("The TITLE");
		setLayout(new FlowLayout());
		
		leftlist=new JList(foods);
		leftlist.setVisibleRowCount(3);
		leftlist.setSelectionMode(ListSelectionModel.MULTIPLE_INTERVAL_SELECTION);
		add(new JScrollPane(leftlist));
		
		movebutton = new JButton("Move -->");
		add(movebutton);
		movebutton.addActionListener(
				new ActionListener(){ 
					@SuppressWarnings("deprecation")
					public void actionPerformed(ActionEvent e) {
						rightlist.setListData(leftlist.getSelectedValues());
					}
				}
		);
		rightlist=new JList();
		rightlist.setVisibleRowCount(3);
		rightlist.setFixedCellWidth(100); // as it is vacant list, add width and height to showup
		rightlist.setFixedCellHeight(15);
		rightlist.setSelectionMode(ListSelectionModel.MULTIPLE_INTERVAL_SELECTION);
		add(new JScrollPane(rightlist));
		

	}

}
