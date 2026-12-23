#include<iostream>
#include<cmath>
#include<fstream>
#include<cstdlib>

using namespace std;

int main(){
    
    ofstream myfile1;
    ifstream myfile2;
    myfile1.open("New1.txt");
    myfile1<<"this is a test of file operation\n";
    myfile1.close();
    myfile2.open("New1.txt");
    char word[50];
    myfile2>>word;
    while (myfile2.good()){
          cout<< word << " ";
       //  myfile2>>word;
          }
    cout<<word;  
    system("pause");
    return 0;
    }









