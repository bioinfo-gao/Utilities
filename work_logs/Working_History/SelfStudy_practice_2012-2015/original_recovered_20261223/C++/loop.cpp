#include<iostream>
#include<cmath>

//void myfun(int nm);
int main(){
    using namespace std;
    int x=0,finger=10,eyes=2, *point1,*point2;
    while(x<10){
    cout<<"This is x"<<x<<endl;
    x++;
    }
    point1=&finger;
    point2=&eyes;
    cout<<finger<<endl;
    cout<<&finger<<endl;
    cout<<eyes<<endl;
    cout<<&eyes<<endl;
    cout<<*point1<<endl;
    cout<<*point2<<endl;
    cout<<point1<<endl;
    cout<<point2<<endl;
    system("pause");
    return 0;
    }
//void myfun(int x){
  //  using namespace std;
    //cout<<"My favorat enumber is "<<x<<endl;
    //}










