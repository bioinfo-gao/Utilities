package PI_calculation;

import java.util.ArrayList;

//record the points and assorted them to arrayLists according to their distance from the center
public class point {
	private int x;
	private int y;
	double distance;
	// Constructor
	public point(int x, int y) 	{
		this.setX(x);
		this.setY(y);
	}
	//get and set methods
	public int getX() {
		return x;
	}
	public void setX(int x) {
		this.x = x;
	}
	public int getY() {
		return y;
	}
	public void setY(int y) {
		this.y = y;
	}
	//calculate the distance from the center
	public double calculatedistance(){
	    distance = Math.sqrt((getX()-300)*(getX()-300) + (getY()-300)*(getY()-300));
	    return distance; 
	}
	//assorted points to arrayLists according to their distance from the center
	static ArrayList<point> pointsList = new ArrayList<point>();
	static ArrayList<point> innerPointsList = new ArrayList<point>();
	static ArrayList<point> outerPointsList = new ArrayList<point>();
	
	static   public ArrayList<point> addPoints(point p) {
	    pointsList.add(p);
	    return pointsList;
	}
	static   public ArrayList<point> addInnerPoints(point p) {
	    if (p.calculatedistance()<=200){
	    	innerPointsList.add(p);	
	    }
	    return innerPointsList;
	 }
	static   public ArrayList<point> addOuterPoints(point p) {
	    if (p.calculatedistance()>200){
		    outerPointsList.add(p);	
    	} 
	    return outerPointsList;
	}
	
	public static ArrayList<point> getPointsList() {
		return pointsList;
	}
	
	public static void setPointsList(ArrayList<point> pointsList) {
		point.pointsList = pointsList;
	}
	
	//the removeAll method to clear the history when necessary
	public static ArrayList<point> removeAll() {
		 pointsList= getPointsList();
         pointsList.clear();
		 return pointsList;
	 }
}
