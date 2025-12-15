using System;
using System.Collections.Generic;
using System.IO;

public class RecursiveFileSearch
{
    static System.Collections.Specialized.StringCollection log = new System.Collections.Specialized.StringCollection();

    public static List<FileInfo> filesInDirectory = new List<FileInfo>();

    public static void WalkDirectoryTree(System.IO.DirectoryInfo root, string[] types)
    {
        List<FileInfo> files = new List<FileInfo>();
        System.IO.DirectoryInfo[] subDirs = null;

        try
        {
            foreach (string type in types)
            {
                files.AddRange(root.GetFiles(type));
            }
        }
        catch (UnauthorizedAccessException e)
        {
            log.Add(e.Message);
        }

        catch (System.IO.DirectoryNotFoundException e)
        {
            Console.WriteLine(e.Message);
        }

        foreach (System.IO.FileInfo fi in files)
        {
            filesInDirectory.Add(fi);
        }

        subDirs = root.GetDirectories();

        foreach (System.IO.DirectoryInfo dirInfo in subDirs)
        {
            WalkDirectoryTree(dirInfo, types);
        }
    }
}