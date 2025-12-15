using System;
using System.Collections.Generic;
using System.Text;
using System.Threading.Tasks;
using rage.ToolLib.CmdLine;

namespace LogImportService
{
    public class ServiceConfiguration: CommandLineConfiguration
    {
        public ServiceConfiguration(string[] args)
            : base(args)
        {
        }


    }
}
