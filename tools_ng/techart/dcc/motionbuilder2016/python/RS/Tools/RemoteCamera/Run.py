from RS.Tools import UI, RemoteCamera
from RS.Tools.RemoteCamera.Dialogs import RemoteCameraUI


@UI.Run(title="Remote Camera Connection v{}".format(RemoteCamera.__version__), dockable=True,
        url=r"https://hub.rockstargames.com/display/ANIM/Motionbuilder+Remote+Connection+Tool")
def Run(show=True):
    print "goat"
    return RemoteCameraUI.SetupWidget()



    

