package staticMethod;

public class apples {

	public static void main(String[] args) {
		tuna m1= new tuna("Megan","Fox");
		tuna m2= new tuna("Natalie","Portman");
		tuna m3= new tuna("Taylor","Swift");
		tuna m4= new tuna("Lynda","Goodman");
		tuna m5= new tuna("Yang","Chen");
		
		System.out.println(tuna.getMembers());// use a class not object
		System.out.println(m1.getFirst());
		System.out.println(m1.getLast());
		System.out.println(m1.getMembers());
		
		System.out.println(m3.getFirst());
		System.out.println(m3.getLast());
		System.out.println(m3.getMembers());
		
		System.out.println(m5.getFirst());
		System.out.println(m5.getLast());
		System.out.println(m5.getMembers());
	}

}
