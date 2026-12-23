package polymorphism;

public class apples {

	public static void main(String[] args) {
		fatty bucky = new fatty();
		food t[]= new food[2];
		t[0]= new tuna();
		t[1]=new potpie();
		
		for (int i=0;i<2;i++){
			t[i].eat();
		}
		bucky.digest(t[0]);
	}

}