package cs565.hw5;

public class LongTask extends Thread {
	private SharedResults sharedData;
	private int start, end;
	private int subresult=0;
	String name;
	
	public LongTask(SharedResults sD, int st, int ed) {
		name = "Thread_" + st + "_" + ed;
		this.sharedData=sD;
		this.start=st; 
		this.end=ed;
		setName(name);
		}	
	// add the numbers
	public  void run() {
		for (int i=start; i <=end; i++) {
			subresult +=i;
			try {
				Thread.sleep((long)(10 * Math.random()));
			} catch (InterruptedException e) {}
		}
		
		sharedData.addToResult(subresult);
		sharedData.getResult();
	}
}
