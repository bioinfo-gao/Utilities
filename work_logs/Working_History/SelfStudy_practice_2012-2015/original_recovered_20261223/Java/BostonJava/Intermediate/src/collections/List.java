package collections;
import java.util.*;

public class List {

	public static void main(String[] args) {
		String[] things = {"eggs","laser","hats","pie"};
		ArrayList<String> list1 = new ArrayList<String>();
		
		for (String x : things)
			list1.add(x);
		
		String[] morethings = {"laser","hats"};
		
		ArrayList<String> list2 = new ArrayList<String>();
		
		for (String y : morethings)
			list2.add(y);
		
		for (int i=0;i<list1.size();i++){
			System.out.printf("%s ", list1.get(i));
		}
		System.out.printf("\n");
		
		for (int i=0;i<list2.size();i++){
			System.out.printf("%s ", list2.get(i));
		}
		System.out.printf("\n");
		
		editlist(list1,list2);
		
		for (int i=0;i<list1.size();i++){
			System.out.printf("%s ", list1.get(i));
		}
	}
	public static void editlist(Collection<String> l1,Collection<String> l2 ){
		Iterator<String> it = l1.iterator();
		while(it.hasNext()){
			if(l2.contains(it.next()))
				it.remove();
		}
	}

}
