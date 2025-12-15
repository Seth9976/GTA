using System;

namespace ApacheService
{
	/// <summary>
	/// Summary description for Midi.
	/// </summary>
	public sealed class Midi
	{
		public Midi()
		{
			//
			// TODO: Add constructor logic here
			//
		}

		[DllImport("winmm.dll")] 
		private static extern int midiStreamOpen(ref int phms, ref int puDeviceID, int cMidi, int dwCallback, int dwInstance, int fdwOpen);
		
		[DllImport("winmm.dll")] 
		private static extern int midiOutLongMsg(int hMidiOut, ref MIDIHDR lpMidiOutHdr, int uSize);



	}
}
