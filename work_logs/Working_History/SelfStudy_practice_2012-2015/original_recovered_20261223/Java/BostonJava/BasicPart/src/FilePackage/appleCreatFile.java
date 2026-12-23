package FilePackage;
import java.io.File;
import java.util.*;

public class appleCreatFile {

	public static void main(String[] args) {
		creatingFile g = new creatingFile();
		g.openFile();
		g.addRecords();
		g.closeFile();

	}

}
