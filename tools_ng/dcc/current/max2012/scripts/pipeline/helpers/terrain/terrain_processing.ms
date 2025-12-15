filein "pipeline/util/RsUniversalLog.ms"
filein "pipeline/util/p4.ms"
filein "pipeline/util/p4_containers.ms"
filein "pipeline/helpers/terrain/terrain_funcs.ms"
filein (RsConfigGetWildwestDir() + "script/3dsmax/simplygon/simplygon.ms" )

-- Setup globals.
global gTerrainProcessingLogFile = ( RsConfigGetLogDir() + "terrainProcessing.ulog" ) 
global grsTPULog = sRsULog()

-- Holds settings for terrain processing.
struct rsTPSettings
(
	private
	
	settingsFile 				= RSMakeSafeSlashes ( RsConfigGetToolsDir() + "etc/config/generic/terrainProcessing.xml" ),
	
	public
	
	debug 						= false,
	currentFn 					= undefined,
	silent 						= false,
	stats							= true,
	hasError						= false,
	proceedWithErrors		= false,
	showErrors					= true,
	
	simplygonSettingsFile	= undefined,
	
	terrainSourceDir			= undefined,
	terrainCacheDir			= undefined,
	terrainPrefix				= undefined,
	weldThreshold 			= undefined,
	
	channelMapMaterial 		= undefined,
	channelMapMatName	= undefined,
	channelMapPrefix 		= undefined,
	channelMapSuffix 		= undefined,
	
	colorMapMaterial			= undefined,
	colorMapMatName		= undefined,
	colorMapPrefix 			= undefined,
	colorMapSuffix 			= undefined,
	
	renderPresetDir			= undefined,
	outputImagesFolder		= undefined,
	inputImagesFolder		= undefined,
	imageHeight				= undefined,
	imageWidth					= undefined,
	imageType 					= undefined,
	vfb 							= false,
	mapFinalQuality			= true,
	
	currentMesh 				= undefined,
	
	-- ProcessingOptions
	
	loadContainer				= true,
	checkOutContainer		=	true,
	CombineTerrain			= true,
	processBakingTextures 	= true,
	processCreateLod		= true,
	processLodInterations   = 1,
	processEdges				= true,
	finalBake					= true,	
	testBounds					= true,
	pairMeshes					= true,
	processUVs					= true,
	NormalizeBoundaryUVs	= true,
	ProcessPairs				= true,
	SnapVerts					= true,
	CopyEdgeNormals			= true,
	CopyEdgeCPVs			= true,
	saveTileToCache			= true,

	dirtyMaterialArray			= #(),

	-- loads settings from XML file
	fn loadXMLsettings = (
		
		local success = false
		
		if ( doesFileExist settingsFile ) then (			
			
			expClass = dotNetClass "System.Xml.XPath.XPathExpression"
			stream = dotNetObject "System.IO.StreamReader" settingsFile
			doc = dotNetObject "System.Xml.XmlDocument"
			doc.load stream
			
			root = doc.documentElement
			
			-- Get settings.
			terrainSourceDir 		= ( RsConfigGetProjRootDir() + ( root.SelectNodes ".//settings/terrainSourceDir" ).item[ 0 ].innerxml ) + "/"
			terrainCacheDir 		= ( RsConfigGetProjRootDir() + ( root.SelectNodes ".//settings/terrainCacheDir" ).item[ 0 ].innerxml ) + "/"
			terrainPrefix 			= ( root.SelectNodes ".//settings/terrainPrefix" ).item[ 0 ].innerxml
			
			channelMapMaterial = ( RsConfigGetProjRootDir() + ( root.SelectNodes ".//settings/channelMapMaterial" ).item[ 0 ].innerxml)
			channelMapMatName= ( root.SelectNodes ".//settings/channelMapMatName" ).item[ 0 ].innerxml
			channelMapPrefix 	= ( root.SelectNodes ".//settings/channelMapPrefix" ).item[ 0 ].innerxml
			channelMapSuffix 	= ( root.SelectNodes ".//settings/channelMapSuffix" ).item[ 0 ].innerxml
			
			colorMapMaterial		= ( RsConfigGetProjRootDir() + ( root.SelectNodes ".//settings/colorMapMaterial" ).item[ 0 ].innerxml)
			colorMapMatName	= ( root.SelectNodes ".//settings/colorMapMatName" ).item[ 0 ].innerxml
			colorMapPrefix 		= ( root.SelectNodes ".//settings/colorMapPrefix" ).item[ 0 ].innerxml
			colorMapSuffix 		= ( root.SelectNodes ".//settings/colorMapSuffix" ).item[ 0 ].innerxml
			
			weldThreshold 		= ( ( root.SelectNodes ".//settings/weldThreshold" ).item[ 0 ].innerxml ) as float
			outputImagesFolder 	= ( RsConfigGetProjRootDir() + ( root.SelectNodes ".//settings/outputImagesFolder" ).item[ 0 ].innerxml ) + "/"
			inputImagesFolder 	= ( RsConfigGetProjRootDir() + ( root.SelectNodes ".//settings/inputImagesFolder" ).item[ 0 ].innerxml ) + "/"
			renderPresetDir		= ( RsConfigGetProjRootDir() + ( root.SelectNodes ".//settings/renderPresetsFolder" ).item[ 0 ].innerxml )
			imageWidth				= ( ( root.SelectNodes ".//settings/imageWidth" ).item[ 0 ].innerxml ) as integer
			imageHeight			= ( ( root.SelectNodes ".//settings/imageHeight" ).item[ 0 ].innerxml ) as integer
			imageType 				= ( root.SelectNodes ".//settings/imageType" ).item[ 0 ].innerxml
			silent 					= ( ( root.SelectNodes ".//settings/silent" ).item[ 0 ].innerxml ) as BooleanClass
			
			
			local theNodes =  ( ( root.SelectNodes ".//settings/shaders" ).item[ 0 ].childnodes ) 
			for n in 0 to theNodes.count  - 1 do (
				
				append dirtyMaterialArray theNodes.itemof[n].innerxml
				
			)
			
			simplygonSettingsFile = ( RsConfigGetToolsDir() + ( root.SelectNodes ".//settings/simplygonSettingsFile" ).item[ 0 ].innerxml)

			if not silent then format "%\n" ( "Loading terrain processing settings from (" + settingsFile + ")." )
			
			success = true
			
		) else (
			local msg = "Could not load settings file for terrain processing!  Was expecting it here (" + settingsFile + ")."
			grsTPULog.LogError msg appendToFile:false
		)
		
		success
	)
	
)

-- struct to contain bounds grid infor for tile
struct tileBoundObj 
(
	public
	name = undefined,
	
	public
	uvBounds = #(
		(datapair name:"west" verts:undefined),
		(datapair name:"east" verts:undefined),
		(datapair name:"south" verts:undefined),
		(datapair name:"north" verts:undefined)				
	),	
	
	public 
	fn getUvBounds = this.uvBounds,
	fn getFailedVerts = this.failedVerts,	
		
	private
	cornerVerts = #(),
	northEast = undefined,
	northWest = undefined,	
	southEast = undefined,
	southWest =undefined,
	
	public 
	northMax = undefined,
	north = #(),
	southMax = undefined,
	south = #(),	
	eastMax = undefined,
	east = #(),
	westMax =undefined,
	west = #(),
	noMatch = undefined,
	chains = #(),
	passTest = false,	
	failedVerts = #(),
	
	-- Same compare function used by bsearch and qsort:
	fn LookupTableComparator a b = (
		if a[1] > b[1] then 1
		else if a[1] < b[1] then -1
		else 0
	),

	fn reverseArray theArray = (

		local newArray = #()
		
		for i in theArray.count to 1 by -1 do
		(
			append newArray theArray[i]
		)
		
		newArray
		
	),

	fn LookupTableLookup itemKey itemTable = (
		local lookupKey = #(itemKey)
		bsearch lookupKey itemTable LookupTableComparator
	),
	  
	-- returns the grid Bound as a datapair when given a tilename
	fn getGridBound tileName = (
		
		-- Make sure is lowercase
		tilename = (tolower tilename)		
		
		local albt = #("a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z")
		local  tileArray = #()
		
		-- do the math for each tile bound and create the pairs
		for i in 1 to 16 do (	
			for ii in 2 to 18 do (		
				if ii < 10 then num = ("0"+ii as string) else num = (ii as string) 
				local tile =  (albt[( i + 5)]+"_"+num+"_")
				local xmin = ((-4096 + ((ii - 1) * 512))-512) as float
				local xmax =  (-4096 + ((ii - 1) * 512))  as float
				local ymin =  ((4096 - ((i ) * 512)))  as float
				local ymax = ((4096 - ((i ) * 512))+512) 	as float	 		
	
				
				append tileArray #(tile,xmin,xmax,ymin,ymax)

			)	
		)
		
		qsort tileArray this.LookupTableComparator 
		local getBounds = this.LookupTableLookup tileName tileArray
		
		if getBounds != undefined then (
			
			this.name = getBounds[1]
			
			ss = stringStream ""
			format "%" getBounds[5] to:ss
			this.northMax = ss as string
			
			ss = stringStream ""
			format "%" getBounds[4] to:ss
			this.southMax = ss as string  
			
			ss = stringStream ""
			format "%" getBounds[3] to:ss
			this.eastMax =  ss as string  
			
			ss = stringStream ""
			format "%" getBounds[2] to:ss		
			this.westMax =  ss as string 
			
			ss = stringStream ""
			format "[%,%]" getBounds[3] getBounds[5] to:ss
			this.northEast = ss as string 
			
			ss = stringStream ""
			format "[%,%]" getBounds[2] getBounds[5] to:ss
			this.northWest = ss as string 
			
			ss = stringStream ""
			format "[%,%]" getBounds[3] getBounds[4] to:ss
			this.southEast =  ss as string 
			
			ss = stringStream ""
			format "[%,%]" getBounds[2] getBounds[4] to:ss
			this.southWest =  ss as string 
		)
		
		this.name
		
	),
	
	fn sortChains obj chainArray = (
		
		local boundEdges = #(this.northEast,this.northWest,this.southEast,this.southWest)

		for chn in chainArray do
		(
				--print "****"
				local boundLoc1 =  this.convertNum2Text2Num (polyop.getVert obj chn[1]) Point2val:true returnString:true
				local boundLoc2 =  this.convertNum2Text2Num (polyop.getVert obj chn[chn.count ]) Point2val:true returnString:true

				if (boundLoc1  == boundEdges[3] and boundLoc2 == boundEdges[1]) then 
				(			
					
					this.uvBounds[2].verts = chn
					--print "EAST"
				) --else format "b1:% b2:% e1:% e2:%\n" boundLoc1 boundLoc2 boundEdges[3] boundEdges[1]
				if (boundLoc1  == boundEdges[1] and boundLoc2 == boundEdges[3])  then
				(			
					chn = this.reverseArray chn
					this.uvBounds[2].verts = chn
					--print "EAST"
				) --else format "b1:% b2:% e1:% e2:%\n" boundLoc1 boundLoc2 boundEdges[1] boundEdges[3]
					
				if (boundLoc1  == boundEdges[2] and boundLoc2 == boundEdges[4]) then
				(
					chn = this.reverseArray chn
					this.uvBounds[1].verts = chn
					--print "WEST"
				)					
				if (boundLoc1  == boundEdges[4] and boundLoc2 == boundEdges[2])  then
				(			
					
					this.uvBounds[1].verts = chn
					--print "WEST"
				)
				
				if (boundLoc1  == boundEdges[1] and boundLoc2 == boundEdges[2]) then
				(			
					chn = this.reverseArray chn
					this.uvBounds[4].verts = chn
					--print "NORTH"
				)
 
				if (boundLoc1  == boundEdges[2] and boundLoc2 == boundEdges[1])  then
				(			
				
					this.uvBounds[4].verts = chn
					--print "NORTH"
				)
				
				if (boundLoc1  == boundEdges[3] and boundLoc2 == boundEdges[4]) then
 				(	
					chn = this.reverseArray chn
					this.uvBounds[3].verts = chn					
					--print "SOUTH"
				)
				if (boundLoc1  == boundEdges[4] and boundLoc2 == boundEdges[3])  then
				(	
					
					this.uvBounds[3].verts = chn					
					--print "SOUTH"
				)


		)
		
	),
	
	
	fn getVertInfo obj = (			

		theChains = this.makeChains obj	
		
		this.SortChains obj theChains
	
		this.chains	 = for chn in uvBounds collect chn.verts

		local boundEdges = #(this.NorthMax,this.SouthMax,this.EastMax,this.WestMax)

		for chn in 1 to 4 do 
		(
			if theChains[chn] != undefined then
			(
				for c in theChains[chn] do 
				(
					
					local onABound = false
					
					local boundLoc =  (polyop.getVert obj c)
					local boundLocX = this.convertNum2Text2Num boundLoc.x returnString:true
					local boundLocY = this.convertNum2Text2Num boundLoc.y	returnString:true
					
					local compareXBound =  (findItem boundEdges boundLocX) 	
					local compareYBound =  (findItem boundEdges boundLocY) 	
					
					if compareXBound == 3 then 
					(
						appendIfUnique this.east c 
						onABound = true
					)
					
					if compareXBound == 4 then
					(
						appendIfUnique this.west c
						onABound = true
					)	
					
					if compareYBound == 1 then
					(
						appendIfUnique this.north c
						onABound = true
					)
					
					if compareYBound == 2 then
					(
						appendIfUnique this.south c		
						onABound = true
					)
					
					--if onABound == false then appendIfUnique this.failedVerts c
						
				)
			)

		)
			
		
		--this.uvBounds[4].verts  = this.reverseArray this.uvBounds[4].verts 
		--this.uvBounds[3].verts  = this.reverseArray this.uvBounds[3].verts 
		--this.uvBounds[1].verts  = this.reverseArray this.uvBounds[1].verts 
		--	this.north = this.reverseArray this.north
		--this.south = this.reverseArray this.south
	
		if this.failedVerts.count > 0 then this.passTest = false
			
		if not this.passTest then format "Verts not on Border.Un-Capped Holes?\n"
			
	),
	
	fn getChainVerts oEditPoly baEdgeSelection silent:true  =
	(			

		local isError = false 
		try (
			-- Init Edge Selection
			local baChainEdges = baEdgeSelection
			local iNumChainEdges = baEdgeSelection.numberSet

			-- Init Vert Selection
			local baChainVerts = (polyop.getVertsUsingEdge oEditPoly baEdgeSelection)
			local baInnerVerts = copy baChainVerts

-- 			-- Sort out if it is a closed edge loop
-- 			if (iNumChainEdges != baChainVerts.numberSet) then
-- 			(
-- 				-- Get chain extreme vertices
-- 				/*
-- 				The for loop runs through all selected edges, gets their vertices,
-- 				then inverts their bit value in the baInnerVerts bitArray. Each vertex
-- 				is inverted two times [true -> false -> true], with the exception
-- 				of the extremes, which are inverted only once [true -> false],
-- 				taking them away from the bitArray.
-- 				Obtain extreme vertices by subtracting baInnerVerts from all
-- 				baChainVerts bitArray.
-- 				*/
-- 				for iEdge in baChainEdges do
-- 				(
-- 					local baEdgeVerts = (polyop.getVertsUsingEdge oEditPoly iEdge)
-- 					for iVert in baEdgeVerts do
-- 		(			
-- 						baInnerVerts[iVert] = not baInnerVerts[iVert]
-- 					)
-- 				)
-- 				local baExtremeVerts = (baChainVerts - baInnerVerts)

-- 				-- Choose the extreme vertex to start from to collect vertices.
-- 				/*
-- 				This determines the direction of the vertices chain collection, but
-- 				since it comes from a bitArray, it's quite random.
-- 				*/
-- 				local iExtremeStartVert = (baExtremeVerts as Array)[1] -- or [2]
-- 			
-- 				-- Init array for vertices collection
-- 				local aiSortedVerts = #(iExtremeStartVert)
-- 			
-- 				-- Init current vertex index
-- 				local iCurrentVert = iExtremeStartVert
-- 				-- Init bitArray of processed edges to avoid walking back in the chain
-- 				local baCrossedEdges = #{}
-- 				-- Collect Vertices
-- 				for i = 1 to iNumChainEdges do
-- 				(
-- 					-- do one step
-- 					local baEdgesFromVert = (polyop.getEdgesUsingVert oEditPoly iCurrentVert)
-- 					local baStepEdge = ((baEdgesFromVert * baChainEdges) - baCrossedEdges)					
-- 					-- non linear chain error catching
-- 					if (baStepEdge.numberSet == 1) then
-- 					(
-- 						baCrossedEdges += baStepEdge
-- 				
-- 						-- collect the vertex
-- 						local iCurrentVert = (((polyop.getVertsUsingEdge oEditPoly baStepEdge) - (aiSortedVerts as BitArray)) as Array)[1]
-- 						aiSortedVerts[i+1] = iCurrentVert			
-- 					)
-- 					else
-- 			(
-- 						if silent == false and aiSortedVerts.count >0 then (
-- 							format "ERROR ROW:%\n" aiSortedVerts
-- 						)
-- 						aiSortedVerts = #()
-- 						isError = true								
-- 					)
-- 				)
-- 			)
-- 			else
			(
				-- Choose a vertex to start the collection
				local iStartVert = (baChainVerts as Array)[1]

				-- Init array for vertices collection
				local aiSortedVerts = #(iStartVert)
			
				-- Init current vertex index
				local iCurrentVert = iStartVert
			
				-- Init bitArray of processed edges to avoid walking back in the chain
				local iStartEdge = (((polyop.getEdgesUsingVert oEditPoly iCurrentVert) * baChainEdges) as Array)[1]
				local baCrossedEdges = #{iStartEdge}

				-- Collect Vertices
				for i = 1 to (iNumChainEdges - 1) do
				(
						-- do one step
						local baEdgesFromVert = (polyop.getEdgesUsingVert oEditPoly iCurrentVert)
						local baStepEdge = ((baEdgesFromVert * baChainEdges) - baCrossedEdges)
				
						-- non linear chain error catching
						if (baStepEdge.numberSet == 1) then
						(
									baCrossedEdges += baStepEdge
							
									-- collect the vertex
									local iCurrentVert = (((polyop.getVertsUsingEdge oEditPoly baStepEdge) - (aiSortedVerts as BitArray)) as Array)[1]
									aiSortedVerts[i+1] = iCurrentVert
						)
								else
						(
																		
									if aiSortedVerts.count >0 then 
									(
										global AA = aiSortedVerts
										format "ERROR ROW:%\n" aiSortedVerts
										aiSortedVerts = #()
										isError = true		
									)							
								)
							)	
				)
			
			
		) catch 
			(
			format "ERROR ROW:%\n" aiSortedVerts			
			isError = true	
			print "FAIL"
		)
		

	--	if isError then return undefined else (
			
			-- Return sorted chain vertices array 
			
	
			return aiSortedVerts
	--	)
	),
			
	fn convertNum2Text2Num val Point2val:false returnString:false= 
	(
		if not Point2val then
		(
			if val > 0 and val < 0.0001 then val = 0.0
			if val < 0 and val > -0.0001  then val = 0.0
				
			val = val as string
			if not returnString then val = val as float
		)
		else
		(
			xVal = val.x
			
			if xVal > 0 and xVal < 0.0001 then xVal = 0.0
			if xVal < 0 and xVal > -0.0001  then xVal = 0.0
			
			xVal = xVal as string
			if not returnString then xVal = xVal as float
			
			yVal = val.y			
						
			if yVal > 0 and yVal < 0.0001 then yVal = 0.0
			if yVal < 0 and yVal > -0.0001  then yVal = 0.0			
			
			yVal = yVal as string
			if not returnString then yVal = yVal as float
			
			if not returnString then val = [xVal,yVal] else val = ("["+xVal+","+yVal+"]")
		)

		val
	),		
	
	fn getCornerVerts obj =
	(	
		local boundCorners = #(this.southWest,this.NorthEast,this.Northwest,this.southEast)
		
		alledges = (polyop.getOpenEdges obj)
		
		for edg in alledges do
		(			
			local theVerts = (polyop.getVertsUsingEdge obj edg)
			for v in theVerts do
			(
				returnVal = 0
				
				posLoc = this.convertNum2Text2Num (polyop.getVert obj v) Point2val:true returnString:true				
			
				
				for bCorner in boundCorners do
				(
					if bCorner == posLoc then returnVal = v
					 
				)	
				
				if returnVal != 0 then (

					appendIfUnique this.cornerVerts returnVal
				)
				
			)
		
		)
		this.cornerVerts
	),
					
	fn makeChains obj = 
	(
		local corners = this.getCornerVerts obj
		local chains = #()
		
		if corners.count == 4 then
		(
			local sortedVerts =  (this.getChainVerts  obj (this.removeOpenEdgesNotOnBounds obj))
			local newChain = #()	
			
			hangingVerts = #()	
			local foundStart = false
			local startVert 	
			for v in 1 to sortedVerts.count do
			(	
				local aCorner = finditem corners sortedVerts[v]
				
				if aCorner != 0 and foundStart == false then 
				(
					
					foundStart = true
					startVert  = sortedVerts[v]
					
				)
				
				if not foundStart then append hangingVerts sortedVerts[v]
				else if aCorner != 0 then 
				(
					append newChain sortedVerts[v]
					newChain = #()	
					append newChain sortedVerts[v]	
					append chains newChain
					
				) 
				else 
				(					
					append newChain sortedVerts[v]
				)
				
 				if v == sortedVerts.count then 
 				(
					if hangingVerts.count > 0 then
						for hv in  hangingVerts do append newChain hv
						append newChain startVert
 						append chains newChain
 				)	

 			)
		)		
		
		chains
	),	
	
	fn removeOpenEdgesNotOnBounds obj  =
	(		
		local boundEdges = 
		#(
			this.northMax,
			this.southMax,
			this.eastMax,
			this.westMax 
		)

		theEdgesBitarray =  (polyop.getOpenEdges obj) 
		theEdges = theEdgesBitarray as array
		VertArray = #()
		for ed in theEdges do 
		(
			
			theVerts =  ( polyop.getVertsUsingEdge obj ed )
			
			for v in theVerts do
			(
				
				xVal = (this.convertNum2Text2Num (polyop.getvert obj v).x returnString:true )
				yVal = (this.convertNum2Text2Num (polyop.getvert obj v).y returnString:true )
				if (xVal == boundEdges[3] or xVal == boundEdges[4]) or (yVal == boundEdges[1] or yVal == boundEdges[2]) then 
				(
					
				)
				else appendifUnique VertArray v
					
			)
			
		)
		
		this.failedVerts = VertArray as bitarray 
		
		( theEdgesBitarray - ( polyop.getEdgesUsingVert obj ( VertArray as bitarray ) ) )
		
	
	),
	
	public 
	fn populate obj = 
	(		
		
		local testGridBound = this.getGridBound obj.name
		if testGridBound != undefined then this.getVertInfo obj	
			
	)	
	

)


