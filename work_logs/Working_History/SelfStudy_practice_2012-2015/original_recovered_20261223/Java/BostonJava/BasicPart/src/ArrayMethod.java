
public class ArrayMethod {
	public static void main(String[] args){
		int bucky[] =new int[10];
		for(int i=0; i<10;i++){
			bucky[i]=i*i;
			System.out.println(bucky[i]);
		}
		change(bucky);
		for(int y: bucky){
			System.out.println(y);
		}
	
	}
	public static void change(int x[]){
		for(int counter=0; counter<x.length;counter++){
			x[counter]+=5;
			System.out.println(x[counter]);
		}
	}

}
