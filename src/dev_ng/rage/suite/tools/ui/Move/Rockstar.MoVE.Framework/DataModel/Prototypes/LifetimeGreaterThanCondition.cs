using System;
using System.Globalization;
using System.Runtime.Serialization;
using System.Xml;
using New.Move.Core;

namespace Rockstar.MoVE.Framework.DataModel.Prototypes
{
    /// <summary>
    /// Represents a condition that can be placed onto a transition that is valid when a
    /// life time value is greater than a specified value.
    /// </summary>
    [Serializable]
    public class LifetimeGreaterThanCondition : ConditionBase, ISerializable
    {
        #region Fields
        /// <summary>
        /// The tag that is used to serialise/deserialise the
        /// <see cref="TriggerValue"/> property.
        /// </summary>
        private const string ValueSerialisationTag = "TriggerValue";

        /// <summary>
        /// The private field used for the <see cref="TriggerValue"/> property.
        /// </summary>
        private RealConditionProperty triggerValue;
        #endregion

        #region Constructors
        /// <summary>
        /// Initialises a new instance of the <see cref="LifetimeGreaterThanCondition"/> class.
        /// </summary>
        /// <param name="name">
        /// The name of the condition.
        /// </param>
        public LifetimeGreaterThanCondition(string name)
            : base(name)
        {
            this.triggerValue = 0.5;
        }

        /// <summary>
        /// Initialises a new instance of the <see cref="LifetimeGreaterThanCondition"/> class
        /// using the specified serialisation info and streaming context as data providers.
        /// </summary>
        /// <param name="info">
        /// The serialisation info that provides access to the data used to initialise
        /// this instance.
        /// </param>
        /// <param name="context">
        /// The source of the serialisation info.
        /// </param>
        public LifetimeGreaterThanCondition(SerializationInfo info, StreamingContext context)
            : base(info, context)
        {
            this.triggerValue = new RealConditionProperty();
            foreach (SerializationEntry entry in info)
            {
                switch (entry.Name)
                {
                    case ValueSerialisationTag:
                        this.triggerValue = (RealConditionProperty)entry.Value;
                        break;
                    default:
                        break;
                }
            }
        }

        /// <summary>
        /// Initialises a new instance of the <see cref="LifetimeGreaterThanCondition"/> class
        /// using the specified System.Xml.XmlReader as a data provider.
        /// </summary>
        /// <param name="reader">
        /// The System.Xml.XmlReader that provides access to the xml data used to initialise
        /// this instance.
        /// </param>
        /// <exception cref="System.ArgumentNullException">
        /// Thrown if the <paramref name="reader"/> is parameter is null.
        /// </exception>
        public LifetimeGreaterThanCondition(XmlReader reader)
        {
            if (reader == null)
            {
                throw new ArgumentNullException("reader");
            }

            this.Deserialise(reader);
        }
        #endregion

        #region Properties
        /// <summary>
        /// Gets the trigger value property for this condition.
        /// </summary>
        public RealConditionProperty TriggerValue
        {
            get { return this.triggerValue; }
        }

        /// <summary>
        /// Gets the type descriptor that describes the condition.
        /// </summary>
        public override Type Descriptor
        {
            get { return typeof(LifetimeGreaterThanDescriptor); }
        }

        /// <summary>
        /// Gets the xml export type name for this condition.
        /// </summary>
        public override string XMLExportTypeName
        {
            get { return "LifetimeGreaterThan"; }
        }
        #endregion

        #region Methods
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
        void ISerializable.GetObjectData(SerializationInfo info, StreamingContext context)
        {
            this.GetSerializationData(info, context);
            info.AddValue(ValueSerialisationTag, this.TriggerValue);
        }

        /// <summary>
        /// Returns a object that is a deep clone of the current instance.
        /// </summary>
        /// <param name="parent">
        /// The parent for the cloned object.
        /// </param>
        /// <returns>
        /// A object that is a deep clone of the current instance.
        /// </returns>
        public override ICondition Clone(Condition parent)
        {
            LifetimeGreaterThanCondition clone = new LifetimeGreaterThanCondition(this.Name);
            clone.triggerValue = new RealConditionProperty(this.TriggerValue);
            clone.TriggerValue.Parent = parent;
            return clone;
        }

        /// <summary>
        /// Exports the par-code-gen xml representation of this instance.
        /// </summary>
        /// <param name="parentNode">
        /// The parent par-code-gen xml node that this instance appends itself to.
        /// </param>
        public override void ExportToXML(PargenXmlNode parentNode)
        {
            parentNode.AppendValueElementNode(
                "Trigger", "value", this.TriggerValue.Value.ToString());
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

            writer.WriteStartElement("lifetimegreaterthan");
            writer.WriteAttributeString(ConditionBase.NameSerialisationTag, this.Name);

            if (this.TriggerValue != null)
            {
                writer.WriteAttributeString(
                    ValueSerialisationTag,
                    this.TriggerValue.Value.ToString(CultureInfo.InvariantCulture));
            }
            else
            {
                writer.WriteAttributeString(ValueSerialisationTag, "0.5");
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

            this.Name = reader.GetAttribute(ConditionBase.NameSerialisationTag);
            this.triggerValue = double.Parse(reader.GetAttribute(ValueSerialisationTag));
            reader.Skip();
        }
        #endregion
    } // Rockstar.MoVE.Framework.DataModel.Prototypes.LifetimeGreaterThanCondition {Class}
} // Rockstar.MoVE.Framework.DataModel.Prototypes {Namespace}
