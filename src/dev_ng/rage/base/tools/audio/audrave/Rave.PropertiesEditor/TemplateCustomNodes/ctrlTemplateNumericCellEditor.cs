namespace Rave.PropertiesEditor.TemplateCustomNodes
{
    using System;
    using System.ComponentModel;
    using System.Drawing;
    using System.Windows.Forms;
    using System.Xml;

    using Rave.PropertiesEditor.CustomNodes;
    using Rave.TypeDefinitions.Infrastructure.Interfaces;
    using Rave.Types.Infrastructure.Interfaces.Objects.Templates;
    using Rave.Types.Infrastructure.Interfaces.Objects.TypedObjects;

    [DesignerCategory("code")]
    internal class TemplateNumericEditingControl : NumericUpDown,
                                                   IDataGridViewEditingControl
    {
        private string m_Alias;
        private ISimpleFieldDefinition m_Field;
        private XmlNode m_FieldNode;
        private ITypedObjectInstance m_Object;

        private XmlNode m_ParentNode;
        private ITemplate m_Template;
        private XmlNode m_TemplateFieldNode;
        private ITypedObjectInstance m_TemplateObject;
        private XmlNode m_TemplateParentNode;
        private bool valueChanged;

        #region IDataGridViewEditingControl Members

        public object EditingControlFormattedValue
        {
            get { return this.Value.ToString(); }
            set
            {
                if (value is String)
                {
                    this.Value = Int32.Parse(value.ToString());
                }
            }
        }

        public object GetEditingControlFormattedValue(DataGridViewDataErrorContexts context)
        {
            return this.EditingControlFormattedValue;
        }

        public void ApplyCellStyleToEditingControl(DataGridViewCellStyle dataGridViewCellStyle)
        {
            this.Font = dataGridViewCellStyle.Font;
            this.TextAlign = ctrlNumericCell.TranslateAlignment(dataGridViewCellStyle.Alignment);
            this.BackColor = Color.White;
        }

        // Implements the IDataGridViewEditingControl.EditingControlRowIndex 
        // property.
        public int EditingControlRowIndex { get; set; }

        // Implements the IDataGridViewEditingControl.EditingControlWantsInputKey 
        // method.
        public bool EditingControlWantsInputKey(Keys key, bool dataGridViewWantsInputKey)
        {
            return true;
        }

        // Implements the IDataGridViewEditingControl.PrepareEditingControlForEdit 
        // method.
        public void PrepareEditingControlForEdit(bool selectAll)
        {
        }

        // Implements the IDataGridViewEditingControl
        // .RepositionEditingControlOnValueChange property.
        public bool RepositionEditingControlOnValueChange
        {
            get { return false; }
        }

        // Implements the IDataGridViewEditingControl
        // .EditingControlDataGridView property.
        public DataGridView EditingControlDataGridView { get; set; }

        // Implements the IDataGridViewEditingControl
        // .EditingControlValueChanged property.
        public bool EditingControlValueChanged
        {
            get { return this.valueChanged; }
            set { this.valueChanged = value; }
        }

        // Implements the IDataGridViewEditingControl
        // .EditingPanelCursor property.
        public Cursor EditingPanelCursor
        {
            get { return base.Cursor; }
        }

        #endregion

        public void Init(ITemplate template,
                         ITypedObjectInstance o,
                         ITypedObjectInstance templateObject,
                         XmlNode parent,
                         XmlNode templateParent,
                         IFieldDefinition field)
        {
            this.DecimalPlaces = 8;
            this.Increment = 0.01m;

            this.m_Template = template;

            this.m_Object = o;
            this.m_TemplateObject = templateObject;

            this.m_ParentNode = parent;
            this.m_TemplateParentNode = templateParent;

            this.m_Field = field as ISimpleFieldDefinition;
            this.m_Alias = string.Empty;
            this.m_FieldNode = null;

            this.m_TemplateFieldNode = PropertyEditorUtil.FindXmlNode(field.Name, this.m_TemplateParentNode);

            if (this.m_TemplateFieldNode != null &&
                this.m_TemplateFieldNode.Attributes["ExposeAs"] != null)
            {
                this.m_Alias = this.m_TemplateFieldNode.Attributes["ExposeAs"].Value;
            }

            if (this.m_Alias != string.Empty)
            {
                this.m_FieldNode = PropertyEditorUtil.FindXmlNode(this.m_Alias, this.m_ParentNode);
            }

            if (this.m_Field.Max !=
                this.m_Field.Min)
            {
                this.Minimum = (decimal) this.m_Field.Min;
                this.Maximum = (decimal) this.m_Field.Max;
            }
            else
            {
                this.Minimum = decimal.MinValue;
                this.Maximum = decimal.MaxValue;
            }

            if (this.m_FieldNode != null)
            {
                this.Value = Decimal.Parse(this.m_FieldNode.InnerText);
            }
            else if (this.m_TemplateFieldNode != null)
            {
                this.Value = Decimal.Parse(this.m_TemplateFieldNode.InnerText);
            }
            else
            {
                if (this.m_Field.DefaultValue != null)
                {
                    this.Value = Decimal.Parse(this.m_Field.DefaultValue);
                }
                else
                {
                    this.Value = 0;
                }
            }
        }

        public void UpdateNode()
        {
            if (!this.m_Object.IsReadOnly)
            {
                if (this.m_FieldNode == null)
                {
                    if (this.m_Alias == string.Empty)
                    {
                        var takenAliases = this.m_Template.GetExposedFieldNames();

                        var tempAlias = this.m_Field.Name.ToLower();
                        var variation = 1;
                        while (takenAliases.Contains(tempAlias))
                        {
                            tempAlias = this.m_Field.Name.ToLower() + variation;
                            variation++;
                        }

                        this.m_Alias = tempAlias;
                    }

                    if (this.m_TemplateFieldNode == null)
                    {
                        this.m_TemplateFieldNode = this.m_TemplateParentNode.OwnerDocument.CreateElement(this.m_Field.Name);
                        this.m_TemplateParentNode.AppendChild(this.m_TemplateFieldNode);
                        this.m_TemplateParentNode.InnerText = this.m_Field.DefaultValue;
                    }

                    ((XmlElement) this.m_TemplateFieldNode).SetAttribute("ExposeAs", this.m_Alias);

                    this.m_FieldNode = this.m_ParentNode.OwnerDocument.CreateElement(this.m_Alias);
                    this.m_ParentNode.AppendChild(this.m_FieldNode);
                }

                this.m_FieldNode.InnerText = this.Value.ToString();
                this.m_Object.MarkAsDirty();
                this.m_TemplateObject.MarkAsDirty();
                this.valueChanged = true;
                this.EditingControlDataGridView.NotifyCurrentCellDirty(true);
            }
        }

        protected override bool ProcessCmdKey(ref Message msg, Keys keyData)
        {
            if (keyData == Keys.Enter)
            {
                this.UpdateNode();
                return true;
            }
            if (keyData == (Keys.Control | Keys.C) && !string.IsNullOrEmpty(this.Text))
            {
                Clipboard.SetText(this.Text);
                return true;
            }

            return base.ProcessCmdKey(ref msg, keyData);
        }
    }
}