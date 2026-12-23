package FilePackage;
import java.io.File;
import java.util.*;

public class appleReadFile {

	public static void main(String[] args) {
		readFile g = new readFile();
		g.openFile();
		g.readRecords();
		g.closeFile();

	}

}
