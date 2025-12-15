using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace ConsoleApplication1
{
    class Program
    {
        static void Main(string[] args)
        {
            WCFTestClient.TestClient testClient = new WCFTestClient.TestClient();
            testClient.Run();
            testClient.Stop();
        }
    }
}
