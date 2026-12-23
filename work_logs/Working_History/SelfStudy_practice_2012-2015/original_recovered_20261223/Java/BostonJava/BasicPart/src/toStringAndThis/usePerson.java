package toStringAndThis;

public class usePerson {
	public static void main(String args[]){
		thisParameter d1= new thisParameter(9,28,1976);
		PersonWith_This p1= new PersonWith_This("Zhen Gao", d1);
		System.out.println(p1);
	}

}
