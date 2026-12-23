package collections;
import java.util.*;

public class listToArray {
	public static void main(String[] args) {
		String[] stuff ={"babies","watermelon","melons","fudge"};
		for (String x: stuff)
			System.out.printf("%s ", x);
		System.out.println();
		
		LinkedList<String> thelist = new  LinkedList<String>(Arrays.asList(stuff));
		
		thelist.add("pumpking");
		thelist.addFirst("1st_Thing");
		
		stuff = thelist.toArray(new String[thelist.size()]); //list back to array
		
		for (String x: stuff)
			System.out.printf("%s ", x);

	}

}
