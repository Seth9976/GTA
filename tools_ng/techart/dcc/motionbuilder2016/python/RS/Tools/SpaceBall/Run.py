from RS.Tools.SpaceBall.Dialogs import SpaceBallUI
reload(SpaceBallUI)

def Run():
    dialog = SpaceBallUI.MainWindow()
    dialog.show()

Run()
