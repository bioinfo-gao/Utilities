package exceptionHandling;
import java.util.*;

public class sample {

	public static void main(String[] args) {
        Scanner input = new Scanner(System.in);
        int x =1;
        do{
	        try{
		        System.out.println("Enter first num: ");
		        int n1 = input.nextInt();
		        System.out.println("Enter second num: ");
		        int n2 = input.nextInt();
		        int division = n1/n2;
		        System.out.println(division);
		        x=2;
	        }catch(Exception e){
	        	System.out.println("There is mistakes");
	        }
        }while(x==1);
	}

}
