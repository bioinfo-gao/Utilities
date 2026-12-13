package cs520.hw6;
public class SharedResults {
	private  int result=0;
	
	// add the the given integer argument and adds it to the shared result.
	public synchronized void addToResult(int amount) {
		result +=amount;
		System.out.printf( "%s, is adding %d, the accumulated value is %d\n",
				Thread.currentThread().getName(), amount, result);		
		notifyAll();
	}
	
	public synchronized int getResult() {
		try {
			wait();
		} catch (InterruptedException e) {
			e.printStackTrace();
		}
		notifyAll();
		return result;
	}
}

	
	


