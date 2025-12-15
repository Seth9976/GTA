--  
-- Collision-From-Texture methods
-- 	Neal D Corbett (R* Leeds) 09/2014
-- 
--	Artists can use the Collision Setter tool to associate textures with collision-material surface-names & settings.
--	This script offers methods for storing and retrieving this data.
-- 

global gRsTexToColl = undefined
global RsBlankCollName = "_BLANK"

fileIn (RsConfigGetWildWestDir() + "script/3dsMax/_common_functions/FN_RSTA_string.ms")
fileIn (::RsConfigGetWildWestDir() + "script/3dsMax/Maps/Materials/terrain_helperFunctions.ms")

----------------------------------------------------
-- RsCollSurfaceDef:
--	Collision-surface descriptor
----------------------------------------------------
struct RsCollSurfaceDef 
(
	-- Default collision-surface settings:
	Name = "", Material = "DEFAULT", 
	Flags = 0, MatId, PedPop= - 1, ProcCullImmune = false,
	
	---------------------------------------------------------------------------
	-- Create new instance of struct from a given xml-element:
	---------------------------------------------------------------------------
	fn CreateFromXmlElem XmlElem = 
	(
		-- Create new surface-descriptor:
		local NewSurfDef = RsCollSurfaceDef()
		
		-- Transfer named xml-properties to descriptor:
		for Item in gRsTexToColl.GetXferInfo() do 
		(
			local ItemAttr = XmlElem.Attributes.ItemOf[Item.XmlName]
			
			if (ItemAttr != undefined) do 
			(
				SetProperty NewSurfDef Item.MaxProp.Name (itemAttr.value as (Item.MaxProp.Class))
			)
		)
		
		-- Return surface-descriptor:
		return NewSurfDef
	)
)

