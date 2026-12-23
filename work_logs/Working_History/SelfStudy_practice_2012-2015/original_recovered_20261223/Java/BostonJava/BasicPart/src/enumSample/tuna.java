package enumSample;

public enum tuna {
	bucky("nice","22"),
	kelsey("cutie", "12"),
	julie("mistake","12"),
	nicole("italian","13"),
	candy("different","14"),
	erin("I wish","16");
	
	private final String desc;
	private final String year;
	
	tuna(String d, String b){
		desc=d;
		year=b;
	}
	
	public String getDesc(){
		return desc;
	}
	public String getYear(){
		return year;
	}

}
