-- Tool for tagging up texture data
-- Rockstar North
-- 12/10/2010
-- Luke Openshaw
--
-- 18/10/2011
-- Neal D Corbett
--   Rewritten with DataGridView

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------
filein "pipeline/util/texturemetatag_utils.ms"

try (destroyDialog RsTexPreview) catch ()
try (RsTexMetaRoll.ClearEditedRows()) catch ()
try (destroyDialog RsTexMetaRoll) catch ()
callbacks.removeScripts id:#RsTexTag

-- 'Map Scope' texmaps will have their tcs-file under a folder for their object's map, 
--	instead of being put in the global-tcs folder.
global idxTexMapScopeExport = getattrIndex "Gta Texture" "Map Scope Export"

-- This texmap attribute stores a texture's template-name when its TCS-file is saved.
--	This is used by this tool and by some exporters to re-save TCS-files with the templates set in this scene,
global idxTexProcTemplate = getattrindex "Gta Texture" "Processing Template"

--/////////////////////////////////////////--/////////////////////////////////////////
--Build a list of texture templates for the supplied texture list
--/////////////////////////////////////////--/////////////////////////////////////////
fn RsBuildTexTemplateList objtexmaplist typelist = 
(
	usedTexTemplates = #()

	local idx = 1
	for texmap in objtexmaplist do 
	(
		if (isKindOf texmap Bitmaptexture) do 
		(
			template = getattr texmap idxTexProcTemplate
			
			if (template != "") then 
			(
				append usedTexTemplates template
			)
			else 
			(
				append usedTexTemplates (RsResolveTexMapTypeName typelist[idx])
			)
		)

		idx = idx+1
	)
	usedTexTemplates
)

rollout RsTexPreview "Texture Preview" width:260 height:260
(
	bitmap bmTexPreview width:256 height:256
)

