using Rage.Move;
using New.Move.Core;

namespace Move.Diagram.Nodes
{
    /*
    [PluginTitle("animation")]
    [PluginDescription("provides animation nodes")]
    [PluginAuthor("")]
    [PluginVersion("1.0.0.0")]
     */
    public class Animation : IPlugin
    {
        static class Const
        {
            public static string Name = "animation";
            public static string Description = "provides animation nodes";
            public static string Author = "RAGE";
            public static string Version = "";
        }

        public IPluginHost Host { get; set; }

        public string Name { get { return Const.Name; } }
        public string Description { get { return Const.Description; } }
        public string Author { get { return Const.Author; } }
        public string Version { get { return Const.Version; } }

        public void Initialize()
        {
            ILogicDesc desc = new AnimationNodeDesc();

            //App.Instance.Runtime.LogicDescriptions.Add(desc);
            Motiontree.Desc.Children.Add(desc);
        }

        public void Dispose()
        {
        }
    }
}