package cs565.hw2;
import java.io.*;
import java.util.*;

public class produceRandomGrades<T extends Number> {	
	
	//produce an ArralyList with integer number bewteen 0 and 100
	public ArrayList<Integer> randomInt() {
		ArrayList<Integer> grades;
		grades = new ArrayList<>();
	    for (int i =0; i<5; i++){
	    	Integer g = (int) ((Math.random()*101)%100); //random Integer between 0 to 100
	        grades.add(g);
	     }
	     return grades;
    }
	//produce an ArralyList with double float number bewteen 0 and 100
	public ArrayList<Double> randomDou() {
		ArrayList<Double> grades;
		grades = new ArrayList<>();
	    for (int i =0; i<5; i++){
	    	Double g = Math.random()*100; //random double between 0 to 100
	        grades.add(g);
	     }
	    return grades;
	}
}
	
	