rollout RsTexMetaRoll "Texture Export Template Tagging"
(
	dotNetControl RsBannerPanel "Panel" pos:[0,0] height:32 width:RsTexMetaRoll.width
	local bannerStruct = makeRsBanner dn_Panel:RsBannerPanel versionNum:1.25 versionName:"Breezy Space" wiki:"Texture_template_tagging" filename:(getThisScriptFilename())
	
	progressBar prgRefreshList color:(color 246 186 0) height:10 width:590 offset:[-10,0]
	
	group "Branch (Tool needs restarted if you change the branch):"
	(
		label lblBranchToolWorkingIn "" align:#left bold:true
	)
	
	group "List Options"
	(
		dropdownlist ddl_selType width:150 align:#left across:4 items:#("Selected Object Texmaps", "MatEditor Active Slot Texmaps")
		edittext edt_stringFilterIn "Filter | Include :" width:150 align:#left offset:[15,3]
		edittext edt_stringFilterEx "Exclude : " width:150 align:#left offset:[30,3]		
		button btnRefresh "Refresh List" width:100 align:#right offset:[0,0]
	)

	
	groupBox gb_selection "Multiple Selection" width:425 Height:50 offset:[-10,0]	

	dropdownlist ddlTextureType align:#left across:4 width:200 offset:[0,-35]
	checkbox chkUnique "Unique" align:#left offset:[70,-33]
	button btnApplySelected "Apply To Selection" align:#left offset:[-10,-36] width:130
	button btnMakeChanges "Update Changed TCS" width:150 height:35 offset:[0,-45] align:#right

	
	dotNetControl texmapListCtrl "RsCustomDataGridView" visible:true offset:[-6,5]
	


	-- Link to currently-defined versions of rollouts:
	local TexPreviewRoll = ::RsTexPreview
	local ThisRollout = ::RsTexMetaRoll
	
	-- List of texmap-names listed in ParentTxds file:
	local ParentTxdsLookup
	
	local TexTuneMapList = #()
	local TexMapList = #()
	local TexMapMatIds = ()
	local templateNames
	local directTCSEdit
	local textureMetaDir
	local templateFile
	local changedRowIdx = #()
	local TexFolderName
	local tcsEditList = #()
	
	-- DOTNET VALUES --
	
	local textFont, dingFont, textFontBold, textFontItalic
	
	local DNknownColour = dotNetClass "system.Drawing.KnownColor"
	local DNcolour = dotNetClass "System.Drawing.Color"
	local DNeditedColour = DNcolour.fromARGB 170 64 0
	local DNparentTxdColour = DNcolour.fromARGB 32 32 32
	
	local selColour = DNcolour.fromKnownColor DNknownColour.MenuHighlight
	
	local textCol = (colorMan.getColor #windowText) * 255
	local windowCol = (colorMan.getColor #window) * 255
	local notLoadedCol = if (windowCol[1] < 128) then (windowCol * 1.5) else (windowCol * 0.85)
	
	local textColour = DNcolour.FromArgb textCol[1] textCol[2] textCol[3]
	local backColour = DNcolour.FromArgb windowCol[1] windowCol[2] windowCol[3]
	
	local doUpdate = true
	local currSelectedItem = undefined
	
	local regex = dotnetclass "System.Text.RegularExpressions.Regex"
	local re_IgnoreCase = (dotnetclass "System.Text.RegularExpressions.RegexOptions").IgnoreCase
	
	
	--Column indices
	local idColumn			= 0
	local nameColumn		= 1
	local templateColumn 	= 2
	local uniqueColumn 		= 3
	local parentColumn		= 4
	
	local pedScene = False
	
	--/////////////////////////////////////////
	-- FUNCTIONS --
	--/////////////////////////////////////////
	
	----------------------------------------------------------------------------------------------------
	-- Find path to tcs-file 'filename' based on current file:
	----------------------------------------------------------------------------------------------------
	fn getLocalPath filename geoNode: =
	(
		filename = getFilenameFile filename
		
		local localPath = undefined
		case of
		(
			(matchPattern TexFolderName pattern:"maps*"):
			(
				local ObjCont = undefined
				
				if (geoNode != unsupplied) then
				(
					-- Get node by name:
					if not (isValidNode geoNode) then
					(
						geoNode = getNodeByName geoNode
					)
					
					ObjCont = Containers.IsInContainer geoNode
				)
				
				-- Get object's mapname from containername if found, otherwise use maxfile name:
				local MapName = if (isValidNode ObjCont) then ObjCont.Name else (GetFilenameFile Maxfilename)
				local RelativePath = RsGetRelativeMapDir MapName:MapName
				
				localpath = textureMetaDir + RelativePath + Filename + ".tcs"
			)
			
			
			(matchPattern TexFolderName pattern:"vehicles"):
			(
				local contentDir = (pathConfig.stripPathToLeaf maxFilePath)
				local contentName = (getfilenamefile maxFileName) + "/"
				localpath = textureMetaDir + contentDir + contentName + filename + ".tcs"
			)
			
			
			--otherwise its a ped or weapon
			default:
			(
				--local contentDir = RsMakeSafeSlashes (pathConfig.stripPathToLeaf maxFileName)
				local contentDir = (getfilenamefile maxFileName) + "/"
				localpath = textureMetaDir + contentDir + filename + ".tcs"
			)
		)
		
		--format "localPath: % \n" localpath
		
		return (RsMakeSafeSlashes localPath)
	)

	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn LookForMap mapNameOrTexmap = 
	(
		doUpdate = false
		local safeSel = selection as array
		clearSelection()
		progressstart "checking for texture"
		try
		(
			counter = 0
			for o in objects do
			(
				local tmps = #()
				local bmps = #()
				RsGetTexMapsFromObjWithMaps o tmps bmps
				local doSelect = false
				if classof mapNameOrTexmap == Bitmaptexture then
				(
					doSelect = 0!=findItem bmps mapNameOrTexmap
				)
				else
					doSelect = 0!=findItem tmps (tolower (mapNameOrTexmap as string))
				if doSelect then
				(
					selectMore o
				)
				if not (progressupdate ((counter as float/objects.count)*100)) then
					exit
				counter += 1
--				gc light:true
			)
		)
		catch(messagebox (getCurrentException() as string))
		progressend()
		gc light:true
		doUpdate = true
	)
	
	--/////////////////////////////////////////
	-- return the fstat for a filename if anything
	--/////////////////////////////////////////
	fn fileExistsInP4 filename = 
	(
		--check for p4 connection
		if not gRsPerforce.connected() then
		(
			gRsPerforce.connect()
		)
		
		local fstat = gRsPerforce.getFileStats #(filename)
		if fstat.count != 0 then
		(
			fstat = gRsPerforce.record2struct fstat[1]
			--check if its deleted, as it will then need re-adding
			if (hasProperty fstat "headAction") then
			(
				if fstat.headAction == "delete" then return false
				else return true
			)
			else return false
		)
		else return false
	)
	
	--//////////////////////////////////////////////////////////////////////////////////
	-- Create a new TCS file if one doesnt exist
	--//////////////////////////////////////////////////////////////////////////////////
	fn updateCreateTCS row tcsFilename selectedTemplate =
	(
		--format "tcs: % template: % \n" tcsFilename selectedTemplate
		local texmapIdx = texmapListCtrl.rows.item[row].cells.item[0].tag
		local sourceTex = texmapListCtrl.rows.item[row].cells.item[1].tag
		
		--is it in Perforce?
		local existsInP4 = fileExistsInP4 tcsFilename
		
		--sync it to make sure we have it local if its not there already
		if (not (RsFileExist tcsFilename)) then
		(
			gRsPerforce.sync #(tcsFilename)
		)
		
		if existsInP4 or ( RsFileExist tcsFilename ) then
		(
			--print "exists"
			gRsPerforce.add_or_edit #(tcsFilename) silent:false
			--add to a list in case we need to revert them on user quit before commiting
			append tcsEditList tcsFilename
			
			-- Open up the tcs file to find out what's set currently
			xmlDoc = XMlDocument()
			xmlDoc.init()
			xmlDoc.load ( tcsFilename )
			xmlRoot = xmlDoc.document.DocumentElement

			if xmlRoot != undefined then 
			(
				parentnode = RsGetXmlElement xmlRoot "parent"
				
				-- If not already set to this template then open up the tcs file and edit it, leaving in
				-- default changelist
				if ( parentnode == undefined ) then
				(
					parentnode = xmlDoc.createelement "parent" appendTo:xmlRoot
				)
				if ( parentnode.InnerText != selectedTemplate ) do
				(
					parentnode.InnerText = selectedTemplate	
					xmlDoc.save ( tcsFilename )
				)
			)
			else
			(
				gRsUlog.LogError ("failed to create XML document root for tcs "+tcsFilename)
				gRsUlog.Validate()
			)
		)
		else if (not existsInP4) then
		(					
			print "file not existent - create new."
			local textureName = toLower (getFilenameFile tcsFilename)
			
			local exportTexture = unsupplied
			local exportTIF = textureName + ".tif"
			case TexFolderName of
			(
				"maps":			exportTexture = RsConfigGetAssetsDir() + "maps/textures/" + exportTIF
				"maps_half":	exportTexture =	RsConfigGetAssetsDir() + "maps/textures/" + exportTIF
				default:		exportTexture = unsupplied
			)
			
			--local sourceTex = RsMakeSafeSlashes ( toLower ( texmaplist[texmapIdx].filename ) )
			selectedTemplate = RsResolveTypeNameToTemplate selectedTemplate templatesXmlFilename:templateFile
--			format "selectedTemplate: % \n" selectedTemplate
			RsGenerateTemplateReferenceFile tcsFilename selectedTemplate exportTexture:exportTexture sourceTextures:#(sourceTex)
			--add to a list in case we need to revert them on user quit before commiting
			append tcsEditList tcsFilename
		)
		
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn WriteOutTCSFile row = 
	(
		--local texmapIdx = texmapListCtrl.rows.item[row].cells.item[0].tag
		local mapScope = (texmapListCtrl.Item 3 row).EditedFormattedValue
		local mapScopeGeo = (texmapListCtrl.Item 3 row).tag
		
		--local filename = (getFilenameFile texmaplist[texmapIdx].filename) + ".tcs"
		local filename = texmapListCtrl.rows.item[row].cells.item[1].value + ".tcs"
		tcsFilename	= undefined
		
		--what type of content are we messing with here
		case TexFolderName of
		(
			"maps":tcsFilename = textureMetaDir + filename
			"maps_half":tcsFilename = textureMetaDir + filename
			
			--everything else
			default:
			(
				local contentName = (getfilenamefile maxFileName) + "/"
				tcsFilename = textureMetaDir + contentName + filename
			)
		)
		
		
		--check if unique is set
		if mapScope then
		(
			tcsFilename	= getLocalPath filename geoNode:mapScopeGeo
		)
		
		--get the template name from the column row
		local templateName = (texmapListCtrl.Item 2 row).EditedFormattedValue
		local selectedTemplate = (RsResolveTypeNameToTemplate templateName templatesXmlFilename:templateFile)
--		print ("templateIdx:"+templateIdx as string+" tmpl:"+tmpl as string+", selectedTemplate:"+selectedTemplate as string)
		
		--modify the tcs template if it is different or create it if it doesnt exist
		case TexFolderName of
		(
			--for componentpeds look for variations and set them too
			"componentpeds":
			(
				--get the root of the name
				local nameRoot = regex.match (getFilenameFile tcsFilename) "\w+_diff_\d+" re_IgnoreCase
				local nameEnd = regex.match (getFilenameFile tcsFilename) "_[a-z]+$" re_IgnoreCase
				
				if nameRoot.success and nameEnd.success then
				(
					--get tcs files with common name
					for tcs in (getFiles ((getFilenamePath tcsFilename) + "*.tcs")) do
					(
						--only the diffs have variants so use that to filter with
						local match = regex.match (getFilenameFile tcs) (nameRoot.value + "_[a-z]" + nameEnd.value) re_IgnoreCase
						if match.success then
						(
							updateCreateTCS row tcs selectedTemplate
						)
					)
				)
			)
			
			default:
			(
				updateCreateTCS row tcsFilename selectedTemplate
			)
		)
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn menuClickEvntHandler sender args = 
	(
		if undefined==currSelectedItem then
			return false
		
		if "Find objs with same texture" == sender.Text then
			LookForMap currSelectedItem[1]
		else
			LookForMap currSelectedItem[2]
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn setTexListSize size:[ThisRollout.width, ThisRollout.height] = 
	(
		local bufferVal = texmapListCtrl.pos.x
		texmapListCtrl.width = Size.X - (2 * bufferVal)
		texmapListCtrl.height = Size.Y - (texmapListCtrl.pos.y + bufferVal)
		texmapListCtrl.AutoResizeColumns()
		
		RsBannerPanel.width = Size.X
	)
	
	-----------------------------------------------------------
	-- Is 'texName' on the ParentTxd list?
	-----------------------------------------------------------
	fn isParentTxdTex texName =
	(
		if (ParentTxdsLookup == undefined) do 
		(
			ParentTxdsLookup = RsCreateParentTxdLookup()
		)
		
		((findItem ParentTxdsLookup texName) != 0)
	)
	
	--////////////////////////////////////////////////////////////////////////////////
	-- Get a combo template name from the tcs filename
	--////////////////////////////////////////////////////////////////////////////////
	fn getComboTemplateName filename =
	(
		local retval = undefined
		
		if (RsFileExists filename) then
		(
			local templateInTCS = RsExtractTemplateFromFile filename
			templateInTCS = RsResolveTemplateToTypeName templateInTCS templatesXmlFilename:templateFile
			
			local templateMatch = for item in TexTuneMapList where templateInTCS == item.desc collect item.desc
			local templateNamesIdx = 0
			if templateMatch.count != 0 then
			(
				templateNamesIdx = findItem templateNames templateMatch[1]
			)
			
			if templateNamesIdx != 0 then retval = templateNames[templateNamesIdx]
		)
		
		--return
		retval
	)
	
	--//////////////////////////////////////////////////////////////////////////////////
	-- Do a MatchPattern on an array of strings
	--//////////////////////////////////////////////////////////////////////////////////
	fn matchPatternArray in_string matchArray =
	(
		for i in matchArray do 
		(
			if (matchPattern in_string pattern:("*" + (trimLeft (trimRight i)) + "*") ignoreCase:true) do return true		
		)
		return false
	)
	
	--//////////////////////////////////////////////////////////////////////////////////
	--Update the list of textures in the UI
	--//////////////////////////////////////////////////////////////////////////////////
	fn refreshTexmapList = 
	(
		if not doUpdate then
			return true
		
		local templateRefs = for texTuneMap in TexTuneMapList collect texTuneMap.desc
			
		local rowDict = dotNetObject "RSG.MaxUtils.MaxDictionary"

		texmapListCtrl.rows.clear()
		
		local obj = selection
		local objTexmaps = (ddl_selType.selection == 1)
		
		
		--check if we're working with a ped scene
		headMesh = for o in objects where matchpattern (tolower o.name) pattern:"head_0*" collect o
		if not (headMesh.count != 0 and matchPattern maxFilePath pattern:"*art\\peds\\*" ignoreCase:true) then --its map file
		(
			local exportMap = RsMapObjectGetMapContainerFor obj[1]
			if undefined != exportMap then
			RsMapSetupGlobals exportMap
		)
		else
		(
			pedScene = True
		)
		
		local progCounter = 0
		TexmapList = #()
		
		for item in obj do
		(			
			--TexmapList = #()
			TexmapMatIdList = #()
			local matIdList = #()
			local bitmaplist = #()
			local typelist = #()
			
			if (not objTexmaps) or (obj != undefined) do 
			(
				
				if objTexmaps then 
				(
					RsGetTexMapsFromMaterialWithMap item item.mat bitmaplist texmaplist maptypelist:typelist matIdList:matIdList
				)
				else 
				(
					RsGetTexMapListForMat meditMaterials[activeMeditSlot] texmaplist texmaptypelist:typelist matIdList:matIdList
				)
				
				-- List of indexes to be removed:
				local DeleteIdxs = #{}
				
				-- Expand any CompositeMaps:
				local compIdx = 0
				while (compIdx < texmaplist.count) and (not keyboard.escpressed) do
				(
					compIdx += 1
					local compTex = texmaplist[compIdx]

					-- Expand composite texmaps:
					if (isKindOf compTex CompositeTexturemap) do 
					(
						-- Mark current index for deletion later:
						DeleteIdxs[compIdx] = True
						
						local theType = typelist[compIdx]
						local theMatId = matIdList[compIdx]
						local insertIdx = compIdx
						
						-- Iterate subtextures and append relevant data to the arrays
						--	Step through by 2 to skip mask-maps
						for subNum = 1 to (getNumSubTexmaps compTex) by 2 do
						(
							-- Insert items after the last one, to maintain sub-texture list-order:
							insertIdx += 1
							
							--we just want the texture
							local subTex = getsubtexmap compTex subNum
							local texmapname = RsMakeSafeTextureName (RsStripTexturePath (subTex.filename))
							insertItem texmapname bitmaplist insertIdx
							insertItem subTex texmaplist insertIdx
							insertItem theType typelist insertIdx
							insertItem theMatId matIdList insertIdx
						)
					)
				)
				
				-- Mark Tint Palette entries for removal:
				for tintIdx = 1 to typelist.count where (not DeleteIdxs[tintIdx]) and (typelist[tintIdx] == "Tint Palette") do 
				(
					DeleteIdxs[tintIdx] = True
				)
				
				-- Re-collect arrays, with unwanted entries removed:
				if (DeleteIdxs.NumberSet != 0) do 
				(
					DeleteIdxs.Count = bitmapList.Count
					local KeepIdxs = (-DeleteIdxs)
					for ThisArray in #(bitmapList, texmaplist, typelist, matIdList) do 
					(
						-- Recreate array, keep existing array-reference:
						local NewArray = for n = KeepIdxs collect ThisArray[n]
						ThisArray.Count = 0
						join ThisArray NewArray
					)
				)
				
				-- Set up ID-column data to show mat id, plus texmap id as a letter
				local matIdTexmapCount = #()
				TexmapMatIdList = for matId in matIdList collect 
				(
					case of 
					(
						(matId == -1):("[lightmap]")
						(matId < 1):(matId as string)
						Default:
						(
							if (matIdTexmapCount[matId] == undefined) do (matIdTexmapCount[matId] = 0)
							local subTexmapNum = matIdTexmapCount[matId] += 1
							local subTexmapString = "abcdefghijklmnoqrstuvwxyz"[subTexmapNum]
							
							local matIdString = matId as string
							case matIdString.count of 
							(
								1:(matIdString = "    " + matIdString)
								2:(matIdString = "  " + matIdString)
							)
							
							matIdString + subTexmapString
						)
					)
				)
				
				--remove any duplicate textures from the list
				--format "texmaplist: % \n" texmaplist
				for i=1 to texmaplist.count do
				(
					local currTex = texmaplist[i]
					if undefined != currTex then
					(
						for k=1 to texmaplist.count where
							undefined != texmaplist[k] and
							k != i and
							currTex.filename == texmaplist[k].filename
						do
						(
							texmaplist[k] = undefined
							if bitmaplist.count != 0 then bitmaplist[k] = undefined
						)
					)
				)
				
				--------------------------------------------------------------------------
				--- FILTER OUT BY NAME 
				--------------------------------------------------------------------------				
				if (edt_stringFilterIn.text != "") OR (edt_stringFilterEx.text != "") do 
				(
					local includeArray = filterString edt_stringFilterIn.text ", "
					local excludeArray = filterString edt_stringFilterEx.text ", "
					
					for i=1 to texmaplist.count do 
					(
						tMap = texmaplist[i]
						if (tMap != undefined) do 
						(						
							if (bitmaplist[i] == undefined) then texmaplist[i] = undefined
							else 
							(	
								filename = getFilenameFile tMap.filename
								-- INCLUDE 
								if (includeArray.count != 0) do 
								(
									if not (matchPatternArray filename includeArray) do texmaplist[i] = undefined
								)	
								
								-- EXCLUDE
								if (excludeArray.count != 0) do 
								(							
									if (matchPatternArray filename excludeArray) do texmaplist[i] = undefined	
								)		
							)							
						)
					)				
				)				


				local usedTexTemplates = RsBuildTexTemplateList texmaplist typelist
				local dataIdx = 0
				prgRefreshList.value = 0		--reset progressBar
				for texMapNum = 1 to texmaplist.count do 
				(
					local texmap = texmapList[texmapNum]
					local bitmaplistItem = bitmaplist[texmapNum]
					local tcsFilename = ""
					
					if undefined != texmap and texmap.filename != undefined then 
					(
						local texmapId = TexmapMatIdList[texMapNum]
						local texmapName = ""
						
						local doubleBarrelledName = #()
						if bitmaplistItem != undefined then
						(
							doubleBarrelledName = filterString bitmaplistItem "+"
						)
						local sourceTexturePath = ""
						
						--check if we got a texture+alpha combo
						if doubleBarrelledName.count > 1 then
						(
							local ss = StringStream ""
							for bits in doubleBarrelledName do format "%" bits to:ss
							texmapName = ss as String
							
							--set the combined sourcePath
							local sourcePath = getFilenamePath texmap.filename
							sourceTexturePath = sourcePath + doubleBarrelledName[1] + ".bmp+" + sourcePath + doubleBarrelledName[2] + ".bmp"
							sourceTexturePath = RsMakeSafeSlashes (tolower sourceTexturePath)
						)
						else
						(
							texmapName = getFilenameFile texmap.filename
							sourceTexturePath =  RsMakeSafeSlashes (tolower texmap.filename)
						)
						
						local texmapType = undefined
						local parentTxd = isParentTxdTex texmapName
						--if parentTxd then texMapScopeExport = false else texMapScopeExport = true
						
						-- If we are directly editing the tcs files then load the current template and find out what the UI name 
						-- for that template is so the combo box can be set correctly.
						local texMapScopeExport = false
						
						if ( directTCSEdit ) then
						(
							local filename = texmapName + ".tcs"
							--format "filename: % \n" filename
							tcsFilename	= textureMetaDir + filename
							local tcsExistsInP4 = fileExistsInP4 tcsFilename
							
							local localpath = getLocalPath tcsFilename geoNode:item
							if (localpath == undefined) then
							(
								return false
							)
							local localpathExistsInP4 = fileExistsInP4 localPath
							if localpathExistsInP4 and (not (RsFileExist localpath)) then gRsPerforce.sync #(localpath)
							--format "localpath: % \n" localpath
							
							if not pedScene then
							(
								if (localpathExistsInP4 or (RsFileExist localpath)) and (not parentTxd) then texMapScopeExport = true
								
								if localpathExistsInP4 or (RsFileExist localpath) then
								(
									--DEBUG print (localpath as string+" exists")
									--localpath exists so its unique to this sscene therefore the tcsFilename is the localpath
									tcsFilename	= localpath
									--format "tcsFilename: % \n" tcsFilename
								
									templateInTCS = RsExtractTemplateFromFile localpath
									if undefined==templateInTCS then
									(
										texmapType = "Default"
									)
									else
									(
										texmapType = RsResolveTemplateToTypeName templateInTCS templatesXmlFilename:templateFile
									)								
								)
								else if tcsExistsInP4 or (RsFileExist tcsFilename) then
								(
									templateInTCS = RsExtractTemplateFromFile tcsFilename
									if undefined==templateInTCS then
									(
										texmapType = "Default"
									)
									else
									(
										texmapType = RsResolveTemplateToTypeName templateInTCS templatesXmlFilename:templateFile
									)
								)
								else 	-- If tcs doesn't exist then set UI to be default template
								(
									--print "tcs doesnt exist"
									texmapType = "Default"
								)
							)
							else if pedScene then
							(
								if localpathExistsInP4 or (RsFileExist localpath) then
								(
									tcsFilename	= localpath
								
									templateInTCS = RsExtractTemplateFromFile localpath
									if undefined==templateInTCS then
									(
										texmapType = "Default"
									)
									else
									(
										texmapType = RsResolveTemplateToTypeName templateInTCS templatesXmlFilename:templateFile
									)								
								)
								else 	-- If tcs doesn't exist then set UI to be default template
								(
									--print "tcs doesnt exist"
									texmapType = "Default"
								)
							)
						)
						else	-- If not doing direct tcs edit, get type the normal way
						(
							texmapType = usedTexTemplates[dataIdx += 1]
							if ((findItem templateNames texmapType) == undefined) do (texmapType = undefined)
							--texMapScopeExport = getattr texmap idxTexMapScopeExport
						)
						
						--Row data for the list 					Column data													tag data
						local rowData = #(#(texmapId, texmapName, texmapType, texMapScopeExport, parentTxd), #(texMapNum, tcsFilename, sourceTexturePath, item.name))
						--format "tcsfilename: %\n" tcsFilename
							
						--generate row Hash
						local hashSS = StringStream ""
						format "%%%%%%%%" texmapId texmapName texmapType texMapScopeExport parentTxd sourceTexturePath tcsFilename item.name to:hashSS
						local rowHash = getHashValue (hashSS as String) 1
						
						--add this data to the rowDict
						if (rowDict.ContainsKey rowHash) == false then
						(
							rowDict.add rowHash rowData
						)
						
						local objProgress = (100.0 * (progCounter as Float / obj.count))
						local progRemaining = 100.0 - objProgress
						
						prgRefreshList.value = objProgress + (texMapNum as Float * (progRemaining / texmaplist.count))
						--prgRefreshList.value = (100.0 * (texMapNum as Float / texmaplist.count as Float))
					)
				)
			)
			progCounter += 1
		)
		
		prgRefreshList.value = 0
		
		struct ColumnDataIdxStruct
		(
			texmapId_idx = 1,
			texmapId_dnIdx = 0,
			
			texmapName_idx = 2,
			texmapName_dnIdx = 1,
			
			texmapType_idx = 3,
			texmapType_dnIdx = 2,
			
			texMapScopeExport_idx = 4,
			texMapScopeExport_dnIdx = 3,
			
			parentTxd_idx = 5,
			parentTxd_dnIdx = 4
		)
		local columnDataIdx = ColumnDataIdxStruct()
		
		struct TagDataIdxStruct
		(
			texMapNum_idx = 1,
			texMapNum_dnIdx = 0,
			
			tcsFilename_idx = 2,
			tcsFilename_dnIdx = 1,
			
			sourceTexturePath_idx = 3,
			sourceTexturePath_dnIdx = 2,
			
			item_idx = 4
		)
		local tagDataIdx = TagDataIdxStruct()
		
		
		--create the rows and populate the list
		local rowDictIt = (rowDict.values).GetEnumerator()
		
		while rowDictIt.MoveNext() != false do
		(
			local thisRow = rowDictIt.current
			local columnData = thisRow[1]
			--format "columnData: % % % % %\n" columnData[1] columnData[2] columnData[3] columnData[4] columnData[5]
			local tagData = thisRow[2]
			--format "tagData: % %\n" tagData[1] tagData[2]
			
			--create the row
			local newRowNum = texmapListCtrl.rows.add columnData
			local rowCells = texmapListCtrl.rows.item[newRowNum].cells
			
			--Add the tag data
				--set the texture path in cell 0 for image preview
			rowCells.item[columnDataIdx.texmapId_dnIdx].tag = tagData[tagDataIdx.texMapNum_idx]
				--set the sourceTexturePath as the Texture Name cell tag
			rowCells.item[columnDataIdx.texmapName_dnIdx].tag = tagData[tagDataIdx.sourceTexturePath_idx]
				--set the item name in the unique column tag data
			rowCells.item[columnDataIdx.texMapScopeExport_dnIdx].tag = tagData[tagDataIdx.item_idx]
			
			--get the combo template value dependent on whther the texture is currently set unqiue or not
			local comboTemplate = undefined
			if (columnData[columnDataIdx.texMapScopeExport_idx] as BooleanClass) == true then
			(
				comboTemplate = getComboTemplateName (getLocalPath (getFilenameFile tagData[tagDataIdx.tcsFilename_idx]) geoNode:tagData[tagDataIdx.item_idx])
			)
			else
			(
				comboTemplate = getComboTemplateName tagData[tagDataIdx.tcsFilename_idx]
			)
			
			--set the dropdown to that value
			if comboTemplate != undefined then
			(
				rowCells.item[templateColumn].value = comboTemplate
			)
			
			--colour if a parentTxd and italisise the font
			if (columnData[columnDataIdx.parentTxd_idx] as BooleanClass) == true then
			(
				rowCells.item[columnDataIdx.texMapScopeExport_dnIdx].Style.BackColor = DNparentTxdColour
			)
		)
						
		texmapListCtrl.ClearSelection()
	)

	---------------------------------------------------------------------------------------------------------
	-- Initialise controls:
	---------------------------------------------------------------------------------------------------------
	fn InitCtrls = 
	(
		-- Initialise tech-art banner:
		bannerStruct.setup()
		
		local DNcolour = (dotNetClass "System.Drawing.Color")
		DNeditedColour = DNcolour.fromARGB 170 64 0
		DNparentTxdColour = DNcolour.fromARGB 32 32 32

		texmapListCtrl.AllowUserToAddRows = false
		texmapListCtrl.AllowUserToDeleteRows = false
		texmapListCtrl.AllowUserToOrderColumns = true
		texmapListCtrl.AllowUserToResizeRows = false
		texmapListCtrl.AllowUserToResizeColumns = false
		texmapListCtrl.AllowDrop = false
		texmapListCtrl.MultiSelect = true

		texmapListCtrl.dock = texmapListCtrl.dock.fill
		texmapListCtrl.DefaultCellStyle.backColor = backColour
		texmapListCtrl.DefaultCellStyle.foreColor = textColour

		textFont = texmapListCtrl.font
		dingFont = dotNetObject "System.Drawing.Font" "Webdings" textFont.size
		textFontBold = dotnetobject "system.drawing.font" textFont (dotnetclass "system.drawing.fontstyle").bold
		textFontItalic = dotnetobject "system.drawing.font" textFont (dotnetclass "system.drawing.fontstyle").italic

		texmapListCtrl.columnCount = 2
		texmapListCtrl.EnableHeadersVisualStyles = false
		texmapListCtrl.ColumnHeadersDefaultCellStyle.backColor = backColour
		texmapListCtrl.ColumnHeadersDefaultCellStyle.foreColor = textColour
		texmapListCtrl.ColumnHeadersDefaultCellStyle.font = textFontBold
		
		-- Set up index-number column:
		local idxCol = texmapListCtrl.columns.item[0]
		idxCol.HeaderText = "ID"
		idxCol.ReadOnly = true
		idxCol.width = 34
		
		-- Set up texmap-name column
		local texmapNameCol = texmapListCtrl.columns.item[1]
		texmapNameCol.ReadOnly = true
		texmapNameCol.AutoSizeMode = texmapNameCol.AutoSizeMode.Fill --texmapNameCol.AutoSizeMode.AllCells
		texmapNameCol.HeaderText = "Texture Name"

		-- Set up texmap-type combobox colum:
		local texmapTypeCol = dotNetObject "System.Windows.Forms.DataGridViewComboBoxColumn"
		texmapTypeCol.HeaderText = "Texture Type"
		--texmapTypeCol.width = 200
		texmapTypeCol.AutoSizeMode = texmapNameCol.AutoSizeMode.AllCells
		texmapTypeCol.DefaultCellStyle.backColor = backColour
		texmapTypeCol.FlatStyle = texmapTypeCol.FlatStyle.Flat
		
		texmapListCtrl.columns.add texmapTypeCol

		-- Set up texmap-type combobox colum:
		local texmapScopeCol = dotNetObject "System.Windows.Forms.DataGridViewCheckBoxColumn"
		texmapScopeCol.HeaderText = "Unique"
		texmapScopeCol.width = 55
		--texmapScopeCol.AutoSizeMode = texmapNameCol.AutoSizeMode.AllCells
		texmapScopeCol.DefaultCellStyle.backColor = backColour

		texmapListCtrl.columns.add texmapScopeCol
		
		-- Set up parent txd combobox colum:
		local texmapParentCol = dotNetObject "System.Windows.Forms.DataGridViewTextBoxColumn"
		texmapParentCol.HeaderText = "ParentTxd"
		--texmapParentCol.width = 55
		texmapParentCol.AutoSizeMode = texmapNameCol.AutoSizeMode.Fill
		texmapParentCol.DefaultCellStyle.backColor = backColour

		texmapListCtrl.columns.add texmapParentCol
		
		
		local mnu = dotNetObject "ContextMenuStrip"
		local texItem = dotNetObject "ToolStripMenuItem" "Find objs with same texture";
		dotNet.AddEventHandler texItem "Click" menuClickEvntHandler
		mnu.Items.Add texItem
--		local mapItem = dotNetObject "ToolStripMenuItem" "Find objs with same texmap";
--		dotNet.AddEventHandler mapItem "Click" menuClickEvntHandler
--		mnu.Items.Add mapItem
		texmapListCtrl.ContextMenuStrip = mnu
		
		setTexListSize()
	)
	
	---------------------------------------------------------------------------------------------------------
	-- Initialise tool for it's specific purpose:
	---------------------------------------------------------------------------------------------------------
	fn InitData xmlTemplateFile doTcsEdit TextureFolder = 
	(
		-- This xml contains the list of valid template-names:
		TemplateFile = xmlTemplateFile

		-- Tcs-file subfolder (e.g. "maps", "vehicles")
		--	(Also used to find out if any special-case processing needs to be done)
		TexFolderName = TextureFolder

		-- Folder that Tcs-files will be read from and put into:
		TextureMetaDir = (RsConfigGetMetadataDir() + "/textures/" + TexFolderName + "/")
		
		-- Should this tool edit Tcs-files ('True') or just edit 'Process Template' texmap-attributes?
		--	(vehicle/weapon-exports read this attrib and re-export tcs-files - otherwise this attrib is just used as a backup)
		DirectTCSEdit = doTcsEdit

		-- Load template-names:
		local TexTuneMapList = #()
		RsLoadTexTuneConfig TexTuneMapList templatesXmlFilename:xmlTemplateFile
		TemplateNames = for texTuneMap in TexTuneMapList collect texTuneMap.desc
		
		-- Add template-name list to 'Texture Type' column and multiselect dropdowns:
		local MapTypeCol = TexmapListCtrl.Columns.Item[templateColumn]
		MapTypeCol.CellTemplate.Items.AddRange TemplateNames
		ddlTextureType.Items = TemplateNames
		
		-- Get data from scene, and resize columns to fit:
		RefreshTexmapList()
		TexmapListCtrl.AutoResizeColumns()
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn TexPreviewPosition =
	(
		if TexPreviewRoll.open and TexPreviewRoll.isDisplayed then
		(
			--is the parent rollout minimized?
			if (ThisRollout.placement == #minimized) then 
			(
				DestroyDialog TexPreviewRoll
			)
			else 
			(
				local ThisRollPos = GetDialogPos ThisRollout
				SetDialogPos TexPreviewRoll [(ThisRollPos.x + ThisRollout.width + 24), (ThisRollPos.y + 5)]
			)
		)
	)
	
	--/////////////////////////////////////////--/////////////////////////////////////////--/////////////////////////////////////////--/////////////////////////////////////////
	-- Update the background colour of the trow when an editbale column has been changed
	--/////////////////////////////////////////--/////////////////////////////////////////--/////////////////////////////////////////--/////////////////////////////////////////
	fn setEditedRow rowIdx =
	(
		texmapListCtrl.rows.item[rowIdx].DefaultCellStyle.backcolor = DNeditedColour
	)
	
	--/////////////////////////////////////////--/////////////////////////////////////////
	-- Set the row to the defualt backColour
	--/////////////////////////////////////////--/////////////////////////////////////////
	fn setUpdatedRow rowIdx =
	(
		texmapListCtrl.rows.item[rowIdx].DefaultCellStyle.backcolor = backColour
	)
	
	--/////////////////////////////////////////
	--Add the row index to 
	--the list of rows to update
	--when the btnMakeChanges is pressed
	--/////////////////////////////////////////
	fn addRowToChangedRowIdx rowIdx =
	(
		if findItem changedRowIdx rowIdx == 0 then append changedRowIdx rowIdx
	)
	
	--/////////////////////////////////////////
	-- EVENTS
	--/////////////////////////////////////////
	
	--/////////////////////////////////////////
	--Update the TCS files marked for change
	--/////////////////////////////////////////
	on btnMakeChanges pressed do
	(
		--print changedRowIdx
		local progMax = changedRowIdx.count
		local itemCount = 1
		progressStart "Update TCS Files:"
		for item in changedRowIdx do
		(
			WriteOutTCSFile item
			itemCount += 1
			setUpdatedRow item
			progressUpdate (100.0 * (itemCount / progMax))
		)
		
		progressEnd()
		
		changedRowIdx = #()
	)
	
	--/////////////////////////////////////////--/////////////////////////////////////////
	-- Apply the selected template to the currently chosen
	--texture list selection
	--/////////////////////////////////////////--/////////////////////////////////////////
	on btnApplySelected pressed do
	(
		--print "apply selected"
		local selectedCells = texmapListCtrl.SelectedCells 
		local selectedRows = for c=0 to (selectedCells.count - 1) collect selectedCells.item[c].rowIndex
		selectedRows = makeUniqueArray selectedRows
		
		--unique set
		local doUnique = chkUnique.state
		
		for theRow in selectedRows do
		(
			--check for parentTxd is true if unique checkbox has been set
			--local theRow = selectedRows.item[row]
			--break()
			
			if doUnique then --if parentTxd is false then set the unique check to true
			(
				(texmapListCtrl.Item 3 theRow).Value = if (texmapListCtrl.Item 4 theRow).value == true then false else true
				texmapListCtrl.UpdateCellValue 3 theRow
			)

			templateName = ddlTextureType.selected
			(texmapListCtrl.Item 2 theRow).value = templateName

			--update the row edited colour status
			setEditedRow theRow
			
			--add to list to enact changes
			addRowToChangedRowIdx theRow
		)
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on ddl_selType selected arg do 
	(
		refreshTexmapList()
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on btnRefresh pressed do 
	(
		refreshTexmapList()
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn isCombobox ctrl = 
	(
		(ctrl != undefined) and ((ctrl.gettype()).name == "DataGridViewComboBoxEditingControl")
	)
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn isCheckbox ctrl = 
	(
		(ctrl != undefined) and ((ctrl.gettype()).name == "DataGridViewCheckBoxEditingControl")
	)
	
	
	--/////////////////////////////////////////--/////////////////////////////////////////--/////////////////////////////////////////--/////////////////////////////////////////
	-- Update the preview bitmap when the cell is entered either by mouse or keypress
	--/////////////////////////////////////////--/////////////////////////////////////////--/////////////////////////////////////////--/////////////////////////////////////////
	on texmapListCtrl CellEnter ev arg do
	(
		--if we have anything selected
		if texmapListCtrl.selectedcells.count == 0 then return false
			
		-- Display/update the preview image window:
		if (not TexPreviewRoll.open) do 
		(
			createDialog TexPreviewRoll
			TexPreviewPosition()
		)
		
		-- Update the texture displayed:
		(
			local img = bitmap TexPreviewRoll.bmTexPreview.width TexPreviewRoll.bmTexPreview.height
			
			local texmapIdx = texmapListCtrl.rows.item[arg.RowIndex].cells.item[0].tag
			local texMap = texmaplist[texmapIdx]
			
			if (texMap != undefined) do 
			(
				renderMap TexMap filter:true into:img
			)
			
			TexPreviewRoll.bmTexPreview.bitmap = img
		)
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on texmapListCtrl CellClick ev arg do
	(
		if (arg.ColumnIndex == 2) and (arg.RowIndex > 0) do
		(
			ev.BeginEdit off
			if isCombobox ev.EditingControl do 
			(
				ev.EditingControl.DroppedDown = on
			)
		)
	)
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on texmapListCtrl CellMouseUp ev arg do
	(
		local rowIdx = arg.RowIndex
		if rowIdx < 0 then return false
			
		local thisRow = texmapListCtrl.rows.item[rowIdx]
		local texmapIdx = (texmapListCtrl.Item idColumn rowIdx).tag
		
		
		
		--Unique checkbox
		if (arg.ColumnIndex == uniqueColumn) do	
		(
			--check if the parent txd is set, cant be modified if it is..
			if thisRow.cells.item[parentColumn].value == true then
			(
				(texmapListCtrl.Item uniqueColumn rowIdx).EditingCellFormattedValue = false
				return ok
			)
			
			--whats the current value of the unique checkbox, so we know if we changed it.
			local isUnique = thisRow.cells.item[uniqueColumn].EditedFormattedValue
			local filename = thisRow.cells.item[nameColumn].value + ".tcs"
			
			tcsFilename	= undefined
			if TexFolderName == "maps" then tcsFilename = textureMetaDir + filename
			
			--
			if (not isUnique) then --set the unique switch to false
			(
				(texmapListCtrl.Item uniqueColumn rowIdx).EditingCellFormattedValue = false
				texmapListCtrl.UpdateCellValue uniqueColumn rowIdx
				
				--set the template to the global version if it exists
				if ((fileExistsInP4 tcsFilename) or (RsFileExists tcsFilename)) then
				(
					--get the template it contains
					local comboTemplate = getComboTemplateName tcsFilename
					
					--set the dropdown to that value
					if comboTemplate != undefined then
					(
						thisRow.cells.item[templateColumn].value = comboTemplate
						
						--set the attr
						setattr texmaplist[texmapIdx] idxTexMapScopeExport isUnique
					)
				)
				
				return ok
			)
			else if isUnique then
			(
				--set the template to the local version
				local localPath = getLocalPath (getFilenameFile tcsFilename) geoNode:thisRow.cells.item[3].tag
				
				if (RsFileExists localPath) then
				(
					--get the template it contains
					local comboTemplate = getComboTemplateName localPath
					
					--set the dropdown to that value
					if comboTemplate != undefined then
					(
						thisRow.cells.item[templateColumn].value = comboTemplate
						
						--set the attr
						setattr texmaplist[texmapIdx] idxTexMapScopeExport isUnique
					)
				)
				else
				(
					updateCreateTCS rowIdx localPath thisRow.cells.item[templateColumn].value
					--set the row colour to changed
					setEditedRow rowIdx
					
					--add to list to enact changes
					addRowToChangedRowIdx rowIdx
					
					--set the attr
					setattr texmaplist[texmapIdx] idxTexMapScopeExport isUnique
				)
				
				return ok
			)
		)
	)
	
	--/////////////////////////////////////////
--	local lastTexmap = undefined
	--/////////////////////////////////////////
	on texmapListCtrl CellMouseDown ev arg do
	(
		if (arg.Button == (dotnetclass "MouseButtons").Right) then
		(
			local texmapIdx = texmapListCtrl.rows.item[arg.RowIndex].cells.item[0].tag
			local texMap = texmaplist[texmapIdx]
			local texmapName = texmapListCtrl.rows.item[arg.RowIndex].cells.item[1].value
			currSelectedItem = #(texmapName, texMap)
-- 			print ("same? "+ (lastTexmap == texMap) as string)
-- 			lastTexmap = texMap
		)
	)
	
	local dropDownCtrl
	
		
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	fn onDropDownClosed ev arg =
	(		
		local texmapIdx = texmapListCtrl.rows.item[ev.EditingControlRowIndex].cells.item[0].tag
		if getattr texmaplist[texmapIdx] idxTexProcTemplate == texmapListCtrl.rows.item[ev.EditingControlRowIndex].cells.item[2].editedformattedvalue then
		(
			--set the row colour to changed
			setEditedRow ev.EditingControlRowIndex
			
			--add to list to enact changes
			addRowToChangedRowIdx ev.EditingControlRowIndex
			
			return OK
		)
		
		if (selIdx != 0) do 
		(
 			local templateIdx = ev.SelectedIndex + 1
-- 			print ("templateIdx:"+templateIdx as string)
-- 			print ("closing templateNames[templateIdx]:"+templateNames[templateIdx] as string)
			if ( not directTCSEdit ) then
			(
				setattr texmaplist[texmapIdx] idxTexProcTemplate templateNames[templateIdx]
			)
			else
			(
				--WriteOutTCSFile ev.EditingControlRowIndex
			)
			
			--set the row colour to changed
			setEditedRow ev.EditingControlRowIndex
			
			--add to list to enact changes
			addRowToChangedRowIdx ev.EditingControlRowIndex
		)
	)

	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on texmapListCtrl EditingControlShowing ev arg do
	(
		if (isCombobox arg.control) and (arg.control.tag == undefined) do
		(
			dropDownCtrl = arg.control
			dotNet.removeAllEventHandlers dropDownCtrl
			dotnet.addEventHandler dropDownCtrl "DropDownClosed" onDropDownClosed
		)
	)

	--/////////////////////////////////////////
	--Main rollout resized
	--/////////////////////////////////////////
	on RsTexMetaRoll resized size do 
	(
		setTexListSize size:size
		RsTexMetaRoll.width = 600
		
		--update the preview window position
		TexPreviewPosition()
	)
	
	--/////////////////////////////////////////
	-- When the main rollout is moved
	--/////////////////////////////////////////
	on RsTexMetaRoll moved pos do
	(
		--update the preview window position
		TexPreviewPosition()
	)

	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on RsTexMetaRoll open do 
	(
		InitCtrls()
		
		lblBranchToolWorkingIn.text = gRsBranch.Name
		
		callbacks.removeScripts id:#RsTexTag
		callbacks.addscript #selectionSetChanged "RsTexMetaRoll.refreshTexmapList()" id:#RsTexTag
	)
	
	--/////////////////////////////////////////
	--Check for any unsaved changes when
	--the close button is pressed
	--/////////////////////////////////////////
	on RsTexMetaRoll oktoclose do
	(
		--check theres not outstanding changes that have not been executed
		if changedRowIdx.count != 0 then
		(
			if (not queryBox "There are tcs that have changed but not updated yet\n Are you sure you want to quit?" title:"Sure?") then
			(
				return false
			)
			else
			(
				for item in tcsEditList do
				(
					format "reverting: % \n" item
					gRsPerforce.revert item
					--delete the local item
					if (doesFileExist item) then
					(
						deleteFile item
					)
				)
			)
		)
	)
	
	
	--/////////////////////////////////////////
	--
	--/////////////////////////////////////////
	on RsTexMetaRoll close do 
	( 	
		for r = 0 to texmapListCtrl.rows.count - 1 do
		(
			dotnet.removeAllEventHandlers texmapListCtrl.rows.item[r].cells.item[2]
			dotnet.removeAllEventHandlers texmapListCtrl.rows.item[r].cells.item[3]
		)
		callbacks.removeScripts id:#RsTexTag
		
		-- Remove the texture-preview window if it is open:
		try(DestroyDialog TexPreviewRoll) catch ()
	)
)

--/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- AJM: textureFolder is passed to find out what tcs folder it should be checking/writing to (only done if TcsEdit is true)
--/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn RsCreateTextureTagTool xmlTemplateFile:(RsConfigGetEtcDir() + "texture/templates.xml") TcsEdit:false textureFolder:"globals" = 
(
	try (destroyDialog RsTexMetaRoll) catch ()
	
	-- WARNING: This has to be force-recompiled, otherwise in the case where a template change has been selected, when closing
	--	the Rollout the texmapListCtrl is not dealt with properly, and when reopening the tool it can error
	RS_CustomDataGrid forceRecompile:true
	
	createDialog RsTexMetaRoll width:600 height:550 style:#(#style_titlebar, #style_resizing, #style_sysmenu, #style_minimizebox, #style_maximizebox)
	RsTexMetaRoll.InitData xmlTemplateFile TcsEdit textureFolder
)

-- TEST BIT --
IF FALSE DO 
(
	local TestType = #Maps
	local XmlDir = (RsConfigGetEtcDir() + "texture/")
	
	case TestType of 
	(
		#Vehicles:(RsCreateTextureTagTool xmlTemplateFile:(XmlDir + "vehicletemplates.xml"))
		#Peds:(RsCreateTextureTagTool xmlTemplateFile:(XmlDir + "pedtemplates.xml"))
		#Maps:(RsCreateTextureTagTool xmlTemplateFile:(XmlDir + "maptemplates.xml") TcsEdit:true textureFolder:(RsConfigGetTCMapsRootFolderName()))
	)
)
