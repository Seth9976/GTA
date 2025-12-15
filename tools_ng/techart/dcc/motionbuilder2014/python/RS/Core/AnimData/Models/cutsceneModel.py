"""
Models for dealing with contexts
"""
from PySide import QtGui, QtCore

from RS.Core.AnimData import Context, Const
from RS.Core.AnimData._internal import contexts as animContexts
from RS.Core.AnimData.Models import baseContext
from RS.Tools.CameraToolBox.PyCoreQt.Models import baseModel, lazyLoadModelItem


class ContextProjectItem(baseContext.ContextBaseItem):
    def _populateChildren(self):
        return [ContextCutsceneItem(scene, self, rootItem=self._rootItem) for scene in self._context.getAllCutscenes()]


class ContextCutsceneItem(baseContext.ContextBaseItem):
    def _populateChildren(self):
        return [baseContext.BaseTrialsItem(trial, self, rootItem=self._rootItem) for trial in self._context.getAllTrials()]


class CutscenesModel(baseModel.BaseModel):
    """
    Base Model Type
    """
    def __init__(self, initalProject=None, parent=None):
        self._initalProject = initalProject
        super(CutscenesModel, self).__init__(parent=parent)

    def getHeadings(self):
        """
        Model does not have any headings that mean anything
        """
        return ["Context"]

    def columnCount(self, parent=QtCore.QModelIndex()):
        """
        Get the amount of columns in the model
        """
        return len(self.getHeadings())

    def setupModelData(self, parent):
        """
        setup the model data

        Takes in a (baseModelItem.BaseModelItem) object as the root Item, which
        the other items are parented to
        """
        if self._initalProject is None:
            for prj in Context.animData.getAllProjects():
                parent.appendChild(ContextProjectItem(prj, parent=parent, rootItem=self))
        else:
            parent.appendChild(ContextProjectItem(self._initalProject, parent=parent, rootItem=self))

    def findContextIndex(self, context):
        """
        Get the index of a given context, if found

        args:
            context (AnimData.Context): The context to find

        returns:
            QModelIndex of the location
        """
        if context is None:
            return QtCore.QModelIndex()

        sameType = False
        # Project
        if isinstance(context, animContexts.Project):
            projName = context.name
            sameType = True
        else:
            projName = context.project().name

        projIdx = self.match(self.createIndex(0, 0), 0, projName, 1, QtCore.Qt.MatchExactly)
        if len(projIdx) == 0:
            return QtCore.QModelIndex()
        projIdx = projIdx[0]
        if sameType:
            return projIdx
        return QtCore.QModelIndex()


if __name__ == "__main__":
    import sys
    app = QtGui.QApplication(sys.argv)

    mainModel = CutscenesModel(Context.animData.getProjectByName("GTA 5"))
    # win = QtGui.QColumnView()
    win = QtGui.QTreeView()
    win.setModel(mainModel)
    win.show()
    sys.exit(app.exec_())
