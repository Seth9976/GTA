call ..\rex\setmayapath.bat
set XDEFINE=NT_PLUGIN
set XPROJ=%RAGE_DIR%\base\src
set LIBS=%LIBS% %RAGE_CORE_LIBS%
set TESTER_BASE=maya_plugin
set TESTERS=REXNodes
set RESOURCES=pluginMain.cpp quadricGeom.cpp quadricGeom.h ragePhBoundBoxNode.cpp ragePhBoundBoxNode.h ragePhBoundBoxNodeUI.cpp ragePhBoundBoxNodeUI.h ragePhBoundCapsuleNode.cpp ragePhBoundCapsuleNode.h ragePhBoundCapsuleNodeUI.cpp ragePhBoundCapsuleNodeUI.h ragePhBoundCylinderNode.cpp ragePhBoundCylinderNode.h ragePhBoundCylinderNodeUI.cpp ragePhBoundCylinderNodeUI.h ragePhBoundSphereNode.cpp ragePhBoundSphereNode.h ragePhBoundSphereNodeUI.cpp ragePhBoundSphereNodeUI.h REXNodes.cpp rexnodes.h REXNodeShape.cpp REXNodeShape.h REXNodeShapeUI.cpp REXNodeShapeUI.h
