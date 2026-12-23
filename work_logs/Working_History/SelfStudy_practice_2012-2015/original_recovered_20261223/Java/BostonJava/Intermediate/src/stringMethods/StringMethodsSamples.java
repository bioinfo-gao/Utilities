package stringMethods;

public class StringMethodsSamples {

	public static void main(String[] args) {
		String[] words = {"funk","chunk","furry","barconator"};
		
		for(String w : words){
			if(w.startsWith("fu"))
				System.out.println(w+ " starts with fu");
		}
		for(String w : words){
			if(w.endsWith("unk"))
				System.out.println(w+ " ends with unk");
		}
		
		String a = "abcd";
		String b = "gao";
		String c = "Gao";
		String d = "Gao";
		if(a.equals("abcd")) System.out.println("is same!");
		if(b.equals(c)) System.out.println("is same!");
		if(b.equals(d)) System.out.println("is same!");
		if(b.equalsIgnoreCase(c)) System.out.println("is same!");
		System.out.println(a+b);
		System.out.println(c.concat(d));
		System.out.println(a.replace("bcd","pple"));
		
		String e = "     monster    ";
		System.out.println(e.trim());
		
		String s = "buckyrobertsbuckyrobert";
		System.out.println(s.indexOf('k'));
		System.out.println(s.indexOf('k', 5));
		System.out.println(s.indexOf("roberts"));
	}

}
