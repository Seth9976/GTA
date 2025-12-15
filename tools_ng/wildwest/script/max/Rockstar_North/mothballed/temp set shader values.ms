
-- load the common functions
filein "rockstar/export/settings.ms"

-- Figure out the project data
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()
theProjectConfig = RsConfigGetProjBinConfigDir()
theProjectPedFolder = theProjectRoot + "art/peds/"
-- Load the common fucntions file

-- Load common functions	
filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_common.ms")
filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_Rage_Shaders.ms")



mss = 1
sia = #(0.01,0.05,0.1,0.2,0.5)
sfa = #(10,20,50,75,150)

subslot =0

for  si= 1 to 5 do (
	for sf=1 to 5 do (
		subslot = subslot+1
		print subslot
		RAGEsetV mss subslot "specular falloff" sfa[sf]
		RAGEsetV mss subslot "specular intensity" sia[si]
	)
)

