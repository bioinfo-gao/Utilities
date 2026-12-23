package cs565.hw5;
public class Test {
	public static void main(String[] args) {
		
		SharedResults jointAccount = new SharedResults();
	
		LongTask p1 = new LongTask(jointAccount,1,100);
		LongTask p2 = new LongTask(jointAccount,101,200);
		LongTask p3 = new LongTask(jointAccount,201,300);
		LongTask p4 = new LongTask(jointAccount,301,400);
		LongTask p5 = new LongTask(jointAccount,401,500);
		
		p1.start();
		p2.start();
		p3.start();
		p4.start();
		p5.start();
		
		try {
			p1.join();	
			p2.join();
			p3.join();
			p4.join();
			p5.join();
			
		} catch (InterruptedException e) {
			e.printStackTrace();		
		}
		
		System.out.println("Result = " + jointAccount.getResult()); 
	}
}