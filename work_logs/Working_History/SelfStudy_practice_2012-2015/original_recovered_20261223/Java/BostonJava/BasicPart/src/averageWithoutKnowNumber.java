
public class averageWithoutKnowNumber {

	public static void main(String[] args) {
		 int ave1=average(3988,8,19);
		 System.out.println(ave1);
         System.out.println(average(3,8,19));
	}
	public static int average(int... numbers) {
		int total=0;
		for (int x: numbers)
			total+=x;
        return total/numbers.length; 
	}
	
	
}
