
public class UsingTime {

	public static void main(String[] args) {
		Time timepoint1= new Time();
		System.out.println(timepoint1.toMilitray());
		System.out.println(timepoint1.toRegular());
		Time timepoint2= new Time();
		timepoint2.setTime(13,0,50);
		System.out.println(timepoint2.toMilitray());
		System.out.println(timepoint2.toRegular());
		Time timepoint3= new Time();
		timepoint3.setTime(24,577,50);
		System.out.println(timepoint3.toMilitray());
		System.out.println(timepoint3.toRegular());
		Time timepoint4= new Time();
		timepoint4.setTime(13,-2,50);
		System.out.println(timepoint4.toMilitray());
		System.out.println(timepoint4.toRegular());
	}

}
