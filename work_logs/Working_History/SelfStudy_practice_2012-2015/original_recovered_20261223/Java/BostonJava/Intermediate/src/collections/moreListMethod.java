package collections;
import java.util.*;
import java.util.List;

public class moreListMethod {
	public static void main(String[] args) {
		String[] stuff ={"babies","watermelon","melons","fudge", "youtube", "zhen", "Gao", "Lena"};
		List<String> ls = Arrays.asList(stuff);
		
		Collections.sort(ls);
		System.out.printf("%s \n", ls); //UPcase in the earlier in ASCII
		
		Collections.sort(ls, Collections.reverseOrder());
		System.out.printf("%s \n", ls); 
		
		String[] stuff2 = new String[8];
		List<String> lsCopy = Arrays.asList(stuff2);
		
		Collections.copy(lsCopy, ls);
		System.out.printf("%s \n", lsCopy);
		
		String[] stuff3 = new String[8];
		List<String> ls3 = Arrays.asList(stuff3);
		
		Collections.fill(ls3, "X");
		System.out.printf("%s \n", ls3);
		
		}

}
