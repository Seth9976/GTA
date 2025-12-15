using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Xml.Linq;

namespace RSG.ShortcutMenu.Tasks
{
    /// <summary>
    /// 
    /// </summary>
    public class LabelItem : ShortcutItemBase
    {
        /// <summary>
        /// 
        /// </summary>
        /// <param name="elem"></param>
        public LabelItem(XElement elem)
            : base(elem)
        {
        }
    }
}
