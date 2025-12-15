using System;
using System.Collections.Generic;
using System.Runtime.Serialization;
using System.Xml;

using Move.Utils;
using System.Globalization;
using System.Windows;

namespace New.Move.Core
{
    /// <summary>
    /// Represents the outout node of a motion tree.
    /// </summary>
    [Serializable]
    public class Output : Logic
    {
        #region Constructors
        /// <summary>
        /// Initialises a new instance of the <see cref="New.Move.Core.Output"/> class
        /// using the specified serialisation info and streaming context as data providers.
        /// </summary>
        /// <param name="info">
        /// The serialisation info that provides access to the data used to initialise
        /// this instance.
        /// </param>
        /// <param name="context">
        /// The source of the serialisation info.
        /// </param>
        public Output(SerializationInfo info, StreamingContext context)
            : base(info, context)
        {
            this.Desc = new OutputDesc();
            this.AdditionalText =
                (string)info.GetValue(Logic.AdditionalTextSerializationTag, typeof(string));
        }

        /// <summary>
        /// Initialsies a new instance of the <see cref="New.Move.Core.Output"/> class.
        /// </summary>
        /// <param name="desc">
        /// The descriptive creation object for this instance.
        /// </param>
        public Output(IDesc desc)
            : base(desc)
        {
            OutputTransform = new SourceTransform(this);
        }
        
        /// <summary>
        /// Initialises a new instance of the <see cref="New.Move.Core.Output"/> class
        /// using the specified System.Xml.XmlReader as a data provider.
        /// </summary>
        /// <param name="reader">
        /// The System.Xml.XmlReader that provides access to the xml data used to initialise
        /// this instance.
        /// </param>
        /// <exception cref="System.ArgumentNullException">
        /// Thrown if the <paramref name="reader"/> or <paramref name="database"/>
        /// parameter is null.
        /// </exception>
        public Output(XmlReader reader, Database database, Guid parent)
            : base(new OutputDesc())
        {
            if (reader == null)
            {
                throw new ArgumentNullException("reader");
            }

            if (database == null)
            {
                throw new ArgumentNullException("database");
            }

            this.OutputTransform = new SourceTransform(this);
            this.Parent = parent;
            this.Database = database;
            this.Deserialise(reader);
        }
        #endregion

        #region Properties
        /// <summary>
        /// Gets or sets the input anchor for the output node.
        /// </summary>
        public SourceTransform OutputTransform
        {
            get;
            private set;
        }
        #endregion

        #region Methods
        /// <summary>
        /// Resets all of the identifiers for this node and its children making sure other
        /// nodes and connections are also updated.
        /// </summary>
        public override void ResetIds(Dictionary<Guid, Guid> map)
        {
            this.Id = Database.GetId(map, this.Id);
        }

        /// <summary>
        /// Retrieves all of the identifiers currently in use in this node and all children.
        /// </summary>
        /// <returns>
        /// All of the identifiers currently in use in this node and all children.
        /// </returns>
        public override List<Guid> GetAllGuids()
        {
            List<Guid> ids = new List<Guid>();
            ids.Add(this.Id);
            ids.Add(this.OutputTransform.Id);
            return ids;
        }

        /// <summary>
        /// Populates a System.Runtime.Serialization.SerializationInfo with the data
        /// needed to serialise this instance.
        /// </summary>
        /// <param name="info">
        /// The serialisation info to populate with data.
        /// </param>
        /// <param name="context">
        /// The destination for this serialisation.
        /// </param>
        public override void GetObjectData(SerializationInfo info, StreamingContext context)
        {
            info.AddValue(Logic.AdditionalTextSerializationTag, this.AdditionalText);
            base.GetObjectData(info, context);
        }

        /// <summary>
        /// Exports the par-code-gen xml representation of this instance.
        /// </summary>
        /// <param name="parentNode">
        /// The parent par-code-gen xml node that this instance appends itself to.
        /// </param>
        /// <param name="hashedNames">
        /// A collection of hashed names to use during the export process.
        /// </param>
        public override void ExportToXMLImpl(PargenXmlNode parentNode, ICollection<string> hashedNames)
        {
        }

        /// <summary>
        /// Returns a object that is a deep clone of the current instance.
        /// </summary>
        /// <returns>
        /// A object that is a deep clone of the current instance.
        /// </returns>
        public override ISelectable Clone(Logic clone)
        {
            Output highClone = new Output(new OutputDesc());
            highClone.AdditionalText = this.AdditionalText;
            highClone.Database = this.Database;
            highClone.Enabled = this.Enabled;
            highClone.Name = this.Name;
            highClone.Position = this.Position;
            return highClone;
        }

        /// <summary>
        /// Serialises this instance to the given System.Xml.XmlWriter.
        /// </summary>
        /// <param name="writer">
        /// The System.Xml.XmlWriter that this instance should be serialised to.
        /// </param>
        public override void Serialise(XmlWriter writer)
        {
            if (writer == null)
            {
                return;
            }

            writer.WriteStartElement("output");

            writer.WriteAttributeString("Name", this.Name);
            writer.WriteAttributeString(
                "Id", this.Id.ToString("D", CultureInfo.InvariantCulture));

            if (this.Position != null)
            {
                writer.WriteStartElement("Position");
                writer.WriteAttributeString(
                    "x", this.Position.X.ToString(CultureInfo.InvariantCulture));
                writer.WriteAttributeString(
                    "y", this.Position.Y.ToString(CultureInfo.InvariantCulture));
                writer.WriteEndElement();
            }

            if (OutputTransform != null)
            {
                writer.WriteStartElement("OutputTransform");
                this.OutputTransform.Serialise(writer);
                writer.WriteEndElement();
            }

            writer.WriteEndElement();
        }

        /// <summary>
        /// Uses the specified System.Xml.XmlReader to initialise the fields for this instance.
        /// </summary>
        /// <param name="reader">
        /// The System.Xml.XmlReader that provides the data used to initialise this instance.
        /// </param>
        private void Deserialise(XmlReader reader)
        {
            if (reader == null)
            {
                return;
            }

            this.Name = reader.GetAttribute("Name");
            this.Id = Guid.ParseExact(reader.GetAttribute("Id"), "D");
            if (reader.IsEmptyElement)
            {
                reader.Skip();
                return;
            }

            reader.ReadStartElement();
            while (reader.MoveToContent() != XmlNodeType.EndElement)
            {
                if (!reader.IsStartElement())
                {
                    reader.Read();
                    continue;
                }

                if (string.CompareOrdinal(reader.Name, "Position") == 0)
                {
                    double x = double.Parse(reader.GetAttribute("x"), CultureInfo.InvariantCulture);
                    double y = double.Parse(reader.GetAttribute("y"), CultureInfo.InvariantCulture);
                    this.Position = new Point(x, y);
                    reader.Skip();
                }
                else if (string.CompareOrdinal(reader.Name, "OutputTransform") == 0)
                {
                    this.OutputTransform = new SourceTransform(reader, this);
                }
                else
                {
                    reader.Read();
                }
            }

            reader.Skip();
        }
        #endregion Methods
    }
}