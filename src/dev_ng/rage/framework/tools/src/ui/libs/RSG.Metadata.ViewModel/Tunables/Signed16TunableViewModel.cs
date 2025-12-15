//---------------------------------------------------------------------------------------------
// <copyright file="Signed16TunableViewModel.cs" company="Rockstar">
//     Copyright © Rockstar Games 2014. All rights reserved
// </copyright>
//---------------------------------------------------------------------------------------------

namespace RSG.Metadata.ViewModel.Tunables
{
    using RSG.Metadata.Model.Tunables;

    /// <summary>
    /// The view model for a <see cref="Signed16Tunable"/> model object.
    /// </summary>
    public class Signed16TunableViewModel : TunableViewModelBase<Signed16Tunable>
    {
        #region Constructors
        /// <summary>
        /// Initialises a new instance of the <see cref="Signed16TunableViewModel"/> class.
        /// </summary>
        /// <param name="tunable">
        /// The 16-bit integer tunable that this view model is representing.
        /// </param>
        /// <param name="parent">
        /// The parent tunable view model for this view model.
        /// </param>
        public Signed16TunableViewModel(Signed16Tunable tunable, ITunableViewModel parent)
            : base(tunable, parent)
        {
        }
        #endregion Constructors

        #region Properties
        /// <summary>
        /// Gets or sets the value currently assigned to the 16-bit integer tunable.
        /// </summary>
        public short Value
        {
            get { return this.Model.Value; }
            set { this.Model.Value = value; }
        }
        #endregion Properties
    } // RSG.Metadata.ViewModel.Tunables.Signed16TunableViewModel {Class}
} // RSG.Metadata.ViewModel.Tunables {Namespace}
