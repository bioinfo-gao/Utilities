package classes;

import java.awt.event.WindowAdapter;
import java.awt.event.WindowEvent;
import javax.swing.*;

@SuppressWarnings("serial")
public class UseJTable extends JFrame {

  String data[][] = {{"John", "Sutherland", "Student"},
                     {"George", "Davies", "Student"},
                     {"Melissa", "Anderson", "Associate"},
                     {"Stergios", "Maglaras", "Developer"}, };

  String fields[] = {"Name", "Surname", "Status"};

public UseJTable(String title, String fields[], String data[][]  ) {
    super( title );
   // setSize( 150, 150 );
    addWindowListener( new WindowAdapter() {
      public void windowClosing( WindowEvent we ) {
        dispose();
        System.exit( 0 );
      }
    } );
    
    init();
    pack();
    setVisible( true );
  }

public UseJTable(String title) {
    super( title );
    //setSize( 150, 150 );
    addWindowListener( new WindowAdapter() {
      public void windowClosing( WindowEvent we ) {
        dispose();
        System.exit( 0 );
      }
    } );
    
    
    init();
    pack();
    setVisible( true );
  }

@SuppressWarnings("unused")
public static void main( String[] argv ) {
	  UseJTable myTable = new UseJTable("JTable Example" );
  }

private void init() {
    JTable jt = new JTable( data, fields );
    JScrollPane pane = new JScrollPane( jt );
    getContentPane().add( pane );
  }
}
