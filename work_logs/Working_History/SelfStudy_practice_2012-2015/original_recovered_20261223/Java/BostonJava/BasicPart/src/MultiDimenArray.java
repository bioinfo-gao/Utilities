
public class MultiDimenArray {
	public static void main(String[] args){
		int gao[][]={{2,4,6,8,10},{3,5,7},{2,3,5,7,9,11}};
	    display(gao); 
	}
	public static void display(int[][] x){
		for(int r=0; r<x.length;r++){
			System.out.println("row  " + r);
			for(int  c=0; c<x[r].length;c++){
			    System.out.print(x[r][c]+"\t");
		    }
			System.out.println();
	    }
	}
}
