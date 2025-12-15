filein (RsConfigGetWildWestDir() + "script/max/Rockstar_North/character/includes/FN_oldWWTU.ms")
OldWWCollectToolUsageData (getThisScriptFilename())


-- Set up translation on all selected bones

for thebone in selection do
(	
	tag =getUserPropbuffer thebone
	tag = tag + "\r\nexportTrans = true"
	setUserPropbuffer thebone tag
)


