package enumSample;
import java.util.EnumSet;
public class apple {

	public static void main(String[] args) {
		for(tuna people:tuna.values()){
		    System.out.printf("%s\t%s\t%s\n", people, people.getDesc(),people.getYear());
		}
		System.out.printf("\nAnd now for the range of constants");
		for(tuna people:EnumSet.range(tuna.kelsey, tuna.candy)){
		    System.out.printf("%s\t%s\t%s\n", people, people.getDesc(),people.getYear());
		}
	}

}
