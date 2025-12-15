using RSG.Rag.Widgets;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RSG.Rag.ViewModel.Widgets
{
    /// <summary>
    /// 
    /// </summary>
    public class SliderUInt16ViewModel : SliderViewModel<UInt16>
    {
        #region Constructor(s)
        /// <summary>
        /// 
        /// </summary>
        /// <param name="widget"></param>
        public SliderUInt16ViewModel(WidgetSlider<UInt16> widget)
            : base(widget)
        {
        }
        #endregion // Constructor(s)
    } // SliderUInt16ViewModel
}
