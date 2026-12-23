package theeads;

public class Bucky {
    public static void main(String[] args) {
       
        Thread t1 = new Thread(new Tuna("one"));
        Thread t2 = new Thread(new Tuna("two"));
        Thread t3 = new Thread(new Tuna("three"));
        Thread t4 = new Thread(new Tuna("Four"));
       
        t1.start(); // start() means call run method
        t2.start();
        t3.start();
        t4.start();
    }
}