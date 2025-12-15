using System;
using System.Collections.Generic;
using Visualization.Core;

namespace Visualization.WaveSlots
{
    public class WaveSlotsModel : IWaveSlotsModel
    {
        #region IWaveSlotsModel Members

        public bool Init()
        {
            return true;
        }

        public void Reset()
        {
        }

        public void Visualize(IEnumerable<VisualizerPacket> packets)
        {
            throw new NotImplementedException();
        }

        #endregion
    }
}