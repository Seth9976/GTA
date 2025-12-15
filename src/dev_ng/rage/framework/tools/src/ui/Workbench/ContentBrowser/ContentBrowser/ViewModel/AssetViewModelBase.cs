using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Text;
using System.Windows;
using System.Windows.Threading;
using RSG.Base.Editor;
using RSG.Base.Editor.Command;
using RSG.Model.Common;
using RSG.Base.Windows.DragDrop;

namespace ContentBrowser.ViewModel
{
    /// <summary>
    /// Abstract base class for all view model objects that are apart of the browser item source
    /// </summary>
    public class AssetViewModelBase : ModelBase, IAssetViewModel, IDragSource
    {
        #region Members

        private IAsset m_assetModel;
        private Boolean m_isSelected = false;
        private Boolean m_isExpanded = false;

        #endregion // Members

        #region Properties

        /// <summary>
        /// A IAsset reference to the model the view model
        /// is representing
        /// </summary>
        public IAsset Model
        {
            get { return m_assetModel; }
            set
            {
                SetPropertyValue(value, () => Model,
                    new RSG.Base.Editor.Command.PropertySetDelegate(
                        delegate(Object newValue)
                        {
                            m_assetModel = (IAsset)newValue;
                        }
                ));
            }
        }
   
        /// <summary>
        /// Selection property for this ViewModel.
        /// </summary>
        public Boolean IsSelected
        {
            get { return m_isSelected; }
            set
            {
                SetPropertyValue(value, () => IsSelected,
                    new RSG.Base.Editor.Command.PropertySetDelegate(
                        delegate(Object newValue)
                        {
                            m_isSelected = (Boolean)newValue;
                            this.OnSelectionChanged(!value, value);
                        }
                ));
            }
        }

        /// <summary>
        /// Expansion property for this ViewModel.
        /// </summary>
        public Boolean IsExpanded
        {
            get { return m_isExpanded; }
            set
            {
                SetPropertyValue(value, () => IsExpanded,
                    new RSG.Base.Editor.Command.PropertySetDelegate(
                        delegate(Object newValue)
                        {
                            m_isExpanded = (Boolean)newValue;
                            this.OnExpansionChanged(!value, value);
                        }
                ));
            }
        }

        /// <summary>
        /// The main name property which by default
        /// will be shown as the header for a browser item
        /// </summary>
        public virtual String Name
        {
            get { return this.Model.Name; }
        }

        /// <summary>
        /// A collection of all the commands that are attached to this view model
        /// </summary>
        public ObservableCollection<Workbench.AddIn.Commands.IWorkbenchCommand> Commands
        {
            get;
            set;
        }

        /// <summary>
        /// The default command for this asset. This can be null but if not will be the command executed
        /// when the user double clicks and the command will be in bold in the right click menu.
        /// </summary>
        public Workbench.AddIn.Commands.IWorkbenchCommand DefaultCommand
        {
            get;
            set;
        }

        #endregion // Properties

        #region Constructor

        /// <summary>
        /// Default constructor
        /// </summary>
        public AssetViewModelBase(IAsset model)
            : base()
        {
            this.Model = model;
        }

        #endregion // Constructor

        #region Virtual Functions

        /// <summary>
        /// This gets called whenever the selection state for this view model
        /// has changed
        /// </summary>
        protected virtual void OnSelectionChanged(Boolean oldValue, Boolean newValue)
        {
        }

        /// <summary>
        /// This gets called whenever the expansion state for this view model
        /// has changed
        /// </summary>
        protected virtual void OnExpansionChanged(Boolean oldValue, Boolean newValue)
        {
        }

        /// <summary>
        /// Gets called when a drag operation is started on a UI Element bound to this 
        /// </summary>
        public virtual Object StartDrag(DragInfo dragInfo)
        {
            dragInfo.Effects = DragDropEffects.Move;
            return this.Model;
        }

        #endregion // Virtual Functions

        #region Object Overrides

        /// <summary>
        /// Make sure the name is returned on ToString
        /// </summary>
        public override String ToString()
        {
            return this.Name;
        }

        /// <summary>
        /// Gets the hash code for this level
        /// using the name property
        /// </summary>
        public override int GetHashCode()
        {
            return this.Name.GetHashCode();
        }

        #endregion // Object Overrides
    } // BrowserItemViewModelBase
} // BrowserItemViewModelBase
