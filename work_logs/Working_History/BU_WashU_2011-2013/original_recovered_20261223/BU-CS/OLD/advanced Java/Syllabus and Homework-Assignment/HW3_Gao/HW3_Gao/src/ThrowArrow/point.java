package ThrowArrow;
import java.util.ArrayList;

//record the points in arrayList 
public class point {
	private int x;
	private int y;
	// Constructor
	public point(int x, int y) 	{
		this.setX(x);
		this.setY(y);
	}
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
	
	static ArrayList<point> pointsList = new ArrayList<point>();
	static   public ArrayList<point> addpoints(point p) {
	    pointsList.add(p);
	    return pointsList;
	 }
	
	public static ArrayList<point> getPointsList() {
		return pointsList;
	}
	public static void setPointsList(ArrayList<point> pointsList) {
		point.pointsList = pointsList;
	}
	public static ArrayList<point> removeAll() {
		 pointsList= getPointsList();
         pointsList.clear();
		 return pointsList;
	 }
}