-- Methods for getting appropriate collision-surfaces for given textures:
struct RsTexToColl 
(
	Private
	_missingXMLTexNames = #(),
	
	_foundTexMapNames = #(),
	_foundTexMapXMLs = #(),
	_foundTexMapXMLtimes = #(),
	_foundTexMapElems = #(),
	
	-- Arrays that will be cleared when 'LocalDataName' changes:
	_localDataArrayNames = #(#_FoundTexMapNames, #_FoundTexMapXMLs, #_FoundTexMapXMLtimes, #_FoundTexMapElems),
	
	_xmlFilenames = #(),
	_xmlFileTexNames = #(),
	_xmlFileTimes = #(),
	
	_globalTexNames = #(), 
	_globalFileTime,
	
	-- Xpath-match string for finding xml elements with valid 'material' values
	_validSurfacesMatchStr,
	
	dnFileInfo = (DotNetClass "System.IO.FileInfo"),
	dnTimeSpan = (DotNetClass "system.timeSpan"),
	dnDateTime = (DotNetClass "System.DateTime"),
	dnXmlDocument = (DotNetClass "System.Xml.XmlDocument"),
	
	-- Array used for transferring between xml-elements and texture-structs:
	XferInfo = 
	#(
		dataPair xmlName:"name" maxProp:(dataPair name:#name class:string),
		dataPair xmlName:"material" maxProp:(dataPair name:#material class:string),
		dataPair xmlName:"flags_unfucked" maxProp:(dataPair name:#flags class:integer),
		dataPair xmlName:"pedPop" maxProp:(dataPair name:#pedPop class:float),
		dataPair xmlName:"procCullImmune" maxProp:(dataPair name:#procCullImmune class:booleanClass)
	),
	
	Public 
	
	-- Text/Surface-definition xmls are stored here:
	CollSetXmlPath = if (not gRsIsOutsource) then (RsConfigGetNetworkDir() + "/collisionSet/") else (RsConfigGetStreamDir core:True + "/collisionSetXml/"),
	
	-- Xmls are cached locally to here:
	CollSetCachePath = (RsConfigGetStreamDir core:True + "/collisionSet/"),
	
	NetworkErrorShown = False,
	
	localDataName, m_filelocalXml, 
	m_FileGlobalXml = "global.xml",
	DefaultDataName = "unknown",
	DefaultXmlPath = (DefaultDataName + ".xml"),
	
	-- Set up values on struct-init:
	on Create do 
	(
		-- Get valid surface-type names: (unused/inappropriate names are filtered out)
		local validSurfaceMats = for item in (RsCollMatDef.LoadCollisionEntries Filtered:True) collect (ToUpper item.name)
		
		-- Add non-game blank-surfacetype: (i.e. non-collider)
		Append validSurfaceMats RsBlankCollName
		
		-- Generate Xpath-match string for finding xml elements with valid surface-names
		local surfaceMatchStr = this.XmlMakeAttribMatchString "material" validSurfaceMats
		
		-- This string will be added to texture-name searches
		_validSurfacesMatchStr = surfaceMatchStr
	),
	
	-- Returns the Collision Setter rollout, if open
	fn GetCollisionSetter = 
	(
		local theTool = ::RsCollisionSetRoll
		if (IsKindOf theTool RolloutClass) and (theTool.open) then 
			return theTool
		else 
			return Undefined
	),
	
	-- Accessor-functions for private values:
	fn GetXferInfo = (return XferInfo),
	fn GetFindTexNum TexName = (FindItem _foundTexMapNames (ToLower texName)),
	
	-- Set up paths for current file:
	fn SetupPaths Objs:(GetCurrentSelection()) = 
	(
		local PrevLocalDataName = LocalDataName
		
		-- Set the default LocalDataName: ("unknown")
		LocalDataName = DefaultDataName
		
		-- Get count of objects' containers:
		local ObjConts = MakeUniqueArray (for Obj in Objs collect (RsGetObjContainer Obj))
		
		-- Only set LocalDataName if objs are all in same container, or are all uncontainered:
		if (ObjConts.Count == 1) do 
		(
			local Cont = ObjConts[1]
			
			if (isKindOf Cont Container) then 
			(
				-- Set 'LocalDataName' to container-name:
				LocalDataName = (ToLower (Cont.Name))
			)
			else 
			(
				-- Set 'LocalDataName' to Maxfilename, if object(s) is uncontainered:
				if (maxfilename != "") do 
				(
					LocalDataName = (ToLower (GetFilenameFile maxfilename))
				)
			)
		)
		
		-- Clear found-texmap arrays if 'LocalDataName' has changed:
		--	(don't bother doing this if objs list is empty)
		if (objs.count != 0) and (localDataName != prevLocalDataName) do 
		(
			for arrayName in _localDataArrayNames do 
			(
				(GetProperty this arrayName).Count = 0
			)
		)
		
		-- Set xml-path where object's data will be saved to (for texturenames that aren't in global.xml)
		m_FileLocalXml = (LocalDataName + ".xml")
		
		return m_FileLocalXml
	),
	
	-------------------------------------------------------------------------------------
	-- LocalCacheSync:
	--	Ensures that the local xml-file cache matches the files on the server
	-------------------------------------------------------------------------------------
	fn LocalCacheSync = 
	(
		-- Skip processing if we've already hit a network-error:
		if NetworkErrorShown do 
		(
			return False
		)
		
		PushPrompt "Checking for Xml changes on network..."
		
		-- Check to see if xml-path exists:
		if (not doesFileExist CollSetXmlPath) do 
		(
			if (gRsIsOutsource) then
			(
				-- Generate fresh (local) folder for Outsource tools:
				makedir CollSetXmlPath
			)
			else
			(
				-- Disable this function if we were unable to access remote folder:
				if (not NetworkErrorShown) do 
				(
					messageBox ("Network-path not found:\n" + CollSetXmlPath + "\n\nUsing local cache instead.  Surface-editing is disabled.") title:"Collision Setter: Network fail"
					NetworkErrorShown = True
				)
			)
			
			PopPrompt()
			return False
		)
		
		local notFirstRun = doesFileExist collSetCachePath
		makeDir collSetCachePath
		
		-- Checking dir-info via dotNet is much quicker than Max's file-time checking:
		local cacheDirInfo = dotNetObject "system.IO.DirectoryInfo" CollSetCachePath
		local networkDirInfo = dotNetObject "system.IO.DirectoryInfo" CollSetXmlPath
		
		local cacheFilePaths = #()
		local cacheFileNames = #()
		local cacheFileTimes = #()
		
		for fileInfo in cacheDirInfo.getfileSysteminfos() do 
		(
			append cacheFilePaths fileInfo.fullname
			append cacheFileNames (toLower fileInfo.name)
			append cacheFileTimes fileInfo.LastWriteTime.ticks
		)
	
		local deleteFiles = (for n = 1 to cacheFilePaths.count collect n) as bitArray
			
		local copyFiles = #()
			
		local filename, findName, findNum, copyName
		for fileInfo in networkDirInfo.getfileSysteminfos() do 
		(
			findName = toLower fileInfo.name
			findNum = findItem cacheFileNames findName
			
			if (findNum == 0) then 
			(
				append copyFiles (DataPair RemotePath:fileInfo.fullname LocalPath:(RsMakeSafeSlashes (collSetCachePath + fileInfo.name)))
			)
			else 
			(
				copyName = cacheFilePaths[findNum]
				
				-- Copy different files over from server:
				if fileInfo.LastWriteTime.ticks != cacheFileTimes[findNum] then 
				(
					append copyFiles (DataPair RemotePath:fileInfo.fullname LocalPath:copyName)
				)
				else 
				(
					deleteFiles[findNum] = false
				)
			)
		)

		-- Remove files that weren't found on server:
		local deleteFiles = for fileNum = deleteFiles do 
		(
			SetFileAttribute CacheFilePaths[fileNum] #readOnly false
			(dotNetClass "System.IO.File").Delete CacheFilePaths[fileNum]
		)
		
		local TimeStart = Timestamp()
		
		-- Copy files that were listed for transfer:
		if (copyFiles.count != 0) do 
		(
			local PromptMsg = if NotFirstRun then "Updating local Xml-cache" else "Building local xml-cache" 
			PromptMsg += (" (copying " + (CopyFiles.Count as string) + " files)")
			
			-- Copy files from server:
			for n = 1 to copyFiles.count while (not Keyboard.EscPressed) do 
			(
				-- Update statusprompt-progressbar:
				ReplacePrompt (RsProgressString PromptMsg (1.0 * n / CopyFiles.Count))
				
				local CopyItem = CopyFiles[n]
				(dotNetClass "System.IO.File").Copy CopyItem.RemotePath CopyItem.LocalPath True
				--format "Copying: %\n" (CopyItem as string)
			)
		)
		
		PopPrompt()
		
		--format "[Cache-sync took: % seconds]\n" (0.001 * (Timestamp() - TimeStart))
		return OK
	),
	------------------------------------------------------------------
	-- PullRemoteFileChanges:
	--	Update locally-cached version of a specific file:
	------------------------------------------------------------------
	fn PullRemoteFileChanges Filename = 
	(
		PushPrompt "Pulling XML changes from server..."
		Filename = (FilenameFromPath Filename)		
		
		local LocalPath = (CollSetCachePath + Filename)
		local RemotePath = (CollSetXmlPath + Filename)
		
		-- Get file-info: (quicker than Max methods)
		PushPrompt "Checking file sync state..."
		local LocalFileInfo = (dotNetObject "System.IO.FileInfo" LocalPath)
		local RemoteFileInfo = (dotNetObject "System.IO.FileInfo" RemotePath)
		PopPrompt()
		
		if (RemoteFileInfo.Exists) then 
		(
			-- Overwrite local copy with remote version if times are different (or local doesn't exist)
			if (not LocalFileInfo.LastWriteTime.Equals RemoteFileInfo.LastWriteTime) do 
			(
				(dotNetClass "System.IO.File").Copy RemotePath LocalPath True
				SetFileAttribute LocalPath #readOnly false
			)
		)
		else 
		(
			-- Delete local copy if remote one doesn't exist:
			if (LocalFileInfo.Exists) do 
			(
				(dotNetClass "System.IO.File").Delete LocalPath
			)
		)
		
		PopPrompt()
		return OK
	),
	------------------------------------------------------------------
	-- PushLocalFileChanges:
	--	Push changed local version of file to server:
	------------------------------------------------------------------
	fn PushLocalFileChanges Filename = 
	(
		PushPrompt "Pushing XML changes to server..."
		Filename = (FilenameFromPath Filename)
		
		local LocalPath = (CollSetCachePath + Filename)
		local RemotePath = (CollSetXmlPath + Filename)
		format "Copy: % -> %\n" LocalPath RemotePath
		
		-- Get file-info: (quicker than Max methods)
		PushPrompt "Checking file sync state..."
		local LocalFileInfo = (dotNetObject "System.IO.FileInfo" LocalPath)
		local RemoteFileInfo = (dotNetObject "System.IO.FileInfo" RemotePath)
		PopPrompt()
		
		if (LocalFileInfo.Exists) then 
		(
			-- Is local version empty for some reason?
			if (LocalFileInfo.Length == 0) then 
			(
				-- Fix by deleting, and re-syncing to remote version!
				(dotNetClass "System.IO.File").Delete LocalPath
				PullRemoteFileChanges Filename
			)
			else 
			(
				-- Overwrite server copy with local version if times are different, or local is missing:
				if (not LocalFileInfo.LastWriteTime.Equals RemoteFileInfo.LastWriteTime) do 
				(
					(dotNetClass "System.IO.File").Copy LocalPath RemotePath True
				)
			)
		)
		else 
		(
			-- Delete remote version if local one has been removed:
			if (RemoteFileInfo.Exists) do 
			(
				(dotNetClass "System.IO.File").Delete RemotePath
			)
		)
		
		PopPrompt()
		
		return OK
	),
	
	-- Build string to perform case-insensitive search for nodes with certain attribute-names
	fn XmlMakeAttribMatchString attribName findNames ignoreCase:False = 
	(
		-- Convert to array if searching for single string
		if (not IsKindOf findNames Array) do 
			texNames = #(findNames)
		
		local selectStr = StringStream ""
		
		for idx = 1 to findNames.count do 
		(
			-- Add pipe between search-items
			if (idx != 1) do 
				Format " or " to:selectStr
			
			-- Add search-query that'll search by attribute
			if ignoreCase then 
			(
				-- Converts everything to lower-case before matching
				local findName = ToLower findNames[idx]
				Format "translate(@%,'ABCDEFGHIJKLMNOPQRSTUVWXYZ','abcdefghijklmnopqrstuvwxyz')='%'" attribName findName to:selectStr
			)
			else
			(
				Format "@%='%'" attribName findNames[idx] to:selectStr
			)
		)
		
		return (selectStr as String)
	),
	
	-- Build string to perform case-insensitive search for multiple texmap-names
	fn XmlMakeTextureMatchString texNames extraSearchStr:"" ignoreCase:False = 
	(
		if (not IsKindOf texNames Array) do 
			texNames = #(texNames)
		
		-- Make matcher-string for texmap-name attributes
		local nameSearchStr = this.XmlMakeAttribMatchString "name" texNames ignoreCase:ignoreCase
		
		local selectStr = StringStream ""
		Format ".//texture[(%)" nameSearchStr to:selectStr
		
		if (extraSearchStr != "") do 
			Format " and (%)" extraSearchStr to:selectStr
		
		Format "]" to:selectStr
		
		return (selectStr as String)
	),
	
	-- Returns list of texmap-names with valid surface-names found in given xml-file
	fn GetXmlFileTexNames xmlPath = 
	(
		-- Quickly search file-contents lists
		local contentsNum = FindItem _xmlFilenames xmlPath
		local fileTime = GetFileModDate xmlPath
		
		-- Invalidate cached data if file has changed
		if (contentsNum != 0) do 
		(
			if (_xmlFileTimes[contentsNum] != fileTime) do 
			(
				DeleteItem _xmlFilenames contentsNum
				DeleteItem _xmlFileTexNames contentsNum
				DeleteItem _xmlFileTimes contentsNum
			)
			
			contentsNum = 0
		)
		
		-- Extract all texture-names from new/updated xml-file, for quick search
		if (contentsNum == 0) then 
		(
			local stream = dotNetObject "System.IO.StreamReader" xmlPath
			local xmlDoc = (DotNetObject dnXmlDocument)
			
			--HACKY FIX
			--read the text stream to check the first char due to some weird perforce issue detailed in url:bugstar:5424665
			--once this is fixed then we should be able to load the xml from file path directly
			--currently it seems some xml have a null char at the start of the document
			--so here check for that and rebuild a clean string to read the xml from if necessary
			local streamStr = stream.ReadToEnd()
			if (streamStr[1] != "<") then
			(
				local cleanStr = substring streamStr 2 -1
				
				xmlDoc.LoadXml cleanStr
			)
			else
			(
				xmlDoc.Load xmlPath
			)
			stream.Dispose()
			
			if (xmlDoc.childNodes.count == 0) do 
				throw ("Failed to open xml: " + xmlPath)
			
			-- This xpath collects the 'name' attributes for all texture-elements that have known 'material' values
			local searchStr = (".//texture[" + _validSurfacesMatchStr + "]/@name")
			local texNameAttrs = xmlDoc.SelectNodes searchStr
			
			local texNames = #()
			for idx = 0 to (texNameAttrs.count - 1) do 
			(
				local texNameAttr = texNameAttrs.Item idx
				local getName = texNameAttr.value
				
				-- Collect lower-case texturenames
				--	Warn if non-lowercase names were found
				if (getName != ToLower getName) then 
					Format "WARNING: Non-lowercase texmap-name found: '%' (in %)\n" getName xmlPath
				else 
					Append texNames getName
			)
			
			-- Cache data for later searches
			Append _xmlFilenames xmlPath
			Append _xmlFileTimes fileTime
			Append _xmlFileTexNames texNames
		)
		else 
		(
			-- Retrieve cached data
			local texNames = _xmlFileTexNames[contentsNum]
		)
		
		return texNames
	),
	
	-- Returns list of texmap-names with valid surface-names found in given xml-file
	fn GetXmlFileTexNames xmlPath = 
	(
		-- Quickly search file-contents lists
		local contentsNum = FindItem _xmlFilenames xmlPath
		local fileTime = GetFileModDate xmlPath
		
		-- Invalidate cached data if file has changed
		if (contentsNum != 0) do 
		(
			if (_xmlFileTimes[contentsNum] != fileTime) do 
			(
				DeleteItem _xmlFilenames contentsNum
				DeleteItem _xmlFileTexNames contentsNum
				DeleteItem _xmlFileTimes contentsNum
			)
			
			contentsNum = 0
		)
		
		-- Extract all texture-names from new/updated xml-file, for quick search
		if (contentsNum == 0) then 
		(
			local stream = dotNetObject "System.IO.StreamReader" xmlPath
			local xmlDoc = (DotNetObject dnXmlDocument)
			
			--HACKY FIX
			--read the text stream to check the first char due to some weird perforce issue detailed in url:bugstar:5424665
			--once this is fixed then we should be able to load the xml from file path directly
			--currently it seems some xml have a null char at the start of the document
			--so here check for that and rebuild a clean string to read the xml from if necessary
			local streamStr = stream.ReadToEnd()
			if (streamStr[1] != "<") then
			(
				local cleanStr = substring streamStr 2 -1
				
				xmlDoc.LoadXml cleanStr
			)
			else
			(
				xmlDoc.Load xmlPath
			)
			stream.Dispose()
			
			if (xmlDoc.childNodes.count == 0) do 
				throw ("Failed to open xml: " + xmlPath)
			
			-- This xpath collects the 'name' attributes for all texture-elements that have known 'material' values
			local searchStr = (".//texture[" + _validSurfacesMatchStr + "]/@name")
			local texNameAttrs = xmlDoc.SelectNodes searchStr
			
			local texNames = #()
			for idx = 0 to (texNameAttrs.count - 1) do 
			(
				local texNameAttr = texNameAttrs.Item idx
				local getName = texNameAttr.value
				
				-- Collect lower-case texturenames
				--	Warn if non-lowercase names were found
				if (getName != ToLower getName) then 
					Format "WARNING: Non-lowercase texmap-name found: '%' (in %)\n" getName xmlPath
				else 
					Append texNames getName
			)
			
			-- Cache data for later searches
			Append _xmlFilenames xmlPath
			Append _xmlFileTimes fileTime
			Append _xmlFileTexNames texNames
		)
		else 
		(
			-- Retrieve cached data
			local texNames = _xmlFileTexNames[contentsNum]
		)
		
		return texNames
	),
	
	------------------------------------------------------------------
	-- GetTextureElements:
	--	Returns xml-elements of texNames found in xml
	------------------------------------------------------------------
	fn GetTextureElements texNames xmlFilename texElems: toFind: = 
	(
		-- We assume that all texnames are lowercase in xmls
		texNames = for texName in texNames collect (ToLower texName)
		
		-- Create blank return-lists if unsupplied:
		if (texElems == unsupplied) do 
			texElems = for item in texNames collect undefined
		
		if (toFind == unsupplied) do 
			toFind = (for n = 1 to texNames.count collect n) as bitarray
		
		local xmlPath = RsMakeBackSlashes (collSetCachePath + xmlFilename)
		
		if (toFind.numberSet == 0) or (not DoesFileExist XmlPath) do 
			return texElems
		
		-- Update Collision Setter if open
		local collSetRoll = this.GetCollisionSetter()
		if (collSetRoll != Undefined) do 
			collSetRoll.lblStatus.text = ("Reading: " + xmlFilename)
		
		-- Get texmap-names from this xml file
		local fileTexNames = this.GetXmlFileTexNames xmlPath
		
		-- Find searched-for texmaps in name-list for this file
		local foundInFile = #{}
		local foundTexNames = #()
		for texNum = toFind do 
		(
			local texName = texNames[texNum]
			if (FindItem fileTexNames texName) != 0 do 
			(
				foundInFile[texNum] = True
				Append foundTexNames texName
			)
		)
		
		-- If textures are mentioned in file, do a proper xml-load:
		if (foundInFile.numberSet != 0) do 
		(
			-- Get file's modified-date, for later comparison
			local fileTime = GetFileModDate xmlPath
			
			local loadDoc = XmlDocument()	
			loadDoc.Init()
			loadDoc.Load xmlPath
			local xmlDoc = loadDoc.document
			
			if (xmlDoc.childNodes.count == 0) do 
				throw ("Failed to open xml: " + xmlPath)
			
			-- Find all xml-nodes whose Name attribute matches any of the requested texnames
			--	'_validSurfacesMatchStr' only matches elements with valid collision-material names
			local selectString = this.XmlMakeTextureMatchString foundTexNames extraSearchStr:_validSurfacesMatchStr
			
			-- Find matching texture-nodes
			local foundNodes = xmlDoc.SelectNodes selectString
			
			for idx = 0 to (foundNodes.count - 1) do
			(
				-- Get texture->collision xml-element
				local texXmlElem = foundNodes.ItemOf[idx]
				
				-- Convert to collision-surface definition
				local surfaceDef = (RsCollSurfaceDef.CreateFromXmlElem texXmlElem)
				--surfaceDef.SetXmlFilename xmlFilename
				
				-- Get element's texname
				--	This will be lower-case, because we've only searched for lowercase names
				local texElemName = surfaceDef.name
				
				-- Work out which of the requested texnames this element corresponds to
				local nameNum = Undefined
				for foundIdx in foundInFile while (nameNum == Undefined) do 
				(
					if (texElemName == texNames[foundIdx]) do 
						nameNum = foundIdx
				)
				
				toFind[nameNum] = False
				texElems[nameNum] = surfaceDef
				
				-- Add/edit found-textures list
				local findNum = (this.GetFindTexNum texElemName)
				if (findNum == 0) do 
				(
					Append _foundTexMapNames texElemName
					findNum = _foundTexMapNames.count
				)
				
				-- These arrays are automatically expanded if findNum is new:
				_foundTexMapElems[findNum] = texElems[nameNum]
				_foundTexMapXMLs[findNum] = xmlFilename
				_foundTexMapXMLtimes[findNum] = fileTime
				
				-- Remove texture-name from missing-textures list:
				findNum = FindItem _missingXMLTexNames (ToLower texElemName)
				if (findNum != 0) do 
					DeleteItem _missingXMLTexNames findNum
			)
		)
		
		return texElems
	),
	
	--------------------------------------------------------------
	-- GetTextureElement:
	--	Returns an xml-element if texName was found in xml
	--------------------------------------------------------------
	fn GetTextureElement texName XmlFilename = 
	(
		return (this.GetTextureElements #(texName) cmlFilename)[1]
	),
	
	--------------------------------------------------------------
	-- GetGlobalTextureNames:
	--	Returns all texturenames listed in global.xml
	--------------------------------------------------------------
	fn GetGlobalTextureNames = 
	(
		local GlobalPath = (CollSetXmlPath + m_fileGlobalXml)
		local GlobalFileInfo = (dotNetObject "System.IO.FileInfo" GlobalPath)
		local FileTime = (GlobalFileInfo.LastWriteTime.ToString())
		
		-- Update 'GlobalTexNames' if it's changed:
		if (_globalFileTime != fileTime) do 
		(
			_globalFileTime = fileTime
			_globalTexNames.count = 0
			
			if (GlobalFileInfo.Exists) do 
			(
				local collMapDoc = XmlDocument()	
				collMapDoc.init()
				collMapDoc.load GlobalPath
				
				local rootElem = collMapDoc.document.DocumentElement
				local childNodeList = rootElem.ChildNodes
				
				-- Collect Global texmap-names:
				_globalTexNames = for i = 0 to (childNodeList.Count - 1) collect 
				(
					ToLower (childNodeList.ItemOf[i].Attributes.ItemOf["name"].value)
				)
			)
		)
		
		return _globalTexNames
	),
	
	--------------------------------------------------------------------------------------------
	-- GetTexListDataFromXML:
	--	Get xml-elements for multiple textures, if they have them:
	--	'DontReadFiles': Don't search xmls for data; rely on previously-loaded data
	--------------------------------------------------------------------------------------------
	fn GetTexListDataFromXML texNamesIn doSetupPaths:True dontReadFiles:False matClicked:False = 
	(
		local timestart = timestamp()
		local cancelled = keyboard.escPressed
		
		if (texNamesIn.count == 0) do (return #())
		
		-- Set default save/load path for selected objects:
		if DoSetupPaths do 
		(
			SetupPaths()
		)
		
		local texNames = for texName in texNamesIn collect (toLower texName)
		local texElems = for texName in texNamesIn collect undefined
		local texElemsToFind = (for n = 1 to texNamesIn.count collect n) as bitarray
		
		local checkedFiles = #()
		
		local PreFoundNonLoadedFiles = #()
		
		-- Make sure network-cache is up-to-date:
		LocalCacheSync()
		
		local collSetRoll = this.GetCollisionSetter()
		
		-- First, see if surface-names have been loaded previously for any of these texture-names:
		if (not cancelled) and (texElemsToFind.numberSet != 0) do 
		(
			for nameNum = texElemsToFind do 
			(
				local FindTexNum = (GetFindTexNum TexNames[nameNum])
				
				if (findTexNum != 0) do 
				(
					-- Use stored texture-element data, if file is still up-to-date:
					if (getFileModDate (collSetCachePath + _foundTexMapXMLs[findTexNum])) == _foundTexMapXMLtimes[findTexNum] do 
					(
						texElems[nameNum] = _foundTexMapElems[findTexNum]
						texElemsToFind[nameNum] = false
						
						-- Update Collision Setter controls, if rollout is supplied:
						--	Only show this if user has clicked on material-list:
						if (matClicked) and (collSetRoll != Undefined) do 
						(
							collSetRoll.lblStatus.text = ("Loaded from: " + _foundTexMapXMLs[findTexNum])
							
							-- Set Toggle Global button state appropriately:
							collSetRoll.btnToggleGlobal.checked = (MatchPattern _foundTexMapXMLs[findTexNum] pattern:m_fileglobalXml)
						)
					)
				)
			)
		)
		
		-- If this is set, we'll only provide pre-loaded elements:
		if dontReadFiles do 
		(
			texElemsToFind = #{}
		)
		
		-- Stop searching for texture-entries that we've already determined are missing:
		if (not cancelled) and (texElemsToFind.numberSet != 0) do 
		(
			for nameNum = texElemsToFind do 
			(
				if ((FindItem _missingXMLTexNames texNames[nameNum]) != 0) do 
				(
					texElemsToFind[nameNum] = false
				)
			)
		)
		
		-- Initially search these xmls for unfound texturenames:
		for XmlFilename in #(m_fileglobalXml, m_filelocalXml, DefaultXmlPath) while (not Cancelled) and (TexElemsToFind.NumberSet != 0) do 
		(
			GetTextureElements TexNames XmlFilename TexElems:TexElems ToFind:TexElemsToFind
			append CheckedFiles XmlFilename
			
			-- Has user cancelled load?
			Cancelled = Keyboard.EscPressed
		)
		
		-- Next, look in files where we've previously found matches:
		--	(these are probably more likely to contain matches 
		if (not Cancelled) and (TexElemsToFind.NumberSet != 0) do 
		(
			-- Collect number of times each filename is used:
			local FoundFilenames = #()
			local FoundFileTexCounts = #()
			
			for XmlFilename in _foundTexMapXMLs do
			(
				local findNum = findItem foundFilenames XmlFilename
				if (findNum == 0) do 
				(
					append FoundFilenames XmlFilename
					append FoundFileTexCounts (DataPair Filename:XmlFilename TexCount:0)
					FindNum = FoundFilenames.count
				)
				FoundFileTexCounts[findNum].TexCount += 1
			)
			
			-- Re-order list to put files with most-found textures first:
			--	(as these will probably be more likely to list other related textures)
			fn sortByTexCount v1 v2 = 
			(
				v2.TexCount - v1.TexCount
			)
			qsort foundFileTexCounts sortByTexCount
			
			for Item in FoundFileTexCounts while (not (cancelled = keyboard.escPressed)) do
			(
				local XmlFilename = Item.Filename
				GetTextureElements texNames XmlFilename texElems:texElems toFind:texElemsToFind
				append checkedFiles XmlFilename
			)
		)
		
		-- Otherwise, check through the rest of the xml-files, just in case:
		if (not Cancelled) and (TexElemsToFind.NumberSet != 0) do 
		(
			-- Filter out pre-searched files:
			local collSetFiles = for filename in getfiles (CollSetXmlPath + "*.xml") where (findItem checkedFiles (filenameFromPath filename) == 0) collect (filenameFromPath filename)
			
			-- Put shorter filenames at start of list, they're more likely to be useful.
			-- Sorts same-length names alphabetically
			fn sortByLength v1 v2 = 
			(
				case of 
				(
					(v1.count > v2.count):1
					(v1.count < v2.count):-1
					default:(stricmp v1 v2)
				)
			)
			qsort collSetFiles sortByLength
			
			local collSetFilesReordered = #()
			
			-- If the 'LocalDataName' matches the usual GTA5 container-naming convention, 
			-- we can order the file-list to search related containers first:
			if (matchPattern LocalDataName pattern:"???_*") then 
			(
				local sameSubAreaFiles = #()
				local sameAreaFiles = #()
				local otherFiles = #()
				
				local subAreaPattern = (substring LocalDataName 1 3) + "_*"
				local areaPattern = (substring LocalDataName 1 2) + "?_*"
				
				for filename in collSetFiles do 
				(
					local filenameFile = getFilenameFile filename
					case of 
					(
						(matchPattern filenameFile pattern:subAreaPattern):(append sameSubAreaFiles filename)
						(matchPattern filenameFile pattern:areaPattern):(append sameAreaFiles filename)
						default:(append otherFiles filename)
					)
				)
				
				join collSetFilesReordered sameSubAreaFiles
				join collSetFilesReordered sameAreaFiles
				join collSetFilesReordered otherFiles
			)
			else 
			(
				join collSetFilesReordered collSetFiles
			)

			for XmlPath in collSetFilesReordered while (not (cancelled = keyboard.escPressed)) and (texElemsToFind.numberSet != 0) do
			(
				local countWas = texElemsToFind.numberSet
				GetTextureElements texNames XmlPath texElems:texElems toFind:texElemsToFind
				
				/*
				if (countWas != texElemsToFind.numberSet) do 
				( 	
					format "  Texture: % found in %\n" (texName as string) XmlPath
				)
				*/
			)
			
			if (not cancelled) and (texElemsToFind.numberSet != 0) do
			(
				-- The TexNames weren't found in any xml files, so add them to 
				-- the list so we don't try to search everything  for then again:
				for nameNum = texElemsToFind do 
				(
					AppendIfUnique _missingXMLTexNames texNames[nameNum]
					
					-- Remove texturename from found-textures list, if it was found previously:
					local FindNum = (this.GetFindTexNum TexNames[nameNum])
					if (findNum != 0) then 
					(
						DeleteItem _foundTexMapNames findNum
						DeleteItem _foundTexMapXMLs findNum
						DeleteItem _foundTexMapElems findNum
						DeleteItem _foundTexMapXMLtimes findNum
					)
				)
			)
		)
		--format "[GetTexListDataFromXML took: % seconds] %\n" (0.001 * (Timestamp() - TimeStart)) (texNamesIn as string)
		
		-- Return list of texture-elements:
		return TexElems
	),
	
	--------------------------------------------------------------
	-- GetTexDataFromXML:
	--	Get a texture's xml-element, if it exists:
	--------------------------------------------------------------
	fn GetTexDataFromXML texName DoSetupPaths:True dontReadFiles:false matClicked:false = 
	(
		local TexElems = GetTexListDataFromXML #(texName) DoSetupPaths:DoSetupPaths dontReadFiles:dontReadFiles matClicked:matClicked
		return (TexElems[1])
	),
	
	---------------------------------------------------------------------------------------
	-- GetDiffTexNamesForObjs:
	--	Returns descriptors for diffuse-texmaps used on list of objects.
	---------------------------------------------------------------------------------------
	fn GetDiffTexInfosForObjs Objs = 
	(
		local TexNames = #()
		local TexInfos = #()
		
		for Obj in Objs do 
		(
			local ObjTexInfos = (gRsMaterials.GetObjTexData Obj)
			
			for TexInfo in ObjTexInfos where TexInfo.isDiffuse do 
			(
				-- Don't collect multiple texmap-descriptors for same texmap-name:
				if (AppendIfUnique TexNames (ToLower TexInfo.TexName)) do 
				(
					append TexInfos TexInfo
				)
			)
		)
		
		return TexInfos
	),
	
	---------------------------------------------------------------------------------------
	-- GetDiffTexNamesForObjs:
	--	Returns  list of diffuse-texturenames used on list of objects.
	---------------------------------------------------------------------------------------
	fn GetDiffTexNamesForObjs Objs = 
	(
		local DiffTexInfos = (GetDiffTexInfosForObjs Objs)
		local TexNames = (for TexInfo in DiffTexInfos collect TexInfo.TexName)
		return TexNames
	),
	
	---------------------------------------------------------------------------------------
	-- LoadTexToCollDataForObjTexs:
	-- 	Make sure texmap-to-surface info has been loaded for Obj's materials
	---------------------------------------------------------------------------------------
	fn LoadTexToCollDataForObjTexs obj = 
	(
		PushPrompt ("Loading texture/collision-surface data for " + Obj.Name)
		
		-- Setup appropriate paths for this object, for use by xml-searcher:
		SetupPaths Objs:#(Obj)
		
		-- Get diffuse-texture names used on object:
		local TexNames = (GetDiffTexNamesForObjs #(Obj))

		-- Load data for listed texnames:
		if (TexNames.Count != 0) do 
		(
			GetTexListDataFromXML texNames doSetupPaths:False
		)
		
		PopPrompt()
		
		return OK
	),
	
	------------------------------------------------------------------------------
	-- GetObjFaceData:
	--	Provides the surface-info required by create/assign tools
	--	GetPos: Optionally gets face-position data, for mesh-matching
	--	AsMesh: Processes poly objects as converted-to-mesh objects:
	------------------------------------------------------------------------------
	fn GetObjFaceData Obj GetPos:False AsMesh:False JustSelFaces:False = 
	(
		-- Garbage-collect...
		PushPrompt "Garbage collection..."
		gc light:true
		(dotnetclass "system.gc").collect()
		PopPrompt()
		
		local timestart = timestamp()
		
		-- Data-struct for collecting object's texture-to-surface data-arrays:
		struct ObjFaceDataStruct 
		(
			HasTerrain = false, 
		
			ColSurfaceNames = #(),
			ColSurfaceFlags = #(),
			ColSurfacePops = #(),
			ColSurfaceProcCullImmune = #(),
			ColSurfaceFaces = #()
		)
		local OutData = ObjFaceDataStruct()
		
		-- Data-struct for collecting per-face data:
		struct faceDat 
		(
			num, 
			colSurfaceNum = 0,
			pos, 
			matchedFace
		)
		
		-- Find geometry-class:
		local ObjOp = (RsMeshPolyOp Obj)
		
		-- Geometry we'll be processing:
		--	(Needs to be matched to calling functions, as PolyOp/MeshOp will provide different facenums)
		local ReadObj = Obj
		
		-- Get copy of non-MeshOp's mesh-value for AsMesh:
		if (AsMesh) and (ObjOp != MeshOp) do 
		(
			ReadObj = (Copy Obj.Mesh)
			ObjOp = MeshOp
		)
		
		-- Get geometry-commands to be used on object:
		local ObjGetFaceCenter = ObjOp.GetFaceCenter
		local ObjGetFaceMatID = RsGetFaceMatIDFunc ReadObj
		
		local NumFaces = (GetNumFaces ReadObj)
		
		-- Get list of faces that we'll pay attention to:
		local UseFaces = #{}
		if JustSelFaces then 
		(
			-- Just selected faces:
			UseFaces = (GetFaceSelection ReadObj)
		)
		else 
		(
			-- All object's faces:
			UseFaces.Count = NumFaces
			UseFaces = (-UseFaces)
		)
		
		-- Make sure data has been preloaded for object's materials:
		LoadTexToCollDataForObjTexs obj
		
		-- Used to find previously-found surface-types:
		local colSurfaceHashes = #()
		
		-- Store list of already-found texture-data by matID and texturename:
		local matIDtextureList = #()
		local texElemList = #()
		local texElemHashList = #()
		local deleteMatIds = #{}
		
		-- List of faces that will be marked as blank, for deletion in collision:
		--	Faces with _BLANK collision-material (i.e. decals) will be appended to this.
		local removeFaces = for FaceNum in (-UseFaces) collect (FaceDat Num:FaceNum)
		
		local defaultElemHash = getHashValue (RsCollSurfaceDef() as string) 1
		
		local waterElem = "WATER"
		local waterElemHash = getHashValue waterElem 1
	
		local ObjMat = Obj.Material
		local hasMultiMat = isKindOf ObjMat multiMaterial
		local matCount = if hasMultiMat then ObjMat.NumSubs else 1
		
		-- Collect terrain-material face-info for object, and generate lookup-list:
		local TerrainMatInfoList = gRsTerrainHelpers.GetDominantFaceTexInfo ReadObj Material:ObjMat EscToAbort:True
		
		-- Skip further processing if 'GetDominantFaceTexInfo' was cancelled:
		local ProgressContinue = (isKindOf TerrainMatInfoList Array)
		
		-- Only extract terrain-materials/faces if terrain-processor returned an array:
		local TerrainMats, TerrainFaces
		local HasTerrain = False
		if (ProgressContinue) do 
		(
			-- Does this object use terrain-materials?
			HasTerrain = (TerrainMatInfoList.Count != 0)
			OutData.HasTerrain = HasTerrain
			
			if HasTerrain do 
			(
				-- Get terrain-materials used
				TerrainMats = for MatInfo in TerrainMatInfoList collect MatInfo.TerrainMat
				
				-- Get list of terrain-faces:
				TerrainFaces = #{}
				TerrainFaces.Count = NumFaces
				for MatInfo in TerrainMatInfoList do (TerrainFaces += MatInfo.GetMatFaces())
			)
		)
		
		local PromptMsg = "Processing Face-Data... [Esc to Cancel]"
		PushPrompt (RsProgressString PromptMsg 0)
		local ProgCount = 0
		local ProgMax = UseFaces.NumberSet
		local PromptUpdateInterval = (ProgMax / 21)
		
		local collSetRoll = this.GetCollisionSetter()
		
		for FaceNum in UseFaces while ProgressContinue and (progressContinue = not keyboard.escPressed) do 
		(
			-- Update progressbars every so often:
			ProgCount += 1
			if ((Mod ProgCount PromptUpdateInterval) == 0) do 
			(
				ReplacePrompt (RsProgressString PromptMsg (1.0 * ProgCount / ProgMax))
					
				-- Update progressbar-control if rollout is supplied:
				if (collSetRoll != Undefined) do 
				(
					collSetRoll.subProgBar.value = (100.0 * progCount / progMax)
				)
			)
			
			-- Get face's matId:
			local MatID = ObjGetFaceMatID ReadObj FaceNum
			
			-- Deal with matIDs that are higher than the material-count:
			if (matID > matCount) do 
			(
				matID = (mod matID matCount) as integer
				if (matID == 0) do (matID = matCount)
			)
			
			-- Get material shown by this face's MatId:
			local SubMat = RsGetSubmatByMatId ObjMat MatID
			local ShaderName = if (isKindOf SubMat Rage_Shader) then (RstGetShadername SubMat) else ""
			
			local collName = undefined
			local texElem = undefined
			local texElemHash = 0
			
			-- Ignore MatIds that are on the delete-list:
			if (not deleteMatIds[matID]) do 
			(
				-- Add decal-materials to delete-list:
				if (matchPattern shaderName pattern:"*decal*") then 
				(
					deleteMatIds[matID] = true
				)
				else 
				(
					-- Faces using terrain/water shaders will get special treatment:
					local isTerrainMat = (HasTerrain and TerrainFaces[FaceNum])
					local isWaterMat = (matchPattern shaderName pattern:"*water*")
					
					local TexName, idxFound
					
					if isTerrainMat then  
					(
						-- Get submaterial's TerrainMats-list index:
						local TerrainIdx = (FindItem TerrainMats SubMat)
						
						-- Get face's TexName from material's TerrainMatInfo:
						local TerrainMatInfo = TerrainMatInfoList[TerrainIdx]
						if (TerrainMatInfo != undefined) do 
						(
							local DiffuseFaces = TerrainMatInfo.GetDiffuseFaces()
							
							-- Find face-list that include this facenum:
							local DiffuseIdx, DiffusePath
							for ThisDiffIdx = 1 to DiffuseFaces.Count while (DiffuseIdx == undefined) do 
							(
								-- Is the facenum on this list?
								if DiffuseFaces[ThisDiffIdx][FaceNum] do 
								(
									DiffuseIdx = ThisDiffIdx
									DiffusePath = TerrainMatInfo.DiffuseTexPaths[ThisDiffIdx]
								)
							)
							
							-- Get TexName for face's dominant diffuse-texture:
							if (DiffusePath != undefined) do 
							(
								TexName = ToLower (GetFilenameFile DiffusePath)
							)
						)
						
						-- Terrain-data is looked-up by TexName:
						idxFound = (FindItem matIDtextureList TexName)
					)
					else 
					(
						-- Non-terrain surface-data is looked-up by matID:
						idxFound = (FindItem matIDtextureList MatID)
					)
					
					-- Generate/find appropriate TexElem for this face's material
					--	(unless it has a terrain-shader whose dominant texture has an undefined filename)
					if (not isTerrainMat) or (TexName != undefined) do 
					(
						-- Get previously-found TexElem data if MatId/terrain-texname was found in lookup-list:
						if (idxFound != 0) then 
						(
							-- Get previously-found TexElem for this TexName/matid:
							texElem = texElemList[idxFound]
							
							-- Get hash previously generated for this TexElem:
							if (texElem != undefined) do 
							(
								texElemHash = texElemHashList[idxFound]
							)
						)
						else 
						(
							local DontReadFiles = False
							
							-- Get TexName for MatId:
							--	(not required for Terrain materials)
							if (TexName == undefined) do 
							(
								-- Get submaterial that'll be applied to object for this MatId:
								local ThisMat = (RsGetSubmatByMatId ObjMat MatID)
							
								-- Generate material-descriptor, with texmaps:
								local MatInfo = RsMaterialItem.DescribeMat ThisMat GetTexMaps:True
							
								-- Collect names and bitmaptextures for material's texmaps:
								if (MatInfo != undefined) and (MatInfo.TexMaps.Count != 0) do 
								(
									-- Get material's first texname:
									TexName = MatInfo.TexMaps[1].TexName
								)
							)
							
							-- Get texture-to-surface info for this texname:
							if (TexName != undefined) do 
							(
								-- Don't read xml-files, as this should've been done earlier:
								TexElem = GetTexDataFromXML TexName DontReadFiles:True DoSetupPaths:False
								
								-- Generate default-values struct if surface wasn't found for texname:
								if (TexElem == undefined) do 
								(
									-- This will have the default 'Material' surface-values:
									TexElem = (RsCollSurfaceDef Name:TexName MatID:MatID PedPop:PedPop)
									
									-- Override default surface-material for textures from water-shaders:
									--	(I'm not sure if any water-shaders actually have texturemaps, but just in case...)
									if isWaterMat do 
									(
										TexElem.Material = "WATER"
									)
								)
							)
							
							-- Create hash of non-name surface-details, for quick comparison:
							if (texElem != undefined) do 
							(
								local hashElem = copy texElem
								hashElem.name = ""
								texElemHash = getHashValue (hashElem as string) 1
							)

							-- Non-terrain data can be looked-up by matID:
							if not isTerrainMat do 
							(
								append matIDtextureList matID
								append texElemList texElem
								append texElemHashList texElemHash
							)
							
							-- Terrain-data is looked-up by TexName:
							if (findItem matIDtextureList TexName == 0) do 
							(
								append matIDtextureList TexName
								append texElemList texElem
								append texElemHashList texElemHash
							)
						) 
					)
					
					-- Undefined texture-surfaces are set to defaults:
					if (TexElem == undefined) do 
					(
						-- 'material' will be "DEFAULT" by default...
						texElem = (RsCollSurfaceDef name:TexName)
						
						if isWaterMat then 
						(
							-- Set default water-shader surface-material:
							texElem.Material = "WATER"
							texElemHash = waterElemHash
						)
						else 
						(							
							texElemHash = defaultElemHash
						)
					)
					
					collName = texElem.Material
				)
			)
			
			-- Create info-struct for this face:
			local FaceInfo = FaceDat num:faceNum
			
			-- Blank surfaces are marked for deletion:
			if (deleteMatIds[matID]) or (collName == RsBlankCollName) then 
			(
				append removeFaces faceInfo
			)
			else 
			(
				-- This is only counted as being a previously-found surface if the hash matches:
				local idxFound = finditem colSurfaceHashes texElemHash
				
				-- Add new index to arrays if this is a new surface-type for this object:
				if (idxFound == 0) do
				(
					-- List of surface-hashes, used for searching:
					append colSurfaceHashes texElemHash
					
					-- Surface-definition: Name:
					append outData.colSurfaceNames collName
					-- Surface-definition: Flags:
					append outData.colSurfaceFlags texElem.flags
					-- Surface-definition: Ped-population:
					append outData.colSurfacePops texElem.pedPop
					-- Surface-definition: Procedural-Cull Immune:
					append outData.colSurfaceProcCullImmune texElem.procCullImmune
					-- Surface-definition: Faces used by this surface-definition:
					append outData.colSurfaceFaces #()
					
					idxFound = outData.colSurfaceNames.count
				)
				
				-- Add info-struct for this face to matching index:
				append outData.colSurfaceFaces[idxFound] faceInfo
				
				-- Set face-specific data:
				FaceInfo.ColSurfaceNum = idxFound
			)
			
			-- Generate face's position-info: (used by Collision Reassign tool)
			if GetPos do 
			(
				-- Find centre of face:
				FaceInfo.Pos = ObjGetFaceCenter ReadObj FaceNum Node:Obj
			)
		)
		PopPrompt()
		
		-- Add unset faces to end of surface-faces list:
		append outData.colSurfaceFaces removeFaces
		
		format "[Face-data collection took: % seconds] %\n" (0.001 * (Timestamp() - TimeStart)) Obj.Name
			
		return if ProgressContinue then OutData else False
	),
	
	--------------------------------------------------------------
	-- Add/edit xml texture-element:
	--------------------------------------------------------------
	fn SetDataSettingXML texElemIn isglobal:false = 
	(
		SetWaitCursor()
		
		local filename = if isglobal then m_fileGlobalXml else m_fileLocalXml
		
		-- We'll edit the local copy:
		local PathXml = (collSetCachePath + filename)
		
		-- Make sure local file is in sync with remote file's state:
		PullRemoteFileChanges Filename
		
		local collMapDoc = XmlDocument()	
		collMapDoc.init()
		
		local FileExists = DoesFileExist PathXml
		
		-- Check for zero-size local file... this is bad, delete it!
		if FileExists and ((GetFileSize PathXml) == 0) do 
		(
			(dotNetClass "System.IO.File").Delete PathXml
			FileExists = False
		)
		
		local PromptText
		
		-- Load existing xml, or create new document:
		if FileExists then 
		(
			PromptText = "Generating file: "
			collMapDoc.load pathXml
		)
		else 
		(
			PromptText = "Editing file: "
			collMapXmlRoot = collMapDoc.createelement("textures")
			collMapDoc.document.AppendChild collMapXmlRoot
		)
		
		PushPrompt (PromptText + Filename)
		
		local rootElem = collMapDoc.document.DocumentElement
		local childNodeList = rootElem.ChildNodes
		
		local setTexElem = undefined
		
		-- Get existing xml-element:
		for i = 0 to ( childNodeList.Count - 1 ) while (setTexElem == undefined) do
		(
			local TexXmlElem = childNodeList.ItemOf[i]
			local readTexElem = (RsCollSurfaceDef.CreateFromXmlElem TexXmlElem)
			
			-- If xml-element with matching name was found, ensure that it matches texElemIn's values:
			if (readTexElem.name == texElemIn.name) do 
			(
				setTexElem = texXmlElem
			)
		)
		
		-- Create new xml-element, if existing wasn't found:
		if (setTexElem == undefined) do 
		(
			setTexElem = collMapDoc.createElement "texture"
			rootElem.AppendChild setTexElem
		)
		
		-- Write texElemIn's data to xml-element:
		for item in xferInfo do 
		(
			local setVal = (getProperty texElemIn item.maxProp.name) as string			
			setTexElem.setAttribute item.xmlName setVal
		)
		
		--format "Saving change to: %\n" pathXml
		collMapDoc.save pathXml
		
		-- Push changes to server:
		PushLocalFileChanges Filename
		
		PopPrompt()
		SetArrowCursor()
		
		-- Abort updates tool-updates if file-save failed:  ('PushLocalFileChanges' will have deleted file if empty)
		if (not DoesFileExist pathXml) do return False
		
		-- Remove texture-name from missing-textures list:
		local findNum = FindItem _missingXMLTexNames (toLower texElemIn.name)
		if (findNum != 0) do 
			DeleteItem _missingXMLTexNames findNum
		
		-- Add/change texture's filename in path-finder array:
		local FindNum = (GetFindTexNum TexElemIn.Name)
		if (findNum == 0) then 
		(
			Append _foundTexMapNames (ToLower texElemIn.name)
			Append _foundTexMapXMLs filename
			Append _foundTexMapElems texElemIn
			Append _foundTexMapXMLtimes (GetFileModDate pathXml)
		)
		else 
		(
			_foundTexMapXMLs[findNum] = filename
			_foundTexMapElems[findNum] = texElemIn
			_foundTexMapXMLtimes[findNum] = (GetFileModDate pathXml)
		)
		
		return OK
	),
	
	--------------------------------------------------------------
	-- Remove an xml texture-element from a file:
	--------------------------------------------------------------	
	fn DeleteDataSettingXML filename texName = 
	(
		SetWaitCursor()
		
		-- Make sure local file is in sync with remote file's state:
		PullRemoteFileChanges Filename
		
		-- Local filepath:
		local XmlPath = (collSetCachePath + filename)
		
		if (not doesFileExist XmlPath) do 
		(
			SetArrowCursor()
			return false
		)
		
		-- Open local xml-file
		local collMapDoc = XmlDocument()	
		collMapDoc.init()
		collMapDoc.load XmlPath
		
		local rootElem = collMapDoc.document.DocumentElement
		local childNodeList = rootElem.ChildNodes
		
		local KeepLooking = True
		for i = 0 to ( childNodeList.Count - 1 ) while keepLooking do 
		(
			local TexXmlElem = childNodeList.ItemOf[i]
			local TexElem = (RsCollSurfaceDef.CreateFromXmlElem TexXmlElem)
			
			if (TexElem.name == TexName) do 
			(
				collMapDoc.removechild rootElem texXmlElem
				collMapDoc.save XmlPath
				keepLooking = false
			)
		)
		
		-- Nope that filename wasn't found here.  Nothing to do, move along.
		if keepLooking do 
		(
			SetArrowCursor()
			return false
		)
		
		if (childNodeList.Count == 0) do  
		(
			-- Remove file if it's now empty:
			(dotNetClass "System.IO.File").Delete XmlPath
		)
		
		-- Push file-edit/deletion to server:
		this.PushLocalFileChanges Filename
		
		-- Remove texturename from path-search lists:
		local findNum = (this.GetFindTexNum texName)
		if (findNum != 0) do 
		(
			DeleteItem _foundTexMapNames findNum
			DeleteItem _foundTexMapXMLs findNum
			DeleteItem _foundTexMapElems findNum
			DeleteItem _foundTexMapXMLtimes findNum
		)
		
		SetArrowCursor()
		
		return true
	),
	
	--------------------------------------------------------------
	-- Removes a texname's xml texture-element from 
	--	whichever file it was found in:
	--------------------------------------------------------------	
	fn DeleteTexnameData TexName = 
	(
		local FindTexNum = (GetFindTexNum TexName)
				
		if (FindTexNum != 0) do 
		(
			local xmlFilename = _foundTexMapXMLs[findTexNum]

			DeleteDataSettingXML XmlFilename TexName
		)
	),
	
	--------------------------------------------------------------
	-- Can this texturename be found in global.xml?
	--------------------------------------------------------------	
	fn IsGlobalDataSettingXML texName = 
	(
		if ((GetTextureElement TexName m_fileglobalXml Quiet:True) != undefined) then True else False
	),
	
	--------------------------------------------------------------
	-- Move texture-element to/from global.xml
	--------------------------------------------------------------	
	fn ToggleGlobalDataSettingXML texName = 
	(		
		local texElem = GetTexDataFromXML texName
		
		if (texElem != undefined) then 
		(
			local isGlobalNow = IsGlobalDataSettingXML texName
			local deleteFrom = if isGlobalNow then m_fileglobalXml else m_fileLocalXml
		
			if (DeleteDataSettingXML deleteFrom texName == false) do 
			(
				local fileType = if isGlobalNow then "global" else "local"
				format "Failed to delete % node for %\n" fileType texName
			)
			SetDataSettingXML texElem isglobal:(not isGlobalNow)
		)
		else 
		(
			local collSetRoll = this.GetCollisionSetter()
			if (collSetRoll != Undefined) do 
			(
				collSetRoll.btnToggleGlobal.checked = False
			)
		)
	),
	
	------------------------------------------------------------------------------------------------------------
	-- GetSurfacesForTexNames:
	--	Returns list of collision-surface names associated with the given list of texture-names
	--	(TexNames should be lower-case with no path/extension)
	------------------------------------------------------------------------------------------------------------
	fn GetSurfacesForTexNames TexNames = 
	(
		-- Load data for each texname:
		local TexElems = GetTexListDataFromXML TexNames
		
		-- Collect collision-material names:
		local DefaultMat = (RsCollSurfaceDef()).Material
		local ColMatNames = for TexElem in TexElems collect (if (TexElem == undefined) then DefaultMat else TexElem.Material)
			
		return ColMatNames
	),
	
	------------------------------------------------------------------------------------------------------------
	-- GetObjColMatFaces:
	--	Returns collision-materials associated with Obj's texmaps, and the faces each is used on
	--	AsMesh: Forces Poly objects to return trimesh facelists
	------------------------------------------------------------------------------------------------------------
	fn GetObjColMatFaces Obj ColMatNames:#() ColMatFaces:#() AsMesh:False = 
	(
		-- Collect data:
		local ObjFaceData = (gRsTexToColl.GetObjFaceData Obj AsMesh:AsMesh)
		
		-- Abort if previous step was cancelled:
		if (ObjFaceData == False) do return False
		
		local ColSurfNames = ObjFaceData.ColSurfaceNames
		
		-- Get facecount, for initialising array-sizes:
		local FaceCount = Obj.Mesh.NumFaces
		
		-- This array is split up by matname/flags/etc - we'll want to combine lists with same matname:
		for ThisList in ObjFaceData.ColSurfaceFaces do 
		(
			for ThisFace in ThisList do 
			(
				local ColSurfNum = ThisFace.ColSurfaceNum
				
				-- Use '_BLANK' surface-name for to-delete faces:
				--	(i.e. decal-shader faces, which aren't given collision)
				local ColMatName = if (ColSurfNum == 0) then RsBlankCollName else ColSurfNames[ColSurfNum]
				
				-- Get/Add collision-material index:
				local ColMatIdx = FindItem ColMatNames ColMatName
				if (ColMatIdx == 0) do 
				(
					append ColMatNames ColMatName
					append ColMatFaces #{}
					
					ColMatIdx = ColMatNames.Count
					ColMatFaces[ColMatIdx].Count = FaceCount
				)
				
				-- Add face to this collision-material's list:
				ColMatFaces[ColMatIdx][ThisFace.Num] = True
			)
		)
		
		return (DataPair ColMatNames:ColMatNames ColMatFaces:ColMatFaces)
	)
)

-- Instance struct:
gRsTexToColl = RsTexToColl()

-- TEST BITS --
if FALSE do 
(
	local timestart = timestamp()
	
	local SelObj = (GetCurrentSelection())[1]
	--gRsTexToColl.SetupPaths Objs:(GetCurrentSelection())
	--gRsTexToColl.GetTexDataFromXML "rsl_hp_hrt_mud_02"
	--gRsTexToColl.GetTexListDataFromXML #("sis_fl_concrete01a")
	--rsprintstruct (gRsTexToColl.GetObjFaceData SelObj)
	local TexNames = (gRsTexToColl.GetDiffTexNamesForObjs #(SelObj))
	--local TexNames = #("rsl_hp_rockscreehill_1", "rsl_hp_hrt_mud_02", "blah")
	print (TexNames as string)
	
	--print (gRsTexToColl.GetSurfacesForTexNames TexNames)
	local ColMatNames = #()
	local ColMatFaces = #()
	print (gRsTexToColl.GetObjColMatFaces SelObj ColMatNames:ColMatNames ColMatFaces:ColMatFaces)
	print (ColMatNames as string)
	print (ColMatFaces as string)
		
	format "[Took: % seconds]\n" (0.001 * (Timestamp() - TimeStart))
)
