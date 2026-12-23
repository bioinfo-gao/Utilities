package databases;
// Demonstrate FileReader. 
// This program uses try-with-resources. It requires JDK 7 or later. 
 
import java.io.*; 
 
public class P16_FileReaderDemo { 
  public static void main(String args[]) { 
 
    try ( FileReader fr = new FileReader("src/bookCode/ch19/P16_FileReaderDemo.java") ) 
    { 
      int c; 
 
      // Read and display the file. 
      while((c = fr.read()) != -1) System.out.print((char) c); 
 
    } catch(IOException e) { 
      System.out.println("I/O Error: " + e); 
    } 
  } 
} 

