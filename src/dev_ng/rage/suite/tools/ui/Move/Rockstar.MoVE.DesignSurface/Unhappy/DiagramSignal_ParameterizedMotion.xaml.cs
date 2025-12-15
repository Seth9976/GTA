using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;

using New.Move.Core;

namespace Rockstar.MoVE.Design
{
    public partial class DiagramSignal_ParameterizedMotion : DiagramSignalControl
    {
        public DiagramSignal_ParameterizedMotion(IAnchor source)
            : base(source.Name, source)
        {
            InitializeComponent();
        }

        public override Point? Sender
        {
            get
            {
                Ellipse PART_Source = (Ellipse)GetTemplateChild("PART_Source");
                return new Point?(PART_Source.TranslatePoint(new Point(0, 0), GetDiagram(this)));
            }
        }

        protected override bool HitTestValid(DependencyObject hitobj)
        {
            return hitobj is DiagramAnchorParameterizedMotionSource;
        }
    }
}
