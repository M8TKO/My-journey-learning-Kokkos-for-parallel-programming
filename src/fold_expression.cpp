#include<iostream>

template<typename T>
struct func{
    void operator()(T t) const {
        std::cout << "Functor call with argument = " << t << std::endl;
    }
};

template<typename F, typename ...Args>
void do_a_fold(const F f, Args ...args){
   (f(args),...);
   //f(args...);
}

int main(){
    func<int> f;
    do_a_fold(f, 1,2,3);
    return 0;
}