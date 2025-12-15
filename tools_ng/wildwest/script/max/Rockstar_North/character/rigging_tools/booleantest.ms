filein (RsConfigGetWildWestDir() + "script/max/Rockstar_North/character/includes/FN_oldWWTU.ms")
OldWWCollectToolUsageData (getThisScriptFilename())

meshToSplit = $'feet_000_u Def'
operand = $splitVol_SKEL_Spine0

boolObj.createBooleanObject meshToSplit operand 4 5
boolObj.setBoolOp 2