import java.util.Scanner;
public class calculator {
	public static void main(String args[]){
		Scanner inputInfo = new Scanner(System.in);
		double fnum, snum, answer;
		System.out.println("Please enter first number ");
		fnum=inputInfo.nextDouble();
		System.out.println("Please enter second number ");
		snum=inputInfo.nextDouble();
		answer = fnum + snum;
		System.out.println("The answer is :" + answer);
		
	}
}