-- main functions
struct rsTPStruct
(
	public	
	settings	= rsTPSettings(),	
	pairedMeshes = #(),	
	doProcess = false,

	-- Inherits container with provided filename	
	fn inheritContainer containerFilename = (	
		
		-- Printed if debug mode  is true
		this.debugOutput "inheritContainer" isFn:true
		
		this.debugOutput  ("Inheriting " + containerFilename )
		try (
			local containerNode = Containers.CreateInheritedContainer containerFilename
			if not this.settings.silent then format "%\n" containerNode
			containerNode.MakeUnique()
			RsContFuncs.deleteLocks containerNode silent:true
			containerNode
		) catch(
			
			this.doWarningsErrors "Inherit Failed" 
		)
	),
	
	-- Saves container with provided container node and filename
	fn saveContainer containerNode containerFilename = (
		
		for obj in $objects where ( classof obj != Col_Mesh ) do (
			
			-- unhide HD meshes.
			if  not ( matchPattern obj.name pattern:"*_LOD*" ignoreCase:true ) then (
				unhide obj
			)
			
		)
		containerNode.localDefinitionFilename = containerFilename			
		containerNode.savecontainer false		
		RsContFuncs.deleteLocks containerNode silent:true		
	),
	
	-- Recursively searches for the supplied container name.
	fn recurseFindContainerFile currentDir containerName &foundContainerFilename = (
		containerFiles = getFiles ( currentDir + "*.maxc" )
		
		for containerFile in containerFiles do (
			if ( getFilenameFile containerFile ) == containerName then (
				foundContainerFilename = containerFile
			)
		)

		subDirs = getDirectories ( currentDir + "*" )
		
		for subDir in subDirs do (
			recurseFindContainerFile subDir containerName &foundContainerFilename
		)
	),
	
		-- Same compare function used by bsearch and qsort:
	fn LookupTableComparator a b = (
		
	da = a[2]
	db = b[2]
		
	if da > db then 1
	else if da < db then -1
	else 0
	),

	fn LookupTableLookup itemKey itemTable = (
	local lookupKey = #(0,itemKey)
	bsearch lookupKey itemTable LookupTableComparator
	),
	
	fn increasePosAccuracy posPoint3 printOut:false= 
	(
		-- Printed if debug mode  is true
		this.debugOutput "increasePosAccuracy" isFn:true
		
		local xVal = formattedPrint posPoint3[1] format:".3f"	
		local yVal = formattedPrint posPoint3[2] format:".3f"
		local zVal = formattedPrint posPoint3[3] format:".3f"
		
-- 		xValFiltered = filterstring xVal "."
-- 		appendVal = formattedPrint (((substring  xValFiltered[2] 4 1000)as float)/1000.00) format:".0f"	
-- 		xValFiltered[2] = ( ((substring xValFiltered[2] 1 3) as integer) + appendVal as integer ) as string
-- 		xVal = xValFiltered[1] + "." + xValFiltered[2]
-- 		
-- 		yValFiltered = filterstring yVal "."
-- 		appendVal = formattedPrint (((substring  yValFiltered[2] 4 1000)as float)/1000.00) format:".0f"	
-- 		yValFiltered[2] = ( ((substring yValFiltered[2] 1 3) as integer) + appendVal as integer ) as string
-- 		yVal = yValFiltered[1] + "." + yValFiltered[2]
-- 		
-- 		zValFiltered = filterstring zVal "."
-- 		appendVal = formattedPrint (((substring  zValFiltered[2] 4 1000)as float)/1000.00) format:".0f"	
-- 		zValFiltered[2] = ( ((substring zValFiltered[2] 1 3) as integer) + appendVal as integer ) as string
-- 		zVal = zValFiltered[1] + "." + zValFiltered[2]
		
		local p3 = ("["+xVal+","+yVal+","+zVal+"]")

		p3
		
	),

	fn getSortedSourceVerts sourceMesh =
	(
		-- Printed if debug mode  is true
		this.debugOutput "getSortedSourceVerts" isFn:true
		
		convertTo sourceMesh TriMeshGeometry
		local start = timestamp()
		local nv = getnumverts sourceMesh
		local vertArray = #()
		
		for v in 1 to nv do
		(
			tempArray  = #()	
			append tempArray v 		
			append tempArray (this.increasePosAccuracy (meshop.getvert sourceMesh v))	
			append vertArray tempArray
		)

		qsort vertArray LookupTableComparator
		
		local end = timestamp()

		if not this.settings.silent then format "qsort of % verts took % seconds\n" nv ((end - start)/1000.0)

		vertArray
	),
	
	fn sortVertMatches a b =
	(
		if a[1] > b[1] then 1
		else if a[1] < b[1] then -1
		else 0
		
	),

	fn doMatching sourceMesh TargetMeshes sortedSourceVerts = 
	(
		-- Printed if debug mode  is true
		this.debugOutput "doMatching" isFn:true

		if classof TargetMeshes != Array then TargetMeshes = #(TargetMeshes)
		local returnArray = #()
		for targetMesh in TargetMeshes do
		(
			if not this.settings.silent then format "\n%\n" targetMesh.name
			convertTo targetMesh TriMeshGeometry
			local start = timestamp()
			local nv = getnumverts targetMesh		
			local matches = #()
			global misses = #()
			global missesPositions = #()
			global noMatches =  #()
			
			for v in 1 to nv do
			(
				
				local testString = (this.increasePosAccuracy (meshop.getvert targetMesh v) printOut:false)	
				local returnVal = LookupTableLookup testString sortedSourceVerts				
				if returnVal != undefined then 
				(
					local pairArray = #()
					append pairArray v
					append pairArray sourceMesh.name
					append pairArray returnVal[1]
					append matches pairArray
			
				) else
				(
					--format "Miss:->%\n" v
					append misses v
					append missesPositions (meshop.getvert targetMesh v)
				)
				
			)
			
			--if not this.settings.silent then format "% Misses\n" misses.count
			
			if misses.count > 0 then 
			(
				noMatches = deepcopy misses
				combinedNv = getnumverts sourceMesh

				for vert in 1 to combinedNv do
				(
					vertPos = meshop.getvert sourceMesh vert
					
					for i in 1 to missesPositions.count do
					(						
						if ( ( distance [0,0,0] ( vertPos - missesPositions[i]) ) < 0.002 ) then 
						(
							local pairArray = #()
							--format "-->%\n" misses[ i ]
							append pairArray misses[ i ]
							append pairArray sourceMesh.name
							append pairArray vert
							append matches pairArray
							if (finditem noMatches misses[ i ] ) != 0 then deleteItem noMatches (finditem noMatches misses[ i ] )
						)	
-- 						else if ( ( distance [0,0,0] ( vertPos - missesPositions[i]) ) < 0.003 ) then
-- 						(
-- 							format "% : %\n" vert vertpos
-- 							
-- 						)
						
					)
					
				)				
			)
			
			if noMatches.count >  0 then 
			(
				for i in 1 to noMatches.count do
				(
 					local pairArray = #()
					append pairArray noMatches[i]
 					append pairArray sourceMesh.name
 					append pairArray undefined
 					append matches pairArray
					
					if not this.settings.silent then format "no matches for vert % : % \n"  noMatches[i]  (meshop.getvert targetMesh noMatches[i])
					
				)
				
				this.doWarningsErrors ( "Could not Match "+ (noMatches.count as string) +" Verts between \"" + targetMesh.name + "\" and \""+  sourceMesh.name + "\"")
				
			)
				
			qsort matches this.sortVertMatches
			
			append returnArray matches

			if not this.settings.silent then format "% matches out of % verts\n" (matches.count - noMatches.count) nv

			local end = timestamp()

			if not this.settings.silent then format "% seconds\n" ((end - start)/1000.0)
		)
		
		returnArray
	),
	
	fn newVertPairing  sourceMesh TargetMeshes = 
	(
		-- Printed if debug mode  is true
		this.debugOutput "NewVertPairing" isFn:true
		
		local sortedVerts = this.getSortedSourceVerts sourceMesh
		local returnPairs = this.doMatching sourceMesh TargetMeshes sortedVerts
		returnPairs
	),

	
	fn bakeResults theCombinedMesh containerNode deleteCombined:true = (		

		-- Printed if debug mode  is true
		this.debugOutput "bakeResults" isFn:true
		local goForward = false 
		
		if this.settings.finalbake then (
			
			
			start= timestamp()
			theCombinedObj = theCombinedMesh
			unhide theCombinedObj
			nameLength = theCombinedObj.name.count
			theCombinedObj.name = theCombinedObj.name + "_combined"
		
			local TerrainMeshes = this.collectTerrainMeshes containerNode copyMesh:false
			
			vertPairs = this.newVertPairing theCombinedObj TerrainMeshes

			for vertexPair in 1 to vertpairs.count do
			(
				vertexPairsToProcess = vertpairs[vertexPair]
				
				tMesh = TerrainMeshes[vertexPair]
				
				-- if we've got matches copy the vertex info
				if vertexPairsToProcess != false then 
				(

					local datapairsToProcess = this.vertPairsInfo2dataPairs vertexPairsToProcess
					for item in datapairsToProcess do
					(		

						try
						(
							this.copyNormals tMesh (getnodebyName item.gMeshName) item.gArray[1]  item.gArray[2]
						) 
						catch (print "error copying normals")
						this.copyCPVs tMesh (getnodebyName item.gMeshName) item.gArray[2]
						this.copyUVs tMesh (getnodebyName item.gMeshName)  item.gArray[2]
					)

				)
				
			)		

			
			select theCombinedObj
			theCombinedObj.name = (substring theCombinedObj.name 1 nameLength)

			
			end = timestamp()
			if this.settings.stats and not this.settings.silent then format "\nBaking Down Info took: % Seconds\n\n" ((end-start)/1000.0)
			
		) else return false

		return true 
	),

	
	fn testMaterial mat = (	

		-- Printed if debug mode  is true
		this.debugOutput "testMaterial" isFn:true
		
		local theTest = false
		
		-- only Test if its a rage shader
		if classof mat == Rage_Shader then (
			
			local theShaderName = RstGetShaderName mat
			this.debugOutput theShaderName
			-- test if the name contains dirty words
			
			for i in 1 to this.settings.DirtyMaterialArray.count do 
			(
				
				if findstring theShaderName this.settings.DirtyMaterialArray[i] != undefined then
				(
					theTest = true
					exit
					
				) else theTest = false
				
			)
		)		
		
		theTest	
	),

	-- fn to test all the materials used by a mesh, including if they are sub materials on a multimaterial
	fn getMaterials testMesh = (
		
		-- Printed if debug mode  is true
		this.debugOutput "getMaterials" isFn:true
		
		-- Material Ids used
		local faceIDs = #()

		-- we will return if the material is using a 'dirty' material. (One on our list of shaders not to use)
		local dirtyMaterial = false
		
		-- different methods for type of object
		local meshType = classof testMesh
		if meshType == Editable_Poly or meshType == PolyMeshObject then
		(
			for f in 1 to (polyop.getnumfaces testMesh) do 
			(		
				-- append all faces ids being used
				appendifUnique faceIDs (polyop.getFaceMatID testMesh f)
			
			)	
			
		) 	
		else if meshType == Editable_Mesh then
		(
			for f in 1 to (meshop.getnumfaces testMesh) do 
			(
				-- append all faces ids being used
				appendifUnique faceIDs (getFaceMatID testMesh f)
			
			)	
		) 		

		-- test material
		local meshMaterial = testMesh.Material
		
		-- if multi, then loop through used materials and check for dirty
		if Classof meshMaterial == Multimaterial then 
		(
			for id in faceIDs do 
			(
				
				if (testMaterial meshMaterial[id]) then (
					
					dirtyMaterial = true				
					exit 
				)
			)
			
		)	
		else 
		(
			-- if not multi just test material
			dirtyMaterial = testMaterial meshMaterial		
		)
		
		this.debugOutput (testMesh.name + " has dirty material : " + dirtyMaterial as string)
		dirtyMaterial
	),

	
	-- calls simplygon fns
	fn simplygonLod theMesh =(
		
		-- Printed if debug mode  is true
		this.debugOutput "simplygonLod" isFn:true
		LocallodMesh = undefined
		if this.settings.simplygonsettingsfile != undefined and (doesfileexist this.settings.simplygonsettingsfile) then (
			
			try (
				if this.settings.silent == false then format "%\n" "Generating Simplygon Lod"
				select theMesh
				theMesh.name = theMesh.name+"_Temp"
				gRsSimplygonCore.reset()
				gRsSimplygonCore.showProgress true
				gRsSimplygonCore.loadSettings this.settings.simplygonsettingsfile	
				gRsSimplygonCore.process objects:theMesh
				LodMesh = (getnodebyname (theMesh.name+"_lod001"))
				theMesh.name = (substring theMesh.name 1 (theMesh.name.count - 5))	
				LodMesh.name = ((substring theMesh.name 1 (theMesh.name.count - 12))	+"_lod001")
				convertTo LodMesh PolyMeshObject 
			) catch (
					
				this.doWarningsErrors "Simplygon Conversion Failed" 
				return undefined 	
			)
			
		) else (
			
			 (this.doWarningsErrors "Simplygon Settings File not Found" 
				return undefined 
			)

		)
		
		LodMesh
	),
	
	-- get the vert info from the meshToProcess  - can specify all or only border verts
	fn vertProcessor meshToProcess onlyBorderVerts:true allVerts:true testGrid:true =
	(
		-- Printed if debug mode  is true
		this.debugOutput "vertProcessor" isFn:true		
		if this.settings.silent == false then format "%" ("Working on: " + meshToProcess.name + "\n")
		
		
		vStart = timestamp()
		local meshType = classof meshToProcess			
		local openEdgesArray =undefined
		local returnVertices = #()
		local selectVertices = #()		
		local edgeVertices = undefined
		
		if meshType == Editable_Poly or meshType == PolyMeshObject or meshType == Editable_Mesh then 
		(
			
			maxOps.CollapseNode meshToProcess off
			
			-- if we only want the border verts 
			if onlyBorderVerts then (
				
				if meshType == Editable_Poly or meshType == PolyMeshObject then
				(
					openEdgesArray = (polyop.getOpenEdges meshToProcess)
					
				) 
				else if meshType == Editable_Mesh then
				(
					openEdgesArray = (meshop.getOpenEdges meshToProcess)
				) 					 
			
				-- Load all edge information into the assembly.		
				if openEdgesArray != undefined and onlyBorderVerts then
				(
					for edgeIndex =1 to openEdgesArray.count do
					(
						local isOpenEdge = openEdgesArray[edgeIndex]
						if ( isOpenEdge == true ) then
						(
							local edgeVertices = undefined
							if meshType == Editable_Poly or meshType == PolyMeshObject then
							(
								edgeVertices = (polyop.getEdgeVerts meshToProcess edgeIndex)
							)
							else if meshType == Editable_Mesh then
							(
								edgeVertices = (meshop.getVertsUsingEdge meshToProcess edgeIndex)
							)
								
							-- find the open vertices 					
							for vertexIndex in edgeVertices do
							(
								
								local openVerts = for openVertex in returnVertices where openVertex[1] == vertexIndex collect openVertex[1]					
							
								if openVerts.count == 0 then
								(
									local vertex  = undefined
									if meshType == Editable_Poly or meshType == PolyMeshObject then
									(
										vertex = polyop.getVert meshToProcess vertexIndex
									)
									else if meshType == Editable_Mesh then
									(
										vertex = meshop.getVert meshToProcess vertexIndex
									)
									
									if testGrid and ( vertex.x == -4096 or vertex.x == 4608 or  vertex.y == -4096 or  vertex.y == 4096) then 
									(
										
									) 
									else (
										
										vector = dotNetObject "RSG.Base.Math.Vector3f" vertex.x vertex.y vertex.z							
										append selectVertices vertexIndex
										append returnVertices #(vertexIndex, vector)
										
									)
								)
							)
						)
					)
					
				) 
				else	
				(
					if this.settings.silent == false then format "No Open Edges"
				)
			
			)			
			else 
			(
				if meshType == Editable_Poly or meshType == PolyMeshObject then
				(
					if allVerts then edgeVertices = #{1..(polyop.getnumverts meshToProcess)}
					else edgeVertices =  polyop.getvertselection meshToProcess
					
				) 
				else if meshType == Editable_Mesh then
				(
						if allVerts then edgeVertices = #{1..(meshop.getnumverts meshToProcess)}
						else edgeVertices = getVertSelection meshToProcess
				) 			
				
				if edgeVertices != undefined then 
				(
					-- get vertices 					
					for vertexIndex in edgeVertices do
					(	
						local vertex  = undefined
						if meshType == Editable_Poly or meshType == PolyMeshObject then
						(
							vertex = polyop.getVert meshToProcess vertexIndex
						)
						else if meshType == Editable_Mesh then
						(
							vertex = meshop.getVert meshToProcess vertexIndex
						)
						
						vector = dotNetObject "RSG.Base.Math.Vector3f" vertex.x vertex.y vertex.z							
						append selectVertices vertexIndex
						append returnVertices #(vertexIndex, vector)

					)
				)
			)
			
		)
		
		vEnd = timestamp()
		local delta = (vEnd - vStart)/1000.0
		--return the Verts
		this.debugOutput (returnVertices as string) isFn:false
		if this.settings.silent == false then format "processed % in % seconds\n"  meshToProcess.name delta
		returnVertices
		
	),
	
	-- pair the verts between the reciever mesh and one or more giver meshes.
	--	selectUnpairedVerts will select verts without a pair
	-- testGrid will make sure the verts are on the tile grid bounds and also ignore unpaired verts if they are on the edge of the world
	-- onlyBorderVerts selects only the border verts
	-- onlyBorderVerts selects only the border verts
	fn getVertPairs receiverMesh giverMesh tolerance haveGiverVerts:undefined getGiverVerts:false selectUnpairedVerts:false testGrid:true onlyBorderVerts:false  allVerts:true MultipleMatch:false =
	(
	
		-- Printed if debug mode  is true
		this.debugOutput "getVertPairs" isFn:true
		
		start= timestamp()

		-- so function can deal with a single Giver mesh or an array
		if classof giverMesh != array then giverMesh = #(giverMesh)		
		
		if receiverMesh != undefined then (
			
			-- create a new C# processor to handle all of the vert data
			TerrainProcessor = dotNetObject "RSG.MaxUtils.TerrainProcessing"  --.NET Object Name 

			--terrainProcessingMode =  gTerrainProcessingMode.EdgeNormalisation
			--TerrainProcessor.SetMode(terrainProcessingMode)
			TerrainProcessor.SetEdgeNormalisationThreshold tolerance --0.01
			TerrainProcessor.SetProcessSourceContainer false
			
			if TerrainProcessor == undefined then 
			(
				this.doWarningsErrors ("Unable to instantiate " + processor + " object.")
				return undefined
			)

			local targetMeshVerticies = #()  -- this is used to keep track of the reciever mesh verts we want to process
			local edgeVertsToProcess = #()
			local unpairedEdgeVerts = #()
			local MultiPairedEdgeVerts = #()
			local targetMeshName = receiverMesh.name

			--get the terrain tile meshes, 
			local originalMeshArray = (#(receiverMesh) + giverMesh) -- RsTerrainGatherMeshes containerObject

			local startNumber = 1
			if getGiverVerts then startNumber = 2
			-- for each mesh in the array lets create a c# mesh, then add all of its open verts to the C# mesh object
			for meshIndex= startNumber to originalMeshArray.count do
			(		
				local currentMesh = originalMeshArray[meshIndex]				
				local currentMeshClass = classof currentMesh
				
				-- stop if it's not geometry
				if  superclassof currentMesh != GeometryClass	then return false
				
				
				local returnVertices				
				--get Verts. Only border verts if set true
				if meshIndex == 2 and haveGiverVerts != undefined then returnVertices = haveGiverVerts else 
				returnVertices = vertProcessor originalMeshArray[meshIndex] onlyBorderVerts:onlyBorderVerts testGrid:testGrid  allVerts:allVerts
				
				if meshIndex == 1 then
				(
					--if this.settings.silent == false then format " : Receiver Mesh\n"				
					targetMeshVerticies = returnVertices
					
					if getGiverVerts then return targetMeshVerticies
					
				) --else if this.settings.silent == false then format " : Giver Mesh\n"	
		
				if meshIndex == 2 and getGiverVerts then return returnVertices

				--Create an object for a mesh/container in the C# assembly.
				processor = TerrainProcessor.GetInfo originalMeshArray[meshIndex].name -- mesh name is what ever you'd like
				
				--Allocates a new mesh object in the C# assembly.
				local newMeshInfo = processor.GetMesh currentMesh.name 
				
				
				--ADD EACH OF THOSE VERTS TO THE MESH OBJECT
				for vertex in returnVertices do
				(
					newMeshInfo.AddVertex vertex[1] vertex[2]
				)	
				
				newMeshInfo.Sort()
			)					

			--The terrain processor has a new mesh object to process.  SAME AS THE GETINFO name  This links to the mesh objects in terrainprocessor
			TerrainProcessor.SetTarget targetMeshName
				
			--Add all of the container's adjacent containers. SAME NAME AS THE GETINFO This links to the mesh objects in terrainprocessor
			for gM in giverMesh do
			(
				
				TerrainProcessor.AddAdjacent gM.name
			)
			
			--For every vertex you want to be processed, you will want to do:
			for vertInfoIndex in targetMeshVerticies do
			(
				-- pass in the vertex index, and the vector for that index
				
				TerrainProcessor.AddVertex vertInfoIndex[1] vertInfoIndex[2]
			)
			
			--Then actually do all of the processing. - SAME NAME AS THE GETINFO
			TerrainProcessor.Process receiverMesh.name
			
			local noPairErrorString = stringstream ""
			local multiPairErrorString = stringstream ""
			
			
			for vertInfoIndex in targetMeshVerticies do
			(			
				local resultInfo = TerrainProcessor.GetResultInfo vertInfoIndex[1]	-- this is the index of the current vert in the for loop

				--For every result in the vertex list:
				---local bestContainerName = resultInfo.GetBestContainer()
				local bestMeshName = resultInfo[1].GetBestMesh()
				--local bestMesh = FindMeshInContainer bestContainerNode bestMeshName
				local bestVertexIndex = resultInfo[1].GetBestVertexIndex()
				local bestSecondVertexIndex = resultInfo[1].GetBestSecondVertexIndex()
				local appendVert = true
				
				if bestMeshName == undefined then (
					
					if not MultipleMatch then (
						appendVert = false	
						append unpairedEdgeVerts vertInfoIndex[1]
						append noPairErrorString ("\nReciever: \""+receiverMesh.name+"\" Vert: ")		
						append noPairErrorString  ( ((vertInfoIndex[1]) as string)+"\tCould find no pair within Tolerance")	
					)
				)
				
				if bestVertexIndex != undefined and bestVertexIndex == -1  then
				(				
					local theVertLocation 				
					if classof receiverMesh == Editable_Poly or classof receiverMesh == PolyMeshObject then
					(
						theVertLocation = polyop.getVert  receiverMesh vertInfoIndex[1]
					)
					else if classof meshToProcess == Editable_Mesh then
					(	
						theVertLocation = meshop.getVert receiverMesh vertInfoIndex[1]
					)	

				)			
				
				if bestSecondVertexIndex != undefined and bestSecondVertexIndex != -1 then
				(

					if MultipleMatch then (
						append unpairedEdgeVerts vertInfoIndex[1]
						append multiPairErrorString ("\nReciever: \""+receiverMesh.name+"\" Vert: ")		
						append multiPairErrorString  ( ((vertInfoIndex[1]) as string)+"\t")	
						append multiPairErrorString ("Giver: \"" + bestMeshName + "\"\tVert: " + ( bestVertexIndex as string)  )
						append multiPairErrorString (" or Vert: " + (bestSecondVertexIndex as string)) 		
						appendVert = false	
						)

				)

				
				if appendVert then append edgeVertsToProcess #(vertInfoIndex[1], bestMeshName, bestVertexIndex)
			)		

			
			-- select the Non paired verts
			if selectUnpairedVerts then (
				
				if classof receiverMesh == Editable_Poly or classof receiverMesh == PolyMeshObject then
				(		
					polyop.setVertSelection  receiverMesh unpairedEdgeVerts
					
				) else if classof receiverMesh == Editable_Mesh then
				(	
					meshop.setVertSelection receiverMesh unpairedEdgeVerts
				)			
				
			)
			
			noPairErrorString = noPairErrorString as string
			multiPairErrorString = multiPairErrorString as string
			
			if noPairErrorString.count > 0 then 
			(				
				this.doWarningsErrors ("Reciever Vert had undetermined Giver verts.")					
				this.debugOutput noPairErrorString isFn:false
				if not this.settings.proceedWithErrors then return false
					
			)
			
			if multiPairErrorString.count > 0 then 
			(				
				this.doWarningsErrors ("Reciever Vert had Multiple Giver verts.")					
				this.debugOutput multiPairErrorString isFn:false
				if not this.settings.proceedWithErrors then return false
					
			)
 				

				
		)			

		end = timestamp()
		
		if this.settings.stats and not this.settings.silent then format "\nMatching verts took: % Seconds\n\n" ((end-start)/1000.0)
		

		if selectUnpairedVerts and unpairedEdgeVerts.count > 0 then return unpairedEdgeVerts
			
		edgeVertsToProcess
	),
	
	fn makeErrorDisplay obj baseColor errorColor errorName = (
		
		-- Printed if debug mode  is true
		this.debugOutput "makeErrorDisplay" isFn:true
		
		
		local newObj = copy  obj 
		local meshType = classof newObj
		
		newObj.material = standard()	
		
		local numverts, errorVerts
		
		if meshType == Editable_Poly or meshType == PolyMeshObject then
		(
			numverts =polyop.getnumverts newObj
			polyop.setVertSelection newObj #{1..numverts}
			newObj.SetVertexColor baseColor #VertexColor 		
			errorVerts  =  polyop.getVertSelection obj
			if (errorVerts as array).count  == 0 then (
				
				delete newObj
				return false
			)
			this.debugOutput ("ErrorVerts : " + errorVerts as string)
			polyop.setVertSelection newObj errorVerts
			newObj.SetVertexColor errorColor #VertexColor 
			
			vertFaces =  (polyop.getFacesUsingVert newObj errorVerts)		
			faceVertices = (polyop.getVertsUsingFace newObj vertFaces)
			
			polyop.deleteVerts newObj ((#{1..numverts}) - faceVertices)

		) 
		
		else if meshType == Editable_Mesh then
		(
			
			numverts =meshop.getnumverts newObj
 			setVertSelection  newObj #{1..numverts}
 			meshop.setVertColor newObj 1 #{1..numverts} baseColor 
 			errorVerts  =  getVertSelection obj
			if (errorVerts as array).count  == 0 then (
				
				delete newObj
				return false
			)
			
 			this.debugOutput ("ErrorVerts : " + errorVerts as string)
 			setVertSelection newObj errorVerts
 			meshop.setVertColor newObj 1 errorVerts errorColor 
			
 			vertFaces =  (meshop.getFacesUsingVert newObj errorVerts)		
 			faceVertices = (meshop.getVertsUsingFace newObj vertFaces)
 			
			meshop.deleteVerts newObj ((#{1..numverts}) - faceVertices)

		) 
		
		newObj.showVertexColors = on	
		newObj.vertexColorType = 0
		
		max modify mode
		select newObj
		modPanel.addModToSelection (Push ()) ui:on
		newObj.modifiers[#Push].Push_Value = 0.125
			
		maxOps.CollapseNodeTo newObj 1 off	
			
		freeze newObj
		newObj.name = errorName
		newObj			
	),
	
	fn vertPairsInfo2dataPairs vertPairs = 		
	(
		start = timestamp()
		local pairNames = #()
		local allPairs = #()
		
		for item in vertPairs do (
			
			appendifUnique pairNames item[2]
		)
		
		for pairName in pairNames do
		(
			pairArray1 = #()
			pairArray2 = #()
			
			for item in vertPairs do ( 
				
				if item[2] == pairName then (
					
					append pairArray1 item[1]
					append pairArray2 item[3]
					
				)
				
			)
			append allPairs (datapair gMeshName:pairName gArray:#(pairArray1,pairArray2))
		)
		end = timestamp()
		if this.settings.stats and not this.settings.silent then format "Sorted pairs in % seconds\n" ((end - start) / 1000.0)
		allPairs
	),
	
	-- function to Copy Normals
	fn copyNormals receiverMesh giverMesh receiverVertList giverVertList = (
	
		if giverMesh != undefined and receiverMesh != undefined then (		
			
			select giverMesh
			modPanel.addModToSelection (Edit_Normals ()) ui:on
			select receiverMesh
			modPanel.addModToSelection (Edit_Normals ()) ui:on
			max modify mode
			subObjectLevel = 0
			
			xStart = timestamp()

			-- Setup the giver Mesh
			refTransform = giverMesh.objecttransform
			select giverMesh
			giverMeshEditNormals = giverMesh.modifiers[#Edit_Normals].EditNormalsMod
			giverMeshEditNormals.Unify()
			giverMeshEditNormals.MakeExplicit()
			
			-- Create lookup tables for the reference object
			refVertIDtoPos = #()
			local refVertIDtoPosString = #()
			refVertIDtoNormID = #()
			refNormIDtoNorm = #()			

			for i = 1 to giverVertList.count do
			(
				if giverVertList[i] != undefined then
				(
					-- Map vertID to vert position
					refVertIDtoPos[giverVertList[i]] = (giverMeshEditNormals.GetVertex giverVertList[i]) * refTransform
					refVertIDtoPosString[giverVertList[i]] = ((giverMeshEditNormals.GetVertex giverVertList[i]) * refTransform) as string
					-- Map vertID to normalID
					normal_array = #{}
					giverMeshEditNormals.ConvertVertexSelection #{giverVertList[i]} normal_array
					normal_result = normal_array as array
					normID = normal_result[1]
					
					
					if normID != undefined then 
					(
						refVertIDtoNormID[giverVertList[i]] = normID
					
						-- Map normalID to normal
						refNormIDtoNorm[normID] = giverMeshEditNormals.Getnormal normID
					)		
					else
					(
						this.doWarningsErrors ("Vertex Errors Found. Baking Down will not work") warning:false
					)
				)
				else
				(
					
					
				)
			)	
		
			-- Setup the receiver mesh 
			objTransform = receiverMesh.objecttransform
			select receiverMesh
			receiverMeshEditNormals = receiverMesh.modifiers[#Edit_Normals].EditNormalsMod
			receiverMeshEditNormals.Unify()
			receiverMeshEditNormals.MakeExplicit()
			objNumVerts = receiverMeshEditNormals.GetNumVertices()
			
			-- Create lookup tables for the selected object
			objVertIDtoPos = #()
			objVertIDtoNormID = #()
			objNormIDtoNorm = #()
			
			for i = 1 to receiverVertList.count do
			(
				-- Map vertID to vert position
				objVertIDtoPos[receiverVertList[i]] = (receiverMeshEditNormals.GetVertex receiverVertList[i]) * objTransform
				-- Map vertID to normalID
				normal_array = #{}
				receiverMeshEditNormals.ConvertVertexSelection #{receiverVertList[i]} normal_array
				normal_result = normal_array as array
				normID = normal_result[1]
				if normID != undefined then 
				(
					objVertIDtoNormID[receiverVertList[i]] = normID
					
					-- Map normalID to normal
					objNormIDtoNorm[normID] = receiverMeshEditNormals.Getnormal normID
				)
				else
				(
					this.doWarningsErrors ("Vertex Errors Found. Baking Down will not work") warning:false
				)

			)
			
			-- Loop through the verts in the selected object
			for x=1 to receiverVertList.count do
			(
				-- Get the position of the vert in the selected mesh
				cb = objVertIDtoPos[receiverVertList[x]]

				-- Initialise a couple of things
				menordist = 9999999999
				normalt = [0,0,0]
				
				saveI = 0
				
				local findVertPos = finditem refVertIDtoPosString (objVertIDtoPos[receiverVertList[x]] as string)
				if findVertPos != 0 then(
					normID = refVertIDtoNormID[findVertPos] 
					if normID != undefined then normalt = refNormIDtoNorm[normID]
					normID = objVertIDtoNormID[receiverVertList[x]]
					if normID != undefined then receiverMeshEditNormals.SetNormal normID normalt
				)
			)
			
			select giverMesh
			maxOps.CollapseNode giverMesh off
			
			select receiverMesh
			maxOps.CollapseNode receiverMesh off
		
			
			xEnd = timestamp()
			if this.settings.stats and not this.settings.silent then format "Copied normals in % seconds\n" ((xEnd - xStart) / 1000.0)
		) else print "something went wrong"
	),

	fn snapVerts receiverMesh giverMesh receiverVertList giverVertList = (		

		-- Printed if debug mode  is true
		this.debugOutput "snapVerts" isFn:true
		
		start = timestamp()
		
		local meshType = classof receiverMesh	

		for vert in 1 to receiverVertList.count do
		(

				if meshType == Editable_Poly or meshType == PolyMeshObject then
				(
					polyop.setVert receiverMesh receiverVertList[vert]  (polyop.getVert giverMesh giverVertList[vert])
				)
				else if meshType == Editable_Mesh then
				(
					meshop.setVert receiverMesh receiverVertList[vert]  (meshop.getVert giverMesh giverVertList[vert])
				)				

		)
		
		end = timestamp()
		if this.settings.stats and not this.settings.silent then  format "Snapped vert pairs in % seconds\n" ((end - start) / 1000.0)
	),		
	
	fn copyCPVs receiverMesh giverMesh giverVertList = (		

		-- Printed if debug mode  is true
		this.debugOutput "copyCPVs" isFn:true
		
		if (getnumverts receiverMesh) == giverVertList.count  do
		(
			try 
			(
				start = timestamp()
				
				local cpvColor
				local meshType = classof giverMesh		
				local meshType = classof receiverMesh	
				local vert_color_array = #()
				
				-- We need to use editable mesh for our code, setvert speed up		
				if meshType == Editable_Poly or meshType == PolyMeshObject then convertTo giverMesh TriMeshGeometry
				if meshType == Editable_Poly or meshType == PolyMeshObject then convertTo receiverMesh TriMeshGeometry
				
				meshop.setMapSupport giverMesh 0 true
				meshop.setMapSupport receiverMesh 0 false
				meshop.setMapSupport receiverMesh 0 true
				
				-- get vert colors as array 
				for giverVert in giverVertList do
				(
					if giverVert != undefined then
					(
						cpvColor = GetVertColor giverMesh giverVert			
						append vert_color_array [(cpvColor.r/255 as float), (cpvColor.g/255 as float), (cpvColor.b/255 as float)]
					) 
					else
					(
						append vert_color_array [1.0, 0.0, 0.0]
					)
				)
				
				setMeshVertColors receiverMesh 0 vert_color_array
				

				end = timestamp()
				if this.settings.stats and not this.settings.silent then  format "Copied cpvs in % seconds\n" ((end - start) / 1000.0)
			
			)	
			catch
			(
				if this.settings.stats and not this.settings.silent then  format "CPV COPY FAILED!\n"

			)				
	
		)
	),	
	
	-- converts a mesh vert into uv vert 
	fn vertToMapVert obj v mapCh =
	(

		local meshType = classof obj	
		local theArray =#()
		
		if meshType == Editable_Poly or meshType == PolyMeshObject then
		(
			faces = (polyop.getFacesUsingVert obj v) as array 
			faceIndices = for i in faces collect (finditem (polyop.getFaceVerts obj i) v)
			theArray = makeUniqueArray (for i = 1 to faces.count collect (polyop.getMapFace obj mapCh faces[i])[faceIndices[i]])
		) 
		else if meshType == Editable_Mesh then
		(
			faces = (meshop.getFacesUsingVert obj v) as array 
			faceIndices = for i in faces collect (finditem (meshop.getVertsUsingface obj i) v)
			theArray = makeUniqueArray (for i = 1 to faces.count collect (meshop.getMapFace obj mapCh faces[i])[faceIndices[i]])
		)
		
		theArray
	),
	
	fn copyUVs receiverMesh giverMesh giverVertList  uvChannel:1 = (		

		-- Printed if debug mode  is true
		this.debugOutput "copyUVs" isFn:true

		local start = timestamp()

		max create mode

		meshop.setMapSupport receiverMesh 1 false
		meshop.setMapSupport receiverMesh 1 true
		
		global mapArray = #()	          

		for i = 1 to giverVertList.count do 
		(
			
			local texCoord 
			if giverVertList[i] != undefined then 
			(
				texCoord = meshop.getMapVert giverMesh 1 giverVertList[i]
			)
			else
			(
				texCoord = [0,0,0]
			)
			
			append mapArray texCoord

		)
		
		try (setMeshVertColors receiverMesh 1 MapArray) catch( print "set failed")

		local end = timestamp()
		if this.settings.stats and not this.settings.silent then  format "copied uvs  in % seconds\n" ((end - start) / 1000.0)
	),	

	-- pass in the mesh to process, the texture width and height, and the full output path for the texture
	fn terrainRenderToTexture obj rWidth rHeight outputFilePath showVfb = 
	(
		-- Printed if debug mode  is true
		this.debugOutput "terrainRenderToTexture"	isFn:true
		select obj
		max hide inv
		--Clear all render elements 
		obj.iNodeBakeProperties.removeAllBakeElements() 
		--Preparing the Bake Elements:
		bakeElementInst = diffusemap() --instance of the bake element class
		bakeElementInst.outputSzX = rWidth
		bakeElementInst.outputSzY = rHeight --set the size of the baked map
		
		--specifythe full file path, name and type:
		bakeElementInst.fileType = outputFilePath
		bakeElementInst.fileName = filenameFromPath bakeElementInst.fileType
		bakeElementInst.filterOn = false --enable filtering
		bakeElementInst.shadowsOn = false --disable shadows
		bakeElementInst.lightingOn = false --disable lighting
		bakeElementInst.enabled = true --enable baking
		
		
		--Preparing theobjectfor baking:
		obj.INodeBakeProperties.addBakeElement bakeElementInst --add first element
		
		obj.INodeBakeProperties.bakeEnabled = true --enabling baking
		obj.INodeBakeProperties.bakeChannel = 1 --channel to bake
		obj.INodeBakeProperties.nDilations = 1 --expand the texturea bit
		select obj --we are baking the selection, so we select the object
		
		--setup the render presets 
		if (doesFileExist this.settings.renderPresetDir) == True then
		(
			renderPresets.LoadAll 0 (this.settings.renderPresetDir)
		)
		else
		(
			this.doWarningsErrors ("Warning: Could not load render presets from: " + settings.renderPresetDir + " using default mental ray, this could cause processing times to increase!") warning:true
		)
		
		--Call the rendererto bake both elements:
		render rendertype:#bakeSelected vfb:showVfb progressBar:true outputSize:[rWidth,rHeight]
		
		grsperforce.add bakeElementInst.fileType silent:(this.settings.silent) switches:#("-t","binary")
		
		if (getfiles outputFilePath).count != 0 then
		(
			
			--print outputFilePath
			outputFilePath
		)
		else
		(
			retVal = 1
		)
	),	
	
	-- setup and render the block out shader
	fn renderBlockoutShader terrainTileMesh outputFile matLibFilePath matName renderSizeW renderSizeH showVfb=
	(
		-- Printed if debug mode  is true
		this.debugOutput "renderBlockoutShader" isFn:true
		if terrainTileMesh != undefined then
		(
			local prevRenderer = Default_Scanline_Renderer
			local oldAssignedShader = terrainTileMesh.material
			
			-- Set the renderer to the mental ray renderer using the max gbl var
			theMentalRayRender = mental_ray_renderer ()
			theMentalRayRender.FinalGatherEnable2 = false
			theMentalRayRender.ShadowsEnable = false
			theMentalRayRender.RaytraceEnable  = false
			theMentalRayRender.ScanlineEnable  = true
			theMentalRayRender.TaskSize =256
			theMentalRayRender.Jitter = false
			theMentalRayRender.LockSamples = false
			theMentalRayRender.MinimumSamples = if this.settings.mapFinalQuality == true then -1 else  -3
			theMentalRayRender.MaximumSamples  =  if this.settings.mapFinalQuality == true then 1 else  -2
			
			renderers.current = theMentalRayRender
			
			local tempLib = loadTempMaterialLibrary matLibFilePath
			local materialsToBake = for libMaterials in tempLib where stricmp libMaterials.name matName == 0 collect libMaterials
			if materialsToBake.count != 0 and materialsToBake[1] != undefined then
			(
				if materialsToBake.count > 1 then
				(
					this.doWarningsErrors ("Warning: More than one material in the material library given is named: " + matName) warning:true
				)
				
				terrainTileMesh.material = materialsToBake[1]
				local resultTexture = terrainRenderToTexture terrainTileMesh renderSizeW renderSizeH outputFile showVfb				
				if resultTexure == 1 then
				(
					terrainTileMesh.material =	oldAssignedShader
					this.doWarningsErrors ("Failed to save/bake texture, please contact tools!") 					
				)
				
				renderers.current = prevRenderer ()
				terrainTileMesh.material =	oldAssignedShader
				outputFile
				
			)
			else
			(
				this.doWarningsErrors ("Could not find material named, " + matName + ", could not bake texture!") 
			)
		)
		else
		(
			this.doWarningsErrors ("Passed in mesh = undefined, not a valid mesh") 
		)
	),	
	
	-- function to weld whether poly object or mesh object
	fn weldVertices obj = (
		
		-- Printed if debug mode  is true
		this.debugOutput "weldVertices" isFn:true
		obj.weldThreshold = this.settings.weldThreshold
		if classof obj == Editable_Poly or  classof obj == PolyMeshObject then
		(
			local numVertices = polyop.getNumVerts obj
			polyop.weldVertsByThreshold obj #{ 1..numVertices }
		)
		else if classof obj == Editable_Mesh then
		(
			local numVertices = meshop.getNumVerts obj
			meshop.weldVertsByThreshold obj #{ 1..numVertices }
		)
	),
		
	-- planar project uv  for a standard grid
	fn processUVs obj = (
		
		-- Printed if debug mode  is true
		this.debugOutput "processUVs" isFn:true
		-- Add planar projection.
		local uvwmod = UVWMap()
		uvwmod.length = 512.0
		uvwmod.width = 512.0
		
		addModifier obj uvwmod
		-- Collapse 
		maxOps.CollapseNode obj off		
	),	
	
	-- stupid but necessary function to press the assign vertex color button in the vertex paint modifier
	fn pressAssignVColor = 
	(
		-- Printed if debug mode  is true
		this.debugOutput "pressAssignVColor" isFn:true

		if getCommandPanelTaskMode() == #modify and iskindof (modpanel.getCurrentObject()) VertexPaint do
		(
			name = "Assign" 
			if (win = windows.getChildHWND #max "Assign Vertex Colors") != undefined do 
			(
				if (bt = windows.getChildHWND (UIAccessor.GetParentWindow win[1]) name) != undefined do 
				(
					UIAccessor.PressButton bt[1]
				) 
			)
		)

	),
	
	--  make uv's slightly smaller than the edge to avoid lack of padding on texture bake
	fn scaleMapVerts meshToProcess scaleDown:true  = 
	(
		-- Printed if debug mode  is true
		this.debugOutput "scaleMapVerts" isFn:true
		
		local mapping_coord_array = #()
		local numVerts = meshop.getNumVerts meshToProcess
		
		for i = 1 to numVerts do
		(
			local texCoord = meshop.getMapVert meshToProcess 1 i
			if scaleDown then
			(
				append mapping_coord_array ( (texCoord * 0.99) + 0.005 )
			)
			else
			(
				append mapping_coord_array ( (texCoord - 0.005) * 1.010105)
			)
		)

		meshop.setMapSupport meshToProcess 1 false
		meshop.setMapSupport meshToProcess 1 true
		setMeshVertColors meshToProcess 1 mapping_coord_array

	),
	
	-- function to take advantage of the R* fast set vertex color
	fn fastCPVFromColorMap meshToProcess colorMapFilePath =
	(
		-- Printed if debug mode  is true
		this.debugOutput "fastCPVFromColorMap" isFn:true
		
		max create mode
		convertToMesh meshToProcess
		
		local texMap = openBitmap colorMapFilePath
		
		meshop.setMapSupport meshToProcess 0 false
		meshop.setMapSupport meshToProcess 0 true
		
		local pixels = #()
		
		for y = (texMap.height - 1) to 0 by -1 do (
						local px = getPixels texMap [ 0, y ] texMap.width
						append pixels px
		)
		
		
		scaleMapVerts meshToProcess scaleDown:true
		
		local numVerts = meshop.getNumVerts meshToProcess
		
		local start = timeStamp()
		local vert_color_array = #()				
		local undefinedPixels = #()
		
		for i = 1 to numVerts do (
						local texCoord = meshop.getMapVert meshToProcess 1 i
						local px = ( texCoord.x * texMap.width ) as integer
						local py = ( texCoord.y * texMap.height ) as integer
										
						if px == 0 then (
										px = 1
						)
						
						if py == 0 then (
										py = texMap.height
						)
						
						local clr = pixels[ py ][ px ]
						if clr == undefined then 
						(	
							append undefinedPixels (pixels[ py ][ px ])
							clr = (color 0 255 0)
						)
			  
						
						append vert_color_array [(clr.r/255 as float), (clr.g/255 as float), (clr.b/255 as float)]
		)
		
		setMeshVertColors meshToProcess 0 vert_color_array

		scaleMapVerts meshToProcess scaleDown:false
		
		local end = timeStamp()
		local delta = end - start
		
		close texMap
		free texMap

		if this.settings.stats and not this.settings.silent then format "Fast Baked Image to % verts took % seconds\n"  (meshop.getnumverts meshToProcess) ( delta / 1000.0 )
		
	),
	
	-- function to bake a texture map to cpv on a mesh
	fn bakeCPVFromColorMap meshToProcess colorMapFilePath =
	(		
		-- Printed if debug mode  is true
		this.debugOutput "bakeCPVFromColorMap" isFn:true
		
		local start = timestamp()
		
		if meshToProcess != undefined then
		(
			meshToProcess.showVertexColors = true
			meshToProcess.vertexColorType = #color 
			
			local newColorMaterial
			local colorMapFile			
			
			if (colorMapFilePath == undefined) then colorMapFilePath = "default"

			-- Setup Material to bake bitmap
			if (doesFileExist colorMapFilePath) == True then
			(
				colorMapFile = bitmaptexture filename:colorMapFilePath
				
				newColorMaterial = standardmaterial()
				newColorMaterial.diffuseMap = colorMapFile
				
				-- make uv's slightly smaller than the edge to avoid lack of padding on texture bake
-- 				newColorMaterial.diffuseMap.coords.U_Tiling = 0.999
-- 				newColorMaterial.diffuseMap.coords.U_Tiling = 0.999
				
			) else (			
				
				-- if no bitmap just make a standard material
				this.doWarningsErrors ("Warning: Color Map: " + colorMapFilePath + " does not exist! CPV results may not be as expected.") warning:true
				newColorMaterial = standardmaterial()
			)
			
			try (				
			
					this.fastCPVFromColorMap meshToProcess colorMapFilePath
				
			) catch (
				this.doWarningsErrors  "CPV Bake failed"
				return false
			)
		)
		else
		(
			format "%\n" "Cannot find a mesh to bake the CPV colors to!"
			return false
		)	
		
		local end = timestamp()
		if this.settings.stats and not this.settings.silent then format "Baking CPV's took % seconds\n" ((end - start)/1000.0)
		(end - start)	
		true
	),
	

	fn getChainVerts oEditPoly baEdgeSelection silent:true  =
	(			
		-- Printed if debug mode  is true
		this.debugOutput "getChainVerts" isFn:true
		local isError = false 
		try (
			-- Init Edge Selection
			local baChainEdges = baEdgeSelection
			local iNumChainEdges = baEdgeSelection.numberSet

			-- Init Vert Selection
			local baChainVerts = (polyop.getVertsUsingEdge oEditPoly baEdgeSelection)
			local baInnerVerts = copy baChainVerts

			-- Sort out if it is a closed edge loop
			if (iNumChainEdges != baChainVerts.numberSet) then
			(
				-- Get chain extreme vertices
				/*
				The for loop runs through all selected edges, gets their vertices,
				then inverts their bit value in the baInnerVerts bitArray. Each vertex
				is inverted two times [true -> false -> true], with the exception
				of the extremes, which are inverted only once [true -> false],
				taking them away from the bitArray.
				Obtain extreme vertices by subtracting baInnerVerts from all
				baChainVerts bitArray.
				*/
				for iEdge in baChainEdges do
				(
					local baEdgeVerts = (polyop.getVertsUsingEdge oEditPoly iEdge)
					for iVert in baEdgeVerts do
					(
						baInnerVerts[iVert] = not baInnerVerts[iVert]
					)
				)
				local baExtremeVerts = (baChainVerts - baInnerVerts)

				-- Choose the extreme vertex to start from to collect vertices.
				/*
				This determines the direction of the vertices chain collection, but
				since it comes from a bitArray, it's quite random.
				*/
				local iExtremeStartVert = (baExtremeVerts as Array)[1] -- or [2]
			
				-- Init array for vertices collection
				local aiSortedVerts = #(iExtremeStartVert)
				
				-- Init current vertex index
				local iCurrentVert = iExtremeStartVert
				-- Init bitArray of processed edges to avoid walking back in the chain
				local baCrossedEdges = #{}
				-- Collect Vertices
				for i = 1 to iNumChainEdges do
				(
					-- do one step
					local baEdgesFromVert = (polyop.getEdgesUsingVert oEditPoly iCurrentVert)
					local baStepEdge = ((baEdgesFromVert * baChainEdges) - baCrossedEdges)					
					-- non linear chain error catching
					if (baStepEdge.numberSet == 1) then
					(
						baCrossedEdges += baStepEdge
				
						-- collect the vertex
						local iCurrentVert = (((polyop.getVertsUsingEdge oEditPoly baStepEdge) - (aiSortedVerts as BitArray)) as Array)[1]
						aiSortedVerts[i+1] = iCurrentVert			
					)
					else
					(
						if silent == false and aiSortedVerts.count >0 then (
							format "ERROR ROW:%\n" aiSortedVerts
						)
						aiSortedVerts = #()
						isError = true								
					)
				)
			)
			else
			(
				-- Choose a vertex to start the collection
				local iStartVert = (baChainVerts as Array)[1]

				-- Init array for vertices collection
				local aiSortedVerts = #(iStartVert)
				
				-- Init current vertex index
				local iCurrentVert = iStartVert
					
				-- Init bitArray of processed edges to avoid walking back in the chain
				local iStartEdge = (((polyop.getEdgesUsingVert oEditPoly iCurrentVert) * baChainEdges) as Array)[1]
				local baCrossedEdges = #{iStartEdge}

				-- Collect Vertices
				for i = 1 to (iNumChainEdges - 1) do
				(
					-- do one step
					local baEdgesFromVert = (polyop.getEdgesUsingVert oEditPoly iCurrentVert)
					local baStepEdge = ((baEdgesFromVert * baChainEdges) - baCrossedEdges)

					-- non linear chain error catching
					if (baStepEdge.numberSet == 1) then
					(
						baCrossedEdges += baStepEdge
				
						-- collect the vertex
						local iCurrentVert = (((polyop.getVertsUsingEdge oEditPoly baStepEdge) - (aiSortedVerts as BitArray)) as Array)[1]
						aiSortedVerts[i+1] = iCurrentVert
					)
					else
					(
						if silent == false and aiSortedVerts.count >0 then format "ERROR ROW:%\n" aiSortedVerts
						aiSortedVerts = #()
						isError = true						
					)
				)	
			)

			
		) catch (
			if silent == false and aiSortedVerts.count >0 then format "ERROR ROW:%\n" aiSortedVerts			
			isError = true	
		)
		

		if isError then return undefined else (
				
			-- Return sorted chain vertices array 
			return aiSortedVerts
				
		)
	),

	fn reverseArray theArray = (
		
		-- Printed if debug mode  is true
		this.debugOutput "reverseArray" isFn:true
		
		if theArray != undefined then (
			local newArray = #()
			
			for i in theArray.count to 1 by -1 do
			(
				append newArray theArray[i]
			)
			
			return newArray
		)
	),

	fn getBoundVerts obj silent:true = (
		
		-- Printed if debug mode  is true
		this.debugOutput "getBoundVerts"  isFn:true
		
		local theChain = undefined
		local BoundXmin = ((substring (obj.min.x as string) 1 6) as float) 
	
		this.debugOutput ("BoundXmin = " +  BoundXmin as string)
		local BoundYmin = ((substring (obj.min.y as string) 1 6) as float)
		this.debugOutput ("BoundYmin = " +  BoundYmin as string)
		local BoundXmax = ((substring (obj.max.x as string) 1 6) as float)
		this.debugOutput ("BoundXmax = " +  BoundXmax as string)
		local BoundYmax = ((substring (obj.max.y as string) 1 6) as float)	
		this.debugOutput ("BoundYmax = " +  BoundYmax as string)
		local x0y0 = undefined
		local x0y1 = undefined
		local x1y0 = undefined
		local x1y1 = undefined
		local MinXArray = #{}
		local MinYArray = #{}
		local MaxXArray = #{}
		local MaxYArray = #{}
		local boundaryVerts = #()
		local errorVerts = #()
		local openEdgez =  (polyop.getOpenEdges obj) 	
		
		this.debugOutput ("All Open Edges = " +(openEdgez as array).count as string)

		for v in openEdgez do (

			local v1 =  polyop.getVert obj ((polyop.getEdgeVerts obj v)[1])
			local v2 =  polyop.getVert obj ((polyop.getEdgeVerts obj v)[2])	
			local foundBound = false
			v1x = ((substring (v1.x as string) 1 6) as float)
			v2x = ((substring (v2.x as string) 1 6) as float)
			v1y = ((substring (v1.y as string) 1 6) as float)
			v2y = ((substring (v2.y as string) 1 6) as float)
			
			
			if v1x  == BoundXmin and v2x == BoundXmin then (
				foundBound = true
				append MinXArray v 
			)
			if v1y  == BoundYmin and v2y == BoundYmin then (
				foundBound = true
				append MinYArray v
			)
			
			if v1x  == BoundXmax and v2x == BoundXmax then (
				foundBound = true
				append MaxXArray v
			)
			
			if v1y  == BoundYmax and v2y == BoundYmax then (
				foundBound = true
				append MaxYArray v
			)
				
			if foundBound == true then (
				if v1x  == BoundXmin and v1y  == BoundYmin then x0y0 = ((polyop.getEdgeVerts obj v)[1])
				if v1x  == BoundXmin and v1y  == BoundYmax then x0y1 = ((polyop.getEdgeVerts obj v)[1])
				if v1x  == BoundXmax and v1y  == BoundYmin then x1y0 = ((polyop.getEdgeVerts obj v)[1])
				if v1x  == BoundXmax and v1y  == BoundYmax then x1y1 = ((polyop.getEdgeVerts obj v)[1])
			) else (		
				format "%\n" (polyop.getEdgeVerts obj v)
				join errorVerts (polyop.getEdgeVerts obj v)
			)
		)	
	
		if errorVerts.count == 0 then (
				
			this.debugOutput ("MinXArray = " +  (MinXArray as array).count as string)
			this.debugOutput ("MaxXArray = " +  (MaxXArray as array).count as string)
			this.debugOutput ("MinYArray = " +  (MinYArray as array).count as string)
			this.debugOutput ("MaxYArray = " +  (MaxYArray as array).count as string)
			
			this.debugOutput ("x0y0 = " +  (x0y0 as string))
			this.debugOutput ("x0y1 = " +  (x0y1 as string))
			this.debugOutput ("x1y0 = " +  (x1y0 as string))
			this.debugOutput ("x1y1 = " +  (x1y1 as string))			
				
			theChain = this.getChainVerts obj MinXArray				
			if theChain != undefined then  (	
				if this.settings.debug then format "Start : % End : %\n" 	 theChain[1] theChain[theChain.count]				
				if theChain[1] != x0y0 then theChain = this.reverseArray theChain
				if silent == false then format "Sorted Vertices Chain -> %\n" theChain
				append boundaryVerts theChain
			) else (
				if this.settings.silent == false then (this.reverseArray (this.getChainVerts obj MinXArray silent:false)) 
				this.doWarningsErrors "Xmin Chain failed: Verts not on Bounds?"
				return undefined		
			)
		
			theChain = this.getChainVerts obj MaxXArray	
			if theChain != undefined then  (
				if this.settings.debug then format "Start : % End : %\n" 	 theChain[1] theChain[theChain.count]
				if theChain[1] != x1y0 then theChain = this.reverseArray theChain
				if silent == false then format "Sorted Vertices Chain -> %\n" theChain
				append boundaryVerts theChain
			) else (
				this.doWarningsErrors "Xmax Chain failed: Verts not on Bounds?"
				return undefined		
			)
			
			theChain = (this.getChainVerts obj MinYArray)	
			if theChain != undefined then  (
				if this.settings.debug then format  "Start : % End : %\n" 	 theChain[1] theChain[theChain.count]
				if theChain[1] != x0y0 then theChain = this.reverseArray theChain
				if silent == false then format "Sorted Vertices Chain -> %\n"theChain
				append boundaryVerts theChain
			) else (
				this.doWarningsErrors "Ymin Chain failed: Verts not on Bounds?"
				return undefined		
			)
			
			theChain = (this.getChainVerts obj MaxYArray)
			if theChain != undefined then  (
				if this.settings.debug then format  "Start : % End : %\n" 	 theChain[1] theChain[theChain.count]
				if theChain[1] != x0y1 then theChain = this.reverseArray theChain
				if silent == false then format "Sorted Vertices Chain -> %\n" theChain
				append boundaryVerts theChain
			) else (
				this.doWarningsErrors "Ymax Chain failed: Verts not on Bounds?"
				return undefined		
			)	
		
		) else (
			local temArray = #()
			local errorVertArray = #()
			for verts in errorVerts do (
				if not (appendifunique temArray verts) then appendifunique errorVertArray verts
			)
			
			for v in errorVertArray do this.doWarningsErrors ("Bounds Error with Vert number : " + (v as string))
			 
		)
		
		boundaryVerts
	),
	
	fn RelaxCenterUVs obj vertArray = (

		-- Printed if debug mode  is true
		this.debugOutput "RelaxCenterUVs" isFn:true
		
		try
		(
			select obj	
		
			local theVerts = #()
		
			for v in vertArray do join theVerts v


			local mapVerts = #()		
			for v in theVerts do join mapVerts (this.GeoVertToMapVert obj v 1)
			borderMapverts = mapVerts as bitarray


			modPanel.addModToSelection (Unwrap_UVW ()) ui:on
			obj.modifiers[#unwrap_uvw]
			obj.modifiers[#unwrap_uvw].unwrap6.selectVerticesByNode borderMapverts obj
			obj.modifiers[#Unwrap_UVW].autoPin = off
			obj.modifiers[#Unwrap_UVW].PinSelected obj
			obj.modifiers[#Unwrap_UVW].LSCMSolve()			
				
			maxOps.CollapseNodeTo obj 1 off	
				
		) catch (return false)
		true
	),
	
	fn GeoVertToMapVert obj v mapCh =
	(
		faces = (polyop.getFacesUsingVert obj v) as array 
		faceIndices = for i in faces collect finditem (polyop.getFaceVerts obj i) v;
		makeUniqueArray (for i = 1 to faces.count collect (polyop.getMapFace obj mapCh faces[i])[faceIndices[i]]);
	),
	
	fn normalizeUVsByVertDistance obj relaxVerts:true testChecker:false	= (
		
		-- Printed if debug mode  is true
		this.debugOutput "normalizeUVsByVertDistance" isFn:true
			
		-- create the tileObj with all the vert info
		local tileObj = tileBoundObj()
		tileObj.populate obj

		borderNames = #("West","East","South","North")
		
		print tileObj.uvbounds
		local  vertarray = 
		#(
			(tileObj.uvBounds[1].verts), -- West verts
			(tileObj.uvBounds[2].verts), -- East verts
			(tileObj.uvBounds[3].verts), -- South verts
			(tileObj.uvBounds[4].verts) -- North verts
		)
		
		local didItFail = true
		
		-- if we have borders then 
		if vertArray.count > 0 then (
			
		
			
			local VStart = timeStamp()			

			try (
				-- loop through each border
				for va in 1 to VertArray.count do 
				(								

					
						
							local vertPosArray = for v in vertArray[va] collect (polyop.getVert obj v)				
							local  totalEdgeLength = 0.0

							local edgeLengthArray = #((datapair vert:vertArray[va][1] length:totalEdgeLength))
						
							-- calculate the total distance
							for i in 2 to (vertPosArray.count - 1) do
							(
								
								newdist = (distance vertPosArray[i-1] vertPosArray[i])
								totalEdgeLength = totalEdgeLength + newdist
								append edgeLengthArray (datapair vert:vertArray[va][i] length:totalEdgeLength)
								
							)
							
							--print edgeLengthArray
							if this.settings.debug then format "% Total Edge Length:%\n" borderNames[va] totalEdgeLength
							

							for vertpair in edgeLengthArray  do 
							(		 	
									
								local MapVertPos = ( vertpair.length/totalEdgeLength) 		
								local mapVerts = this.GeoVertToMapVert obj vertpair.vert 1		
								
								for mverts in mapVerts do
								(
									
									uvVertpos = polyop.getMapVert obj 1 mverts
									if va == 1 then ( newpos =[0,MapVertPos,uvVertpos[3]] ; polyop.setMapVert obj 1 mverts newpos )
									if va == 2 then (newpos =[1,MapVertPos,uvVertpos[3]] ; polyop.setMapVert obj 1 mverts newpos )
									if va == 3 then (newpos =[MapVertPos,0,uvVertpos[3]] ; polyop.setMapVert obj 1 mverts newpos )
									if va == 4 then (newpos =[MapVertPos,1,uvVertpos[3]] ; polyop.setMapVert obj 1 mverts newpos )

								)
									
							)
						
					
					
				
				)
				
				didItFail = false
			) 
			catch (didItFail = false)
			
			---------------------
						
			allopenEdges = polyop.getopenedges obj
			
			vertArray = #((polyop.getVertsUsingEdge obj allopenEdges) as array)
			
			-----------------
			
				
			if relaxVerts and not didItFail then Relaxer = this.RelaxCenterUVs obj vertArray
			
			if Relaxer == false then didItFail = true else didItFail
			

			local VEnd = timeStamp()
			
			if testChecker then
			(
				
				local testMat = Standardmaterial ()
				testMat.diffuseMap = Checker ()
				testMat.diffuseMap.coords.U_Tiling = 25
				testMat.diffuseMap.coords.V_Tiling = 25
				showTextureMap testMat on
				showTextureMap testMat testMat.diffusemap on
				obj.material = testMat	
			)
			
			if this.settings.stats then format "\nNormalizing Boundary UV's took % seconds\n\n" ((VEnd - VStart) / 1000.0)	
			
		) if didItFail then this.doWarningsErrors "Creating Edge Chain for UV normalize Failed. Will not normalize Boundary UVs"
	),
	
	
	-- Returns the full path on disk of the supplied container name.  It uses the terrainSourceDir as the
	-- starting point of the search.
	fn getTerrainContainerFullFilename containerName = (
		local foundContainerFilename = undefined
		recurseFindContainerFile settings.terrainSourceDir containerName &foundContainerFilename
		
		foundContainerFilename
	),
		 	
	-- p4 check if files are write protected.	
	fn checkP4 fileList:undefined silent:false = (
		if silent == false then gRsPerforce.readOnlyP4Check fileList exclusive:true includeWritable:true else (				
				gRsPerforce.add_or_edit filelist switches:#("-t","binary")				
		)			
	),
	
	-- format and ulog the messgae. 
	fn doWarningsErrors msg warning:false toListener:true theProcessedMesh:this.settings.currentMesh = (
		
		if theProcessedMesh == undefined then theProcessedMesh = "" else  theProcessedMesh  = (" : Processing:"+theProcessedMesh)
			
		if warning == true then (			
			
			if toListener and not this.settings.silent then format "%\n" ("WARNING: "+msg)
			
			 grsTPULog.logWarning (msg+theProcessedMesh)
			
		)	else (
			if not this.settings.proceedWithErrors then (
				
				this.settings.hasError = true				
				grsTPULog.logError (msg+theProcessedMesh)
				
			) else (
				
				this.settings.hasError = false				
				
				grsTPULog.logError (msg+theProcessedMesh)
				
			)
		)
	),		
	
	-- format messages if silent is not true
	fn formatMessage PreMessage theMessage debug:false = (
		
		if not this.settings.silent or debug then format "% : %\n" PreMessage theMessage
	
	), 	
	
	-- Prints debug text if debug mode is true
	fn debugOutput theText isFn:false = (
		
		if this.settings.debug then (			
	
			if this.settings.currentFn !=theText then (
				this.settings.currentFn = theText
				if isFN then msg = ("Fn "+theText+"()") else msg = theText					
				formatMessage "DEBUG"  msg debug:true
			)
			
		)
		
	),	
		
	fn createTileCacheDir = (
		-- Printed if debug mode  is true
		this.debugOutput "createTileCacheDir" isFn:true
		return ( makeDir settings.terrainCacheDir all:true )
	),	
			
	fn loadCachedTile tileName = (
		
		-- Printed if debug mode  is true
		this.debugOutput "loadCachedTile" isFn:true
		
		local cachedTile = undefined		
			
		if ( createTileCacheDir() ) then (
			
			local tileFilePath = settings.terrainCacheDir + settings.terrainPrefix + tileName + ".max" 
			
			local inP4 = grsperforce.local2depot tileFilePath
			if inP4 != undefined then
			(
				local  getStat =gRsPerforce.p4.run "fstat" #(tileFilePath)
				local headRev = getStat.records[1].item "headRev"
				local haveRev = getStat.records[1].item "haveRev"
				
				if haveRev != headRev then 	grsperforce.syncWithRetry #(tileFilePath) force:true			
				
				if this.settings.silent == false then format "%\n" ("--> " + tileFilePath)
				local tileFile = getFiles (tileFilePath)
				
				if tileFile.count == 1 then (
					tileFile = tileFile[ 1 ]
					
					deselect $*
					
					mergeMaxFile tileFile #select #renameMtlDups 
					
					cachedTile = ( selection as array )[ 1 ]
				)
			)
			else
			(
				format "%\n" ("File does not exist: " + tileFilePath)
			)
			
			
		)
		
		cachedTile
	),
				
	fn saveTileToCache tileObj tileName tileLod= (
		
		-- Printed if debug mode  is true		
		this.debugOutput "saveTileToCache" isFn:true
		local success = false
		
		if tileObj != undefined do (
			if ( createTileCacheDir() ) then (
				maxOps.CollapseNode tileObj off
				local tileFile = settings.terrainCacheDir + settings.terrainPrefix + tileName + ".max"	
				
				if tileLod != undefined  then success = saveNodes #(tileObj,tileLod) tileFile quiet:true else	success = saveNodes tileObj tileFile quiet:true
				if success == OK then success = true
				if success then grsperforce.add tileFile silent:(this.settings.silent) switches:#("-t","binary") --check Perforce						
					
			)
		)
		local msg = ("Saved Cached Tile : "+tileName+" : "+(success as string))
		if not this.settings.silent then format "\n%\n\n" msg		
		success
	),	
	
	-- Collects LOD0 terrain meshes out of the supplied container node.
	fn collectTerrainMeshes containerNode copyMesh:false = (
		
		-- Printed if debug mode  is true
		this.debugOutput "collectTerrainMeshes" isFn:true
		local terrainMeshes = #()
		
		if containerNode != undefined then 
		(
			for obj in containerNode.children where ( classof obj != Col_Mesh ) do (
				
				-- Ignore LOD meshes.
				if not ( matchPattern obj.name pattern:"*_LOD*" ignoreCase:true ) then (
					
					-- test if its material is on our dirty materials list. If so then dont add to combine.
					if not (this.getMaterials obj) then 
					(
						if copyMesh then 
						(
							append terrainMeshes ( copy ( convertTo obj Editable_Poly ) )
						) 
						else 
						(
							append terrainMeshes ( convertTo obj Editable_Poly )
						)
					)
				)
			)
		)
		
		if not this.settings.silent then (
			terrainMeshesNames = for obj in terrainMeshes collect obj.name
			this.debugOutput  ("Collected Terrain Meshes: " + terrainMeshesNames as string)
		)
		
		terrainMeshes
	),	
	
	fn determineReceiverState containerNode = (
		
		-- Printed if debug mode  is true
		this.debugOutput "determineReceiverState" isFn:true
		
		local isRecieverBool = undefined
		
		if containerNode != undefined then (
			
			local adjacencyInfoNode = TerrainAdjacencyInfoArray.GetInfo containerNode
			
			if adjacencyInfoNode != undefined then (
				isRecieverBool = adjacencyInfoNode.receiveState
			) else (
				format "%\n" "Could not get adjacency info!"
			)
			this.debugOutput ("Is Reciever = " + isRecieverBool as string+"\n") 
			
		) else isRecieverBool = undefined
		
		isRecieverBool
	),
	
	fn loadSurroundingGivers givers=
	(
		-- Printed if debug mode  is true
		this.debugOutput "loadSurroundingGivers" isFn:true
		local giverPath = undefined
		local loadedGivers = #()
		for giver in givers do
		(
			local loadedGiver = loadCachedTile giver.Name
			append loadedGivers loadedGiver
		)
		loadedGivers
	),
	
	fn generateTerrainLodMesh terrainMesh lodIterations colorMapFilePath=
	(
		-- Printed if debug mode  is true
		this.debugOutput "generateTerrainLodMesh" isFn:true
		
		local lodColorMap
		local newColorMaterial
		local lodTerrainMesh = undefined
		
		if colorMapFilePath != undefined and (doesFileExist colorMapFilePath) == True then
		(
			lodColorMap = bitmaptexture filename:colorMapFilePath
			
			newColorMaterial = standardmaterial()
			newColorMaterial.diffuseMap = lodColorMap
		)
		else
		(		
			if colorMapFilePath == undefined then colorMapFilePath = "undefined" 
			doWarningsErrors ("Diffuse texture: " + colorMapFilePath + " does not exist, assigning blank material.") warning:true
			newColorMaterial = standardmaterial()
		)
		
		-- We start the Simplygon LOD process here		
		for iter = 1 to lodIterations do (			
			if iter > 1 then (
			) else (
				-- this is the first iteration of the LODing									
				lodTerrainMesh = this.simplygonLod terrainMesh
				if lodTerrainMesh != undefined then (			
					select lodTerrainMesh
					lodTerrainMesh.name = (terrainMesh.name  + "_LOD" + (iter - 1) as string)
					--meshToCopy = lodTerrainMesh
						
					if newColorMaterial != undefined then
					(
						lodTerrainMesh.material = newColorMaterial
					) else (
						lodTerrainMesh.material = standardmaterial()						
						doWarningsErrors "There was an issue creating the default shader, created a standard." warning:true
					)
					
					hide lodTerrainMesh
				)				
			)
		)
		lodTerrainMesh
	),

	-- function used to convert a wordspace value where the distance is decimal to the power of
	fn convertPowerOf Point3Val theTolerance = (
		
		-- Printed if debug mode  is true
		this.debugOutput "convertPowerOf" isFn:true
		
		if classof Point3Val == Point3 then (
			local newArray = #()
			local testString = (filterString (Point3Val as string) "[,]")
			for item in testString do (
				
				if findstring Item "e" != undefined then  (
					item = "0.0" 
				) else (
					
					item = ((substring item 1 theTolerance)  as float)
					
				)
				
				append newArray (item as float)
			)
		)
		
		[newArray[1],newArray[2],newArray[3]]
	),	

	-- check the bounds of the tile match where it should be in the overall grid
	fn boundInfoCheck theMesh theTileName:"" = (
		
		-- Printed if debug mode  is true
		this.debugOutput "boundInfoCheck" isFn:true

		local theTile = tileBoundObj()	
		
		local CheckTile = theTile.populate theMesh
		
		if CheckTile == undefined then (
			
			msg = ("Tile Name: \""+  theTileName + "\" is not a valid Tile")
			doWarningsErrors msg 
			return false 
		)
		

		local tileWest = theTile.westMax as string		
		local tileSouth = theTile.SouthMax as string		
		local tileEast = theTile.EastMax as string		
		local tileNorth = theTile.NorthMax as string		
		
		-- make sure the point3 values are valid 
		local meshMin= this.convertPowerOf theMesh.min 5
		local meshMax = this.convertPowerOf theMesh.max 5		
		
		local meshBoundMinX = meshMin.x as string		
		local meshBoundMinY =  meshMin.y  as string		
		local meshBoundMaxX = meshMax.x   as string		
		local meshBoundMaxY = meshMax.y  as string		
		
		local Boundtest = false 
		-- Compare positions		
		if meshBoundMinX != tileWest then (
			msg = ("Bounds Are off: "+"Tile West"+" should be "+(tileWest as string)+", but is "+ (meshBoundMinX as string)) 
			this.doWarningsErrors msg 
			Boundtest = false 
				
		) else (		
				
				this.debugOutput "\nBound Check West:Pass\n"
				Boundtest = false 

		)
		
		if meshBoundMinY != tileSouth then (
			msg = ("Bounds Are off: "+"Tile South"+" should be "+(tileSouth as string)+", but is "+ (meshBoundMinY as string)) 
			this.doWarningsErrors msg 
			Boundtest = false 
				
		) else (		
				
				this.debugOutput "\nBound Check South:Pass\n"
				Boundtest = false 

		)
		
		if meshBoundMaxX != tileEast then (
			msg = ("Bounds Are off: "+"Tile East"+" should be "+(tileEast as string)+", but is "+( meshBoundMaxX as string)) 
			this.doWarningsErrors msg 
			Boundtest = false 
				
		) else (		
				
				this.debugOutput "\nBound Check East:Pass\n"
				Boundtest = false 

		)
		
		if meshBoundMaxY != tileNorth then (
			msg = ("Bounds Are off: "+"Tile North"+" should be "+(tileNorth as string)+", but is "+ (meshBoundMaxY as string)) 
			this.doWarningsErrors msg 
			Boundtest = false 
				
		) else (		
				
				this.debugOutput "\nBound Check North:Pass\n"
				Boundtest = false 

		)

		theTile
	),	
	
	fn combineTerrain containerNode = (		
		
		-- Printed if debug mode  is true
		this.debugOutput "combineTerrain" isFn:true
		
		-- Remove any dodgy vertex info
		
		local terrainMeshes = this.collectTerrainMeshes containerNode copyMesh:false		
		
		for tmesh in terrainMeshes do
		(
			convertTo tmesh PolyMeshObject
			
			tmesh.deleteIsoVerts()   
			tmesh.DeleteIsoMapVerts()
			
		)
		
		local newTerrainMeshes = this.collectTerrainMeshes containerNode copyMesh:true
	
		local combinedTerrain = newTerrainMeshes[ 1 ]
		
		-- Store the combined terrain here.
		if newTerrainMeshes.count > 0 then (			
			
			if newTerrainMeshes.count > 1 then (
				for i = 2 to newTerrainMeshes.count do (					
					if classof combinedTerrain == Editable_Poly then
					(
						polyop.attach combinedTerrain newTerrainMeshes[ i ]
					)
					else if classof combinedTerrain == Editable_Mesh then
					(
						meshop.attach combinedTerrain newTerrainMeshes[ i ]
					)

				)
			)
			-- Rename combined mesh.
			combinedTerrain.name = containerNode.name
			
			-- Remove any dodgy vertex info
			combinedTerrain.deleteIsoVerts()   
			combinedTerrain.DeleteIsoMapVerts()
			
			-- Apply a standard material.
			combinedTerrain.material = Standard()
		
			-- Remove combined terrain from container.
			containerNode.RemoveNodeFromContent combinedTerrain true
			
			-- Reset pivot and transforms.
			CenterPivot combinedTerrain
			ResetXForm combinedTerrain
			collapseStack combinedTerrain					
			
		) else (
			msg =  ( "PROCESSOR Could not collect terrain meshes for container (" + containerNode.name + ")!" )
			this.doWarningsErrors  msg warning:false
		)
			
		combinedTerrain
	),	

	fn errorCatch = (
		
		local msg = ( "*** " +  (getCurrentException()) + " ***\n")
		rsTP.doWarningsErrors msg 
		this.settings.hasError  = true
		
	),
	
	fn createCachedTerrain containerNode isReceiver givers = (
		
		-- Printed if debug mode is true
		this.debugOutput "createCachedTerrain" isFn:true		
		
		--lets combine the Terrain
		if not this.settings.hasError then try (
			
			if this.settings.CombineTerrain then (
				
				-- Create combined terrain tile.
				local combinedTerrain = this.combineTerrain containerNode
				-- Weld vertices of combined terrain.
				this.weldVertices combinedTerrain
				select combinedTerrain	
				
				local tempTERRAINNAME = combinedTerrain.name		
				
				-- Set up map names
				local blockoutColorMapOutputPath = settings.outputImagesFolder 
				local blockoutColorMapInputPath  = settings.inputImagesFolder 
				local channelMapName = (settings.channelMapPrefix + tempTERRAINNAME + settings.channelMapSuffix + settings.imageType)
				local colorMapName = (settings.colorMapPrefix + tempTERRAINNAME + settings.colorMapSuffix + settings.imageType)		
		
				) else return false
				
		) catch (this.errorCatch)

		-- no Errors? then lets test the combined terrain is on the correct tile bounds
		if not this.settings.hasError then try (
			
			if this.settings.testBounds then (				
				this.boundInfoCheck combinedTerrain
			)
			
		) catch (this.errorCatch)		

		-- project uvs on mesh
		if not this.settings.hasError then try (	
			
			if this.settings.processUVs then (
				-- Process UVs
				this.processUVs combinedTerrain		
			)		
			
		) catch (this.errorCatch)			
		
		-- normalize the boundary uv's
		if not this.settings.hasError then try (
			
			if this.settings.NormalizeBoundaryUVs then (
				
				if this.settings.debug then collapseTheStack = false						
			
				-- Normalize boundary UVs & -- Relax interior UVs
				this.normalizeUVsByVertDistance combinedTerrain relaxVerts:true				
				
			
				
				if not this.settings.debug then maxOps.CollapseNode combinedTerrain off	
				
			)		
			
		) catch (this.errorCatch)			
		
		-- bake the textures
		if not this.settings.hasError then try (
			
			if this.settings.processBakingTextures then
			(
				
				local start = timeStamp()
				
				-- render the channel map for the terrain...
				local chanMapTexturePath = this.renderBlockoutShader combinedTerrain (blockoutColorMapOutputPath + channelMapName) settings.channelMapMaterial settings.channelMapMatName settings.imageWidth settings.imageHeight settings.vfb
			
				-- Render the color map for the terrain...
				local colMapTexturePath = this.renderBlockoutShader combinedTerrain (blockoutColorMapOutputPath + colorMapName) settings.colorMapMaterial settings.colorMapMatName settings.imageWidth settings.imageHeight settings.vfb

				local end = timeStamp()			
				if this.settings.stats and not this.settings.silent then format "\nMap Generation took % seconds\n" ((end - start)/ 1000.0)
				
				-- bake the CPV's from the colormap
				
				if not (doesfileexist (blockoutColorMapInputPath + colorMapName)) then (
					local msg =  "\n------------------------------------------------------------------------\n"
					append msg "Input File Does Not Exist :\n "
					append msg (blockoutColorMapInputPath + colorMapName)
					append msg ("\nUsing:\n"+(blockoutColorMapOutputPath + colorMapName))
					append msg	"\n------------------------------------------------------------------------\n"
					
					this.doWarningsErrors msg warning:true
						
					blockoutColorMapInputPath = blockoutColorMapOutputPath
						
				)
				
				this.bakeCPVFromColorMap combinedTerrain (blockoutColorMapInputPath + colorMapName)
				--this.bakeCPVFromColorMap combinedTerrain colMapTexturePath	--OLD
				if not this.settings.silent then format "\n" 
					
				-- Collapse 			
				maxOps.CollapseNode combinedTerrain off	
				
			) 
			
		) catch (this.errorCatch)
		
		-- If receiver then, lets match border verts between the combined terrain and the terrain pieces
		if not this.settings.hasError then try (
			
			-- Process a little differently here if a receiver.
			if isReceiver do (				
				
				
				start = timeStamp()				

				--find the matching pairs of verts from the givers to process
				local vertexPairsToProcess = this.getVertPairs combinedTerrain givers 0.01 selectUnpairedVerts:false onlyBorderVerts:true  testGrid:true
				
				if vertexPairsToProcess != false then (
					
					local datapairsToProcess = this.vertPairsInfo2dataPairs vertexPairsToProcess

					for item in datapairsToProcess do (
						
						if this.settings.SnapVerts then (
							-- snap verts				
							this.snapVerts combinedTerrain (getnodebyName item.gMeshName) item.gArray[1]  item.gArray[2]
						)					

						if this.settings.CopyEdgeNormals then (
							-- copy Boundary Normals
							this.copyNormals combinedTerrain (getnodebyName item.gMeshName) item.gArray[1]  item.gArray[2]
						)
								
						if this.settings.CopyEdgeCPVs then (
							-- copy Boundary CPVs 
							this.copyCPVs combinedTerrain (getnodebyName item.gMeshName) item.gArray[1]  item.gArray[2]
						)
						
					)

				)		
				
				end = timeStamp()		
				
				if this.settings.stats and not this.settings.silent then format "Receiver vert processing took % seconds\n" ((end - start) / 1000.0)
				
				true
				
			) 	
			
		) catch (this.errorCatch)
		
		
		if not this.settings.hasError then try (
			
			-- create lod
			local tileLod = undefined
			
			if settings.processCreateLod then
			(
				start = timeStamp()
				--Create LOD mesh
				tileLod = generateTerrainLodMesh combinedTerrain settings.processLodInterations colMapTexturePath
				end = timeStamp()
				if this.settings.stats and not this.settings.silent then format "Generating LOD took % seconds\n" ((end - start) / 1000.0)
				if this.settings.silent == false then format "\n" 
			)
			
		) catch (this.errorCatch)
		
		if not this.settings.hasError then try (
			
			-- Save terrain to cache		
			if this.settings.saveTileToCache then (
				
				saveTileToCache combinedTerrain containerNode.name tileLod
			)
			
		) catch (this.errorCatch)	
		
		combinedTerrain			
	),			
	
	-- Processing function. Container name is a string .
	fn process containerName = (
		
		-- Makes sure doProcess = true ( settings are loaded) 
		if doProcess then (
			
			this.settings.currentMesh = containerName
			
			-- Printed if debug mode  is true
			this.debugOutput "process" isFN:true
			
			local completed = false			
			processStart = timeStamp()
			
			-- Warning about resetting max file ( will reset automatically if in silent mode)
			if not settings.silent then (
				if ( 
						local msg = "In order to process the terrain, a scene reset needs to be performed.  Do you want to continue?"
						RsQueryBoxTimeOut msg title:"Terrain Processor" timeout:15 ) then (
						proceed = true
					)
			) else proceed = true
			
				
			if proceed then (
					
				resetMaxFile #noPrompt
				local containerFilename = undefined
				local containerNode  = undefined				

				local conName = getfilenamefile containerName 
				local blockoutColorMapOutputPath = settings.outputImagesFolder 
				local blockoutColorMapInputPath  = settings.inputImagesFolder 
				local channelMapName = (settings.channelMapPrefix + conName + settings.channelMapSuffix + settings.imageType)
				local colorMapName = (settings.colorMapPrefix + conName + settings.colorMapSuffix + settings.imageType)		
				local tileFile = settings.terrainCacheDir + settings.terrainPrefix + conName + ".max"	
			
					
				local checkoutList = #(
						
					(blockoutColorMapOutputPath+channelMapName),
					(blockoutColorMapOutputPath+colorMapName),
					tileFile	
						
				)

				-- Must load the container into the scene first.
				if doesFileExist containerName != True and this.settings.LoadContainer then (	
					
					containerFilename = getTerrainContainerFullFilename containerName
				

					if not this.settings.silent then format "No Local File for : %\nTrying P4 Sync\n" containerFilename						
					
					local isContainerFileCheckedOut  = (grsperforce.checkedOutForEdit #(containerFilename) as array)
						
					if isContainerFileCheckedOut.count > 0 then (gRsPerforce.sync #(containerFilename))		
						
					if this.settings.checkOutContainer then append checkoutList containerFilename
						
					if (this.checkp4 filelist:checkoutList silent:this.settings.silent) then 
					(						
							
						containerNode = this.inheritContainer containerFilename		
						
					)	

					
				) else if this.settings.LoadContainer then (		
					
					containerFilename = containerName	
					if not this.settings.silent then  format "Found: %\nVeryfying Latest\n" containerFilename
						
					local isContainerFileCheckedOut  = (grsperforce.checkedOutForEdit #(containerFilename) as array)
						
					if isContainerFileCheckedOut.count > 0 then (gRsPerforce.sync #(containerFilename))		
											
					if this.settings.checkOutContainer then append checkoutList containerFilename
						
					if (this.checkp4 filelist:checkoutList silent:this.settings.silent) then 
					(						
											
						containerNode = this.inheritContainer containerFilename		
						
					)								
			
				)
					
				if containerFilename != undefined and containerNode != undefined and this.settings.LoadContainer then (
					
					-- Load adjacency list info into memory based on loaded container.
					RsTerrainLoadAdjacencyList()						
						
					-- Determine if container is giver or receiver.
					local isReceiver = this.determineReceiverState containerNode
					(if (isReceiver) then tileType = "Receiver" else tileType = "Giver")
					
					if this.settings.silent == false then format "\n\nTile % is: %\n" containerNode.name tileType		
						
					local completedTerrain = false
					
					-- If receiver, then bring in adjacent cached tiles and fix it up.
					if isReceiver then (
						
						local givers = #()
							
						local adjacencyInfo = TerrainAdjacencyInfoArray.GetInfo containerNode
							
						for adjacentContainerName in adjacencyInfo.adjacencyList do (
								
							local adjacentContainer = loadCachedTile adjacentContainerName
							append givers adjacentContainer
								
						)
						
						if not this.settings.silent then format "\n"
								
						for g in givers do (if not this.settings.silent then format "Giver: %\n" g.name)							
							
						completedTerrain = this.createCachedTerrain containerNode true givers 

							
					-- The container to process is a giver, so just cache it off.
					) else (		
						
						completedTerrain = this.createCachedTerrain containerNode false undefined deleteCombined:true			
					)
					
					-- Did tasks Complete? then bake results
					
					if completedTerrain != false then (		
						
						if not this.settings.hasError then try (		
							if settings.finalBake then completed = this.bakeResults completedTerrain containerNode
						) catch (this.errorCatch)		
						
					)
					
				) else this.doWarningsErrors "Container Load Failed"				
			)
				
			processEnd = timeStamp()	
				
			local theTerrain =""			
				
			if containerNode !=  undefined then (
						
					theTerrain = (getfilenamefile containerNode.name)
				
					-- if there are no errors and container was checked out then 	
					if not this.settings.hasError then try (	
						if this.settings.checkOutContainer then this.saveContainer containerNode containerFilename
					) catch (this.errorCatch)	
					
			)
			
			if  gRsPerforce.addQueue.count > 0 then (
				
				gRsPerforce.add gRsPerforce.addQueue
				gRsPerforce.addQueue = #()
				
			)

			-- format processed Message
			format "\n**********************************************************\n"	
			if completed then (					
					
				format "Terrain Processing \"%\" took % seconds\n" theTerrain ((processEnd - processStart) / 1000.0)					
				
			) else (
				if not this.settings.proceedWithErrors then format "Processing Could Not Complete: Not Caching \"%\"\n" theTerrain else
					format "Processing had Errors but Cached Anyway : \"%\"\n" theTerrain
			)
				
			format "**********************************************************\n\n"	

			if not this.settings.debug then resetMaxFile #noPrompt
				
		)			
	),
	
	on create do (		
		
		-- Init and Clear Ulog
		grsTPULog.Init "Terrain Processing" appendToFile:false forceLogFile:gTerrainProcessingLogFile	
		grsTPULog.ClearLogDirectory()	

		-- Loads the Settings
		doProcess = this.settings.loadXMLsettings()

	)
	
)

-- create struct instance
global rsTP = rsTPStruct()

-- rstp.settings.silent = false
-- rsTP.settings.debug 	= true
-- recieverTerrain  = rsTP.collectTerrainMeshes $
-- rstp.newVertPairing $m_09__combined  $M_09_003 --  recieverTerrain --

--rstp.settings.silent = false
--rsTP.settings.debug 	= true
--rsTP.settings.processBakingTextures			= false
-- rsTP.settings.processCreateLod			= false

-- rsTP.process "r_14_"

/*
 rstp.settings.silent = false
rsTP.settings.debug 				= true
-- meshop.setMapSupport $plane002 0 false
-- giverVertList = for v in 1 to (getnumverts $plane001) collect v
-- rsTP.copyCPVs $plane002  $plane001  giverVertList

clearlistener()

containerNode = $selection[1]
combinedTerrain = rsTP. combineTerrain containerNode
recieverTerrain  = rsTP.collectTerrainMeshes containerNode


for tMesh in recieverTerrain do (
	
	--find the matching pairs of verts from the combinedTerrain to process
	
	local vertexPairsToProcess = rsTP.getVertPairs tMesh combinedTerrain  0.01 selectUnpairedVerts:false onlyBorderVerts:false  testGrid:true

	
	-- if we've got matches copy the vertex info
	if vertexPairsToProcess != false then (
		
		local datapairsToProcess = rsTP.vertPairsInfo2dataPairs vertexPairsToProcess
		for item in datapairsToProcess do (			

			this.copyNormals tMesh (getnodebyName item.gMeshName) item.gArray[1]  item.gArray[2]
		--	this.copyCPVs tMesh (getnodebyName item.gMeshName) item.gArray[1]  item.gArray[2]
		--	this.copyUVs tMesh (getnodebyName item.gMeshName) item.gArray[1]  item.gArray[2]
			
		)

	)	
	
)



-- Example For testing ------------------------------------------
/*
-- set the settings here
rsTP.settings.debug 						= true
rsTP.settings.silent 						= false
rsTP.settings.proceedWithErrors 	= true
rsTP.settings.loadContainer 				= true
rsTP.settings.CombineTerrain 			= true
rsTP.settings.testBounds					= true
rsTP.settings.pairMeshes					= true
rsTP.settings.processUVs					= true
rsTP.settings.NormalizeBoundaryUVs	= true
rsTP.settings.processBakingTextures 	= false
rsTP.settings.imageHeight				= 16
rsTP.settings.imageWidth					= 16
rsTP.settings.mapFinalQuality 			= false
rsTP.settings.ProcessPairs				= false
rsTP.settings.SnapVerts					= false
rsTP.settings.CopyEdgeNormals			= false
rsTP.settings.CopyEdgeCPVs				= false
rsTP.settings.processCreateLod			= false
rsTP.settings.finalBake					= false
rsTP.settings.saveTileToCache			= false
clearlistener()

-- then call process function and provide a container name string
rsTP.process "m_11_"
*/
/*
 fn ProjectChannel sourceMesh targetMesh  =
 (
	
	if classof targetMesh != array then targetMesh = #(targetMesh)
	 
	select sourceMesh
	modPanel.addModToSelection (Projection ()) ui:on
		
	projectionModifier  = sourceMesh.modifiers[#Projection]

	for tMesh in targetMesh do
	(
		
		projectionModifier.addObjectNode tMesh
		
	)

	projectionModifier.addRegisteredProjectionType 1
	projectMapping1 = (projectionModifier.getProjectionType 1)
		
	projectMapping1.sameAsSource = true
	projectMapping1.sourceMapChannel = 0
	projectMapping1.targetMapChannel = 0
	
	projectionModifier.resetCage()
	projectionModifier.pushValue = 0.1		
	projectionModifier.projectAll()
	
	
	--- This is a shitty solution, but the projection modifier does not seem to allow projection other than
	
	copySourceMesh = copy sourceMesh
	maxOps.CollapseNode copySourceMesh off
	
	channelInfo.CopyChannel copySourceMesh 3 1
	channelInfo.PasteChannel copySourceMesh 3 0
		
	select copySourceMesh
	modPanel.addModToSelection (Projection ()) ui:on
		
	projectionModifier  = copySourceMesh.modifiers[#Projection]

	for tMesh in targetMesh do
	(
		
		projectionModifier.addObjectNode tMesh
		
	)
	
	projectionModifier.addRegisteredProjectionType 1
	projectMapping1 = (projectionModifier.getProjectionType 1)
		
	projectMapping1.sameAsSource = false
	projectMapping1.sourceMapChannel = 0
	projectMapping1.targetMapChannel = 1	
	
	projectionModifier.resetCage()	
	projectionModifier.pushValue = 0.1	
	projectionModifier.projectAll()

	
	for tMesh in targetMesh do
	(
		select tMesh
		maxOps.CollapseNode tMesh off
	)

	delete copySourceMesh

	maxOps.CollapseNode sourceMesh off
	
 )


 --ProjectChannel $Plane001 $Plane002 0




(
	clearlistener()
	containerNode = $selection[1]
	combinedTerrain = rsTP. combineTerrain containerNode
	recieverTerrain  = rsTP.collectTerrainMeshes containerNode
	
	
	
	start1 = timestamp()
	vertexPairsToProcess = rsTP.getVertPairs combinedTerrain recieverTerrain  0.01
	end1 = timestamp()	
	delta1 = (end1- start1)/1000.0
	print delta1
	
	start2 = timestamp()
	datapairsToProcess = rsTP.vertPairsInfo2dataPairs vertexPairsToProcess
	end2 = timestamp()
	delta2 = (end2- start2)/1000.0
	print delta2
	
	start3 = timestamp()
	for item in datapairsToProcess do (			
	
		rsTP.copyNormals combinedTerrain (getnodebyName item.gMeshName) item.gArray[1]  item.gArray[2]	

	)
	end3 = timestamp()
	delta3 = (end3- start3)/1000.0
	print delta3
	
	start4 = timestamp()
	for item in datapairsToProcess do (			
		
		rsTP.copyCPVs combinedTerrain (getnodebyName item.gMeshName) item.gArray[1]  item.gArray[2]

	)
	end4 = timestamp()
	delta4 = (end4- start4)/1000.0
	print delta4
	
	start5 = timestamp()
	for item in datapairsToProcess do (			
		
		rsTP.copyUVs combinedTerrain (getnodebyName item.gMeshName) item.gArray[1]  item.gArray[2]

	)
	end5 = timestamp()
	delta5 = (end5- start5)/1000.0
	print delta5
	
	
	polyop.setVertColor combinedTerrain 0 #{1..(polyop.getnumverts combinedTerrain)} (color 255 0 100) 
	select combinedTerrain
	modPanel.addModToSelection (Uvwmap ()) ui:on

	start6 = timestamp()
	--ProjectChannel combinedTerrain recieverTerrain
	end6 = timestamp()
	delta6 = (end6- start6)/1000.0
	print delta6

	
	

	format "\nNumber of Combined Verts = %\n" (polyop.getnumverts combinedTerrain)
	format "C# Pairing = % Seconds\nVertPairing = % Seconds\n" delta1 delta2 
	format "CopyNormals = % Seconds\nCopyCPVs = % Seconds\nCopyUVs = % Seconds\n\n" delta3 delta4 delta5
	format "Total = % Seconds\n" (delta1+delta2+delta3+delta4+delta5)
	format "Projection = % Seconds\n\n"delta6
	
)
