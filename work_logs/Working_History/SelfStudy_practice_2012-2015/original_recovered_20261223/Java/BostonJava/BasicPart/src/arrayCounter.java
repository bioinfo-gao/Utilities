import java.util.Random;
public class arrayCounter {
	public static void main(String[] args){
		int freq[] =new int[7];
		Random rand= new Random();
		
		for(int roll=0; roll<1000;roll++){
			++freq[1+rand.nextInt(6)];
		}
		System.out.println("Face\tFreqency");
		
		for(int i=1; i<freq.length;i++){
			System.out.println(i+"\t"+freq[i]);
		}
	}

}
