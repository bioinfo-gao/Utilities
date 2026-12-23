package collections;
import java.util.*;

public class linkedList {

	public static void main(String[] args) {
		String[] things = {"eggs","laser","hats","pie"};
		LinkedList<String> list1 = new LinkedList<String>();
		
		for (String x : things)
			list1.add(x);
		
		String[] morethings = {"sausage","bacon", "goats", "harrypotter"};
		for (String x : morethings)
			list1.add(x);
		
		LinkedList<String> list2 = new LinkedList<String>();
		
		list1.addAll(list2);
		
		list2=null;
		
		printMe(list1);
		removeStuff(list1, 2,5);
		printMe(list1);
		reverseMe(list1);
		
		
	}
	public static void printMe(Collection<String> l){
		for (String b: l)
		    System.out.printf("%s \t", b);
		System.out.println();
		
	}
	
	public static void removeStuff(Collection<String> l, int from, int to ){
		((AbstractList<String>) l).subList(from, to).clear();
	}
	
	public static void reverseMe(AbstractList<String> l){
		ListIterator<String> bobby = l.listIterator(l.size()) ;
		while (bobby.hasPrevious())
			System.out.printf("%s \t", bobby.previous());
	}

}
