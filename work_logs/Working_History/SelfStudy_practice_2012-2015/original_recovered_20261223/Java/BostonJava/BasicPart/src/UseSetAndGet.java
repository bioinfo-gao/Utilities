public class UseSetAndGet {
	
	public static void main(String[] args){
		SetAndGet t1= new SetAndGet();
		SetAndGet t2= new SetAndGet(5);
		SetAndGet t3= new SetAndGet(5,12);
		SetAndGet t4= new SetAndGet(5,12,38);
		System.out.printf("%s\n", t1.toMilitary());
		System.out.printf("%s\n", t2.toMilitary());
		System.out.printf("%s\n", t3.toMilitary());
		System.out.printf("%s\n", t4.toMilitary());
	}
	
}
