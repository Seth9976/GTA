using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Shapes;
using RSG.Editor.Controls;
using RSG.Text.ViewModel;
using RSG.Text.Model;

namespace RSG.Text.View
{
    /// <summary>
    /// Interaction logic for EditDialogueConfigWindow.xaml
    /// </summary>
    public partial class EditDialogueConfigWindow : RsWindow
    {
        public EditDialogueConfigWindow()
        {
            InitializeComponent();
        }

        private void Save_Click(object sender, RoutedEventArgs e)
        {
            this.DialogResult = true;
            this.Close();
        }

        private void Cancel_Click(object sender, RoutedEventArgs e)
        {
            this.DialogResult = false;
            this.Close();
        }
    }
}
