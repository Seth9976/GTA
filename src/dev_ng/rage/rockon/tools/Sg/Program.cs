using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Xml;
using System.Threading;

using Rockstar.Rockon.Diag;

namespace Rockstar.Rockon.Sg
{
    public class Program
    {
        //static void Usage()
        //{
        //    string myname = Process.GetCurrentProcess().ProcessName;

        //    Trace.WriteLine(String.Format("\nUsage: {0} <config XML filename>", myname));
        //}

        //static Error LoadConfig(string filename,
        //                        out XmlDocument doc)
        //{
        //    Context ctx = new SgContext("filename={0}", filename);
        //    doc = null;

        //    try
        //    {
        //        FileInfo inf_info = new FileInfo(filename);

        //        if (!inf_info.Exists)
        //        {
        //            return ctx.Error(ErrorCode.DoesNotExist);
        //        }

        //        doc = new XmlDocument();
        //        string uri = "file://" + inf_info.FullName;
        //        doc.Load(uri);

        //        return ctx.Success1();
        //    }
        //    catch (Exception ex)
        //    {
        //        return ctx.Error(ex);
        //    }
        //}

        //static void Main(string[] args)
        //{
        //    Context ctx = new SgContext();
        //    Error err;

        //    try
        //    {
        //        string filename = (args.Length > 0) ? args[0] : "sgconfig.xml";

        //        XmlDocument doc;
        //        if (null != (err = LoadConfig(filename, out doc)))
        //        {
        //            Usage();
        //            return;
        //        }

        //        SgServer sg = new SgServer();
        //        if (null != (err = sg.Init(doc)))
        //        {
        //            return;
        //        }

        //        Thread.Sleep(Timeout.Infinite);
        //    }
        //    catch (Exception ex)
        //    {
        //        ctx.Error(ex);
        //    }
        //}
    }
}
