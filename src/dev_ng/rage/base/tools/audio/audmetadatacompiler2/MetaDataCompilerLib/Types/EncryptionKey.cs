using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace rage.Types {

    public class EncryptionKey {

        public string part0 { get; private set; }
        public string part1 { get; private set; }
        public string part2 { get; private set; }
        public string part3 { get; private set; }

        public EncryptionKey(string key)
        {
            string[] parts = key.Split(',');
            if(parts.Count()!=4)throw new Exception("Key needs to be specified in four comma separated hex values");
            foreach (string part in parts)
            {
                try
                {
                    Convert.ToUInt32(part, 16);
                }
                catch (Exception ex)
                {
                    throw new Exception("Part "+part+" of key is not a valid hex value");
                }
            }

            part0 = parts[0];
            part1 = parts[1];
            part2 = parts[2];
            part3 = parts[3];
        }

        public override string ToString()
        {
            return part0+","+part1+","+part2+","+part3;
        }
    }
}
