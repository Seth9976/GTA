--
-- File:: pipeline/export/maps/mapgeom.ms
-- Description:: Map exporter geometry export logic functions.
--
-- Author:: David Muir <david.muir@rockstarnorth.com>
-- Date:: 10 June 2009
--
-----------------------------------------------------------------------------
-- HISTORY
-----------------------------------------------------------------------------
-- Rockstar Map Export
-- Rockstar North
-- 1/3/2005
-- by Greg Smith
-- Export a map section into the game
-- Modified 11/07/2005
-- by Shaun
-- Now only only deal with geometry export
--

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------
filein "pipeline/export/maps/globals.ms"
filein "pipeline/util/cloth.ms"
filein "pipeline/util/drawablelod.ms"
filein "rockstar/util/anim.ms"
filein "pipeline/util/xml.ms"
filein "rockstar/util/terrain.ms"

-----------------------------------------------------------------------------
-- Functions
-----------------------------------------------------------------------------

-- Recurse Helper
fn CheckMeAndChildren obj CheckFn &collectArray = 
(
	if (CheckFn obj) then 
	(
		print ("Check function succeeded on "+obj as string)
		append collectArray obj
	)
	for c in obj.children do
	(
		CheckMeAndChildren c CheckFn &collectArray
	)
)

--
-- struct: RsMapGeometry
-- desc: Map geometry export logic
--
struct RsMapGeometry
(

	--------------------------------------------------------------
	-- generate and assign texture palettes
	--------------------------------------------------------------	
	fn RsGenerateAndAssignTexturePalette obj = (
		retval = false
		print obj
		if classof obj.mat == Rage_Shader then (
			shadername = RstGetShaderName obj.mat
				if matchPattern shadername pattern:"*_tnt.sps" == true then (
					--paletteFilename = RsConfigGetMapStreamDir() + "maps/tint_palettes/" + obj.name + "_pal.dds"
					paletteFilename = RsConfigGetTextureSourceDir() + "/tint_palettes/" + obj.name + "_pal.dds"
					RsMakeSurePathExists paletteFilename
					rexGenerateColourPalette obj 256 paletteFilename
					texvarcount = RstGetVariableCount obj.mat
					retval = true
					for i = 1 to texvarcount do (
						varname = RstGetVariableName obj.mat i
						if RsIsTintPalette varname then (
							RstSetVariable obj.mat i paletteFilename
						)
					)
				)
		)
		else if classof obj.mat == Multimaterial then (
			for submat in obj.mat.materialList do (
				if classof submat == Rage_Shader then (
					shadername = RstGetShaderName submat
					if matchPattern shadername pattern:"*_tnt.sps" == true then (
						--paletteFilename = RsConfigGetMapStreamDir() + "maps/tint_palettes/" + obj.name + "_pal.dds"
						paletteFilename = RsConfigGetTextureSourceDir() + "/tint_palettes/" + obj.name + "_pal.dds"
						RsMakeSurePathExists paletteFilename
						rexGenerateColourPalette obj 256 paletteFilename
						texvarcount = RstGetVariableCount submat
						retval = true
						for i = 1 to texvarcount do (
							varname = RstGetVariableName submat i
							if RsIsTintPalette varname then (
								RstSetVariable submat i paletteFilename
							)
						)
					)
				)
			)
		)
		retval
	),


	--------------------------------------------------------------
	-- check that the models that we want export are valid
	--------------------------------------------------------------	
	fn RsFilterExportModels modelsin grpmodelsout = (

		modelsout = #()
		modelslst = #()

		RsGetMapObjects modelsin modelslst exportGeometryCheck:true

		idxModelGroup = getattrindex "Gta Object" "Model Group"

		for obj in modelslst do (

			if getattrclass obj == "Gta Object" then (

				valModelGroup = getattr obj idxModelGroup
			) else (

				valModelGroup = ""
			)

			if valModelGroup == "" or valModelGroup == "null" then (

				-- If the geometry has a Higher Detail Drawable,
				-- then don't append to list.  We want the LOD
				-- textures exported but not the geometry.
				if ( not RsLodDrawable_HasHigherDetailModel obj ) then
					append modelsout obj

			) else (

				found = false

				for i = 1 to grpmodelsout.count do (

					valModelGroupComp = getattr (grpmodelsout[i][1]) idxModelGroup 

					if valModelGroupComp == valModelGroup then (

						append (grpmodelsout[i]) obj
						found = true
					)
				)

				if found == false then (

					append grpmodelsout #(obj)
				)
			)
		)

		return modelsout
	),
	
	--------------------------------------------------------------
	-- removed meshs that are unused by this map section
	--------------------------------------------------------------
	fn RemoveUnused = (

		if RsMapInfoCheck() == false then return false

		-- get a list of all the map objects in the scene

		idxModelGroup = getattrindex "Gta Object" "Model Group"
		idxIsFragment = getattrindex "Gta Object" "Is Fragment"

		totalObjectList = #()
		sourcemapObjectList = #()	
		treeObjectList = #()
		mapObjectList = #()	
		fragObjectList = #()
		groupObjectList = #()	
		RsGetMapObjects rootnode.children totalObjectList exportGeometryCheck:true
		sourcemapObjectList = RsFilterExportModels totalObjectList groupObjectList

		for i = 1 to sourcemapObjectList.count do (

			if classof sourcemapObjectList[i] == SpeedTree_4 then (

				append treeObjectList (RsLowercase(sourcemapObjectList[i].name))
			) if (getattrclass sourcemapObjectList[i] == "Gta Object") and (getattr sourcemapObjectList[i] idxIsFragment == true) then (

				append fragObjectList (RsLowercase(sourcemapObjectList[i].name))
			) else (

				append mapObjectList (RsLowercase(sourcemapObjectList[i].name))
			)
		)

		for i = 1 to groupObjectList.count do (

			groupObjectList[i] = RsLowercase(getattr groupObjectList[i][1] idxModelGroup)
		)

		-- get a list of geometry objects

		geomFileList = getfiles ((RsConfigGetMapStreamDir()) + "maps/" + RsMapName + "/*.?dr")

		-- get a list of geometry dictionaries

		groupFileList = getfiles ((RsConfigGetMapStreamDir()) + "maps/" + RsMapName + "/*.?dd")

		-- get a list of fragment objects and append

		fragmentFileList = getfiles ((RsConfigGetMapStreamDir()) + "maps/" + RsMapName + "/*.?ft")

		-- get a list of speedtree objects and append

		speedtreeFileList = getfiles ((RsConfigGetMapStreamDir()) + "maps/" + RsMapName + "/*.?st")

		-- all to lower case

		for i = 1 to geomFileList.count do (

			geomFileList[i] = RsLowercase(RsRemovePathAndExtension(geomFileList[i]))
		)

		for i = 1 to fragmentFileList.count do (

			fragmentFileList[i] = RsLowercase(RsRemovePathAndExtension(fragmentFileList[i]))
		)

		for i = 1 to speedtreeFileList.count do (

			speedtreeFileList[i] = RsLowercase(RsRemovePathAndExtension(speedtreeFileList[i]))
		)

		for i = 1 to groupFileList.count do (

			groupFileList[i] = RsLowercase(RsRemovePathAndExtension(groupFileList[i]))
		)

		-- check which objects are missing

		toDeleteList = #()

		for objName in geomFileList do (

			-- check that it has geometry

			if finditem mapObjectList objName == 0 then (

				append toDeleteList objName
			)
		)

		for objName in toDeleteList do (

--			objPath = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/" + objName + "/"		
--			RsDeleteDirectory objPath

			objFilename = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/" + objName + ".?dr"			
			RsDeleteFiles objFilename
		)

		-- check which frag objects are missing

		toDeleteList = #()

		for objName in fragmentFileList do (

			-- check that it has geometry

			if finditem fragObjectList objName == 0 then (

				append toDeleteList objName
			)
		)

		for objName in toDeleteList do (

			objFilename = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/" + objName + ".?ft"			
			RsDeleteFiles objFilename
		)


		-- check which group objects are missing

		toDeleteList = #()

		for objName in groupFileList do (

			-- check that it has geometry

			if finditem groupObjectList objName == 0 then (

				append toDeleteList objName
			)
		)

		for objName in toDeleteList do (

			objPath = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/" + objName + "/"		
			RsDeleteDirectory objPath

			objFilename = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/" + objName + ".?dd"
			RsDeleteFiles objFilename
		)

		-- check which tree objects are missing

		toDeleteList = #()

		for objName in speedtreeFileList do (

			-- check that it has geometry

			if finditem treeObjectList objName == 0 then (

				append toDeleteList objName
			)
		)

		for objName in toDeleteList do (

			objPath = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/" + objName + "/"		
			RsDeleteDirectory objPath

			objFilename = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/" + objName + ".?st"
			RsDeleteFiles objFilename
		)		

		return true

	),

	--------------------------------------------------------------
	-- gets a list of all the objects that need exporting for the map
	-- exportobj - a list of objects that you are about to export (so that they are ignored)
	-- notFoundList - filled in with all the objects that are missing
	--------------------------------------------------------------
	fn GetMissing exportobj notFoundList = (

		idxFragment = getattrindex "Gta Object" "Is Fragment"
		idxModelGroup = getattrindex "Gta Object" "Model Group"

		if RsMapInfoCheck() == false then return false

		-- get a list of all the map objects in the scene

		mapObjectList = #()
		lodObjectList = #()

		RsGetMapObjects rootnode.children mapObjectList exportGeometryCheck:true
		mapObjectList = RsFilterExportModels mapObjectList lodObjectList

		-- get a list of geometry objects

		geomFileList = getfiles ((RsConfigGetMapStreamDir()) + "maps/" + RsMapName + "/*.?dr")

		for i = 1 to geomFileList.count do (

			geomFileList[i] = RsLowercase(RsRemovePathAndExtension(geomFileList[i]))
		)

		-- get a list of geometry dictionaries

		groupFileList = getfiles ((RsConfigGetMapStreamDir()) + "maps/" + RsMapName + "/*.?dd")

		for i = 1 to groupFileList.count do (

			groupFileList[i] = RsLowercase(RsRemovePathAndExtension(groupFileList[i]))
		)

		-- get a list of fragment objects and append

		fragmentFileList = getfiles ((RsConfigGetMapStreamDir()) + "maps/" + RsMapName + "/*.?ft")

		for i = 1 to fragmentFileList.count do (

			fragmentFileList[i] = RsLowercase(RsRemovePathAndExtension(fragmentFileList[i]))
		)

		-- add in the object that are about to be exported

		if exportobj != undefined then (

			for obj in exportobj do (

				if getattrclass obj == "Gta Object" then (

					if getattr obj idxFragment == true then (

						append fragmentFileList (RsLowercase(obj.name))
					) else (

						append geomFileList (RsLowercase(obj.name))
					)
				)
			)
		)

		-- check which objects are missing

		for obj in mapObjectList do (

			if getattrclass obj == "Gta Object" then (

				objName = RsLowercase(obj.name)

				valModelGroup = getattr obj idxModelGroup

				if valModelGroup == "null" then (

					if getattr obj idxFragment == true then (

						if finditem fragmentFileList objName == 0 then (

							append notFoundList obj
						)
					) else (

						if finditem geomFileList objName == 0 then (

							append notFoundList obj
						)
					)
				)
			)
		)

		for objList in lodObjectList do (

			for obj in objList do (

				if getattrclass obj == "Gta Object" then (

					valModelGroup = RsLowercase(getattr obj idxModelGroup)

					if valModelGroup != "null" then (

						if finditem groupFileList valModelGroup == 0 then (

							append notFoundList obj
						)
					)
				)
			)
		)		

		return true
	),

	--------------------------------------------------------------
	-- brings up a dialog of the objects that need exporting
	--------------------------------------------------------------
	fn CheckMissing exportobj = (

		notFoundObjList = #()
		global notFoundList = #()
		global countVal = 10

		if (GetMissing exportobj notFoundObjList) == false then return false

		for obj in notFoundObjList do (

			append notFoundList obj.name
		)

		if notFoundList.count == 0 then return true

		global returnOK = #cancel

		rollout RsMapMissing "These objects arent exported. Add them to export?"
		(
			listbox lstMissing items:notFoundList
			button btnYes "Yes" width:100 pos:[30,150]
			button btnNo "No" width:100 pos:[150,150]
			button btnCancel "Cancel" width:100 pos:[270,150]
			timer tmrCount

			on btnYes pressed do (

				returnOK = #yes
				DestroyDialog RsMapMissing
			)	

			on btnNo pressed do (

				returnOK = #no
				DestroyDialog RsMapMissing
			)	

			on btnCancel pressed do (

				returnOK = #cancel
				DestroyDialog RsMapMissing
			)	

			on tmrCount tick do (

				if countVal == 0 then (

					returnOK = #no
					DestroyDialog RsMapMissing 
				) else (

					countVal = countVal - 1
					btnNo.text = "No (" + (countVal as string) + ")"
				)
			)

			on RsMapMissing open do (

				btnNo.text = "No (" + (countVal as string) + ")"
			)
		)

		CreateDialog RsMapMissing width:400 modal:true

		retval = true

		if returnOK == #cancel then (

			if exportobj != undefined then (

				for obj in exportobj do (

					append notFoundObjList obj
				)
			)

			select notFoundObjList
			retval = false

		) else if returnOK == #yes then (

			for obj in notFoundObjList do (

				append exportobj obj
			)
		)

		retval
	),

	--------------------------------------------------------------------------
	-- Creates an xml hierarchy of scene geometry
	--------------------------------------------------------------------------
	fn CreateModelLists outfilename modelsin lodmodelsin = (

		inputobjlist = #()
		txdlist = #()
		txdtexmaplist = #()
		txdmaxsizelist = #()
		txdisbumplist = #()
		txdusagelist = #()

		-- indices we'll need for determining object type
		idxFragment = getattrindex "Gta Object" "Is Fragment"
		idxModelGroup = getattrindex "Gta Object" "Model Group"
		idxTxd = getattrindex "Gta Object" "TXD"
		idxPackTextures = getattrindex "Gta Object" "Pack Textures"

		-- init xml doc
		modelXml = XmlDocument()
		modelXml.init()


		modelXmlRoot = modelXml.createelement("mapgeom")
		modelXml.document.AppendChild modelXmlRoot
		geoElem = modelXml.createelement("geo")
		geoTexElem = modelXml.createelement("geotex")
		geoTexTexElem = modelXml.createelement("geotextex")
		geoBigElem = modelXml.createelement("geobig")
		fragsElem = modelXml.createelement("frags")

		modelXmlRoot.AppendChild(geoElem)
		modelXmlRoot.AppendChild(geoTexElem)
		modelXmlRoot.AppendChild(geoTexTexElem)
		modelXmlRoot.AppendChild(geoBigElem)
		modelXmlRoot.AppendChild(fragsElem)




		RsGetInputObjectList rootnode.children inputobjlist -- All non packed tetxured objects
		RsGetSortedTxdList rootnode.children txdlist -- All txds for give objects

		for txdname in txdlist do (

			texmaplist = #()
			maxsizelist = #()
			isbumplist = #()
			usagelist = #()

			-- get texmap list for all objects that use given txd
			RsGetTexMapsByTxdName texmaplist maxsizelist isbumplist usagelist txdname srcobjlist:inputobjlist				

			append txdtexmaplist texmaplist
			append txdmaxsizelist maxsizelist
			append txdisbumplist isbumplist
			append txdusagelist usagelist
		)




		for i = 1 to modelsin.count do (

			model = modelsin[i]

			if getattrclass model == "Gta Object" then (
				if getattr model idxFragment == false then (

					-- If we're packing all textures with the object...
					if getattrclass model == "Gta Object" and getattr model idxPackTextures == true then (	

						texmaplist = #()
						maxsizelist = #()
						isbumplist = #()

						RsGetTexMapsFromObj model texmaplist maxsizelist isbumplist

						objElem = modelXml.CreateElement(model.name)
						geoTexTexElem.AppendChild(objElem)

						for texmapname in texmaplist do (
							texMapElem = modelXml.CreateElement(texmapname)
							objElem.AppendChild(texMapElem)
						)

					-- Else only pack textures that do not exist in the parent txd 	 
					) else ( --if RsPackingForSingleTextures == true then (

						objtexmaplist = #()
						objmaxsizelist = #()
						objisbumplist = #()

						RsGetTexMapsFromObj model objtexmaplist objmaxsizelist objisbumplist

						txdname = RsLowercase (getattr model idxTxd)

						-- Fetch our parent TXDs texture list
						parenttexmaplist = #()
						RsGetTxdParentTextureList txdname parenttexmaplist		

						texmaplist = #()
						maxsizelist = #()
						isbumplist = #()
						usagelist = #()					

						TxdNum = finditem txdlist txdname

						if TxdNum != 0 then (

							texmaplist = txdtexmaplist[TxdNum]
							maxsizelist = txdmaxsizelist[TxdNum]
							isbumplist = txdisbumplist[TxdNum]
							usagelist = txdusagelist[TxdNum]
						)

		--					RsGetTexMapsByTxdName texmaplist maxsizelist isbumplist usagelist txdname srcobjlist:inputobjlist

						objElem = modelXml.CreateElement(model.name)
						geoTexTexElem.AppendChild(objElem)


						for j = 1 to objtexmaplist.count do (

							texmapname = objtexmaplist[j]
							maxsize = objmaxsizelist[j]

							addToList = false

							idxFound = finditem texmaplist texmapname

							if idxFound != 0 then (

								if usagelist[idxFound] == 1 then (

									addToList = true	
								)
							)
							-- Post-process, don't add textures that are in our parent txd
							if 0 != findItem parenttexmaplist texmapname then
							(
								addToList = false
							)

							if addToList then (
								texmapElem = modelXml.CreateElement(texmapname)
								objElem.AppendChild(texmapElem)
							)
						)			
					)
				)

				-- Fragments
				--if getattr model idxFragment == true then (
				else (
					objElem = modelXml.CreateElement(model.name)
					fragsElem.AppendChild(objElem)
					continue
				)

				objElem = modelXml.CreateElement(model.name)
				geoTexElem.AppendChild(objElem)

			)
		)



		for lodset in lodmodelsin do (

			valModelGroup = getattr lodset[1] idxModelGroup

			objElem = modelXml.CreateElement(valModelGroup)
			geoBigElem.AppendChild(objElem)

			for i = 1 to lodset.count do (

				model = lodset[i]
				lodElem = modelXml.CreateElement(model.name)
				objElem.AppendChild(lodElem)
			)


		)

		result = modelXml.save outfilename
		rubyString = "geo_content = Pipeline::Content::MapGeo.new(\"" + outfilename + "\", project, map_name, generic, \"maps\" )\n"
		rubyString = rubyString + "component_group.add_child(geo_content)\n\n"

		format "Appending %\n" rubyString
		append RsContentScriptQueue rubyString
		result
	),

	--------------------------------------------------------------
	-- preinstance the passed in model set and destroy the source files
	--------------------------------------------------------------
	fn ResourcifyModels modelsin lodmodelsin = (

		-- create an 'all' script

		luaFileName = RsConfigGetScriptDir() + RsMapName + "/map_all.rbs"	
		RsMakeSurePathExists luaFileName

--		allModels = #()
--		allModels = allModels + rootnode.children	
--		lodModels = #()

--		allModels = RsFilterExportModels allModels lodModels
--		CreateScriptResourcifyModels luaFileName allModels lodModels

		-- create the script

		xmlFileName = RsConfigGetScriptDir() + RsMapName + "/map.xml"	
		RsMakeSurePathExists xmlFileName

		CreateModelLists xmlFileName modelsin lodmodelsin



		return true
	),

	--------------------------------------------------------------
	-- preinstance the passed in model set and destroy the source files
	--------------------------------------------------------------
	fn ResourcifyModelsPreview modelsin = (

		-- create the script

		luaFileName = RsConfigGetBinDir() + "/temp.rbs"
		RsMakeSurePathExists luaFileName

		CreateScriptResourcifyModelsPreview luaFileName modelsin 

		-- run the script

		cmdline = RsConfigGetBinDir() + RsConfigGetRagebuilder() + " " + luaFileName

		if doscommand cmdline != 0 then (

			messagebox "failed to build model resources"
			return false
		)

		return true
	),

	--------------------------------------------------------------
	-- Export the SpeedTree object 
	--------------------------------------------------------------		
	fn ExportSpeedTree rootfolder model = (

		saveFolder = rootfolder + model.name + "/"
		saveFile = saveFolder + model.name + ".spt"

		deleteFile (RsMakeBackSlashes(rootfolder + model.name + ".spt"))
		RsDeleteDirectory saveFolder
		RsMakeSurePathExists saveFolder

		saveFile = RsMakeBackSlashes saveFile
--		messagebox saveFile

		model.ExportSptFile saveFile

--		fndFiles = getfiles (saveFolder + "*.*")

--		for fndFile in fndFiles do (

--			messagebox fndFile

--			setFileAttribute fndFile #readOnly false
--		)

--		messagebox "hello"

		if SpeedTreeHasCompositeFile saveFile == false then (

			speedpath = saveFolder + "build/"
			speeditcpath = speedpath + "stc/"
			speedoutpath = speedpath + "out/"

			RsMakeSurePathExists speeditcpath
			RsMakeSurePathExists speedoutpath

			speeditcpath = RsMakeBackSlashes speeditcpath
			speedoutpath = RsMakeBackSlashes speedoutpath

			speeditcfile = speeditcpath + model.name + ".stc"

			tmpfile = openfile speeditcfile mode:"w+"

			if tmpfile != undefined then (

				format "\"__STC_v2.0__\"\n" to:tmpfile
				format "MapName = \"%\"\n" model.name to:tmpfile
				format "Folder = \"%\"\n" speedoutpath to:tmpfile
				format "CopyMaps = 1\n" to:tmpfile
				format "IncludeMipMaps = 0\n" to:tmpfile
				format "DataFile = 1\n" to:tmpfile
				format "UniformNoise = 1\n" to:tmpfile
				format "UniformLighting = 1\n" to:tmpfile
				format "BillboardsOnly = 0\n" to:tmpfile
				format "CleanUp = 1\n" to:tmpfile
				format "EmbedExtension = 0\n" to:tmpfile
				format "SeparateBillboardMap = 0\n" to:tmpfile
				format "StitchShadows = 0\n" to:tmpfile
				format "CreateBillboardNormalMaps = 0\n" to:tmpfile
				format "CreateLeafFrondDetailMaps = 0\n" to:tmpfile
				format "CreateLeafFrondHeightMaps = 0\n" to:tmpfile
				format "CreateLeafFrondNormalMaps = 0\n" to:tmpfile
				format "CreateLeafFrondSpecularMaps = 0\n"  to:tmpfile
				format "CreateLeafFrondUser1Maps = 0\n" to:tmpfile
				format "CreateLeafFrondUser2Maps = 0\n" to:tmpfile
				format "LightDirectionX = 0.707\n" to:tmpfile
				format "LightDirectionY = 0\n" to:tmpfile
				format "LightDirectionZ = 0.707\n" to:tmpfile
				format "LightDiffuseRed = 1\n" to:tmpfile
				format "LightDiffuseGreen = 1\n" to:tmpfile
				format "LightDiffuseBlue = 1\n" to:tmpfile
				format "LightAmbientRed = 0\n" to:tmpfile
				format "LightAmbientGreen = 0\n" to:tmpfile
				format "LightAmbientBlue = 0\n" to:tmpfile
				format "LightSpecularRed = 0\n" to:tmpfile
				format "LightSpecularGreen = 0\n" to:tmpfile
				format "LightSpecularBlue = 0\n" to:tmpfile
				format "StandardShaders = 0\n" to:tmpfile
				format "LeafBorder = 0\n" to:tmpfile
				format "FrondBorder = 0\n" to:tmpfile
				format "BillboardBorder = 0\n" to:tmpfile
				format "ShadowBorder = 0\n" to:tmpfile
				format "TexCoordAdjust = 0\n" to:tmpfile
				format "Extension = 0\n" to:tmpfile
				format "BeginEntry\n" to:tmpfile
				format "SptFile = \"%\"\n" saveFile to:tmpfile
				format "Billboards = 0\n" to:tmpfile
				format "Oversampling = -1\n" to:tmpfile
				format "StreakEdges = 1\n" to:tmpfile
				format "LOD = 0\n" to:tmpfile
				format "Size = 128\n" to:tmpfile
				format "Count = 6\n" to:tmpfile
				format "StreakPixels = 25\n" to:tmpfile
				format "360 = 1\n" to:tmpfile
				format "Horizontal = 0\n" to:tmpfile
				format "BackgroundRed = 0.282353\n" to:tmpfile
				format "BackgroundGreen = 0.305882\n" to:tmpfile
				format "BackgroundBlue = 0.235294\n" to:tmpfile
				format "EndEntry\n" to:tmpfile

				close tmpfile

				currdir = sysInfo.currentdir
				sysInfo.currentdir = "C:\\Program Files\\IDV\\SpeedTreeCAD v4.0\\Bin\\"

				cmd = "speedtreecad -c " + speeditcfile				
				doscommand cmd

				sysInfo.currentdir = currdir
			)
		)

		-- write out info file

		infoFileName = saveFolder + model.name + ".txt"
		infoFile = openfile infoFileName mode:"w+"

		if infoFile == undefined then (

			RsDeleteDirectory saveFolder
			msg = "Error writing " + infoFileName
			MessageBox msg
			return false
		)

		format "seed = %\n" $.seed to:infoFile
		format "height = %\n" $.height to:infoFile
		format "variance = %\n" $.height_variance to:infoFile

		close infoFile

		return true
	),

	--------------------------------------------------------------
	-- export the models and fragments for the whole map
	--------------------------------------------------------------
	fn ExportModelsInner models rootfolder = (

		specfilename = sysInfo.tempdir + "spec.xml"

		retval = true

		inputobjlist = #()
		txdlist = #()
		txdtexmaplist = #()
		txdmaxsizelist = #()
		txdisbumplist = #()
		txdusagelist = #()
		txdresizeexemptionlist = #()


		if RsPackingForSingleTextures then (

			RsGetInputObjectList rootnode.children inputobjlist
			RsGetSortedTxdList rootnode.children txdlist

			reducedobjlist = #()

			for obj in inputobjlist do (

				if classof obj != SpeedTree_4 then (

					append reducedobjlist obj
				)
				
			)

			for txdname in txdlist do (

				texmaplist = #()
				maxsizelist = #()
				isbumplist = #()
				usagelist = #()
				resizeexemptionlist = #()

				RsGetTexMapsByTxdName texmaplist maxsizelist isbumplist usagelist txdname srcobjlist:reducedobjlist resizeexemptionlist:resizeexemptionlist

				append txdtexmaplist texmaplist
				append txdmaxsizelist maxsizelist
				append txdisbumplist isbumplist
				append txdusagelist usagelist
				append txdresizeexemptionlist resizeexemptionlist
			)
		)

		idxFragment = getattrindex "Gta Object" "Is Fragment"
		idxNewFrag = getattrindex "Gta Object" "New Frag"
		idxModelGroup = getattrindex "Gta Object" "Model Group"
		idxDynamic = getattrindex "Gta Object" "Is Dynamic"
		idxPackTextures = getattrindex "Gta Object" "Pack Textures"
		idxTxd = getattrindex "Gta Object" "TXD"
		idxHasUvAnim = GetAttrIndex "Gta Object" "Has UvAnim"
		idxAuthoredOrients = GetAttrIndex "Gta Object" "Authored Orients"
--		idxNoTXD = getattrindex "Gta Object" "No TXD"
		idxNewAmbient = getattrindex "Gta Object" "Day/Night Ambient"

		RsCheckShaders models

		progressStart "exporting models"
		garbageCollectCount = 0
		for i = 1 to models.count do (

			model = models[i]
			
			RsSpecularMapHack model model.material

			print ((i as string) + " of " + (models.count as string) + " (" + model.name + ")")
			setVal = (i as float) / (models.count as float)
			setVal = 100.0 * setVal

			try (

				progressUpdate setVal
			) catch ()

			if getProgressCancel() then throw("progress_cancel")

			exportDir = rootfolder + model.name
			RsDeleteDirectory exportDir
			RsDeleteFiles (exportDir + ".?dr")

			select model

			rexReset()
			graphRoot = rexGetRoot()

			if classof model == SpeedTree_4 then (

				ExportSpeedTree rootfolder model
				continue
			)
			else if getattrclass model == "Gta Object" then (

				if ( ( getattr model idxFragment == true ) or ( getattr model idxNewFrag == true ) ) then 
				(

					tunePath = RsConfigGetCommonDir() + "data/fragments/"
					tuneFile = model.name + ".tune" --(substring model.name 1 (model.name.count-5)) + ".tune"

					safeTunePath = RsMakeBackSlashes tunePath
					safeExportDir = RsMakeBackSlashes exportDir
					print ("tuneFile:"+(safeExportDir + "\\" + tuneFile))

					makeDir safeExportDir
					copyFile (safeTunePath + tuneFile) (safeExportDir + "\\" + tuneFile) 

					RsTotalSurfProperty = ""

					rexReset()
					graphRoot = rexGetRoot()

					entity = rexAddChild graphRoot "entity" "Entity"
					rexSetPropertyValue entity "OutputPath" exportDir
					rexSetPropertyValue entity "SkipBoundSectionOfTypeFile" "true"
					rexSetPropertyValue entity "EntityWriteBoundSituations" "true"
					rexSetPropertyValue entity "EntityFragmentWriteMeshes" "true"

					if model.modifiers.count > 0 and classof model.modifiers[1] == Skin then (

						boneroot = rexGetSkinRootBone model
					) else (

						boneroot = model 
					)

					RsSetupFragBounds boneroot entity exportDir
					rexSetPropertyValue entity "SurfaceType" RsTotalSurfProperty

					select model

					boneroot = rexGetSkinRootBone model
					if boneroot == undefined then boneroot = model
					select boneroot
					RsCreateSpecFile boneroot specfilename foranim:false formap:true
					select model

					skeleton = rexAddChild entity "skeleton" "Skeleton"
					rexSetPropertyValue skeleton "SkeletonAuthoredOrient" "true"
					rexSetPropertyValue skeleton "OutputPath" exportDir
					--rexSetPropertyValue skeleton "ChannelsToExport" "(transX*;transY*;transZ*;)(rotX;rotY;rotZ;)"
					--rexSetPropertyValue skeleton "ChannelsToExport" "(transX;transY;transZ;)(rotX;rotY;rotZ;)"
					rexSetPropertyValue skeleton "ExportCtrlFile" specfilename
					rexSetPropertyValue skeleton "SkeletonWriteLimitAndLockInfo" "true"
					rexSetPropertyValue skeleton "SkeletonRootAtOrigin" "true"
					rexSetNodes skeleton

					-- RAGE Drawable LOD Support
					local modellodobjs = RsLodDrawable_SetUserProps model
					selectMore modellodobjs

					meshobj = rexAddChild entity "mesh" "Mesh"
					rexSetPropertyValue meshobj "OutputPath" exportDir
					rexSetPropertyValue meshobj "ExportTextures" "false"
					rexSetPropertyValue meshobj "MeshForSkeleton" "true"
					rexSetPropertyValue meshobj "MeshAsAscii" "false"
					rexSetPropertyValue meshobj "MeshSkinOffset" "false"
					
					if RsGenerateAndAssignTexturePalette model == true then (
						rexSetPropertyValue meshobj "MeshGenerateTintIndices" "true"
					)

					if getattr model idxNewAmbient then (

						rexSetPropertyValue meshobj "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"
					)
					

					rexSetNodes meshobj

					skeleton = rexAddChild entity "fragment" "Fragment"
					rexSetPropertyValue skeleton "OutputPath" exportDir

					rexSetNodes skeleton

					-- Cloth Support
					local colArray = #()
					local clothObjects = CheckMeAndChildren model RsCloth.IsCloth &colArray
					print ("colArray:"+colArray as string)
					for co in colArray do
						RsCloth.SetupEnvClothForExport co entity meshobj
					
					-- breakable window
					idxIsGlass = GetAttrIndex "Gta Object" "Is Breakable Glass"
					idxGlassType = GetAttrIndex "Gta Object" "Glass type"
					if (GetAttr model idxIsGlass) then
					(
						local glassNodeString = ""
						for c in model.children do
						(
							if (superclassof c)==GeometryClass and (GetAttr c idxIsGlass) then
								glassNodeString += (c.name+";")
						)
						if glassNodeString[glassNodeString.count]==';' then glassNodeString = substring glassNodeString 1 (glassNodeString.count-1)
						print ("glassNodeString:"+glassNodeString)
						rexSetPropertyValue skeleton "FragmentBreakableGlass" glassNodeString
						
						-- glass type
						local glasstype = GetAttr model idxGlassType
						print ("glasstype:"+glasstype)
						if (glasstype)!=undefined then
							setUserProp model "glasstype" glasstype
					)
					
					select model

				) else (

					entity = rexAddChild graphRoot "entity" "Entity"
					rexSetPropertyValue entity "OutputPath" exportDir

					if getattr model idxHasUvAnim then (

						rexSetPropertyValue entity "MeshOptimiseMaterials" "false"
					) else (

						rexSetPropertyValue entity "MeshOptimiseMaterials" "true"
					)

					if getattr model idxDynamic == true or RsIsObjectAnimated model then (

						skeleton = rexAddChild entity "skeleton" "Skeleton"
						rexSetPropertyValue skeleton "SkeletonAuthoredOrient" "true"
						rexSetPropertyValue skeleton "OutputPath" exportDir
						rexSetPropertyValue skeleton "SkeletonWriteLimitAndLockInfo" "true"
						rexSetPropertyValue skeleton "SkeletonRootAtOrigin" "true"

						boneroot = rexGetSkinRootBone model
						if boneroot == undefined then boneroot = model
						select boneroot
						RsCreateSpecFile boneroot specfilename foranim:false formap:true
						select model
						rexSetPropertyValue skeleton "ExportCtrlFile" specfilename

						if RsIsObjectAnimated model then (

							--rexSetPropertyValue skeleton "ChannelsToExport" "(transX*;transY*;transZ*;)(rotX;rotY;rotZ;)"
						--	rexSetPropertyValue skeleton "ChannelsToExport" "(transX;transY;transZ;)(rotX;rotY;rotZ;)"
						) else (

						--	rexSetPropertyValue skeleton "ChannelsToExport" "(transX*;transY*;transZ*;)(rotX;rotY;rotZ;)"					
						)

						if getattr model idxAuthoredOrients then (

							rexSetPropertyValue skeleton "SkeletonAuthoredOrient" "true"
						) else (

							rexSetPropertyValue skeleton "SkeletonAuthoredOrient" "false"
						)

						rexSetNodes skeleton						
					)

					-- RAGE Drawable LOD Support
					local modellodobjs = RsLodDrawable_SetUserProps model
					selectMore modellodobjs

					meshobj = rexAddChild entity "mesh" "Mesh"
					rexSetPropertyValue meshobj "OutputPath" exportDir
					rexSetPropertyValue meshobj "ExportTextures" "false"
					rexSetPropertyValue meshobj "TextureOutputPath" (RsConfigGetTexDir())
					rexSetPropertyValue meshobj "MeshForSkeleton" "false"
					rexSetPropertyValue meshobj "MeshAsAscii" "false"
					rexSetPropertyValue meshobj "MeshSkinOffset" "false"
					rexSetPropertyValue meshobj "MeshExportTextureList" "false"
					

					if getattr model idxNewAmbient then (

						rexSetPropertyValue meshobj "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"
					)
					
					if RsGenerateAndAssignTexturePalette model == true then (
						rexSetPropertyValue meshobj "MeshGenerateTintIndices" "true"
					)
					

					if getattr model idxHasUvAnim then (

						rexSetPropertyValue meshobj "MeshOptimiseMaterials" "false"
					) else (

						rexSetPropertyValue meshobj "MeshOptimiseMaterials" "true"
					)

					texFilename = exportDir + "/entity.textures"
					RsMakeSurePathExists texFilename

					RsDeleteFiles texFilename

					if getattr model idxPackTextures == true then (

						texmaplist = #()
						maxsizelist = #()
						isbumplist = #()
						exemptionList = #()

						RsGetTexMapsFromObjNoStrip model texmaplist maxsizelist isbumplist exemptionList:exemptionList

						texFile = openfile texFilename mode:"w+"

						for j = 1 to texmaplist.count do (

							texmapname = RsRemoveSpacesFromString texmaplist[j]
							maxsize = maxsizelist[j]
							texmapnamestrip = RsStripTexturePath texmapname
							texmapnamestrip = (filterstring texmapnamestrip ".")[1]

							rootTexmapPath = ""
							tokens = filterstring texmapname "/"
							correctTexpath = RsConfigGetTextureSourceDir()
							correctTexpathTokens = filterstring correctTexpath "/"

							if tokens.count > (correctTexpathTokens.count - 1) then (
								for i = 1 to correctTexpathTokens.count do (
									rootTexmapPath = rootTexmapPath + tokens[i] + "/"
								)
							)

							-- Hack: if we find a proxy texture, re-point it to the high-res location
							if (( RsLowercase (RsConfigGetProxyTextureSourceDir())) == (RsLowercase rootTexmapPath)) then (
								texmapname = correctTexpath
								for i = correctTexpathTokens.count + 1 to tokens.count do (
									texmapname = texmapname + "/" + tokens[i]
								)
								print ("Fixed up proxy path to: " + texmapname)
							)
							-- If a texture doesnt reside under the correct texture root then add to misplaced texture list
							else if (RsLowercase correctTexpath) != (RsLowercase rootTexmapPath) then (
								append RsMisplacedTexMaps texMap
								
								-- If our path check is enabled (default) then 
								-- skip this texture export.
								if ( RsMapExportTexturePathCheck and RsMapPedantic ) then
									continue
							)

							outputFile = RsConfigGetTexDir() + texmapnamestrip + ".dds"			

							param = ""
							
							if isbumplist[j] then (

								rexExportBumpTexture texmapname outputFile maxsize
								--append bumpTexList texmapnamestrip
								param = " { Flags 1 }"
							) else if exemptionList[j] then (
								
								rexSetTextureShift 0
								rexExportTexture texmapname outputFile maxsize
								rexSetTextureShift 1
							) else (

								rexExportTexture texmapname outputFile maxsize
							)

							format "%%\n" texmapnamestrip param to:texFile
						)

						close texFile
					) else if RsPackingForSingleTextures == true then (

						objtexmaplist = #()
						objmaxsizelist = #()
						objisbumplist = #()
						objexemptionlist = #()

						RsGetTexMapsFromObjNoStrip model objtexmaplist objmaxsizelist objisbumplist exemptionlist:objexemptionlist

						txdname = RsLowercase (getattr model idxTxd)

						-- Fetch our parent TXDs texture list
						parenttexmaplist = #()
						RsGetTxdParentTextureList txdname parenttexmaplist

						texmaplist = #()
						maxsizelist = #()
						isbumplist = #()
						usagelist = #()
						exemptionList = #()

						TxdNum = finditem txdlist txdname

						if TxdNum != 0 then (

							texmaplist = txdtexmaplist[TxdNum]
							maxsizelist = txdmaxsizelist[TxdNum]
							isbumplist = txdisbumplist[TxdNum]
							usagelist = txdusagelist[TxdNum]
							exemptionlist = txdresizeexemptionlist[TxdNum]
						)

						foundAnItem = false
						foundNoTXD = true
						
						
						for j = 1 to objtexmaplist.count do (

							texmapname = objtexmaplist[j]
							maxsize = objmaxsizelist[j]
							texmapnamestrip = RsStripTexturePath texmapname

							rootTexmapPath = ""
							tokens = filterstring texmapname "/"
							correctTexpath = RsConfigGetTextureSourceDir()
							correctTexpathTokens = filterstring correctTexpath "/"

							if tokens.count > (correctTexpathTokens.count - 1) then (
								for i = 1 to correctTexpathTokens.count do (
									rootTexmapPath = rootTexmapPath + tokens[i] + "/"
								)
							)

							addToList = false

							idxFound = finditem texmaplist texmapnamestrip

							if idxFound != 0 then (

								if usagelist[idxFound] == 1 then (

									addToList = true	

									if foundAnItem == false then (

										foundAnItem = true
										texFile = openfile texFilename mode:"w+"										
									)
								) else (

									foundNoTXD = false
								)
							)

							--print "searching"
							--print texmapnamestrip

							if 0 != findItem parenttexmaplist texmapnamestrip then
							(
								print "found"

								addToList = false
							)							

							if addToList then (

								texmapnamestrip = RsRemoveSpacesFromString (filterstring texmapnamestrip ".")[1]

								outputFile = RsConfigGetTexDir() + texmapnamestrip + ".dds"			

								param = ""

								-- Hack: if we find a proxy texture, re-point it to the high-res location
								if (( RsLowercase (RsConfigGetProxyTextureSourceDir())) == (RsLowercase rootTexmapPath)) then (
									texmapname = correctTexpath
									for i = correctTexpathTokens.count + 1 to tokens.count do (
										texmapname = texmapname + "/" + tokens[i]
									)
									print ("Fixed up proxy path to: " + texmapname)
								)

								-- If a texture doesnt reside under the correct texture root then add to misplaced texture list
								else if (RsLowercase correctTexpath) != (RsLowercase rootTexmapPath) then (
									append RsMisplacedTexMaps texMap
									
									-- If our path check is enabled (default) then 
									-- skip this texture export.
									if ( RsMapExportTexturePathCheck and RsMapPedantic ) then
										continue
								)

								
								if objisbumplist[j] == true then (

									rexExportBumpTexture texmapname outputFile maxsize
									--append bumpTexList texmapnamestrip
									param = " { Flags 1 }"
								) else if objexemptionlist[j] then (
									
									rexSetTextureShift 0
									rexExportTexture texmapname outputFile maxsize
									rexSetTextureShift 1
								) else (

									rexExportTexture texmapname outputFile maxsize
								)

								format "%%\n" texmapnamestrip param to:texFile
							)
						)

						-- If we have no TXD then check our parent texture list
						-- in case we are using any of those.
						if ( foundNoTXD ) then
						(
							local usesParentTxd = false
							parenttexmaplist = #()
							RsGetTxdParentTextureList txdname parenttexmaplist

							-- DEBUG -- if ( parenttexmaplist.count > 0 ) then
							-- DEBUG -- 	format "% parent TXD list: %\n" model.name parenttexmaplist
							-- DEBUG -- format "% TXD list: %\n" model.name objtexmaplist

							for ntex = 1 to objtexmaplist.count do
							(

								if ( 0 != findItem parenttexmaplist (RsRemovePathAndExtension(objtexmaplist[ntex])) ) then
								(
									foundNoTXD = false
									break
								)
							)
						)

						-- DEBUG -- format "Setting No TXD attribute to: %\n" foundNoTXD
--						setattr model idxNoTXD foundNoTXD

						if foundAnItem then (

							close texFile
						)
					)

					rexSetNodes meshobj
				)


				if RsRexExportWithReport() == false then (
					
					retval = false
					exit
				)

				-- Write out drawable IDE file with packed 2dfx objects.
				ideFilename = exportDir + "\\" + model.name + ".ide"
				RsSceneXmlExportIDEForObject ideFilename model.name 
			)
		)
		gc()
		progressEnd()

		retval
	),

	--------------------------------------------------------------
	-- export the geometry of the passed in set
	--------------------------------------------------------------
	fn ExportModels modelsin lodmodelsin rootfolder = (

		cursel = #()
		cursel = cursel + selection

		-- set export options

		models = #()
		models = models + modelsin

		for lodmods in lodmodelsin do (

			models = models + lodmods
		)

		-- do export

		retval = ExportModelsInner models rootfolder

		select cursel

		return retval
	),

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn GenerateProxys = (

		idxFragment = getattrindex "Gta Object" "Is Fragment"

		-- create deletion list

		miloDeletionList = #()

		for obj in rootnode.children do (

			if classof obj == Gta_MILOTri then (

				append miloDeletionList obj
			)
		)

		miloset = #()

		-- regenerate
		numMilos = 0
		i = 0

		for obj in rootnode.children do (

			if classof obj == Gta_MILO then (

				numMilos = numMilos + 1
			)
		)

		progressStart "generating proxys"

		for obj in rootnode.children do (

			if classof obj == Gta_MILO then (

				numObjects = 0
				maxObjects = 400

				progressUpdate (100.0*i/numMilos)
				i = i + 1

				if getProgressCancel() then throw("progress_cancel")

				newobj = Editable_Mesh()				
				newobj.transform = obj.transform

				for childobj in obj.children do (

					if classof childobj == Editable_Mesh or classof childobj == Editable_Poly then (

						addToPreview = true

						if getattrclass childobj == "Gta Object" then (

							idxMiloPreview = GetAttrIndex "Gta Object" "Milo Preview"
							addToPreview = GetAttr childobj idxMiloPreview
						)

						if addToPreview then (

							if numObjects < maxObjects then (
								numObjects = numObjects + 1

								try (

									newobj = newobj + childobj

								)
								catch (
									print ( "GenerateProxy: failed to attach Editable Mesh/Poly " + childobj.name )
								)
							)
						)
					) else if classof childobj == GtaMloPortal then (
						-- Add a marker to portal areas
						newMarker = plane() 
						newMarker.length = 0.1
						newMarker.width = 0.1
						newMarker.lengthsegs = 2
						newMarker.widthsegs = 2
						convertToMesh newMarker
						newMarker.transform = childobj.transform

						try
						(
							newobj = newobj + newMarker
						)
						catch
						(
							print "Busted portal marker"
							print childobj
						)
						delete newMarker

					) else (

						for actualobj in childobj.children do (

							if classof actualobj == Editable_Mesh or classof actualobj == Editable_Poly then (

								addToPreview = true

								if getattrclass actualobj == "Gta Object" then (

									idxMiloPreview = GetAttrIndex "Gta Object" "Milo Preview"
									addToPreview = GetAttr actualobj idxMiloPreview
								)

								if addToPreview then (

									if numObjects < maxObjects then (

										numObjects = numObjects + 1							
										try			
											newobj = newobj + actualobj
										catch (
											print ("GenerateProxy: failed to attach Editable Mesh/Poly child " + actualobj.name)
										)
									)
								)
							) else if classof childobj == GtaMloPortal then (
								newMarker = plane() 
								newMarker.length = 0.1
								newMarker.width = 0.1
								newMarker.lengthsegs = 2
								newMarker.widthsegs = 2
								convertToMesh newMarker
								newMarker.transform = childobj.transform



								newobj = newobj + newMarker

								delete newMarker
							)
						)
					)
				)

				tempnewobj = getnodebyname (obj.name + "_milo_") exact:true

				if tempnewobj != undefined then (
					if classof tempnewobj == Col_Mesh then (
						delete tempnewobj 
						tempnewobj = undefined
					) else (
						addmodifier tempnewobj (MeshSelect())
						collapsestack tempnewobj

	--					convertto tempnewobj editable_patch
	--					convertto tempnewobj editable_mesh

						tempnewobj.mesh = copy newobj.mesh
						deleteitem miloDeletionList (finditem miloDeletionList tempnewobj)				
						delete newobj
						newobj = tempnewobj
					)
				)

				if tempnewobj == undefined then (

					newobj.name = obj.name + "_milo_"					
				)

				mesh2milo newobj
				append miloset newobj
			)
		)

		progressEnd()

		for obj in miloDeletionList do (

			delete obj
		)

		selectionsets["GtaAllMiloMesh"] = miloset

		true
	),

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn SetupBlockModelInfo = (

		modelsin = #()
		RsGetMapObjects rootnode.children modelsin exportGeometryCheck:true

		objNames = #()
		objList = #()

		idxBlockID = getattrindex "Gta Object" "BlockID"
		idxMemModel = getattrindex "Gta Block" "MemModel"

		-- clear all of the blocks details
		for obj in rootnode.children do (

			if classof obj == GtaBlock then (

				append objNames obj.name
				append objList obj

				setattr obj idxMemModel 0
			)
		)

		-- go through the objects and add up the block info

		for model in modelsin do (

			if getattrclass model == "Gta Object" then (	

				blockId = getattr model idxBlockID
				id = finditem objNames blockId

				if id != 0 then (

					obj = objList[id]

					if classof model != XRefObject then (

						memModels = getattr obj idxMemModel

						modelName = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/" + model.name + ".idr"
						memModels = memModels + (getfilesize modelName)

						setattr obj idxMemModel memModels
					)
				)
			)
		)
	),

	--------------------------------------------------------------
	-- export the passed in models and build all the data for a map section
	--------------------------------------------------------------
	fn ExportMap modelsin = (

		rootfolder = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/"

		lodmodelsin = #()

		if (GenerateProxys()) == false then return false
		RemoveUnused()
		if (modelsin = RsFilterExportModels modelsin lodmodelsin) == false then return false
		if (ExportModels modelsin lodmodelsin rootfolder) == false then return false
		if (ResourcifyModels modelsin lodmodelsin) == false then return false

		SetupBlockModelInfo()

		modelsout = #()
		modelsout = modelsout + modelsin 

		for lodmodelset in lodmodelsin do (

			modelsout = modelsout + lodmodelset
		)

		select modelsout

		return true
	),
	
	--
	-- name: ExportAll
	-- desc: Export all map geometry
	--
	fn ExportAll = (
		( ExportMap rootnode.children )
	),
	
	--
	-- name: ExportMissing
	-- desc: Export all map geometry not previously exported (to stream directory)
	--
	fn ExportMissing = (
		
		local notFoundList = #()
		
		if ( ( GetMissing undefined notFoundList ) == false ) then 
			return false
		
		if ( 0 == notFoundList.count ) then 
		(
			MessageBox "Nothing to export"
			return true
		)
		
		( ExportMap notFoundList )
	),
	
	--
	-- name: ExportSelected
	-- desc: Export selected map geometry
	--
	fn ExportSelected = (

		local exportsel = #()
		exportsel = exportsel + selection
	
		if CheckMissing exportsel == false then return false
		( ExportMap exportsel )
	)

) -- RsMapGeometry struct

-- pipeline/export/maps/mapgeom.ms
