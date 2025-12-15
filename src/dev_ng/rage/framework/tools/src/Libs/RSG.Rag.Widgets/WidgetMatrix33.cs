using RSG.Rag.Core;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RSG.Rag.Widgets
{
    /// <summary>
    /// 
    /// </summary>
    //[WidgetGuidAttribute('m', 't', 'x', '9')]
    public class WidgetMatrix33 : WidgetMatrix
    {
        #region Constructor(s)
        /// <summary>
        /// 
        /// </summary>
        public WidgetMatrix33(uint id, IWidgetResolver resolver, IPacketDispatcher dispatcher)
            : base(id, resolver, dispatcher)
        {
        }
        #endregion // Constructor(s)

        #region Properties
        /// <summary>
        /// 
        /// </summary>
        public override int NumRows
        {
            get { return 3; }
        }

        /// <summary>
        /// 
        /// </summary>
        public override int NumColumns
        {
            get { return 3; }
        }
        #endregion // Properties
    } // WidgetMatrix33
}
