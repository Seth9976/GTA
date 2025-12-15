using System.Collections.ObjectModel;
using System.Diagnostics;
using System.Runtime.Serialization;

using Move.Utils;

namespace New.Move.Core
{
    //internal sealed class DatabaseReferencesSerializationSurrogate : ISerializationSurrogate
    //{
    //    public DatabaseReferencesSerializationSurrogate()
    //    {

    //    }

    //    const string ItemsKey = "Items";

    //    public void GetObjectData(object obj, SerializationInfo info, StreamingContext context)
    //    {
    //        Debug.Assert(obj is NoResetObservableCollection<Database>);

    //        NoResetObservableCollection<Database> items = obj as NoResetObservableCollection<Database>;
    //        info.AddValue("Count", items.Count);
    //        for (int index = 0; index < items.Count; ++index)
    //        {
    //            info.AddValue(index.ToString(), items[index].FullyQualifiedFilename);
    //        }
    //    }

    //    public object SetObjectData(object obj, SerializationInfo info, StreamingContext context, ISurrogateSelector selector)
    //    {
    //        NoResetObservableCollection<Database> items = new NoResetObservableCollection<Database>();
    //        int count = (int)info.GetValue("Count", typeof(int));
    //        for (int index = 0; index < count; ++index)
    //        {
    //            Database database = new Database();
    //            database.Load(info.GetString(index.ToString()));
    //            items.Add(database);
    //        }

    //        return items;
    //    }
    //}
}