--
-- File:: pipeline/export/ui/ped_ui.ms
-- Description:: Ped Exporter UI
--
-- Author:: Greg Smith
-- Author:: Luke Openshaw <luke.openshaw@rockstarnorth.com>
-- Author:: David Muir <david.muir@rockstarnorth.com>
-- Author:: Marissa Warner-Wu <marissa.warner-wu@rockstarnorth.com>
-- Date:: 5 August 2009 (refactored)
--
-----------------------------------------------------------------------------
-- HISTORY
--
-- 26/4/2005
-- by Greg Smith
-- by Luke Openshaw 
-- by Marissa Warner-Wu
-----------------------------------------------------------------------------

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------
filein "pipeline/export/peds/validation.ms"
filein "pipeline/export/peds/utils.ms"
filein "pipeline/export/peds/ruby_script_generator.ms"
filein "pipeline/export/rb_image.ms"
filein "pipeline/util/cloth.ms"
filein "pipeline/util/rb_script_generator.ms"
filein "rockstar/export/ragebuilder.ms"
filein "rockstar/util/material.ms"
filein "pipeline/util/string.ms"
filein "pipeline/util/file.ms"
filein "pipeline/util/xml.ms"
filein "rockstar/util/nmload.ms"
filein "rockstar/util/collutil.ms"
filein "rockstar/util/anim.ms"

-----------------------------------------------------------------------------
-- Globals
-----------------------------------------------------------------------------
PlayerNamePrefix = "Player*"
CSName = "CS_*"
DefaultXML = "5_Male"

RsTextureList = #()
RsTextureLoad = "targa file (*.tga)|*.tga|bitmap file (*.bmp)|*.bmp"
RsSupressWarnings = false
RsPedResourceQueue = #()
RsMeshToNameMapList = #()
originalMaterial = undefined

struct MeshToNameMap ( obj, fullname, exportname )

-----------------------------------------------------------------------------
-- Functions
-----------------------------------------------------------------------------

