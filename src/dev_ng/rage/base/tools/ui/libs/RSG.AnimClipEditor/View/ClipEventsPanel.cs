using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Input;

using RSG.AnimClipEditor.ViewModel;

namespace RSG.AnimClipEditor.View
{
    //public class ClipEventsPanel : StackPanel
    //{
    //    #region Properties
    //    public IEnumerable<TagViewModel> SelectedItems
    //    {
    //        get
    //        {
    //            return _SelectedItems;
    //        }
    //        set
    //        {
    //            _SelectedItems = value;
    //        }
    //    }
    //    IEnumerable<TagViewModel> _SelectedItems;
    //    #endregion // Properties

    //    #region Public Methods
    //    public void DeselectAll()
    //    {
    //        this.SelectedItems = CollectSelectedItems();
    //        foreach (TagViewModel item in this.SelectedItems)
    //        {
    //            item.IsSelected = false;
    //        }
    //    }

    //    public IEnumerable<TagViewModel> CollectSelectedItems()
    //    {
    //        List<TagViewModel> selectedItems = new List<TagViewModel>();
    //        ClipViewModel cvm = this.DataContext as ClipViewModel;
    //        foreach (ClipEventViewModel cevm in cvm.TagTracks)
    //        {
    //            foreach (TagViewModel tvm in cevm.Tags)
    //            {
    //                selectedItems.Add(tvm);
    //            }
    //        }
    //        return selectedItems;
    //    }
    //    #endregion // Public Methods

    //    #region Private Methods

    //    #endregion

    //    #region Events
    //    protected override void OnMouseLeftButtonUp(System.Windows.Input.MouseButtonEventArgs e)
    //    {
    //        base.OnMouseLeftButtonUp(e);
    //        DeselectAll();

    //        e.Handled = true;
    //    }
    //    #endregion // Events
    //}
}
