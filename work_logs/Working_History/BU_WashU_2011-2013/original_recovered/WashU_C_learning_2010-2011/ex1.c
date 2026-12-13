#include <cstdlib>
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

void swapbyref(int &, int &);
void swapbyadd(int *, int *);

int main(int argc, char *argv[])
{
    cout << " Exchange two number through middle refernce number" << endl;
    int x, y;
    cout << " Please enter number x:";
    cin >> x;
    cout << " Please enter number y:";
    cin >> y;
    cout << " x=" << x << ", y=" << y
	<< ",x address = " << &x << ", y address =" << &y << endl;
    swapbyref(x, y);

    cout << " the exchanged results are following : " << endl;
    cout << " x=" << x << ", y=" << y
	<< ", x address =" << &x << ", y address =" << &y << endl;

    cout << endl << endl;

    cout << " Exchange two numbers through pin" << endl;
    int k, z;
    cout << " Please enter number k£º";
    cin >> k;
    cout << " Please enter number z£º";
    cin >> z;
    cout << " k=" << k << ", z=" << z
	<< ", k address =" << &k << ", z address =" << &z << endl;
    swapbyadd(&k, &z);
    cout << " The exchanged results are following: " << endl;
    cout << " k=" << k << ", z=" << z
	<< ", k address =" << &k << ", z address =" << &z << endl;
    system("PAUSE");
    return 0;
}

void swapbyref(int &a, int &b)
{
    int t;
    cout << " a=" << a << ", b=" << b
	<< ", a address=" << &a << ", b address=" << &b
	<< ", enter swapbyref()function to exchange the two numbers" <<
	endl;
    t = a;
    a = b;
    b = t;
    cout << " a=" << a << ", b=" << b
	<< ", a address =" << &a << ", b address =" << &b
	<< ", leave swapbyref()function for exchange the two numbers" <<
	endl;
}

void swapbyadd(int *a, int *b)
{
    int t;
    cout << " enter swapbyadd()function to exchange two numbers" << endl;
    cout << " a=" << a << ", b=" << b
	<< " *a=" << *a << ", *b=" << *b
	<< ", a address =" << &a << ", b address=" << &b << endl;
    t = *a;
    *a = *b;
    *b = t;
    cout << " Leave swapbyadd()function for two numbers exchange" << endl;
    cout << " a=" << a << ", b=" << b
	<< " *a=" << *a << ", *b=" << *b
	<< ", a address =" << &a << ", b address=" << &b << endl;
}
