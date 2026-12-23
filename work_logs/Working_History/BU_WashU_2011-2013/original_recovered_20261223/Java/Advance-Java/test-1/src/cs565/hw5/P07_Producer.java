package cs565.hw5;

public class P07_Producer extends Thread {
	private P06_Account account;
	
	public P07_Producer(P06_Account a) {
		super("ProducerThread");
		this.account = a;
	}	
	// do 5 deposits into the account
	public void run() {
		for (int i = 1; i <=5; i++) {
			int amount = (int)(1000 * Math.random());
			account.deposit(amount, i);
			try {
				Thread.sleep((long)(5000 * Math.random()));
			} catch (InterruptedException e) {}
		}
	}
}
