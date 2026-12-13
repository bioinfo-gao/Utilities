package cs565.hw1;
//Description: The base class of Employee 
class Employee
{
	private String 	name;
	private int	wageRate;
	
	// Constructor with two arguments
	
	public Employee(String theName, int theWageRate)
	{
		name = theName;
		wageRate = theWageRate; 
	}
	
	// Public methods
	public void setName(String EmployeeName)
	{
		name = EmployeeName;
	}
	
	public String getName()
	{
		return name;
	}
	
	public void setWageRate(int wRate)
	{
		wageRate = wRate;
	}
	
	public int getWageRate()
	{
		return wageRate;
	}
	
	// return a printed representation for this object
	public double computePayStub(double hours)
	{
		if(hours<=40)
		    return hours*wageRate/40.0;
		else
		    return (double)wageRate;
	}
	
	public String toString()
	{
		return  "Employee : " + name + " @$ " + wageRate + "/week";
	}
}

//Description: subclass of consultant 
class  consultant extends Employee{
    public consultant(String theName,int theWageRate)
    {
        super (theName, theWageRate); 
    }
    //Override computePayStub method
    public double computePayStub(double hours)
    {
        if(hours<=40){
  	        return getWageRate()*hours;
        }else if (hours <=50){
      	    return getWageRate()*40 +((hours-40)*getWageRate())*1.5;
        }else {
      	    return getWageRate()*40 +((50-40)*getWageRate())*1.5;
        }
    }

    public String toString (){
        return "Consultant: "+ getName() + " @$ " + getWageRate() + "/hour";
    }
} 