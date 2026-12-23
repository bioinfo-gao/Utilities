
public class array {
	public static void main(String[] args){
		int bucky[] =new int[10];
		int gao[]={2,4,6,8,10};
		int sum=0;
		for(int i=0; i<10;i++){
			bucky[i]=i;
			System.out.println(bucky[i]);
		}
		System.out.println("=============");
		
		for(int i=0; i<gao.length;i++){
			System.out.println(gao[i]);
			sum+=gao[i];
		}
		System.out.println("=============");
		System.out.println(sum);
	}

}
