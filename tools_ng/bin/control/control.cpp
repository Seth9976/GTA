// Control
// cl /EHsc control.cpp
#include <iostream>
#include <process.h>
int main()
{
    std::cout << "Executing control program." << std::endl;
	return _execlp("cmd", "/K", "X:\\gta5\\tools_ng\\bin\\control\\control.bat", static_cast<char*>(0));
}