--------------------------------------------------------------
-- 
--------------------------------------------------------------	
fn RsClearPatchFolder = (
	patchDir = RsConfigGetPatchDir()
		
	RsDeleteDirectory patchDir
	
	return true
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------		
fn PropGetActualName objname = (

	namebits = filterstring objname "_"
	newname = ""
	
	for i = 1 to 3 do (
	
		if i <= namebits.count then (
	
			newname += namebits[i]
			
			if i < 3 then newname += "_"
		)
	)
	
	newname
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------		
fn ObjIsProp obj = (

	subname = substring obj.name 1 2

	if subname == "P_" then (
	
		return true
	)
	
	if subname == "p_" then (
	
		return true
	)
	
	return false
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------		
fn CountCollision objnode = (

	numBones = 0

	if objnode == undefined then (
	
		return 0
	)

	if classof objnode == Col_Capsule then (
	
		numBones += 1
	)

	for childobj in objnode.children do (
	
		numBones += CountCollision childobj
	)
	
	return numBones
)

fn CheckBones objnode = (

	if classof objnode == Editable_Mesh or classof objnode == Biped_Object or classof objnode == Point then (
	
		objname = RsRemoveSpacesFromString(rslowercase(objnode.name))
	
		if findstring objname "footsteps" == undefined then (
	
			tagval = getuserprop objnode "tag"
			
			if tagval == undefined then (
			
				messagebox (objnode.name + " bone not tagged")
				return false
			)
		)
	)

	for childobj in objnode.children do (
	
		if CheckBones childobj == false then return false
	)

	return true	
)

fn RenameMeshes revert = (
	hasLod = false
	
	print ("name"+selection[1] as string)

	dummyLodName = selection[1].name + "-l"
	selLodObj = getnodebyname dummyLodName exact:true ignorecase:true
	if selLodObj != undefined then hasLod = true


	if revert == false then (
		for child in selection[1].children do (
			tokens = filterstring child.name " "
			pedmeshmap = MeshToNameMap obj:child fullname:child.name exportname:tokens[1]
			append RsMeshToNameMapList pedmeshmap
			child.name = pedmeshmap.exportname
			
		)
		
		if hasLod == true then (
			for child in selLodObj.children do (
				tokens = filterstring child.name " "
				pedmeshmap = MeshToNameMap obj:child fullname:child.name exportname:tokens[1]
				append RsMeshToNameMapList pedmeshmap
				child.name = pedmeshmap.exportname
			)
		)
	)
	else if revert == true then (
		for child in selection[1].children do (
			for pedmeshmap in RsMeshToNameMapList do (
				if pedmeshmap.exportname == child.name then (
					child.name = pedmeshmap.fullname
					continue
				)
			)
		)
		
		if hasLod == true then (
			for child in selLodObj.children do (
				for pedmeshmap in RsMeshToNameMapList do (
					if pedmeshmap.exportname == child.name then (
						child.name = pedmeshmap.fullname
						continue
					)
				)
			)
		)
	)
	else (
		messagebox "Error calling function RenameMeshes.  revert is not a boolean"
		return false
	)

	return true
)

fn RsCheckPreviewFolderWriteable = (

	isDirectoryWriteable 
)

-----------------------------------------------------------------------------
-- Rollouts
-----------------------------------------------------------------------------


--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--------------------------------- PED UTILITIES
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

rollout RsPedUtilityRoll "Ped Utilities"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	
	hyperlink lnkHelp	"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Ped_Export#Ped_Utilities" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	spinner spnCount "Bone Count" range:[0,100,1] type:#integer
	button btnCheck "Check Count"
	button btnRebuild "Rebuild All Images" width:100
	
	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn CountFragBones objnode = (

		numBones = 0

		if objnode == undefined then (
			return 0
		)

		if classof objnode != Col_Capsule then (
			if objnode.name != "Char Footsteps" then (
				numBones += 1
			)
		)

		for childobj in objnode.children do (
			numBones += CountFragBones childobj
		)
		return numBones
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn ReBuildAllImages  = (
	
		BuildImage rebuild:true
		BuildImage playerExport:true rebuild:true
		BuildImage cutsceneExport:true rebuild:true
	)
	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////
	--------------------------------------------------------------
	-- check the count of the selected skin
	--------------------------------------------------------------	
	on btnCheck pressed do (
	
		boneroot = rexGetSkinRootBone selection[1]
		
		if boneroot == undefined then (
		
			boneroot = selection[1]
		)
	
		boneCount = CountFragBones boneroot
		
		if boneCount == spnCount.value then (
		
			messagebox "correct number of bones"
		) else (
		
			messagebox ("there are " + (boneCount as string) + " in this hierarchy")
		)
	)
	
	--------------------------------------------------------------
	-- rebuild all images
	--------------------------------------------------------------

	on btnRebuild pressed do (
	
		if ReBuildAllImages() == false then return false
		
		return true		
	)
	
	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	on RsPedUtilityRoll close do (
	
		RsSettingWrite "rspedutils" "rollup" (not RsPedUtilityRoll.open)
	)
)



--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--------------------------------- PED PROPS
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout RsPedPropsRoll "Ped Props"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	
	hyperlink lnkHelp	"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Ped_Export#Ped_Props" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	button btnExport "Export" width:100
	checkbox chkExportPatch "Preview Export"
	
	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn BuildImage = (
		retval = false
				
				
		content_type = bit.or RS_CONTENT_OUTPUT RS_CONTENT_PLATFORM
		content_type = bit.or content_type RS_CONTENT_PEDS

		rbscript = "content.name == 'pedprops' and content.xml_type == 'rpf'"
		retval = RsBuildAndConvertImage (RsConfigGetStreamDir() + "pedprops/") rbscript (RsConfigGetProjectName()) content_type
		
		retval
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn ExportExtraPropTextures exportDir tlist = (
	
		RsMakeSurePathExists exportDir
	
		for texfile in RsTextureList do (
		
			tfilename = RsLowercase(RsRemovePathAndExtension texfile)
		
			if substring tfilename 1 2 == "p_" then (

				append tlist tfilename
		
				ddsfile = exportDir + (RsRemovePathAndExtension texfile) + ".dds"

				rexExportTexture texfile ddsfile
			)
		)		
	)

	--------------------------------------------------------------
	-- export the textures require for specific txd's
	--------------------------------------------------------------
	fn ExportTextures texmaplist isbumplist exportDir objectName = (
	
		-- Start by checking that the tex dimensions are valid
		if (RsCheckTexDimension texmaplist) then (
			RsMakeSurePathExists exportDir
			
			bumpFileName = exportDir + objectName + ".textures"
			bumpFile = openfile bumpFileName mode:"w+"		

			

			for i = 1 to texmaplist.count do (
			
				texmap = texmaplist[i]
				isbump = isbumplist[i]
					
				stripName = RsStripTexturePath(texmap)
				singleName = (filterstring texmap "+")[1]

				foundFiles = getfiles singleName
				
				if foundFiles.count > 0 then (
				
					outputFile = (exportDir + stripName + ".dds")
					texname = RsRemoveSpacesFromString ((filterstring outputFile ".")[1])
				
					if isbump then (
			
						format "% { Flags 1 }\n" texname to:bumpFile
						rexExportBumpTexture texmap outputFile
					) else (
					
						format "%\n" texname to:bumpFile
						rexExportTexture texmap outputFile
					)
				)
			)
			
			close bumpFile
			return true
		)
		else return false
	)	

	--------------------------------------------------------------
	--
	--------------------------------------------------------------			
	fn getTexFromDirectory dir texlist = (
	
		filenames = getfiles (dir + "*.tga")
		
		for filename in filenames do (
	
			append texlist filename
		)
		
		dirs = getDirectories (dir + "*")
		
		for dir in dirs do (
		
			getTexFromDirectory dir RsTextureList
		)
	)
	
	fn getDiffTexFromDirectory dir texlist = (

		filenames = getfiles (dir + "*.tga")

		for filename in filenames do (
			if findstring filename "diff" != undefined then append texlist filename
		)

		dirs = getDirectories (dir + "*")

		for dir in dirs do (

			getTexFromDirectory dir RsTextureList
		)
	)
	
	fn ExportProps = (

		if RsCreateSetupScript() == false then return false
		
		if selection.count != 1 then (

			messagebox "select just one object to export"
			return false
		)

		selObj = selection[1]

		if classof selObj != Dummy then (

			messagebox "root object has to be a dummy"
			return false
		)

		meshObjs = #()

		for obj in selObj.children do (

			if classof obj == Editable_Mesh or classof obj == Editable_Poly then (

				if ObjIsProp obj then (

					append meshObjs obj
				)
			)
		)

		if meshObjs.count == 0 then (

			messagebox "there are no meshes to export"
			return false
		)

		outputObjectName = selobj.name + "_P"

		-- export files

		pedPropDir = RsConfigGetStreamDir() + "pedprops/" + outputObjectName

		rexReset()

		texmaplist = #()
		maxsizelist = #()
		isbumplist = #()

		for i = 1 to meshObjs.count do (

			obj = meshObjs[i]
			objDir = pedPropDir + "/" + (PropGetActualName obj.name)

			graphRoot = rexGetRoot()

			entity = rexAddChild graphRoot ("entity") "Entity"
			rexSetPropertyValue entity "OutputPath" objDir

			mesh = rexAddChild entity ("mesh" + obj.name) "Mesh"
			rexSetPropertyValue mesh "OutputPath" objDir
			rexSetPropertyValue mesh "ExportTextures" "false"
			rexSetPropertyValue mesh "TextureOutputPath" pedPropDir
			rexSetPropertyValue mesh "MeshForSkeleton" "false"
			rexSetPropertyValue mesh "MeshAsAscii" "true"
			rexSetPropertyValue mesh "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"

			select obj
			rexSetNodes mesh

			RsGetTexMapsFromObj obj texmaplist maxsizelist isbumplist
			
			objtexmaplist = #()
			objmaxsizelist = #()
			objisbumplist = #()
			
			RsSetMapsFlags true true true true
			RsGetTexMapsFromObjNoStrip obj objtexmaplist objmaxsizelist objisbumplist
			if (ExportTextures objtexmaplist objisbumplist (pedPropDir + "/") outputObjectName) == false then return false
		)

		rexExport()

		ExportExtraPropTextures (pedPropDir + "/") texmaplist

		select selObj
		
		
		-- New resourcing start
		
		pedFile = "pedprops/" + selObj.name
		xmlFileName = RsConfigGetScriptDir() + "pedprops/" + selObj.name + ".xml"
		RsMakeSurePathExists xmlFileName

		
		-- init xml doc
		pedPropXml = XmlDocument()
		pedPropXml.init()


		pedPropXmlRoot = pedPropXml.createelement("pedprops")
		pedPropXml.document.AppendChild pedPropXmlRoot
		
		-- texture part
		texXml = pedPropXml.createelement("txd")
		pedPropXmlRoot.AppendChild texXml
		
		for i = 1 to texmaplist.count do (
		
			texmapname = texmaplist[i]
			texmapname = RsRemoveSpacesFromString texmapname
			
			texmapXml = pedPropXml.createelement(texmapname + ".dds")
			texXml.AppendChild texmapXml
		)
		
		textxtXml = pedPropXml.createelement(outputObjectName + ".txt")
		texXml.AppendChild textxtXml
		
		
		-- model part
		geoXml = pedPropXml.createelement("geo")
		pedPropXmlRoot.AppendChild geoXml
		
		
		for i = 1 to meshObjs.count do (
		
			obj = meshObjs[i]
			geocompXml = pedPropXml.createelement(PropGetActualName obj.name)
			geoXml.AppendChild geocompXml
		)
		
		pedPropXml.save xmlFilename
		print xmlFilename
		
		script_str = "ped_prop_name = \"" +  outputObjectName + "\"\n"
		script_str = script_str + "ped_prop_content = Pipeline::Content::PedProp.new( \"" + xmlFilename + "\", project, ped_prop_name )\n"

		script_str = script_str + "component_group.add_child(ped_prop_content)\n\n"
		append RsPedResourceQueue script_str
		
		
		return true
	)
	
	-- This is probably going to be identical to the resourcing for component peds.  Think about making it a global function
	fn WriteAndRunResourcingScript patchExport:false = (
		rubyFileName = 	RsConfigGetScriptDir() + "/pedprops/" + "ped_prop_resourcing.rb"
		print rubyFileName
		RsMakeSurePathExists rubyFileName

		rubyFile = openfile rubyFileName mode:"w+"
		RBGenPedResourcingScriptPre rubyFile
		for script_str in RsPedResourceQueue do (
			format script_str to:rubyFile
		)
		
		RBGenResourcingScriptPost rubyFile
		
		if patchExport == true then (
			RBGenResourcingScriptPatch rubyFile
		)
		close rubyFile

		cmdline = "ruby " + rubyFileName
		if doscommand cmdline != 0 then (

			messagebox "Failed to build ped resources"
			return false
		)

		true
	)
	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////

	--------------------------------------------------------------
	--
	--------------------------------------------------------------			
	on btnExport pressed do (
		RsClearPatchFolder()
		RsPedResourceQueue = #()
		
		-- Stops a crash in RenameMeshes if there is no selection
		if selection.count == 0 then (

			messagebox "Please select the ped dummy to export."
			return false
		) 
		
		if RenameMeshes false == false then return false
		
		try (
			if ExportProps() == false then return false			
		) catch ( -- Safety catch since we're renaming objects
			RenameMeshes true
			format "*** % ***\n" (getCurrentException())
			return false
		)
		if RenameMeshes true == false then return false
		
		if (chkExportPatch.checked == true) do ( 
		
			dir = RsConfigGetPatchDir()
			-- Create the preview folder if it doesn't already exist
			makedir dir
			if(RsDirectoryWriteable dir == false) do (
							
				messagebox "The preview folder cannot be written to - export cancelled (check if systrayrfs is using it)"
				return false
			)
		)
		
		WriteAndRunResourcingScript patchExport:chkExportPatch.checked
		
		if  (chkExportPatch.checked == false) then (
		
			if querybox "Do you wish to build the image?" == true then (
				BuildImage()
			)
		)		
	)
	
	--------------------------------------------------------------
	--
	--------------------------------------------------------------		
	on RsPedPropsRoll close do (
	
		RsSettingWrite "rspedprops" "rollup" (not RsPedPropsRoll.open)
	)
)



--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--------------------------------- PED TEXTURES
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout RsPedTexturesRoll "Ped Textures"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////

	hyperlink lnkHelp	"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Ped_Export#Ped_Textures" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	listbox lstTextures "Textures"
	button btnAdd "Add" offset:[-50,0]
	button btnEdit "Edit"offset:[-10,-26]
	button btnRemove "Remove"offset:[40,-26]
	button btnAutoFill "Autofill"
	
	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////

	--------------------------------------------------------------
	--
	--------------------------------------------------------------		
	fn setList = (
	
		simpleTexList = #()
	
		for tex in RsTextureList do (
		
			simpleName = RsRemovePathAndExtension tex
			
			append simpleTexList simpleName
		)
		
		lstTextures.items = simpleTexList
		
		if maxfilename == undefined then return 0
		
		savePath = maxfilepath + (RsRemovePathAndExtension maxfilename) + ".pedtex"
		
		if RsIsFileReadOnly savePath == true then (
			
			return 0
		)
			
		saveFile = openfile savePath mode:"wt"
		
		if saveFile == undefined then return 0
		
		for texFileName in RsTextureList do (
		
			print texFileName to:saveFile
		)
		
		close saveFile
	)

	--------------------------------------------------------------
	--
	--------------------------------------------------------------		
	fn updatePedTex = (
	
		if maxfilename == undefined then return 0
		if maxfilename == "" then return 0
	
		loadPath = maxfilepath + (RsRemovePathAndExtension maxfilename) + ".pedtex"
		
		loadFile = openfile loadPath mode:"r"
		
		if loadFile == undefined then (
			lstTextures.items = #()			
			return 0
		)
		
		RsTextureList = #()

		while eof loadFile == false do (
		
			fileLine = readline loadFile			
			subLine = substring fileLine 2 (fileLine.count - 2)
			
			if subLine == "" then continue
			
			append RsTextureList subLine
		)
		
		close loadFile
		
		setList()
	)

	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////

	--------------------------------------------------------------
	--
	--------------------------------------------------------------		
	on btnAdd pressed do (
	
		sourcefile = maxfilepath + "textures/tga/in.tga"
	
		newtexturefile = getopenfilename caption:"add a texture file" types:RsTextureLoad filename:sourcefile
		
		if newtexturefile == undefined then return 0
		
		newtexturefile = RsLowercase(newtexturefile)
		
		if finditem RsTextureList newtexturefile != 0 then (
		
			messagebox "already added"
			return 0
		)
		
		append RsTextureList newtexturefile
		
		setList()
	)
	
	--------------------------------------------------------------
	--
	--------------------------------------------------------------		
	on btnEdit pressed do (
		
		if lstTextures.items.count == 0 then return 0
		
		newtexturefile = getopenfilename filename:(RsTextureList[lstTextures.selection]) caption:"add a texture file" types:RsTextureLoad
		
		if newtexturefile == undefined then return 0
		
		newtexturefile = RsLowercase(newtexturefile)
			
		if finditem RsTextureList newtexturefile != 0 and finditem RsTextureList newtexturefile != lstTextures.selection then (
		
			messagebox "already added"
			return 0
		)
	
		RsTextureList[lstTextures.selection] = newtexturefile
		
		setList()
	)
	
	--------------------------------------------------------------
	--
	--------------------------------------------------------------		
	on btnRemove pressed do (
	
		if lstTextures.items.count == 0 then return 0

		deleteitem RsTextureList lstTextures.selection
		
		setList()
	)

	--------------------------------------------------------------
	--
	--------------------------------------------------------------		
	on btnAutoFill pressed do (
	
		RsTextureList = #()

		textureFolder = getSavePath caption:"Choose your base texture folder" initialDir:(maxfilepath+"textures\consoleres")
		
		if texturefolder != undefined then 		
			(
			textureFolder = textureFolder + "\\"
			rootfolder=textureFolder

			dirs = getDirectories rootfolder
			RsPedPropsRoll.getDiffTexFromDirectory rootfolder RsTextureList
			
			for dir in dirs do
				(
				RsPedPropsRoll.getDiffTexFromDirectory dir RsTextureList
				)
			)	
			
		else ()
		
		setList()
	)

	--------------------------------------------------------------
	--
	--------------------------------------------------------------		
	on RsPedTexturesRoll open do (
		callbacks.addScript #filePostOpen "RsPedTexturesRoll.updatePedTex()" id:#RsPedTexPostOpen
		updatePedTex()
	)

	--------------------------------------------------------------
	--
	--------------------------------------------------------------		
	on RsPedTexturesRoll close do (
	
		callbacks.removeScripts #filePostOpen id:#RsPedTexPostOpen
	
		RsSettingWrite "rspedtex" "rollup" (not RsPedTexturesRoll.open)
	)
)



--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--------------------------------- PED FRAGMENT EXPORT
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout RsPedRoll "Ped Fragment Export"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////

	hyperlink lnkHelp	"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Ped_Export#Ped_Fragment_Export" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	group "Generic Ragdoll Setup:"
	(
		dropdownlist lstSkelFrag "Skeleton Fragment File:"
		button btnSetupRagdoll "Setup Ragdoll" width:160
	)
	

	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////
	
	fn ExportExtraTextures pedDir = (
	
		for texfile in RsTextureList do (
		
			ddsfile = pedDir + (RsRemovePathAndExtension texfile) + ".dds"
				
			rexExportTexture texfile ddsfile
		)		
	)
	
	--------------------------------------------------------------
	-- check that you have the correct node selected for export
	--------------------------------------------------------------
	fn IsValidForExport = (
	
		if selection.count != 1 then (
		
			messagebox "please select just one object"
			return false			
		)

		return true	
	)

	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	fn DeleteRagdollRec obj = (
	
		for childobj in obj.children do (
		
			if classof childobj == Col_Capsule or classof childobj == Col_Box then (
			
				delete childobj
			) else (
			
				DeleteRagdollRec childobj
			)
		)
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	fn DeleteRagdoll obj = (
	
		DeleteRagdollRec obj
	
		for childobj in rootnode.children do (
		
			if classof childobj == Constraint then (
			
				delete childobj
			)
		)
	)

	--------------------------------------------------------------
	-- setup the ragdoll helpers
	--------------------------------------------------------------		
	fn SetupRagdoll filename = (
		
		rootBone = rexGetSkinRootBone selection[1]
		
		if rootBone == undefined then (
			messagebox "Could not determine rootbone.  Do you have the mesh selected?"
			return false
		)
	
		DeleteRagdoll rootbone
		
		
		RsNmCreateRagdollScheme rootBone filename
		
		return true
	)
	
	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////

	--------------------------------------------------------------
	-- setup ragdoll button pressed
	--------------------------------------------------------------
	on btnSetupRagdoll pressed do (
	
		if IsValidForExport() == false then 
			return false
		
		local ragdollRoot = ( systemTools.getEnvVariable "RS_TOOLSROOT" ) + "\\etc\\config\\characters\\skelfrag\\"
		local ragdollfile = ragdollRoot + lstSkelFrag.selected + ".xml"
		format "Generic ragdoll file: %; exists? %\n" ragdollfile (getFileSize ragdollfile > 0 )
		
		if SetupRagdoll ragdollfile == false then 
			return false
	)

	--------------------------------------------------------------
	-- initialisation of rollout
	--------------------------------------------------------------
	
	on RsPedRoll open do (
	
		-- Populate the dropdown list
		local ragdollRoot = ( systemTools.getEnvVariable "RS_TOOLSROOT" ) + "\\etc\\config\\characters\\skelfrag\\*.xml"
		local genericRagdollFiles = getFiles ragdollRoot
		for i = 1 to genericRagdollFiles.Count do
		(
			 genericRagdollFiles[i] = ( RsRemovePathAndExtension genericRagdollFiles[i] )
		)
		lstSkelFrag.items = genericRagdollFiles
		
		-- Set the default item in the dropdown
		lstSkelFrag.selection = findItem lstSkelFrag.items DefaultXML
	)
	
	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	
	on RsPedRoll close do (	
	
		RsSettingWrite "rsped" "rollup" (not RsPedRoll.open)
	)
)



--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--------------------------------- PED EXPORT
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout RsPedCompRoll "Ped Export"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////

	hyperlink lnkHelp	"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Ped_Export#Ped_Export" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	button btnExport "Export" width:100
	checkbox chkExportPatch "Preview Export"
	
	local BATCH_TYPE_PEDS = 0
	local BATCH_TYPE_PROPS = 1
	local BATCH_TYPE_ALL = 2
	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn ExportExtraTextures pedDir = (
	
		RsMakeSurePathExists pedDir
	
		for texfile in RsTextureList do (
		
			tfilename = RsLowercase(RsRemovePathAndExtension texfile)
		
			if substring tfilename 1 2 != "p_" then (
		
				ddsfile = pedDir + (RsRemovePathAndExtension texfile) + ".dds"

				rexExportTexture texfile ddsfile
			)
		)		
	)
	
	--------------------------------------------------------------
	-- test an individual object before exporting
	--------------------------------------------------------------	
	fn TestObject obj = (
		
		if classof obj == Editable_Mesh or classof obj == Editable_Poly or classof obj == PolyMeshObject then (

			-- Link_Constraint's dont have a scale option, could use hasproperty but classof is cleaner

			if classof obj.controller != Link_Constraint then (
			
				if ((obj.controller.scale.x > 1.01 or obj.controller.scale.x < 0.99) or (obj.controller.scale.y > 1.01 or obj.controller.scale.y < 0.99) or (obj.controller.scale.z > 1.01 or obj.controller.scale.z < 0.99)) then (

					messagebox (obj.name + " has scaling, cant export")
					select obj
					return false
				)
			)
		)
		
		for childobj in obj.children do (
		
			if TestObject childobj == false then return false
		)
		
		return true
	)
	
	fn DoesVectorMatch check checkAgainst tolerance = (
	
		if check.x + tolerance < checkAgainst.x then return false
		if check.y + tolerance < checkAgainst.y then return false
		if check.z + tolerance < checkAgainst.z then return false			
		if check.x - tolerance > checkAgainst.x then return false
		if check.y - tolerance > checkAgainst.y then return false
		if check.z - tolerance > checkAgainst.z then return false
		
		return true
	)
	
	--------------------------------------------------------------
	-- check that you have the correct node selected for export
	--------------------------------------------------------------
	fn IsValidForExport cutsceneExport:false playerexport:false = (
		
		
		filepath = RsLowercase(RsMakeSafeSlashes(maxfilepath))
		projpath = RsLowercase(RsMakeSafeSlashes(RsConfigGetProjRootDir()))
	
		filepath = filterstring filepath "/"
		projpath = filterstring projpath "/"
		
		if filepath.count > 1 and projpath.count > 1 then (
		
			filepath = filepath[1] + "/" + filepath[2]
			projpath = projpath[1] + "/" + projpath[2]
			
			if filepath != projpath then (
			
				if (queryBox "not exporting to the same project as the source max file, continue anyway?") == false then return false
							
			)
		)
	
		
		if selection.count != 1 then (
		
			messagebox "please select just one object"
			return false			
		)
		
		dummyName = substring maxfilename 1 (maxfilename.count - 4)
		
		if classof selection[1] != Dummy then (
			messagebox "object selected is not a dummy."
			return false
		)
		
		if RsLowercase(selection[1].name) != RsLowercase(dummyName) then (
			if queryBox "dummy object name does not match filename, continue anyway?" == false then return false
			--selLodObj = getnodebyname dummyName exact:true ignorecase:true
			--select selLodObj
			--return false
		)

		checked = false
		
		names = #()
		stdmtls = #()
		pmtls = #()
		RsGetStdMatListForObjects selection[1].children &names &stdmtls &pmtls
		if stdmtls.count > 0 then (
			-- Build the error string
			msgstring = "Ped mesh has std materials applied: "
			for i = 1 to stdmtls.count do (
				stdmtl = stdmtls[i]
				msgstring = msgstring + stdmtl.name + " on "+ names[i]
				
				-- If we have more than one material then add commas
				if i > 1 then (
					msgstring = msgstring + ", "
				)
			)
			messagebox msgstring
			return false
		)
		
		
		for i = 1 to selection[1].children.count do (
			
			obj = selection[1].children[i]
			
			
			if ObjIsProp obj then continue
			
			if cutsceneExport == false and playerexport == false then (
			
				hasMorph = false

				for mods in obj.modifiers do (

					if classof mods == Morpher and mods.enabled == true then (

						hasMorph = true
						exit
					)
				)
				
				if hasMorph == true then (
				
					if querybox(obj.name + " has morph modifier, sure you want to export") == false then (
						return false
					)
				)
			)
			
			if checked == true then continue

			boneroot = rexGetSkinRootBone obj
			
			if CheckBones boneroot == false then (
			
				return false
			)
			
			if CountCollision boneroot < 1 and cutsceneExport == false then (
			
				messagebox "objects collision hasnt been set up"
				return false
			)
			
			checked = true
		)

			TestObject selection[1]
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn StoreOrigMat obj = (
	
		originalMaterial = obj.material 
		obj.material = copy obj.material 
		
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn SetMaterialsToDiffuse obj = (
		print "Entering SetMaterialsToDiff"
		if classof(obj.material) == MultiMaterial then (
			mat = obj.material
			shaderCount = mat.materiallist.count
			for i = 1 to shaderCount do (
				
				shaderName = RstGetShaderName mat.materiallist[i]
				if shadername != false then (
					if (RsLowercase shaderName) == "ped_palette.fx" then (
						RstSetShaderName mat.materiallist[i] "ped_palette_default.fx"
					)
					else (
						RstSetShaderName mat.materiallist[i] "ped_default.fx"
					)
				)
			)
			/*
			for i = 1 to shaderCount do (
				RstSetShaderName mat.materiallist[i] "ped_default.fx"	
			)
			*/
		)
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn PreLODExport = (
		print "Entering PreLODExport"
		selobj = selection[1]
		
		dummyName = selobj.name
		dummyLodName = dummyName + "-L"
		
		selLodObj = getnodebyname dummyLodName exact:true ignorecase:true
		
		if selLodObj != undefined then ( 
			
			if ( false == ( TestObject selLodObj ) ) then
				return false
			
			for childobj in selLodObj.children do (
				StoreOrigMat childobj
				SetMaterialsToDiffuse childobj
			)
		)
		
	)
	
	--------------------------------------------------------------
	-- export the textures require for specific txd's
	--------------------------------------------------------------
	fn ExportTextures texmaplist isbumplist exportDir objectName = (
	
		-- Start by checking that the tex dimensions are valid
		if (RsCheckTexDimension texmaplist) then (
			RsMakeSurePathExists exportDir
			
			bumpFileName = exportDir + objectName + ".textures"
			bumpFile = openfile bumpFileName mode:"w+"	

			

			for i = 1 to texmaplist.count do (
			
				texmap = texmaplist[i]
				isbump = isbumplist[i]
					
				stripName = RsStripTexturePath(texmap)
				singleName = (filterstring texmap "+")[1]

				foundFiles = getfiles singleName
				
				if foundFiles.count > 0 then (
				
					outputFile = (exportDir + stripName + ".dds")
				
					texname = RsRemoveSpacesFromString ((filterstring stripName ".")[1])
				
					if isbump then (
			
						format "% { Flags 1 }\n" texname to:bumpFile
						rexExportBumpTexture texmap outputFile
					) else (
					
						format "% \n" texname to:bumpFile
						rexExportTexture texmap outputFile
					)
				)
			)
			
			close bumpFile
			return true
		)
		else return false
	)
	
	fn QSortFunction value1 value2 = (
		if substring value1.name 1 4 == "head" then
			return -1
		else 
			return 1
					
	)
	
	fn SetParentBone obj parentobj = (
	
		if obj == undefined then return 0
		if parentobj == undefined then return 0
		obj.parent = parentobj
	)
	
	fn GetPedRule ruleName &value = (
		pedRuleFilename = RsConfigGetProjBinConfigDir() + "characters/ped_rules.xml"
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load pedRuleFilename

		xmlRoot = xmlDoc.document.DocumentElement
		if xmlRoot != undefined then (
			ruleelems = xmlRoot.childnodes
			
			for i = 0 to ( ruleelems.Count - 1 ) do (
				ruleelem = ruleelems.itemof(i)
				nameattr = ruleelem.Attributes.ItemOf( "name" )
				print nameattr.Value
				if nameattr.Value == ruleName then (
					valueattr = ruleelem.Attributes.ItemOf( "value" )
					value = valueattr.Value as integer
					print value
					return true
				)
			
			)
		)
		messagebox ("Missing rule for " + ruleName + ".  Check you have latest <project>/bin/")
		false
	)
	
	--------------------------------------------------------------
	-- exports the ped model
	--------------------------------------------------------------	
	fn ExportModel playerExport:false cutsceneExport:false = (

		imageDir = ""
		objName = ""

		if playerExport then (
		
			imageDir = "streamedpeds/" + selection[1].name
			objName = selection[1].name
			
		) else if cutsceneExport then (
		
			imageDir = "cutsprops"
			objName = selection[1].name
	
		) else (
		
			imageDir = "componentpeds"
			objName = selection[1].name
		)

		origmatset = #()		
		renameSet = #()
		selobj = selection[1]
		texmaplist = #()
		maxsizelist = #()
		isbumplist = #()

		dummyName = selobj.name
		dummyLodName = dummyName + "-L"
		
		selLodObj = getnodebyname dummyLodName exact:true ignorecase:true
	
		
		pedFile = RsConfigGetStreamDir() + imageDir + "/" + objName
		pedDir = pedFile + "/"
				
		if playerExport then (
		
			RsDeleteDirectory (RsConfigGetStreamDir() + imageDir)
		) else (
		
			RsDeleteDirectory pedFile
		)
		
		specfilename = sysInfo.tempdir + "spec.xml"
		
		select selobj				
		
		DoneOne = false
		
		newobj = mesh vertices:#([1,0,0],[0,1,0],[0,0,1]) faces:#([1,2,3])
		
		--Reorder array so head is always the first piece of mesh
		sortArr = #()
		for i = 1 to selobj.children.count do (
			append sortArr selobj.children[i] 
			i = i + 1
		)
		qsort sortArr QSortFunction

		skelObj = undefined
		
		local errorItems = #()
		rollout RsSkinErrorRollout "Bare flesh errors"
		(
			listbox lbErrors "Need skin modifier on them:"
			local myErrorItems = #()
			fn populate errorItems =
			(
				myErrorItems = errorItems
				print ("errorItems:"+errorItems as string)
				local errornames = (for errorItem in errorItems collect errorItem.name)
				lbErrors.items = errornames
			)
			on lbErrors selected val do
			(
				try (
					select myErrorItems[val]
				) catch ()
			)
		)

		for i = 1 to sortArr.count do (
		
			obj = sortArr[i]	
			
			if ObjIsProp obj then continue
				
			local found = false
			print obj.modifiers.count
			for mod in obj.modifiers do 
			(
				print "mod"
				if mod.name=="Skin" then found=true
			)
			if not found then 
			(
				append errorItems obj
				continue
			)
			
			rootbone = rexGetSkinRootBone obj
			
			select obj
			
			if DoneOne == false then (
				
				rexReset()
				graphRoot = rexGetRoot()				
				
				skelObj = obj
				
				DoneOne = true

				entity = rexAddChild graphRoot "entity" "Entity"
				rexSetPropertyValue entity "OutputPath" pedDir
				rexSetPropertyValue entity "SkipBoundSectionOfTypeFile" "true"
				rexSetPropertyValue entity "EntityWriteBoundSituations" "true"
				rexSetPropertyValue entity "EntityFragmentWriteMeshes" "true"
				
							
				boneroot = rexGetSkinRootBone obj 
				if RsSupressWarnings == false then RsCheckPedExport boneroot
			
				numBones = RsSetupFragBounds boneroot entity pedDir
				
				savesel = #()
				RsGetBoneList boneroot savesel
				select savesel 
				
				numBones = savesel.count
				numRot = numBones * 3												
				numTrans = 0
				
				-- If the skel has 80 bones then add trans to spine
				if numBones == 80 then (
					spineObj = getNodeByName "Char Spine" exact:true
					if spineObj != undefined then (
						exportTrans = getuserprop spineObj "exportTrans"
						if exportTrans == undefined then (
							userpropString = getUserPropBuffer spineObj
							userpropString = userpropString + "\r\nexportTrans=true"
							setuserpropbuffer spineObj userpropString
						)
					)
				)
				
				for boneobj in savesel do (
				
					 transVal = getuserprop boneobj "exportTrans"
					 
					 if transVal == true or classof boneobj.parent == Dummy then numTrans = numTrans + 1
				)
				
				numTrans = numTrans * 3
				
				RsCreateSpecFile boneroot specfilename
				correctBoneCount = 0
				correctTranslationDofCount = 0
				if GetPedRule "component_bone_count" &correctBoneCount == false then
				(
					MessageBox "incorrect bone count, aborting"
					return false
				)
				if GetPedRule "component_transdof_count" &correctTranslationDofCount == false then
				(
					MessageBox "incorrect translation dof count, aborting"
					return false
				)
				
				if (numBones != correctBoneCount) or (numTrans != correctTranslationDofCount) then (
				
					if (queryBox ("There are " + (numBones as string + " bones and " + (numTrans as string) + " translation dofs. Should be " + (correctBoneCount as string) + " bones, and " + (correctTranslationDofCount as string) + " translation dofs.  Continue?"))) == false then return false
				)
				
				
				select obj
				
				skeleton = rexAddChild entity "skeleton" "Skeleton"
				rexSetPropertyValue skeleton "OutputPath" pedDir
				rexSetPropertyValue skeleton "ExportCtrlFile" specfilename
				rexSetPropertyValue skeleton "SkeletonWriteLimitAndLockInfo" "true"
				rexSetPropertyValue skeleton "SkeletonUseBoneIDs" "true"
				rexSetPropertyValue skeleton "SkeletonAuthoredOrient" "true"
				rexSetPropertyValue skeleton "SkeletonFlipConstraints" "true"
				rexSetPropertyValue skeleton "SkeletonBindFrame" "0"
				rexSetNodes skeleton
				
				mesh = rexAddChild entity "mesh" "Mesh"
				rexSetPropertyValue mesh "OutputPath" pedDir
				rexSetPropertyValue mesh "ExportTextures" "false"
				rexSetPropertyValue mesh "TextureOutputPath" pedDir
				rexSetPropertyValue mesh "MeshForSkeleton" "true"
				rexSetPropertyValue mesh "MeshAsAscii" "true"
				rexSetPropertyValue mesh "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"
				
				select newobj
				
				rexSetNodes mesh
				
				select obj
				
				--RsGetTexMapsFromObjNoStrip obj texmaplist maxsizelist isbumplist
				
				skeleton = rexAddChild entity "fragment" "Fragment"
				rexSetPropertyValue skeleton "OutputPath" pedDir
				rexSetNodes skeleton
				
				rexExport()						
				rexReset()
				graphRoot = rexGetRoot()
				select obj
				
				rexExport()
			
			) else (
			
				if rootbone != rexGetSkinRootBone skelObj then (
					if obj.name!=undefined then
						messagebox (obj.name + "'s skeleton does not match main skeleton, wont export")
					continue
				)
			)
		
			pedObjDir = ""
		
			print ("obj.name:"+obj.name as string)
			if playerExport then (

				pedDictDir = RsConfigGetStreamDir() + imageDir + "/"
				pedObjDir = pedDictDir + obj.name + "/"
			
				-- Write out custom RBS scripts.
				RsPedCreateCustomRagebuilderScripts pedDictDir
			
			) else (

				pedObjDir = pedDir + obj.name + "/"
			)		
		
			rexReset()
			graphRoot = rexGetRoot()						
		
			entity = rexAddChild graphRoot "entity" "Entity"
			rexSetPropertyValue entity "OutputPath" pedObjDir
			rexSetPropertyValue entity "SkipBoundSectionOfTypeFile" "true"
			rexSetPropertyValue entity "EntityWriteBoundSituations" "false"
			rexSetPropertyValue entity "EntityFragmentWriteMeshes" "true"
		
			selectSet = #()
			append selectSet obj 

			if playerExport then (

				objtexmaplist = #()
				objmaxsizelist = #()
				objisbumplist = #()

				RsSetMapsFlags true false true true
				RsGetTexMapsFromObjNoStrip obj objtexmaplist objmaxsizelist objisbumplist 
				RsSetMapsFlags true true true true
				
				if (ExportTextures objtexmaplist objisbumplist pedObjDir "entity") == false then return false

				RsSetMapsFlags false true false false
				RsGetTexMapsFromObjNoStrip obj texmaplist maxsizelist isbumplist
				RsSetMapsFlags true true true true
				
				format "Object: %\n" obj.name
				format "\tMaps: %\n\n" texmaplist
				
			) else (
			
				RsSetMapsFlags true true true true
				RsGetTexMapsFromObjNoStrip obj texmaplist maxsizelist isbumplist
			)
			
			if selLodObj != undefined then (
		
				for childobj in selLodObj.children do (
				
					print childobj.name
					if (RsLowercase childobj.name) == (RsLowercase obj.name) then (
					
						childobj.name = childobj.name + "_l"
					
						append origmatset childobj.material
						append renameSet childobj
						append selectSet childobj
						
						childobj.material = copy childobj.material
						
						RsSetMaterialToAllDefault childobj.material
						RsGetTexMapsFromObjNoStrip childobj texmaplist maxsizelist isbumplist
						
						userpropString = getUserPropBuffer childobj
						userpropString = userpropString + "\r\nlod=1"
						setuserpropbuffer childobj userpropString
					)
				)
			)
			
			bits = filterstring obj.name "_"
			
			frameOffset = 0
			tempXaf = ""
			
			fbexists = 1
			try 
			(
				select $PointFB_C_Jaw
			)
			
			catch 
			(
				fbexists = 0
			)
			
			
			if fbexists == 1 and bits.count > 1 and (RsLowercase bits[1]) == "head" then (

				select #($FB_C_Brow, $FB_C_Cheeks, $FB_L_Brow, $FB_L_Crn_Mouth, $FB_L_Eyeball, $FB_L_Eyelid, $FB_R_Brow, $FB_R_Crn_Mouth, $FB_R_Eyeball, $FB_R_Eyelid, $FB_R_LipUpper, $FB_C_Jaw, $FB_L_LipUpper, $FB_R_LipLower, $FB_L_LipLower, $PointFB_L_LipUpper, $PointFB_R_LipLower, $PointFB_R_LipUpper, $PointFB_C_Jaw, $PointFB_L_LipLower)
			
				if selection.count > 0 then (
			
					xafFilePath = maxfilepath + "xaf\\"
					tempXaf = xafFilePath + "temp.xaf"


					-- this is a bugfix from a forum
					attArray = #()
					usrArray = #()

					-- save out the animation
					LoadSaveAnimation.saveanimation tempXaf $ attArray usrArray savesegment:true segInterval: (interval 0f 100f)			

					--frameOffset = (bits[2] as integer) * 100
					maxname = ((filterstring (maxfilename) ".")[1])
					searchFile = xafFilePath + maxname + "_" + obj.name + ".xaf"

					print searchFile

					LoadSaveAnimation.loadanimation searchFile $
				)
			)
		
			select selectSet
			
			mesh = rexAddChild entity "mesh" "Mesh"
			rexSetPropertyValue mesh "OutputPath" pedObjDir
			rexSetPropertyValue mesh "ExportTextures" "false"
			rexSetPropertyValue mesh "TextureOutputPath" pedDir 
			rexSetPropertyValue mesh "MeshForSkeleton" "true"
			rexSetPropertyValue mesh "MeshAsAscii" "true"
			rexSetPropertyValue mesh "SkeletonBindFrame" (frameOffset as string)
			rexSetPropertyValue mesh "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"
			rexSetNodes mesh
			
			select rootbone
			
			skeleton = rexAddChild entity "skeleton" "Skeleton"
			rexSetPropertyValue skeleton "OutputPath" pedObjDir
			--rexSetPropertyValue skeleton "ChannelsToExport" "(transX*;transY*;transZ*;)(rotX;rotY;rotZ;)"
			rexSetPropertyValue skeleton "ExportCtrlFile" specfilename
			rexSetPropertyValue skeleton "SkeletonUseBoneIDs" "true"
			rexSetPropertyValue skeleton "SkeletonAuthoredOrient" "true"
			rexSetPropertyValue skeleton "SkeletonFlipConstraints" "true"
			rexSetPropertyValue skeleton "SkeletonBindFrame" (frameOffset as string)
			
			rexSetNodes skeleton

			-- Setup cloth fragment and CharCloth nodes
			if ( RsCloth.IsCloth obj ) then
			(
				format "Exporting ped cloth object: %\n" obj.name
				RsCloth.SetupCharClothForExport obj rootbone pedObjDir entity mesh
			)

			rexExport()
			
			if tempXaf != "" then (
			
				storesel = #() + selection
			
				select #($FB_C_Brow, $FB_C_Cheeks, $FB_L_Brow, $FB_L_Crn_Mouth, $FB_L_Eyeball, $FB_L_Eyelid, $FB_R_Brow, $FB_R_Crn_Mouth, $FB_R_Eyeball, $FB_R_Eyelid, $FB_R_LipUpper, $FB_C_Jaw, $FB_L_LipUpper, $FB_R_LipLower, $FB_L_LipLower, $PointFB_L_LipUpper, $PointFB_R_LipLower, $PointFB_R_LipUpper, $PointFB_C_Jaw, $PointFB_L_LipLower)
			
				LoadSaveAnimation.loadanimation tempXaf $
				
				select storesel
			)
		)
		
		if errorItems.count>0 then
		(
			CreateDialog RsSkinErrorRollout
			RsSkinErrorRollout.populate errorItems
			return false
		)
				
		delete newobj
		
		select selobj
		
		if (ExportTextures texmaplist isbumplist pedDir dummyName) == false then return false
		
		deletefile specfilename
		
		ExportExtraTextures pedDir
				
		for i = 1 to renameSet.count do (
		
			obj = renameSet[i]
			obj.material = origmatset[i]
			obj.name = substring obj.name 1 (obj.name.count - 2)
		)
				
		return true
	)
	
	--------------------------------------------------------------
	-- resourcify the model data
	--------------------------------------------------------------	
	fn ExportMetaData playerExport:false cutsceneExport:false patchExport:false = (
		
		patchDir = RsConfigGetPatchDir()
		
		-- override the mipmap value for ped txd's
		if cutsceneExport then (
			
			infoFileName = RsConfigGetBinDir() + "info.rbs"
			infoFile = openfile infoFileName mode:"w+"
			format "set_mipmapcount_max(1)\n" to:infoFile 
			format "set_mipmap_interleaving(0)\n" to:infoFile 
			close infoFile
		)
		
		morphobj = undefined
		
		-- Set the morph target object 
		
		for i = 1 to selection[1].children.count do (

			obj = selection[1].children[i]

			isMorph = false

			for mods in obj.modifiers do (

				if classof mods == Morpher and mods.enabled == true then (

					morphobj = obj
					exit
				)
			)
		)
		
		if playerExport then (
				
			imageDir = "streamedpeds"
			objName = selection[1].name
		) else if cutsceneExport then (
		
			imageDir = "cutsprops"
			objName = selection[1].name
		) else (

			imageDir = "componentpeds"
			objName = selection[1].name
		)

		pedFile = imageDir + "/" + objName
		playerFile = imageDir + "/" + objName

		texmaplist = #()
		maxsizelist = #()
		isbumplist = #()

		for obj in selection[1].children do (

			if ObjIsProp obj then continue

			if playerExport then (

				RsSetMapsFlags false true false false
				RsGetTexMapsFromObj obj texmaplist maxsizelist isbumplist
				RsSetMapsFlags true true true true
			) else (

				RsSetMapsFlags true true true true
				RsGetTexMapsFromObj obj texmaplist maxsizelist isbumplist
			)
		)
				
		xmlFileName = RsConfigGetScriptDir() + imageDir + "/" + objName + ".xml"
		RsMakeSurePathExists xmlFileName

		-- init xml doc
		pedXml = XmlDocument()
		pedXml.init()


		pedXmlRoot = pedXml.createelement("ped")
		pedXml.document.AppendChild pedXmlRoot
		
		-- model part
		geoXmlElem = pedXml.createelement( "geo" )
		fragXmlElem = pedXml.createelement( "frag" )
		pedXmlRoot.AppendChild geoXmlElem
		pedXmlRoot.AppendChild fragXmlElem
		
		for i = 1 to selection[1].children.count do (
						
			obj = selection[1].children[i]

			if ObjIsProp obj then continue
			
			meshXmlElem = pedXml.createelement(obj.name)
			
			if ( RsCloth.IsCloth obj ) then
				fragXmlElem.AppendChild meshXmlElem
			else
				geoXmlElem.AppendChild meshXmlElem
		)
		
		
		
		-- txd part
		
		txdXmlElem = pedXml.createelement("txd")
		pedXmlRoot.AppendChild txdXmlElem

		for i = 1 to texmaplist.count do (

			texmapname = texmaplist[i]
			texmapname = RsRemoveSpacesFromString texmapname

			texXmlElem = pedXml.createelement(texmapname)
			txdXmlElem.AppendChild texXmlElem
			
		)

		for i = 1 to RsTextureList.count do (

			texfile = RsTextureList[i]
			texmapname = RsRemovePathAndExtension texfile

			texXmlElem = pedXml.createelement(texmapname)
			txdXmlElem.AppendChild texXmlElem
			
		)
		
		-- blendshape info (fun times)
		-- we only have one blendshape per ped at the moment but ive set it
		-- up so the tools can support multiple if necessary
		hasBlendShape = false
		if morphobj != undefined then hasBlendShape = true
		
		
		if morphobj != undefined then (
			bsXmlElem = pedXml.createelement("blend")
			pedXmlRoot.AppendChild bsXmlElem
			
			bmeshXmlElem = pedXml.createelement(morphobj.name)
			bsXmlElem.AppendChild bmeshXmlElem
			
		)	

		
		pedXml.save xmlFilename
		script_str = "ped_name = \"" +  objName + "\"\n"
		script_str = script_str + "ped_content = Pipeline::Content::"
		
		
		if playerExport then script_str = script_str + "PedPlayer"							
		else if cutsceneExport then script_str = script_str + "PedCutscene"
		else script_str = script_str + "PedOther"
		
		script_str = script_str + ".new( \"" + xmlFilename + "\", project, ped_name, " + (hasBlendShape as string) + " )\n"

		script_str = script_str + "component_group.add_child(ped_content)\n\n"
		append RsPedResourceQueue script_str
	)
	
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn RestoreLODShaders obj = (
		/*
		if classof(obj.material) == MultiMaterial then (
				obj.material = originalMaterial
			)
		print obj.material
		*/
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn PostLODExport = (
		/*
		selobj = selection[1]
						
		dummyName = selobj.name
		dummyLodName = dummyName + "-L"
						
		selLodObj = getnodebyname dummyLodName exact:true ignorecase:true
		
		if selLodObj != undefined then (
			for childobj in selLodObj.children do (
				RestoreLODShaders childobj
			)
		)
		*/
	)
	--------------------------------------------------------------
	-- builds the vehicle image
	--------------------------------------------------------------		
	fn BuildImage playerExport:false cutsceneExport:false rebuild:false = (

		retval = false
		
		
		content_type = bit.or RS_CONTENT_OUTPUT RS_CONTENT_PLATFORM
		content_type = bit.or content_type RS_CONTENT_PEDS
		if playerExport then (

			local rubyFileName = ( RsConfigGetScriptDir() + "streamedpeds/build_rpf.rb" )
			retval = RsPedScriptGenerator.BuildStreamedPedsRpf rubyFileName

		) else if cutsceneExport then (
		
			rbscript = "content.name == 'cutsprops' and content.xml_type == 'rpf'"
			retval = RsBuildAndConvertImage (RsConfigGetStreamDir() + "cutsprops/") rbscript (RsConfigGetProjectName()) content_type

		) else (

			rbscript = "content.name == 'componentpeds' and content.xml_type == 'rpf'"
			retval = RsBuildAndConvertImage (RsConfigGetStreamDir() + "componentpeds/") rbscript (RsConfigGetProjectName()) content_type
		)

		retval
	)
	
	
	--------------------------------------------------------------
	-- Tag bones for cutscene animation
	--------------------------------------------------------------	
	fn TagBones = (
		
		rootSelect = selection[1]
		
		boneList = #()
		idList = #()

		--need to make sure that all bones are unique

		-- Load the XML file
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load (RsConfigGetContentDir() + "/animconfig/boneids.xml")
	
		bonesrootelement = xmlDoc.document.DocumentElement

		if bonesrootelement == undefined then (
			messagebox "Error reading XML bone list file."
			return false
		)

				-- Check that this is a valid XML
		if bonesrootelement.name == "boneids" then (
		
			rootChildren = bonesrootelement.childnodes
			
			-- Iterate through the parts
			for i = 0 to ( rootChildren.Count - 1 ) do (
			
				-- Read and set info for this part
				currentChild = rootChildren.itemof(i)
				boneelement = currentChild.firstchild
				
				-- Have we found the part we want?
				if currentChild.name == "peds" then (
					entries = boneelement.childnodes
				
					--Need to make sure that all bones are unique
					for j = 0 to ( entries.Count - 1 ) do (
						elem = entries.itemof(j)
						select $*
			
						bonename = elem.GetAttribute( "name" )
						
						--print bonename
						for obj in selection do (
							

							if obj.name == bonename and classof obj == Biped_Object then (
								
								newid = elem.GetAttribute( "id" )

								idxFound = finditem idList newid

								if (idxFound == 0) then (

									append boneList bonename
									append idList newid
									
									userpropString = getUserPropBuffer obj
									userpropString = userpropString + "\r\ntag=" + newid
									setuserpropbuffer obj userpropString
								) else (
									
									userpropString = getUserPropBuffer obj
									userpropString = userpropString + "\r\ntag=undefined"
									setuserpropbuffer obj userpropString

									messagebox (bonename + ": already found id " + (newid as string) + " from " + boneList[idxFound])
								)
							)
						)
					) --for j = 0 to ( entries.Count - 1 )
					
				) --if currentChild.name == "peds"
			) -- for i = 0 to ( rootChildren.Count - 1 ) 
		) --if bonesrootelement.name == "boneids"

		if rootSelect != undefined then select rootSelect

		return true

	)
	
	fn WriteAndRunResourcingScript pedtype patchExport:false = (
		rubyFileName = 	RsConfigGetScriptDir() + "/" + pedtype + "/" + "ped_resourcing.rb"
		print rubyFileName
		RsMakeSurePathExists rubyFileName
		
		rubyFile = openfile rubyFileName mode:"w+"
		RBGenPedResourcingScriptPre rubyFile
		for script_str in RsPedResourceQueue do (
			format script_str to:rubyFile
		)
		
		
		RBGenResourcingScriptPost rubyFile
		
		if patchExport == true then (
			RBGenResourcingScriptPatch rubyFile
		)
		close rubyFile
		
		cmdline = "ruby " + rubyFileName
		if doscommand cmdline != 0 then (

			messagebox "Failed to build ped resources"
			return false
		)
		
		
		true
	)
	
	

	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////
	
	--------------------------------------------------------------
	-- export button pressed
	--------------------------------------------------------------
	on btnExport pressed do (
		-- Check to see that we have something selected
		sel = selection as array
		if sel.count == 0 then (
			messagebox "Please select the ped dummy to export."
			return false
		) 
		else (
			local isPlayerExport = false
			local isCutsceneExport = false
			local isPreview = false
			
			RsPedResourceQueue = #()
			if RenameMeshes false == false then return false
			try 
			(
				-- Set up all the export parameters:
				-- export the player
				print "NAME"
				print $.name
				if matchPattern $.name pattern:PlayerNamePrefix ignoreCase:true then (
					format "Exporting the Player...\n"
					isPlayerExport = true
				)
				-- export a CS character
				else if matchPattern $.name pattern:CSName then (
					format "Exporting CS character...\n"
					isCutsceneExport = true
				)
				-- do a regular export
				else (
					format "Exporting a component ped...\n"
				)

				format "here1\n"
				
				-- check if we are exporting a preview
				if chkExportPatch.checked == true then (
				
					
					dir = RsConfigGetPatchDir()
					-- Create the preview folder if it doesn't already exist
					makedir dir
					if(RsDirectoryWriteable dir == false) do (
												
						messagebox "The preview folder cannot be written to - export cancelled (check if systrayrfs is using it)"
						return false
					)
					if (isPlayerExport) then (
						messagebox "Cannot do a preview export for the player, doing a regular export instead."
					)
					else (
						isPreview = true
					)
				)

				
				if RsClearPatchFolder() == false then return false
				if RsCreateSetupScript() == false then return false


				if IsValidForExport cutsceneExport:isCutsceneExport playerexport:isPlayerExport == false then return false

				if PreLODExport() == false then return false
				

				-- Export
				if ExportModel playerExport:isPlayerExport cutsceneExport:isCutsceneExport == false then return false
				if ExportMetaData playerExport:isPlayerExport cutsceneExport:isCutsceneExport == false then return false

				
			) catch ( -- Safety catch since we're renaming objects
				RenameMeshes true
				format "*** % ***\n" (getCurrentException())
				return false
			)
			if RenameMeshes true == false then return false

			-- Either do a preview if this is checked...
			if ( isPreview ) then 
			(
				if ( isPlayerExport ) then
				(
					if ( WriteAndRunResourcingScript "streamedpeds" patchExport:true == false ) then
						return false
				)
				else if ( isCutsceneExport == false ) then
				(
					if ( WriteAndRunResourcingScript "componentpeds" patchExport:true == false ) then 
						return false
				)
				else if ( isCutsceneExport ) then
				(
					if ( WriteAndRunResourcingScript "cutsprops" patchExport:true == false ) then 
						return false
				)
				else 
				(
					MessageBox "Error: logic error creating patch resourcing script.  Contact tools."
					return false
				)
				
				if ( PostLODExport () == false ) then 
					return false
			)
			-- ...or export the ped
			else 
			(
				if ( isPlayerExport ) then
				(
					if ( WriteAndRunResourcingScript "streamedpeds" == false ) then
						return false
				)
				else if ( isCutsceneExport == false ) then
				(
					if ( WriteAndRunResourcingScript "componentpeds" == false ) then 
						return false
				)
				else if ( isCutsceneExport ) then
				(
					if ( WriteAndRunResourcingScript "cutsprops" == false ) then 
						return false
				)
				else
				(
					MessageBox "Error: logic error creating resourcing script.  Contact tools."
					return false
				)
			
				
				if PostLODExport () == false then return false
				if ( queryBox "Do you want to build the image?" == true ) then 
					BuildImage playerExport:isPlayerExport cutsceneExport:isCutsceneExport
			)
			
			return true
		)
	)
	
	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	on RsPedCompRoll close do (
	
		RsSettingWrite "rspedcomp" "rollup" (not RsPedCompRoll.open)
	)
)



--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--------------------------------- PED BATCH EXPORT
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout RsBatchExportRoll "Ped Batch Export"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	
	hyperlink lnkHelp	"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Ped_Export#Ped_Batch_Export" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	button btnExportPeds "Export Peds" width:100
	button btnExportProps "Export Props" width:100
	button btnExportAll "Export All" width:100
	button btnBuildXML "Build XML File" width:100
	checkbox chkRecreateRagdoll "Recreate Ragdoll"
	edittext edtXmlDest "XML Output:" text:"c:\pedlist.txt"	

	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////
	--------------------------------------------------------------
	-- run the batch process of all peds in batchped.xml
	--------------------------------------------------------------		
	fn PedBatchProcess projectName exportType = (

		-- Load the XML file
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load (RsConfigGetProjBinConfigDir() + "\\characters\\batchped.xml")	
	
		gtarootelement = xmlDoc.document.DocumentElement
		rootchildren = gtarootelement.childnodes
		
		-- Find the project node
		for i = 0 to ( rootchildren.Count - 1 ) do (
			child = rootchildren.itemof(i)
			if child.name == projectName then gtarootelement = child
		)

		gtaelement = gtarootelement.firstchild
		gtaelement = gtaelement.firstchild
		
		SetQuietMode true
		
		-- Loop through every element in the XML group and open and export it.
		if gtaelement.name == "objects" then (
			entries = gtaelement.childnodes
			
			for i = 0 to ( entries.Count - 1 ) do (
				elem =entries.itemof(i)
			
				gc()
				projpath = RsLowercase(RsMakeBackSlashes(RsConfigGetProjRootDir()))
				testfilename =  RsConfigGetArtDir() + "peds" + RsLowercase(elem.innertext)
				print "testfilename"
				print testfilename
				if RsCheckFileHasLoaded testfilename == true then (
					hideByCategory.helpers = false
					if RsCheckForCollision() == true then (
						if RsCheckForPedTex testfilename == true then (

							--Suppress Max warnings before loading
							found = false

							-- Supress RS warnings by setting global bool flag.
							RsSupressWarnings = true
							if RsCheckForDummy() == true then (
								
								if chkRecreateRagdoll.checked then (
								
									saveSel = selection[1]
									toSelect = undefined
								
									for obj in selection[1].children do (
									
										rootBone = rexGetSkinRootBone saveSel
										
										if rootBone != undefined then (
										
											toSelect = rootBone
											exit
										)
									)
									
									select toSelect
								
									if RsUppercase(substring maxfilename 1 2) == "M_" then (
								
										if RsPedRoll.SetupRagdoll ((getdir #plugcfg) + "\\gta_man.xml") == false then return false
									) else (
									
										if RsPedRoll.SetupRagdoll ((getdir #plugcfg) + "\\gta_woman.xml") == false then return false
									)
									
									select saveSel
								)
								
								if RsCreateSetupScript() == false then RsAddGenericBatchError ("Error occured writing setup script for " + testfilename)
								if exportType == BATCH_TYPE_PEDS then (
									
									if RsPedCompRoll.IsValidForExport() == false then RsAddGenericBatchError ("Error occured during validation for " + testfilename + ". Is collision setup?  Is there scaling?")		
									else (
										if RsPedCompRoll.ExportModel() == false then RsAddGenericBatchError ("Error occured during export of " + testfilename)
										else (
											if RsPedCompRoll.ExportMetaData() == false then RsAddGenericBatchError ("Error occured while generating meta data for " + testfilename)
											else 	
											(
												if RsPedCompRoll.WriteAndRunResourcingScript "streamedpeds" patchExport:true == false then RsAddGenericBatchError ("Error occured while packing files for " + testfilename)
											)
										)

									)
																)
								else if exportType == BATCH_TYPE_PROPS then (
									if RsPedPropsRoll.ExportProps() == false then RsAddGenericBatchError ("Error exporting props for " + testfilename)
									else (
										if RsPedPropsRoll.WriteAndRunResourcingScript() == false then RsAddGenericBatchError ("Error occured while packing files for " + testfilename)
									)
								)
								else if exportType == BATCH_TYPE_ALL then (
									if RsPedCompRoll.IsValidForExport() == false then RsAddGenericBatchError ("Error occured during validation for " + testfilename + ". Is collision setup? Is there scaling?")		
									else (
										if RsPedCompRoll.ExportModel() == false then RsAddGenericBatchError ("Error occured during export of " + testfilename)
										else (
											if RsPedCompRoll.ExportMetaData() == false then RsAddGenericBatchError ("Error occured while resourcifying " + testfilename)
											else (
												if RsPedCompRoll.WriteAndRunResourcingScript "streamedpeds" patchExport:true == false then RsAddGenericBatchError ("Error occured while packing files for " + testfilename)
												else (
													if RsPedPropsRoll.ExportProps() == false then RsAddGenericBatchError ("Error exporting props for " + testfilename)
													else (
														if RsPedPropsRoll.WriteAndRunResourcingScript() == false then RsAddGenericBatchError ("Error occured while packing files for " + testfilename)
													)
												)
											)
										)
									)
									
								)
							)
							
							RsSupressWarnings = false
						) 
					)
				)
			)
		) 
		else (
			messagebox "Error: Could not parse XML, objects node not found"
		)
		
		if exportType == BATCH_TYPE_PEDS then RsPedCompRoll.BuildImage()
		else if exportType == BATCH_TYPE_PROPS then RsPedPropsRoll.BuildImage()
		else if exportType == BATCH_TYPE_ALL then (
			RsPedCompRoll.BuildImage()
			RsPedPropsRoll.BuildImage()
		)
		
		
		RsCheckBatchExport()
		
		SetQuietMode false
		return true
	)
	
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn BuildXmlFile = (
	
		base = RsConfigInfos[RsCurrentConfig].streamdir + "componentpeds/"
		
		dirs = GetDirectories (base + "*")
		
		models = #()
		dirCount = dirs.count
		
		pedlist = createFile edtXmlDest.text
				
		openFile edtXmlDest.text
		
		
		for i = 1 to dirCount do 
		(
		
			-- get the model folders

			temp = filterstring dirs[i] "\\"
			
			dir = temp[4] 
			

			model = trimRight dir "\\"
			models[i] = model

			outStream = "<file id=\"\" suffix=\"path\">\\Ped_models\\" + models[i] + "\\" + models[i] + ".max</file>\n"

			format outStream to: pedlist

		)           
		
		DOSCommand ("notepad " + edtXmlDest.text)
		close pedlist
	)
	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	on btnExportProps pressed do (
	
		PedBatchProcess RsSettingsRoll.lstConfig.selected BATCH_TYPE_PROPS
		
		return true
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	on btnExportPeds pressed do (
		
		if RsClearPatchFolder() == false then return false		
		PedBatchProcess RsSettingsRoll.lstConfig.selected BATCH_TYPE_PEDS
		
		return true
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	on btnExportAll pressed do (
					
		PedBatchProcess RsSettingsRoll.lstConfig.selected BATCH_TYPE_ALL

		return true
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	on btnBuildXML pressed do (
		BuildXmlFile()
	)
)

rollout RsPedExpressionRoll "Ped Expression Export"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	
	hyperlink lnkHelp	"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Ped_Export#Ped_Expression_Export" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	button btnExportExpr "Export Expressions"
	dropdownlist lstDicts "Dictionaries"
	dropdownlist lstExprs "Expressions"
	
	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////
	
	struct ExpressionDictReference ( name, entries )
	local ExpressionDictList = #()
	
	fn ExportExprs = (
		
		boneList = selection as array
		if bonelist.count < 1 then (
			messagebox "No objects selected.  Bailing out."
			return false
		)
		
		exprXML = RsConfigGetProjRootDir() + "assets/anim/expressions/" + lstDicts.selected + "/" + lstExprs.selected + ".xml"
		exprBin = RsConfigGetProjRootDir() + "assets/anim/expressions/" + lstDicts.selected + "/" + lstExprs.selected + ".expr"
		RsMakeSurePathExists exprXML
		
		if rageAnimExprExport.Export boneList exprXML "" false == false then (
			return false
		)
		
		cmdline = RsConfigGetBinDir() + "anim/makeexpressions.exe -exprdata " + exprXML + " -out " + exprBin
		
		print cmdline
		if doscommand cmdline != 0 then (
		
			messagebox "Failed to build export expression properly"
			return false
		)
		
		
	)
	
	fn BuildExprs = (
		
		rubyFileName = 	RsConfigGetScriptDir() + "/expressions/" + "expression_resourcing.rb"
		print rubyFileName
		RsMakeSurePathExists rubyFileName

		src_dir = RsConfigGetProjRootDir() + "assets/anim/expressions/" + lstDicts.selected + "/"
		stream_dir = RsConfigGetStreamDir() + "expressions/"

		rubyFile = openfile rubyFileName mode:"w+"
		RBGenExpressionResourcingScriptPre rubyFile
		script_str = "expression_content = Pipeline::Content::ExpressionGroup.new( \"" + src_dir + "\", \"" + lstDicts.selected + "\", project, \"" + stream_dir + "\" )\n"			
		script_str = script_str + "component_group.add_child(expression_content)\n\n"
		
		format script_str to:rubyFile
		
		RBGenResourcingScriptPost rubyFile
		close rubyFile

		cmdline = "ruby " + rubyFileName
		if doscommand cmdline != 0 then (

			messagebox "Failed to build expression resources"
			return false
		)
		
		true
	)
	
	fn BuildRpf = (
		contenttype = bit.or RS_CONTENT_OUTPUT RS_CONTENT_PLATFORM

		rubyFileName = RsConfigGetScriptDir() + "/expressions/build_rpf.rb"
		RsMakeSurePathExists rubyFileName
		deletefile rubyFileName
		rubyFile = createfile rubyFileName

		RBGenDynamicRPFResourcingScript rubyFile (RsConfigGetProjectName()) "expressions" "expressions"

		close rubyFile

		cmdline = "ruby" + " "	
		cmdline = cmdline + rubyFileName

		if doscommand cmdline != 0 then (

			messagebox ("failed to make expression image")
			return false
		)
		
		content_type = RS_CONTENT_OUTPUT
		
		rbscript = "content.name == 'expressions' and content.xml_type == 'rpf'"
		retval = RsBuildAndConvertImage (RsConfigGetStreamDir() + "expressions/") rbscript (RsConfigGetProjectName()) content_type
	
		return retval
	)
	
	fn GetExpressionsForDictionary dictname = (
		for exprDict in ExpressionDictList do (
			if exprDict.name == dictname then return exprDict.entries
		)
		
		undefined 
	)
	
	fn GetDictionaryList = (
		templist = #()
		
		for exprDict in ExpressionDictList do append templist exprDict.name
		
		templist
	)
	
	fn LoadDictionaryDescriptions = (
		dictXmlFile = RsConfigGetProjBinConfigDir() + "/characters/expression_dictionaries.xml"
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load dictXmlFile

		xmlRoot = xmlDoc.document.DocumentElement
		if xmlRoot != undefined then (
			dictelems = xmlRoot.childnodes
			tempDictArray = #()
			for i = 0 to ( dictelems.Count - 1 ) do (
				dictelem = dictelems.itemof(i)
				nameattr = dictelem.Attributes.ItemOf( "name" )

				exprDictRef = ExpressionDictReference nameattr.value #()
				append tempDictArray nameattr.value

				exprelems = dictelem.childnodes

				for j = 0 to ( exprelems.Count - 1 ) do (
					exprelem = exprelems.itemof(j)
					exprnameattr = exprelem.Attributes.ItemOf( "name" )
					append exprDictRef.entries exprnameattr.value

				)

				append ExpressionDictList exprDictRef

			)
			
		)
		
	)
	
	fn PopulateExpressionUi = (
		LoadDictionaryDescriptions()
		lstDicts.items = GetDictionaryList()
		
		expressions = GetExpressionsForDictionary lstDicts.selected
		if expressions != undefined then lstExprs.items = expressions
	)
	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////
	on RsPedExpressionRoll open do (
		PopulateExpressionUi()
		
	)
	
	on lstDicts selected newsel do (
		expressions = GetExpressionsForDictionary lstDicts.selected
		if expressions != undefined then lstExprs.items = expressions
	)
	
	on btnExportExpr pressed do (
		
		if ExportExprs() == false then return false
		if BuildExprs() == false then return false
		
		if querybox "Would you like to build the expressions RPF file?" == true then BuildRpf()
	)
	
)


try CloseRolloutFloater RsPedUtil catch()
RsPedUtil = newRolloutFloater "Rockstar Ped Exporter" 200 430 50 126
addRollout RsSettingsRoll RsPedUtil rolledup:(RsSettingsReadBoolean "rssettings" "rollup" false)
addRollout RsPedTexturesRoll RsPedUtil rolledup:(RsSettingsReadBoolean "rspedtex" "rollup" false)
addRollout RsPedRoll RsPedUtil rolledup:(RsSettingsReadBoolean "rsped" "rollup" false)
addRollout RsPedCompRoll RsPedUtil rolledup:(RsSettingsReadBoolean "rspedcomp" "rollup" false)
addRollout RsPedPropsRoll RsPedUtil rolledup:(RsSettingsReadBoolean "rspedprops" "rollup" false)
addRollout RsPedUtilityRoll RsPedUtil rolledup:(RsSettingsReadBoolean "rspedutils" "rollup" false)
addRollout RsBatchExportRoll RsPedUtil rolledup:(RsSettingsReadBoolean "rspedbatch" "rollup" false)
addRollout RsPedExpressionRoll RsPedUtil rolledup:(RsSettingsReadBoolean "rspredexpr" "rollup" false)
