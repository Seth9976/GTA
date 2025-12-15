using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace speechgen
{
    [System.Serializable]
    public class LineToBuild
    {
        public string Speaker { get; set; }
        public string Text { get; set; }
        public string FileName { get; set; }
        public uint MaxFileSize { get; set; }
    }
}
