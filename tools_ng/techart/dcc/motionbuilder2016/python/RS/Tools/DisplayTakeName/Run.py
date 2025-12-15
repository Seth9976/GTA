from RS.Tools.DisplayTakeName.Dialog import displayTakeName


def Run():
    widget = displayTakeName.DisplayTakeNameDialog()
    widget.show()
    return widget