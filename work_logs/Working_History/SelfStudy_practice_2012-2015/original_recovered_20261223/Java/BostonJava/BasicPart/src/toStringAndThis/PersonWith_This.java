package toStringAndThis;


public class PersonWith_This {
	private String name;
	private thisParameter birthday;

	public PersonWith_This(String n, thisParameter date) {
		name=n;
		birthday=date;
	}
	public String toString() {
        return String.format("My name is %s  My birthday is %s ",name,birthday); 
	}

}
