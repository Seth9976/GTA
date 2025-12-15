namespace Rave.WaveBrowser.UserActions
{
    using System;
    using System.Collections.Generic;
    using System.Text;
    using System.Windows.Forms;

    using Rave.Instance;
    using Rave.Utils;
    using Rave.WaveBrowser.Infrastructure.Interfaces;
    using Rave.WaveBrowser.Infrastructure.Nodes;

    /// <summary>
    ///   Summary description for DeleteBankFolderAction.
    /// </summary>
    public class DeleteBankFolderAction : UserAction
    {
        private readonly string m_AssetPath;
        private readonly string m_FolderPath;
        private readonly string m_ObjectName;
        private readonly PackNode m_Parent;
        private readonly string m_ParentPath;
        private readonly List<string> m_Platforms;
        private readonly Dictionary<string, EditorTreeNode.NodeDisplayState> m_PreviousStates;
        private bool bDeleteAll;

        public DeleteBankFolderAction(IActionParams parameters)
        {
            this.ActionParameters = parameters;
            this.m_Parent = (PackNode) this.ActionParameters.Node.Parent;
            this.m_ObjectName = this.ActionParameters.Node.GetObjectName();
            this.m_ParentPath = this.m_Parent.GetObjectPath();
            this.m_PreviousStates = new Dictionary<string, EditorTreeNode.NodeDisplayState>();
            this.m_Platforms = new List<string>(this.ActionParameters.Platforms);

            //asset path
            var sb = new StringBuilder();
            sb.Append(this.m_ParentPath);
            sb.Append("\\");
            sb.Append(this.m_ObjectName);
            this.m_AssetPath = sb.ToString();

            //folder path
            sb = new StringBuilder();
            sb.Append(Configuration.PlatformWavePath);
            sb.Append(this.m_AssetPath);
            this.m_FolderPath = sb.ToString();
        }

        /// <summary>
        /// Gets the tree node associated with the action.
        /// </summary>
        public EditorTreeNode Node
        {
            get
            {
                return this.ActionParameters.Node;
            }
        }

        public override string GetAssetPath()
        {
            return this.m_AssetPath;
        }

        protected override bool doAction()
        {
            if (this.m_Parent.TryToLock())
            {
                foreach (var platform in this.m_Platforms)
                {
                    this.m_PreviousStates.Add(platform, this.ActionParameters.Node.GetNodeDisplayState(platform));
                    this.ActionParameters.Node.RemovePlatform(platform);
                }
                this.bDeleteAll = false;
                if (this.ActionParameters.Node.GetPlatforms().Count == 0)
                {
                    if (this.m_Parent.TreeView.InvokeRequired)
                    {
                        this.m_Parent.TreeView.Invoke(new Action<TreeNode>(this.m_Parent.Nodes.Remove),
                                                 new object[] {this.ActionParameters.Node});
                    }
                    else
                    {
                        this.m_Parent.Nodes.Remove(this.ActionParameters.Node);
                    }
                    this.bDeleteAll = true;
                }
                this.ActionParameters.Node.UpdateDisplay();

                return true;
            }
            return false;
        }

        protected override bool doCommit()
        {
            try
            {
                // firstly delete any .lock file that exists
                if (RaveInstance.AssetManager.ExistsAsAsset(this.m_FolderPath + "\\.lock"))
                {
                    if (RaveInstance.RaveAssetManager.WaveChangeList == null)
                    {
                        RaveInstance.RaveAssetManager.WaveChangeList =
                            RaveInstance.AssetManager.CreateChangeList("[Rave] Wave Changelist");
                    }
                    RaveInstance.RaveAssetManager.WaveChangeList.MarkAssetForDelete(this.m_FolderPath + "\\.lock");
                }
            }
            catch (Exception ex)
            {
                ErrorManager.HandleError(ex);
                return false;
            }

            foreach (var platform in this.m_Platforms)
            {
                this.ActionParameters.WaveBrowser.GetPendingWaveLists().GetPendingWaveList(platform).RecordDeleteBankFolder(
                    this.m_ParentPath + "\\" + this.m_ObjectName);
            }
            return true;
        }

        protected override bool doApply(IPendingWaveList temporaryWaveList, string platform)
        {
            try
            {
                // firstly delete any .lock file that exists
                if (RaveInstance.AssetManager.ExistsAsAsset(this.m_FolderPath + "\\.lock"))
                {
                    if (RaveInstance.RaveAssetManager.WaveChangeList == null)
                    {
                        RaveInstance.RaveAssetManager.WaveChangeList =
                            RaveInstance.AssetManager.CreateChangeList("[Rave] Wave Changelist");
                    }
                    RaveInstance.RaveAssetManager.WaveChangeList.MarkAssetForDelete(this.m_FolderPath + "\\.lock");
                }
            }
            catch (Exception ex)
            {
                ErrorManager.HandleError(ex);
                return false;
            }

            temporaryWaveList.RecordDeleteBankFolder(
                    this.m_ParentPath + "\\" + this.m_ObjectName);
            
            return true;
        }

        public override string GetSummary()
        {
            var platforms = new StringBuilder();
            for (var i = 0; i < this.ActionParameters.Platforms.Count; i++)
            {
                platforms.Append(this.ActionParameters.Platforms[i]);
                if (i != this.ActionParameters.Platforms.Count - 1)
                {
                    platforms.Append(",");
                }
            }

            var sb = new StringBuilder();
            sb.Append("delete bank folder ");
            sb.Append(this.m_ObjectName);
            sb.Append(" in ");
            sb.Append(this.m_ParentPath);
            sb.Append(" on ");
            sb.Append(platforms.ToString());

            return sb.ToString();
        }

        protected override bool doUndo()
        {
            if (this.bDeleteAll)
            {
                if (this.m_Parent.TreeView.InvokeRequired)
                {
                    this.m_Parent.TreeView.Invoke(new Func<TreeNode, int>(this.m_Parent.Nodes.Add),
                                             new object[] {this.ActionParameters.Node});
                }
                else
                {
                    this.m_Parent.Nodes.Add(this.ActionParameters.Node);
                }
            }

            foreach (var platform in this.m_Platforms)
            {
                this.ActionParameters.Node.AddPlatform(platform, this.m_PreviousStates[platform]);
                this.m_PreviousStates.Remove(platform);
            }
            this.ActionParameters.Node.UpdateDisplay();

            return true;
        }
    }
}