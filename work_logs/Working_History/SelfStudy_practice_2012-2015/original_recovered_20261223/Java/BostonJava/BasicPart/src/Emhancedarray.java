
public class Emhancedarray {
	public static void main(String[] args){
		int bucky[] =new int[10];
		int sum=0;
		for(int i=0; i<10;i++){
			bucky[i]=i*i;
			System.out.println(bucky[i]);
		}
		
		for(int x: bucky){
			sum+=x;
		}
		System.out.println("=============");
		System.out.println(sum);
	}

}
