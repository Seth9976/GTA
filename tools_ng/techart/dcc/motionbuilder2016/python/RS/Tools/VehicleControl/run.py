from RS import ProjectData
import sys


def Run():
     thismodule = sys.modules[__name__]
     setattr(thismodule, "tool", ProjectData.data.LaunchVehicleControls())
