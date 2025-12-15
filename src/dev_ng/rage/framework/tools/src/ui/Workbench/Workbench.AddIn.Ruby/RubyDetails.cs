using System;
using System.Reflection;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using Workbench.AddIn;
using Workbench.AddIn;
using Workbench.AddIn.UI;

namespace Workbench.AddIn.Ruby
{
    
    /// <summary>
    /// Ruby Plugin Details.
    /// </summary>
    [ExportExtension(Workbench.AddIn.ExtensionPoints.PluginInformation,
        typeof(IPluginDetails))]
    class RubyDetails : IPluginDetails
    {
        #region Constants
        /// <summary>
        /// 
        /// </summary>
        private static readonly String AUTHOR = "David Muir <david.muir@rockstarnorth.com>";
        #endregion // Constants

        #region Properties and Associated Member Data
        /// <summary>
        /// 
        /// </summary>
        public BitmapSource Image 
        { 
            get; 
            private set;
        }

        /// <summary>
        /// 
        /// </summary>
        public String Title 
        {
            get { return this.AssInfo.Title; } 
        }

        /// <summary>
        /// 
        /// </summary>
        public String Version 
        {
            get { return this.AssInfo.FileVersion; } 
        }

        /// <summary>
        /// 
        /// </summary>
        public String Author 
        {
            get { return AUTHOR; } 
        }

        /// <summary>
        /// 
        /// </summary>
        public String Copyright
        {
            get { return this.AssInfo.Copyright; }
        }
        #endregion // Properties and Associated Member Data

        #region Member Data
        /// <summary>
        /// 
        /// </summary>
        private RSG.Base.Reflection.AssemblyInfo AssInfo;
        #endregion // Member Data

        #region Constructor(s)
        /// <summary>
        /// Default constructor.
        /// </summary>
        public RubyDetails()
        {
            this.AssInfo = new RSG.Base.Reflection.AssemblyInfo(
                Assembly.GetExecutingAssembly());

            BitmapSource b = System.Windows.Interop.Imaging.CreateBitmapSourceFromHBitmap(
                Resources.Images.RubyIcon80x80.GetHbitmap(),
                IntPtr.Zero,
                System.Windows.Int32Rect.Empty,
                System.Windows.Media.Imaging.BitmapSizeOptions.FromEmptyOptions());
            this.Image = (BitmapSource)b;
        }
        #endregion // Constructor(s)
    }

} // Workbench.AddIn.Ruby namespace
