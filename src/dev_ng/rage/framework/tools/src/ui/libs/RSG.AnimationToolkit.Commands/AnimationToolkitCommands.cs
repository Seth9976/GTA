using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Input;
using System.Windows.Media.Imaging;
using RSG.Editor;
using RSG.Editor.SharedCommands;

namespace RSG.AnimationToolkit.Commands
{
    public class AnimationToolkitCommands
    {
        #region Fields
        /// <summary>
        /// String table resource manager for getting at the command related strings.
        /// </summary>
        private static readonly CommandResourceManager _commandResourceManager =
            new CommandResourceManager(
                typeof(AnimationToolkitCommands).Namespace + ".Resources.CommandStringTable",
                typeof(AnimationToolkitCommands).Assembly);

        /// <summary>
        /// The private cache of System.Windows.Input.RoutedCommand objects.
        /// </summary>
        private static readonly RockstarRoutedCommand[] _internalCommands =
            new RockstarRoutedCommand[Enum.GetValues(typeof(CommandId)).Length];
        #endregion // Fields

        #region Enumerations
        /// <summary>
        /// Defines all of the command identifiers for the different core Rockstar commands.
        /// </summary>
        public enum CommandId
        {
            OpenZipFolder,
            OpenClipFiles,
            SelectAll,
            DeSelectAll,
            OpenSourceFolderAppend,
            OpenZipFolderAppend,
            OpenConcatListFile,
            OpenConcatListFileAppend,
            OpenPresetFile,
            SavePresetFile
        }
        #endregion // Enumerations

        #region Properties
        /// <summary>
        /// Gets the value that represents the OpenZipFolder command.
        /// </summary>
        public static RockstarRoutedCommand OpenZipFolder
        {
            get { return EnsureCommandExists(CommandId.OpenZipFolder); }
        }

        /// <summary>
        /// Gets the value that represents the OpenClipFiles command.
        /// </summary>
        public static RockstarRoutedCommand OpenClipFiles
        {
            get { return EnsureCommandExists(CommandId.OpenClipFiles); }
        }

        /// <summary>
        /// Gets the value that represents the OpenPresetFile command.
        /// </summary>
        public static RockstarRoutedCommand OpenPresetFile
        {
            get { return EnsureCommandExists(CommandId.OpenPresetFile); }
        }

        /// <summary>
        /// Gets the value that represents the OpenPresetFile command.
        /// </summary>
        public static RockstarRoutedCommand SavePresetFile
        {
            get { return EnsureCommandExists(CommandId.SavePresetFile); }
        }

        /// <summary>
        /// Gets the value that represents the SelectAll command.
        /// </summary>
        public static RockstarRoutedCommand SelectAll
        {
            get { return EnsureCommandExists(CommandId.SelectAll); }
        }

        /// <summary>
        /// Gets the value that represents the DeSelectAll command.
        /// </summary>
        public static RockstarRoutedCommand DeSelectAll
        {
            get { return EnsureCommandExists(CommandId.DeSelectAll); }
        }

        /// <summary>
        /// Gets the value that represents the OpenSourceFolderAppend command.
        /// </summary>
        public static RockstarRoutedCommand OpenSourceFolderAppend
        {
            get { return EnsureCommandExists(CommandId.OpenSourceFolderAppend); }
        }

        /// <summary>
        /// Gets the value that represents the OpenZipFolderAppend command.
        /// </summary>
        public static RockstarRoutedCommand OpenZipFolderAppend
        {
            get { return EnsureCommandExists(CommandId.OpenZipFolderAppend); }
        }

        /// <summary>
        /// Gets the value that represents the OpenConcatListFile command.
        /// </summary>
        public static RockstarRoutedCommand OpenConcatListFile
        {
            get { return EnsureCommandExists(CommandId.OpenConcatListFile); }
        }

        /// <summary>
        /// Gets the value that represents the OpenConcatListFileAppend command.
        /// </summary>
        public static RockstarRoutedCommand OpenConcatListFileAppend
        {
            get { return EnsureCommandExists(CommandId.OpenConcatListFileAppend); }
        }

        #endregion

        #region Methods
        /// <summary>
        /// Creates a new System.Windows.Input.RoutedCommand object that is associated with the
        /// specified identifier.
        /// </summary>
        /// <param name="id">
        /// The identifier for the command to create.
        /// </param>
        /// <param name="provider">
        /// An object that supplies culture-specific formatting information.
        /// </param>
        /// <returns>
        /// The newly create System.Windows.Input.RoutedCommand object.
        /// </returns>
        private static RockstarRoutedCommand CreateCommand(String id, BitmapSource icon)
        {
            String name = _commandResourceManager.GetString(id, CommandStringCategory.Name);
            String category = _commandResourceManager.GetString(id, CommandStringCategory.Category);
            String description = _commandResourceManager.GetString(id, CommandStringCategory.Description);
            InputGestureCollection gestures = _commandResourceManager.GetGestures(id);

            return new RockstarRoutedCommand(
                name, typeof(AnimationToolkitCommands), gestures, category, description, icon);
        }

        /// <summary>
        /// Makes sure the internal value for the command associated with the specified
        /// identifier exists and returns it.
        /// </summary>
        /// <param name="commandId">
        /// The identifier for the command that should be created and returned.
        /// </param>
        /// <param name="icon">
        /// The icon that the command should be using.
        /// </param>
        /// <returns>
        /// The <see cref="RSG.Editor.RockstarRoutedCommand"/> object associated with the
        /// specified identifier.
        /// </returns>
        private static RockstarRoutedCommand EnsureCommandExists(CommandId commandId, BitmapSource icon = null)
        {
            int commandIndex = (int)commandId;
            if (commandIndex < -1 || commandIndex >= _internalCommands.Length)
            {
                return null;
            }

            RockstarRoutedCommand command = _internalCommands[commandIndex];
            if (command == null)
            {
                lock (_internalCommands)
                {
                    if (command == null)
                    {
                        command = CreateCommand(commandId.ToString(), icon);
                        _internalCommands[commandIndex] = command;
                    }
                }
            }

            return command;
        }
        #endregion // Methods
    }
}
