using System;
using System.Collections;
using System.ComponentModel;
using System.Configuration.Install;

namespace ApacheService
{
	/// <summary>
	/// Summary description for ProjectInstaller.
	/// </summary>
	[RunInstaller(true)]
	public class ProjectInstaller : System.Configuration.Install.Installer
	{
		private System.ServiceProcess.ServiceProcessInstaller ApachePatchProcessInstaller;
		private System.ServiceProcess.ServiceInstaller ApachePatchServiceInstaller;
		/// <summary>
		/// Required designer variable.
		/// </summary>
		private System.ComponentModel.Container components = null;

		public ProjectInstaller()
		{
			// This call is required by the Designer.
			InitializeComponent();

			// TODO: Add any initialization after the InitializeComponent call
		}

		/// <summary> 
		/// Clean up any resources being used.
		/// </summary>
		protected override void Dispose( bool disposing )
		{
			if( disposing )
			{
				if(components != null)
				{
					components.Dispose();
				}
			}
			base.Dispose( disposing );
		}


		#region Component Designer generated code
		/// <summary>
		/// Required method for Designer support - do not modify
		/// the contents of this method with the code editor.
		/// </summary>
		private void InitializeComponent()
		{
			this.ApachePatchProcessInstaller = new System.ServiceProcess.ServiceProcessInstaller();
			this.ApachePatchServiceInstaller = new System.ServiceProcess.ServiceInstaller();
			// 
			// ApachePatchProcessInstaller
			// 
			this.ApachePatchProcessInstaller.Account = System.ServiceProcess.ServiceAccount.LocalSystem;
			this.ApachePatchProcessInstaller.Password = null;
			this.ApachePatchProcessInstaller.Username = null;
			// 
			// ApachePatchServiceInstaller
			// 
			this.ApachePatchServiceInstaller.DisplayName = "Apache Patch Server";
			this.ApachePatchServiceInstaller.ServiceName = "ApachePatchService";
			// 
			// ProjectInstaller
			// 
			this.Installers.AddRange(new System.Configuration.Install.Installer[] {
																					  this.ApachePatchProcessInstaller,
																					  this.ApachePatchServiceInstaller});

		}
		#endregion
	}
}
