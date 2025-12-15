--AD_Tools.ms
--Andy Davis ©2011 Rockstar London
--Toolbox for creating game artwork

--version 1.2
--new layout and new grey icons

--version 1.3
--some tools now display information in the info panel

--December 2010 version 1.4
--added smooth control to geometry panel
--new Rockstar tab with big buttons for Rockstar tools

--January 2011 version 1.5
--select panel added
--applyMatID button: works with a query function

--July 2011 version 1.6
--callbacks implemented
--hooks up with callbackscript, SelectionInfo.ms

--October 2012 version 1.7
--updated for GTA V project

filein (RsConfigGetWildWestDir() + "script/max/rockstar_london/utils/RSL_dotNetUIOps.ms")
filein "ColorVertices.ms"
filein "MapTools.ms"
filein "SetVertexColor.ms"
filein "PerforceOps.ms"
filein "ApplyRandomColor.ms"

----------------------------------------------------------------------------------------------------------------
--GLOBALS
----------------------------------------------------------------------------------------------------------------
global ADTools
global HideHelpersButton
global ADT_HideGeometryButton
global ADT_HideLightsButton
----------------------------------------------------------------------------------------------------------------
--STRUCTURE
----------------------------------------------------------------------------------------------------------------

struct ADTools_Struct
(
	------------------------------------------------------------------------------------------------------------------------------------------
	--UI VARIABLES
	------------------------------------------------------------------------------------------------------------------------------------------
	
	Form,
	WinLocX = 0,
	WinLocY = 120,
	WinWidth = 320,
	WinHeight = 240,
	ButtonSize = 32,
	IconFolder = RsConfigGetWildWestDir()+"script/max/rockstar_london/images/AD_Icons/",
	ADT_Iconsize = 32,
	StartTab = 0,
	InfoPanel,
	TabPanel,
	SelectPanel,
	SelectTextBox,
	SmoothSlider,
	ApplyMatIDSlider,
	ToolTip,
	UberVariable = #("string", "test"),
	
	--DOTNET VARIABLES
	DS_Fill = (dotNetClass "System.Windows.Forms.DockStyle").Fill,
	Font_Futura = dotNetObject "System.Drawing.Font" "Futura" 8,
	Font_Calibri = dotNetObject "System.Drawing.Font" "Calibri" 8,
	FS_Standard = (dotNetClass "System.Windows.Forms.FlatStyle").Standard,
	SP_Manual =  (dotNetClass "System.Windows.Forms.FormStartPosition").Manual,
	TA_Center =  (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter,
	TA_Left =  (dotNetClass "System.Drawing.ContentAlignment").MiddleLeft,
	RGB_Charcoal = (dotNetClass "System.Drawing.Color").fromARGB 40 40 40,
	RGB_Transparent = (dotNetClass "System.Drawing.Color").transparent,
	RGB_Black = (dotNetClass "System.Drawing.Color").Black,
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--GENERAL FUNCTIONS
	------------------------------------------------------------------------------------------------------------------------------------------
	
	fn RefreshTools =
	(
		filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\RSL_SceneControl.ms")
		filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\AD_Tools\\AD_Tools.ms")
	),
	
	fn FileInWithArgument script argument =
	(
		filein script
		local scriptCommand = getFilenameFile  script
		execute (scriptCommand + " \"" + argument + "\"")
	),
	
	fn MapImage imageName =
	(
		local iconPath = IconFolder + imageName
		return (dotNetClass "System.Drawing.Image").FromFile(iconPath)
	),
	
	fn InitIconButton =
	(
		local newButton = dotNetObject "Button"
		newButton.Size = dotNetObject "System.Drawing.Size" ButtonSize ButtonSize
		newButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Popup
		newButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		newButton.Padding = dotNetObject "System.Windows.Forms.Padding" 0
		return newButton
	),
	
	fn InitButton Tag =
	(
		local newButton = dotNetObject "Button"
		newButton.Size = dotNetObject "System.Drawing.Size" ButtonSize ButtonSize
		newButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Popup
		newButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		newButton.BackgroundImage = MapImage (Tag + ".bmp")
		ToolTip.SetToolTip newButton (ADTools.SplitCasing Tag)
		return newButton
	),
	
	fn InitStandardButton ButtonName =
	(
		local newButton = dotNetObject "Button"
		newButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Standard
		newButton.Width = (ButtonSize * 2)
		newButton.Height = ButtonSize
		newButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		newButton.Text = ButtonName
		newButton.Font = Font_Calibri
		newButton.BackColor = RGB_Transparent
		newButton.ForeColor = RGB_Black
		ToolTip.SetToolTip newButton ButtonName
		return newButton
	),
	
	fn InitUberIcon Tag =
	--new type of button that uses transparent pngs
	(
		local newButton = dotNetObject "Button"
		newButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Standard
		newButton.Width = ButtonSize
		newButton.Height = ButtonSize
		newButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		newButton.BackColor = RGB_Transparent
		ToolTip.SetToolTip newButton (ADTools.SplitCasing Tag)
		newButton.BackgroundImage = MapImage (Tag + ".png")
		return newButton
	),
	
	fn SplitCasing instring capstart:true =
	(
		local regexObject = dotNetObject (regExType = (dotNetClass "System.Text.RegularExpressions.Regex")) (@"(?<!^)(?=[A-Z])")
		local stringArray = regexObject.split instring
		local returnString = stringArray[1]
		if (capstart == true) then returnString[1] = toUpper returnString[1]
		if stringArray.count > 1 then
		(
			for i = 2 to stringArray.count do
			(
				returnString =  returnString + " " + toLower (stringArray[i])
			)
		)
		return returnString
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--LOAD/SAVE FUNCTIONS
	------------------------------------------------------------------------------------------------------------------------------------------
	
	IniFilePath = RsConfigGetWildWestDir()+"script/max/rockstar_london/config/AD_Tools.ini",
	
	fn LoadIniFile =
	(
		local SmoothValue = 45
		try
		(
			ADTools.StartTab = getINISetting ADTools.IniFilePath "ADTools" "StartTab" as integer
			ADTools.WinLocX = getINISetting ADTools.IniFilePath "ADTools" "WinLocX" as integer
			ADTools.WinLocY = getINISetting ADTools.IniFilePath "ADTools" "WinLocY" as integer
			ADTools.WinWidth = getINISetting ADTools.IniFilePath "ADTools" "WinWidth" as integer
			ADTools.WinHeight = getINISetting ADTools.IniFilePath "ADTools" "WinHeight" as integer
			SmoothValue = getINISetting ADTools.IniFilePath "ADTools" "SmoothValue" as integer
		)
		catch()
		ADTools.TabPanel.selectedIndex = ADTools.StartTab
		ADTools.Form.Location = dotNetObject "system.drawing.point" ADTools.WinLocX ADTools.WinLocY
		ADTools.Form.Size = dotNetObject "System.Drawing.Size" ADTools.WinWidth ADTools.WinHeight
		ADTools.SmoothSlider.Value = SmoothValue
		QueryScript = (RsConfigGetProjRootDir() + "/tools/wildwest/script/max/rockstar_london/utils/AD_Tools/SelectionInfo.ms")
		callbacks.addScript #selectionSetChanged fileName:QueryScript id:#ADCallbacks
	),
	
	fn SaveIniFile =
	(
		setINISetting ADTools.IniFilePath "ADTools" "StartTab" (ADTools.StartTab as string)
		setINISetting ADTools.IniFilePath "ADTools" "WinLocX" (ADTools.WinLocX as string)
		setINISetting ADTools.IniFilePath "ADTools" "WinLocY" (ADTools.WinLocY as string)
		setINISetting ADTools.IniFilePath "ADTools" "WinWidth" (ADTools.WinWidth as string)
		setINISetting ADTools.IniFilePath "ADTools" "WinHeight" (ADTools.WinHeight as string)
		setINISetting ADTools.IniFilePath "ADTools" "SmoothValue" (ADTools.SmoothSlider.Value as string)
		callbacks.removeScripts #selectionSetChanged id:#ADCallbacks
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--EVENT HANDLERS
	------------------------------------------------------------------------------------------------------------------------------------------
	
	fn TabClicked =
	(
		ADTools.StartTab = ADTools.TabPanel.selectedIndex
	),
	
	fn SetWindowLocation = 
	(
		ADTools.WinLocX = ADTools.Form.Location.X
		ADTools.WinLocY = ADTools.Form.Location.Y
	),

	fn SetWindowSize =
	(
		ADTools.WinWidth = ADTools.Form.Size.Width
		ADTools.WinHeight = ADTools.Form.Size.Height
	),
	
	fn ClearSelectTextBox =
	(
		ADTools.SelectTextBox.Text = ""
	),
	
	fn SelectObject =
	(
		objSet = for this in objects where (toLower this.name == toLower ADTools.SelectTextBox.text) collect this
		if objSet.count > 0 then
		(
			select objSet
			max zoomext sel
			message = ("\"" + ADTools.SelectTextBox.text + "\"'" + " selected")
			if objSet.count > 1 then message = (message + "\nwarning: " + objSet.count as string + " objects with that name")
			ADTools.InfoPanel.Text = message
		)
		else
		(
			ADTools.InfoPanel.Text = ("\"" + ADTools.SelectTextBox.text + "\"'" + " not found")
		)
	),
	
	fn SelectEnterPressed s e =
	(
		if e.KeyCode == (dotNetClass "System.Windows.Forms.Keys").Enter then
		(
			ADTools.SelectObject()
		)
	),

	
	------------------------------------------------------------------------------------------------------------------------------------------	
	--GENERAL
	------------------------------------------------------------------------------------------------------------------------------------------	
	fn PivotBase = ADTools.FileInWithArgument "AD_SetPivot.ms" "base",
	fn PivotCenter = ADTools.FileInWithArgument "AD_SetPivot.ms" "center",
	fn PivotOrigin = ADTools.FileInWithArgument "AD_SetPivot.ms" "origin",
	fn PivotMatch = filein "PivotMatch.ms",
		
	fn CenterToCenter =
	(
		ADTools.InfoPanel.Text = "Center to center"
		filein "CenterToCenter.ms"
	),
	
	fn XFormReset =
	(
		ADTools.InfoPanel.Text = "Reset transform"
		filein "ResetXForm.ms"
	),
	
	fn ToggleXray = filein "ToggleXray.ms",
	fn Outliner = filein "Outliner.ms",	
	fn SelectByColor = max select by color,
	fn LODEditor = filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\rsl_lodeditor.ms"),
	fn SkinModifier = filein "AD_Skin.ms",
	
	fn LockTransforms = 
	(
		ADTools.InfoPanel.Text = "Transforms locked"
		ADTools.FileInWithArgument "LockTransforms.ms" "on"
	),
	
	fn UnlockTransforms = 
	(
		ADTools.InfoPanel.Text = "Transforms unlocked"
		ADTools.FileInWithArgument "LockTransforms.ms" "off"
	),
	
	fn Export = ADTools.FileInWithArgument "NoExport.ms" "off",
		
	fn NoExport = ADTools.FileInWithArgument "NoExport.ms" "on",
		
	fn ToggleExport = ADTools.FileInWithArgument "NoExport.ms" "toggle",
		
	fn WirecolorTool =
	(
		ADTools.InfoPanel.Text = "Wirecolor Tool"
		filein "WirecolorTool.ms"
	),
	
	fn Dimensions = 
	(
		objDimensions = filein "AD_Dimensions.ms"
		if objDimensions == undefined then
		(
			ADTools.InfoPanel.Text = "Please select an object"
		)
		else
		(
			ADTools.InfoPanel.Text = objDimensions
		)
	),
	
	fn MeasureDistance = 
	(
		DistanceValue = filein "MeasureDistance.ms"
		if DistanceValue != undefined then
		(
			ADTools.InfoPanel.Text = ("Distance is " + (DistanceValue as string))
		)
		else
		(
			ADTools.InfoPanel.Text = "Please select two objects"
		)
	),
	
	fn AttributeTool = 
	(
		ADTools.InfoPanel.Text = "Attribute tool"
		filein "AttributeTool.ms"
	),
	
	fn ToggleCommandPanel =
	(
		filein "ToggleCommandPanel.ms"
		ADTools.InfoPanel.Text = "Command panel on"
	),
	
	fn PropCollisionTool =
	(
		ADTools.InfoPanel.Text = "Prop Collision Tool"
		filein "PropCollisionTool.ms"
	),
	
	fn Autoprimitive =
	(
		ADTools.InfoPanel.Text = "Autoprimitive"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/Autoprimitive.ms")
	),
	
	fn ToggleCollisionMesh =
	(
		ADTools.InfoPanel.Text = "Toggle collision mesh"
		filein "ToggleCollisionMesh.ms"
	),
	
	fn SceneControl =
	(
		ADTools.InfoPanel.Text = "Scene Control"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_SceneControl.ms")
	),
	
	fn Uberpoint =
	(
		filein "Uberpoint.ms"
	),
	
	fn MP3Units =
	(
		ADTools.InfoPanel.Text = "Max Payne 3 units"
		ADTools.FileInWithArgument "SetUnits.ms" "Max Payne 3"
	),
	
	fn BlokUnits =
	(
		ADTools.InfoPanel.Text = "Blok units"
		ADTools.FileInWithArgument "SetUnits.ms" "Blok"
	),
	
	fn IncreaseGridResolution =
	(
		ADTools.FileInWithArgument "GridResolution.ms" "increase"
	),
	
	fn DecreaseGridResolution =
	(
		ADTools.FileInWithArgument "GridResolution.ms" "decrease"
	),
	
	fn ToggleGrid =
	(
		try(ADTools.InfoPanel.Text = "Toggle grid")
		catch()
		max grid toggle
	),
	
	fn Blok =
	(
		ADTools.InfoPanel.Text = "Open Blok"
		loadMaxFile "c:\Archive\Max\Blok.max"
	),
	
	fn SetConstraint = filein "SetConstraint.ms",
	fn KillConstraints = filein "KillConstraints.ms",
	
	fn Lister =
	(
		filein "Lister.ms"
		ADTools.InfoPanel.Text = "Lister"
	),
	
	fn ToggleViewportColor =	
	(
		ADTools.InfoPanel.Text = "Toggle viewport color"
		filein "ToggleViewportColor.ms"
	),
		
	fn PathFinder = filein "PathFinder.ms",
		
	fn OpenMP3Scene = filein "OpenMP3Scene.ms",
		
	fn RandomSelect =
	(
		ADTools.InfoPanel.Text = "Random select"
		filein "ZZ_RandomSelector.mse"
	),
	
	fn LODCircle =
	(
		ADTools.InfoPanel.Text = "LOD Circle"
		filein "LODCircle.ms"
	),
	
	fn PlanePortalToggle =
	(
		ADTools.InfoPanel.Text = "Plane to portal toggle"
		filein "PlanePortalToggle.ms"
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------	
	--GEOMETRY
	------------------------------------------------------------------------------------------------------------------------------------------	
	
	fn EdgeLoop s e = filein "AD_EdgeLoop.ms",
	fn Zap s e = filein "Zap.ms",
	fn MoveToLast s e = filein "AD_MoveToLast.ms",
	fn XFormFreeze s e = filein "AD_FreezeXForm.ms",
	fn MoveToOrigin s e = filein "MoveToOrigin.ms",
	fn ConnectEdges s e = filein "AD_Connect.ms",
	fn SplitEdges s e = filein "AD_SplitEdges.ms",
	fn HideSelectedPolys s e = ADTools.FileInWithArgument "HidePolys.ms" "hideselected",
	fn HideUnselectedPolys s e = ADTools.FileInWithArgument "HidePolys.ms" "hideunselected",
	fn UnhideAllPolys s e = ADTools.FileInWithArgument "HidePolys.ms" "unhideall",
	
	fn ConvertToEditablePoly =
	(
		ADTools.InfoPanel.Text = "Convert to editable poly"
		macros.run "Modifier Stack" "Convert_to_Poly"
	),
	
	fn GrowSelection =
	(
		ADTools.InfoPanel.Text = "Grow selection"
		macros.run "Editable Polygon Object" "EPoly_Grow"
	),
	
	fn ShrinkSelection =
	(
		ADTools.InfoPanel.Text = "Shrink selection"
		macros.run "Editable Polygon Object" "EPoly_Shrink"
	),
	
	fn PolySmooth =
	(
		ADTools.FileInWithArgument "PolySmooth.ms" (ADTools.SmoothSlider.Value as string)
	),
	
	fn CapHoles =
	(
		ADTools.InfoPanel.Text = "Cap holes"
		filein "CapHoles.ms"
	),
	
	fn ShapeFromSelection =
	(
		ADTools.InfoPanel.Text = "Shape from selection"
		filein "ShapeFromSelection.ms"
	),
	
	fn SetCollisionType s e =	ADTools.FileInWithArgument "SetCollisionType.ms" s.Tag,
	
	fn HighPolyList =
	(
		ADTools.InfoPanel.Text = "High poly list"
		filein "HighPolyList.ms"
	),
	
	fn CollisionSelector =
	(
		ADTools.InfoPanel.Text = "CollisionSelector"
		filein "CollisionSelector.ms"
	),
	
	fn MayaLoft =
	(
		ADTools.InfoPanel.Text = "Collision Selector"
		filein "MayaLoft.ms"
	),
	
	fn BackFaceCull = 
	(
		ADTools.InfoPanel.Text = "Backface cull"
		for this in selection where superclassof this == GeometryClass and classof this != XrefObject do this.backFaceCull = true
	),
	
	fn BoxPolyToggle =
	(
		ADTools.InfoPanel.Text = "Box/Poly Toggle"
		filein "BoxPolyToggle.ms"
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------	
	--TEXTURE/LIGHT
	------------------------------------------------------------------------------------------------------------------------------------------	
	fn TestTexture s e = filein "AD_TestTexture.ms",
	fn MaxUVTransform s e = filein "AD_UVTransform.ms",
	fn BoxMap = filein "AD_BoxMap.ms",
	fn FlipUVsH = ADTools.FileInWithArgument "AD_FlipUVs.ms" "horizontal",
	fn FlipUVsV = ADTools.FileInWithArgument "AD_FlipUVs.ms" "vertical",
		
	fn ToggleVertexColors =
	(
		ADTools.InfoPanel.Text = "Toggle vertex colors"
		filein "ToggleVertexColors.ms"
	),
	
	fn ToggleVertexAlpha =
	(
		ADTools.InfoPanel.Text = "Toggle vertex alpha"
		filein "ToggleVertexAlpha.ms"
	),
	
	fn SetVC s e =
	(
		local targetColor = (color s.BackColor.r s.BackColor.g s.BackColor.b)
		local mapChannel = s.Tag
		SetVertexColor targetColor mapChannel
	),
	
	fn ClearMaterials =
	(
		ADTools.InfoPanel.Text = "Clear materials"
		filein "AD_ClearMaterials.ms"
	),
	
	fn ShowMaps =
	(
		ADTools.InfoPanel.Text = "Show maps in viewport"
		filein "ShowMapsInViewport.ms"
	),
	
	fn ToggleTextures =
	(
		ADTools.InfoPanel.Text = "Toggle texture maps"
		filein "ToggleTextures.ms"
	),
	
	fn ToggleShaded =
	(
		ADTools.InfoPanel.Text = "Toggle shaded"
		filein "ToggleShaded.ms"
	),
	
	fn ApplyMatID s e =
	(
		IDValue = s.parent.Controls.Item[1].value
		ADTools.FileInWithArgument "ApplyMatID.ms" (IDValue as string)
	),
	
	fn Query =
	(
		filein "Query.ms"
	),
	
	fn GetMaterial =
	(
		filein "GetMaterial.ms"
	),
	
	fn ApplyMaterial =
	(
		filein "ApplyMaterial.ms"
	),
	
	fn ApplyCollisionShader =
	(
		filein "ApplyCollisionShader.ms"
		ADTools.InfoPanel.Text = "Apply collision shader"
	),
	
	fn ApplyGreyShader =
	(
		filein "ApplyGreyShader.ms"
		ADTools.InfoPanel.Text = "Apply grey shader"
	),
	
	fn ApplyTestShader =
	(
		filein "ApplyTestShader.ms"
		ADTools.InfoPanel.Text = "Apply test shader"
	),
	
	fn ToggleDefaultLighting =
	(
		max default lighting toggle
		ADTools.InfoPanel.Text = "Toggle default lighting"
	),
	
	fn ShowMaterials =
	(
		filein "ShowMaterials.ms"
	),
	
	fn CopyUVs =
	(
		CopyMapFace()
	),
	
	fn PasteUVs =
	(
		PasteMapFace()
	),
	
	fn CycleUVs =
	(
		CycleMapFaces()
	),
	
	fn FixMultimaterial =
	(
		filein "FixMultimaterial.ms"
	),
	
	fn Automap =
	(
		filein "Automap.ms"
		macros.run "Modifier Stack" "Collapse_Stack"
		ADTools.InfoPanel.text = "Automap"
	),
	
	fn MaterialViewer =
	(
		filein "MaterialViewer.ms"
		ADTools.InfoPanel.text = "Material viewer"
	),
	
	fn TextureFromShader =
	(
		filein "TextureFromShader.ms"
	),
	
	fn ApplyRandomGray =
	(
		ApplyRandomColor color1:(color 40 40 40) color2:(color 180 180 180) isgradient:true
	),
	
	fn ApplyRandomYellow =
	(
		ApplyRandomColor color1:(color 180 180 0) color2:(color 255 255 255) isgradient:true
	),
	
	fn ApplyRandomRainbow =
	(
		ApplyRandomColor()
	),
	
	fn Matter =
	(
		filein "Matter.ms"
	),
	
	fn SelectTXDOrphans =
	(
		ADTools.InfoPanel.Text = "Select TXD Orphans"
		filein "SelectTXDOrphans.ms"
	),
	
	fn FixMaterialNames =
	(
		ADTools.InfoPanel.Text = "Fix Multimaterial names"
		filein "FixMaterialNames.ms"
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------	
	--ROCKSTAR
	------------------------------------------------------------------------------------------------------------------------------------------
	
	fn LODBaker =
	(
		ADTools.InfoPanel.Text = "LOD Baker"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/rsl_lodbaker.ms")
	),
	
	fn PropViewer =
	(
		ADTools.InfoPanel.Text = "Prop Viewer"
-- 		macros.run "Prop" "propviewer"
		DOSCommand ("X:\\payne\\tools\\bin\\PropViewer_RSL\\PropViewer.exe")
	),
	
	fn MapExport =
	(
		ADTools.InfoPanel.Text = "Map export"
		filein "rockstar/export/map.ms"
	),
	
	fn PT_WirecolorTool = 
	(
		ADTools.InfoPanel.Text = "Attribute tool"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_WireColorSetting.ms")
	),
	
	fn CollisionOps = 
	(
		ADTools.InfoPanel.Text = "Collision Ops"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_CollisionOps2.ms")
	),
	
	fn TXDOps = 
	(
		ADTools.InfoPanel.Text = "TXD Ops"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_TXDOps2.ms")
	),
	
	fn SimpleLevelCreator =
	(
		ADTools.InfoPanel.Text = "Simple Level Creator"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/design/rsl_simplelevelcreator.ms")
	),
	
	fn SceneStats =
	(
		ADTools.InfoPanel.Text = "Scene Stats"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_SceneMemoryStats.ms")
	),
	
	fn TextureStats =
	(
		ADTools.InfoPanel.Text = "Texture Stats"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/TextureStats.ms")
	),
	
	fn PropTXDOps = 
	(
		ADTools.InfoPanel.Text = "Prop TXD Ops"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_PropTXDOps.ms")
	),
	
	fn MaterialLibraryOps = 
	(
		ADTools.InfoPanel.Text = "Material Library Ops"
		filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/helpers/RSL_MaterialLibraryOps.ms")
	),
	
	fn OpenVFav2NE =
	(
		if (loadMaxFile (RsConfigGetProjRootDir() + "payne_art\\Maps\\v_fav2\\fa_mp2ne.max")) then
		(
-- 			PerforceCheckout (RsConfigGetProjRootDir() + "payne_art/Maps/v_fav2/fa_mp2ne.max")
			ADTools.InfoPanel.Text = "v_fav2 loaded"
			ADTools.RefreshTools()
		)
		else ADTools.InfoPanel.Text = "v_fav2 failed to load"
	),
	
	fn OpenVFav1SE =
	(
		if (loadMaxFile (RsConfigGetProjRootDir() + "payne_art/Maps/v_fav1/fa_mp1se.max")) then
		(
			ADTools.InfoPanel.Text = "v_fav1 loaded"
			ADTools.RefreshTools()
		)
		else ADTools.InfoPanel.Text = "v_fav1 failed to load"
	),
	
	fn OpenBlok =
	(
		if (loadMaxFile ("c:\\archive\\projects\\max\\blok.max")) then
		(
			ADTools.InfoPanel.Text = "blok loaded"
			ADTools.RefreshTools()
		)
		else ADTools.InfoPanel.Text = "blok failed to load"
	),
	
	fn OpenBG =
	(
		if (loadMaxFile ("C:\\Users\\adavis\\Documents\\My Dropbox\\Projects\\Robogammon\\Robogammon.max")) then
		(
			ADTools.InfoPanel.Text = "BG loaded"
			ADTools.RefreshTools()
		)
		else ADTools.InfoPanel.Text = "BG failed to load"
	),
	
	fn OpenVNYABG =
	(
		if (loadMaxFile (RsConfigGetProjRootDir() + "payne_art/Maps/v_ny_alleys/nya_bg.max")) then
		(
			ADTools.InfoPanel.Text = "nya_bg loaded"
			ADTools.RefreshTools()
		)
		else ADTools.InfoPanel.Text = "nya_bg failed to load"
	),
	
	fn OpenVNYAGar =
	(
		if (loadMaxFile (RsConfigGetProjRootDir() + "payne_art/Maps/v_ny_alleys/nya_gar.max")) then
		(
			ADTools.InfoPanel.Text = "nya_gar loaded"
			ADTools.RefreshTools()
		)
		else ADTools.InfoPanel.Text = "nya_gar failed to load"
	),
	
	fn OpenVBusdepBG =
	(
		if (loadMaxFile (RsConfigGetProjRootDir() + "payne_art\\Maps\\v_busdep\\v_bus_bg.max")) then
		(
			ADTools.InfoPanel.Text = "v_bus_bg loaded"
			ADTools.RefreshTools()
		)
		else ADTools.InfoPanel.Text = "v_bus_bg failed to load"
	),
	
	------------------------------------------------------------------------------------------------------------------------------------------
	--UI
	------------------------------------------------------------------------------------------------------------------------------------------
	fn CreateUI =
	(		
		-- form setup
		Form = dotNetObject "maxCustomControls.maxForm"
		Form.MaximumSize = dotNetObject "System.Drawing.Size" 1600 1280
		Form.MinimumSize = dotNetObject "System.Drawing.Size" 254 150
		Form.Size = dotNetObject "System.Drawing.Size" WinWidth WinHeight	
		Form.Text = "AD Tools 1.7"
		Form.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		Form.FormBorderStyle =  (dotNetClass "System.Windows.Forms.FormBorderStyle").Sizable
		dotNet.AddEventHandler Form "Load" LoadIniFile
		dotNet.AddEventHandler Form "Closing" SaveIniFile
		dotNet.AddEventHandler Form "Move" SetWindowLocation
		dotNet.AddEventHandler Form "Resize" SetWindowSize
		
		Table = dotNetObject "TableLayoutPanel"
		Table.Dock = DS_Fill
		Form.Controls.Add Table
		Table.RowCount = 3
		Table.rowStyles.add (RS_dotNetObject.rowStyleObject "percent" 100)
		Table.rowStyles.add (RS_dotNetObject.rowStyleObject "absolute" 36)
		Table.rowStyles.add (RS_dotNetObject.rowStyleObject "absolute" 25)
		Form.Controls.Add Table
		
		------------------------------------------------------------------------------------------------------------------------------------------
		--MENU PANEL
		------------------------------------------------------------------------------------------------------------------------------------------
		
		ToolTip = dotnetobject "ToolTip"
		
		TabPanel = dotNetObject "System.Windows.Forms.TabControl"
		TabPanel.Dock = DS_Fill
		TabPanel.Font = dotNetObject "System.Drawing.Font" "Futura" 7
		Table.Controls.Add TabPanel 0 0
		ADT_Tab1 = dotNetObject "System.Windows.Forms.TabPage"
		ADT_Tab2 = dotNetObject "System.Windows.Forms.TabPage"
		ADT_Tab3 = dotNetObject "System.Windows.Forms.TabPage"
		ADT_Tab4 = dotNetObject "System.Windows.Forms.TabPage"
		ADT_Tab1.text = "General"
		ADT_Tab2.text = "Geometry"
		ADT_Tab3.text = "Texure/Light"
		ADT_Tab4.text = "Rockstar"
		TabPanel.Controls.Add ADT_Tab1
		TabPanel.Controls.Add ADT_Tab2
		TabPanel.Controls.Add ADT_Tab3
		TabPanel.Controls.Add ADT_Tab4
		dotNet.AddEventHandler TabPanel "SelectedIndexChanged" TabClicked
		
		------------------------------------------------------------------------------------------------------------------------------------------
		--CONTROL DEFINITIONS
		------------------------------------------------------------------------------------------------------------------------------------------
		
		--smooth panel
		SmoothPanel = dotNetObject "TableLayoutPanel"
		SmoothPanel.Width = 96
		SmoothPanel.Height = 32
		SmoothPanel.BackColor = RGB_Transparent
		SmoothPanel.RowCount = 1
		SmoothPanel.rowStyles.add (RS_dotNetObject.rowStyleObject "absolute" 26)
		SmoothPanel.ColumnCount = 2
		SmoothPanel.ColumnStyles.add (RS_dotNetObject.ColumnStyleObject "absolute" 52)
		SmoothPanel.ColumnStyles.add (RS_dotNetObject.ColumnStyleObject "absolute" 48)
		SmoothPanel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		SmoothPanel.BackgroundImage = MapImage "Blank.bmp"
		
		SmoothButton = dotNetObject "Button"
		SmoothButton.Text = "SMOOTH"
		SmoothButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Standard
		SmoothButton.Font = dotNetObject "System.Drawing.Font" "Calibri" 7
		SmoothButton.Size = dotNetObject "System.Drawing.Size" ButtonSize ButtonSize
		SmoothButton.Dock = DS_Fill
		SmoothButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		ToolTip.SetToolTip SmoothButton "Poly smooth"
		dotNet.AddEventHandler SmoothButton "Click" PolySmooth
		SmoothPanel.Controls.Add SmoothButton 0 0
		
		SmoothSlider = dotNetObject "NumericUpDown"
		SmoothSlider.Dock = DS_Fill
		SmoothSlider.Maximum = 180
		SmoothSlider.Minimum = 0
		SmoothSlider.Margin = dotNetObject "System.Windows.Forms.Padding" 5
		SmoothSlider.Height = 32
		SmoothPanel.Controls.Add SmoothSlider 1 0	
		
		------------------------------------------------------------------------------------------------------------------------------------------
		
		------------------------------------------------------------------------------------------------------------------------------------------
		--GENERAL PANEL
		------------------------------------------------------------------------------------------------------------------------------------------
		GeneralPanel = dotNetObject "System.Windows.Forms.FlowLayoutPanel"
		GeneralPanel.Dock = DS_Fill
		GeneralPanel.BackColor = RGB_Charcoal
		ADT_Tab1.Controls.Add GeneralPanel
		
		OpenMP3SceneButton = InitUberIcon "OpenMP3Scene"
		ToolTip.SetToolTip OpenMP3SceneButton "Open MP3 Scene"
		dotNet.AddEventHandler OpenMP3SceneButton "Click" OpenMP3Scene
		GeneralPanel.Controls.Add OpenMP3SceneButton
		
		SceneControlButton = InitUberIcon "SceneControl"
		dotNet.AddEventHandler SceneControlButton "Click" SceneControl
		GeneralPanel.Controls.Add SceneControlButton
		
		PivotToOriginButton = InitUberIcon "PivotToOrigin"
		dotNet.AddEventHandler PivotToOriginButton "Click" PivotOrigin
		GeneralPanel.Controls.Add PivotToOriginButton
		
		PivotToBaseButton = InitUberIcon "PivotToBase"
		dotNet.AddEventHandler PivotToBaseButton "Click" PivotBase
		GeneralPanel.Controls.Add PivotToBaseButton
		
		PivotToCenterButton = InitUberIcon "PivotToCenter"
		dotNet.AddEventHandler PivotToCenterButton "Click" PivotCenter
		GeneralPanel.Controls.Add PivotToCenterButton
		
		PivotMatchButton = InitIconButton()
		PivotMatchButton.BackgroundImage = MapImage "AD_PivotMatch.bmp"
		ToolTip.SetToolTip PivotMatchButton "Pivot match"
		dotNet.AddEventHandler PivotMatchButton "Click" PivotMatch
		GeneralPanel.Controls.Add PivotMatchButton
		
		MoveToLastButton = InitIconButton()
		MoveToLastButton.BackgroundImage = MapImage "AD_MoveToLast.bmp"
		ToolTip.SetToolTip MoveToLastButton "Move objects to the last selected object's pivot"
		dotNet.AddEventHandler MoveToLastButton "Click" MoveToLast
		GeneralPanel.Controls.Add MoveToLastButton
		
		CenterToCenterButton = InitIconButton()
		CenterToCenterButton.BackgroundImage = MapImage "CenterToCenter.bmp"
		ToolTip.SetToolTip CenterToCenterButton "Move objects to the last selected object's center"
		dotNet.AddEventHandler CenterToCenterButton "Click" CenterToCenter
		GeneralPanel.Controls.Add CenterToCenterButton
		
		ResetXFormButton = InitIconButton()
		ResetXFormButton.BackgroundImage = MapImage "AD_ResetXForm.bmp"
		ToolTip.SetToolTip ResetXFormButton "Reset transform"
		dotNet.AddEventHandler ResetXFormButton "Click" XFormReset
		GeneralPanel.Controls.Add ResetXFormButton
		
		MoveToOriginButton = InitUberIcon "MoveToOrigin"
		dotNet.AddEventHandler MoveToOriginButton "Click" MoveToOrigin
		GeneralPanel.Controls.Add MoveToOriginButton
		
		OutlinerButton = InitUberIcon "Outliner"
		dotNet.AddEventHandler OutlinerButton "Click" Outliner
		GeneralPanel.Controls.Add OutlinerButton
		
		DimensionsButton = InitIconButton()
		DimensionsButton.BackgroundImage = MapImage "AD_Dimensions.bmp"
		ToolTip.SetToolTip DimensionsButton "Print dimensions"
		dotNet.AddEventHandler DimensionsButton "Click" Dimensions
		GeneralPanel.Controls.Add DimensionsButton
		
		MeasureDistanceButton = InitIconButton()
		MeasureDistanceButton.BackgroundImage = MapImage "MeasureDistance.bmp"
		ToolTip.SetToolTip MeasureDistanceButton "Measure distance between two objects"
		dotNet.AddEventHandler MeasureDistanceButton "Click" MeasureDistance
		GeneralPanel.Controls.Add MeasureDistanceButton
		
		SkinButton = InitIconButton()
		SkinButton.BackgroundImage = MapImage "AD_Skin.bmp"
		ToolTip.SetToolTip SkinButton "Skin modifier"
		dotNet.AddEventHandler SkinButton "Click" SkinModifier
		GeneralPanel.Controls.Add SkinButton
		
		LockTransformsButton = InitUberIcon "LockTransforms"
		dotNet.AddEventHandler LockTransformsButton "Click" LockTransforms
		GeneralPanel.Controls.Add LockTransformsButton
		
		UnlockTransformsButton = InitUberIcon "UnlockTransforms"
		dotNet.AddEventHandler UnlockTransformsButton "Click" UnlockTransforms
		GeneralPanel.Controls.Add UnlockTransformsButton
		
		WirecolorToolButton = InitButton "WirecolorTool"
		dotNet.AddEventHandler WirecolorToolButton "Click" WirecolorTool
		GeneralPanel.Controls.Add WirecolorToolButton
		
		SelectByColorButton = InitIconButton()
		SelectByColorButton.BackgroundImage = MapImage "AD_SelectByColor.bmp"
		ToolTip.SetToolTip SelectByColorButton "Select by Color"
		dotNet.AddEventHandler SelectByColorButton "Click" SelectByColor
		GeneralPanel.Controls.Add SelectByColorButton
		
		AttributeToolButton =InitButton "AttributeTool"
		dotNet.AddEventHandler AttributeToolButton "Click" AttributeTool
		GeneralPanel.Controls.Add AttributeToolButton
		
		ToggleCommandPanelButton = InitButton "ToggleCommandPanel"
		dotNet.AddEventHandler ToggleCommandPanelButton "Click" ToggleCommandPanel
		GeneralPanel.Controls.Add ToggleCommandPanelButton
		
		MP3UnitsButton = InitStandardButton "MP3 Units"
		dotNet.AddEventHandler MP3UnitsButton "Click" MP3Units
		GeneralPanel.Controls.Add MP3UnitsButton
		
		BlokUnitsButton = InitStandardButton "Blok Units"
		dotNet.AddEventHandler BlokUnitsButton "Click" BlokUnits
		GeneralPanel.Controls.Add BlokUnitsButton
		
		ToggleGridButton = InitUberIcon "ToggleGrid"
		dotNet.AddEventHandler ToggleGridButton "Click" ToggleGrid
		GeneralPanel.Controls.Add ToggleGridButton
		
		IncreaseGridResolutionButton = InitUberIcon "IncreaseGridResolution"
		dotNet.AddEventHandler IncreaseGridResolutionButton "Click" IncreaseGridResolution
		GeneralPanel.Controls.Add IncreaseGridResolutionButton
		
		DecreaseGridResolutionButton = InitUberIcon "DecreaseGridResolution"
		dotNet.AddEventHandler DecreaseGridResolutionButton "Click" DecreaseGridResolution
		GeneralPanel.Controls.Add DecreaseGridResolutionButton
		
		BlokButton = InitUberIcon "Blok"
		dotNet.AddEventHandler BlokButton "Click" Blok
		GeneralPanel.Controls.Add BlokButton
		
		MapExportButton = InitUberIcon "Export"
		dotNet.AddEventHandler MapExportButton "Click" MapExport
		GeneralPanel.Controls.Add MapExportButton
		
		UberpointButton = InitUberIcon "Uberpoint"
		dotNet.AddEventHandler UberpointButton "Click" Uberpoint
		GeneralPanel.Controls.Add UberpointButton
		
		SetConstraintButton = InitUberIcon "SetConstraint"
		dotNet.AddEventHandler SetConstraintButton "Click" SetConstraint
		GeneralPanel.Controls.Add SetConstraintButton
		
		KillConstraintsButton = InitUberIcon "KillConstraints"
		dotNet.AddEventHandler KillConstraintsButton "Click" KillConstraints
		GeneralPanel.Controls.Add KillConstraintsButton
		
		ListerButton = InitButton "Lister"
		dotNet.AddEventHandler ListerButton "Click" Lister
		GeneralPanel.Controls.Add ListerButton
		
		CheckoutCurrentSceneButton = InitUberIcon "CheckoutCurrentScene"
		dotNet.AddEventHandler CheckoutCurrentSceneButton "Click" CheckoutCurrentScene
		GeneralPanel.Controls.Add CheckoutCurrentSceneButton
		
		ToggleViewportColorButton = InitUberIcon "ToggleViewportColor"
		dotNet.AddEventHandler ToggleViewportColorButton "Click" ToggleViewportColor
		GeneralPanel.Controls.Add ToggleViewportColorButton
		
		PathFinderButton = InitUberIcon "PathFinder"
		dotNet.AddEventHandler PathFinderButton "Click" PathFinder
		GeneralPanel.Controls.Add PathFinderButton
		
		RandomSelectButton = InitStandardButton "Random Select"
		dotNet.AddEventHandler RandomSelectButton "Click" RandomSelect
		GeneralPanel.Controls.Add RandomSelectButton
		
		LODCircleButton = InitStandardButton "LOD Circle"
		dotNet.AddEventHandler LODCircleButton "Click" LODCircle
		GeneralPanel.Controls.Add LODCircleButton
		
		PlanePortalToggleButton = InitStandardButton "Plane To Portal"
		dotNet.AddEventHandler PlanePortalToggleButton "Click" PlanePortalToggle
		Generalpanel.Controls.Add PlanePortalToggleButton
		
		------------------------------------------------------------------------------------------------------------------------------------------
		--GEOMETRY PANEL
		------------------------------------------------------------------------------------------------------------------------------------------
		GeometryPanel = dotNetObject "System.Windows.Forms.FlowLayoutPanel"
		GeometryPanel.Dock = DS_Fill
		GeometryPanel.BackColor = RGB_Charcoal
		ADT_Tab2.Controls.Add GeometryPanel
		
		HideUnselectedPolysButton = InitUberIcon "HideUnselectedPolys"
		dotNet.AddEventHandler HideUnselectedPolysButton "Click" HideUnselectedPolys
		GeometryPanel.Controls.Add HideUnselectedPolysButton
		
		HideSelectedPolysButton = InitUberIcon "HideSelectedPolys"
		dotNet.AddEventHandler HideSelectedPolysButton "Click" HideSelectedPolys
		GeometryPanel.Controls.Add HideSelectedPolysButton
		
		UnhideAllPolysButton = InitUberIcon "UnhideAllPolys"
		dotNet.AddEventHandler UnhideAllPolysButton "Click" UnhideAllPolys
		GeometryPanel.Controls.Add UnhideAllPolysButton
		
		GeometryPanel.Controls.Add SmoothPanel
		
		EdgeLoopButton = InitIconButton()
		EdgeLoopButton.BackgroundImage = MapImage "AD_EdgeLoop.bmp"
		ToolTip.SetToolTip EdgeLoopButton "Connect edges"
		dotNet.AddEventHandler EdgeLoopButton "Click" EdgeLoop
		GeometryPanel.Controls.Add EdgeLoopButton
		
		ConnectButton = InitIconButton()
		ConnectButton.BackgroundImage = MapImage "AD_Connect.bmp"
		ToolTip.SetToolTip ConnectButton "Connect edges"
		dotNet.AddEventHandler ConnectButton "Click" ConnectEdges
		GeometryPanel.Controls.Add ConnectButton
		
		SplitEdgesButton = InitIconButton()
		SplitEdgesButton.BackgroundImage = MapImage "AD_SplitEdges.bmp"
		ToolTip.SetToolTip SplitEdgesButton "Split edges"
		dotNet.AddEventHandler SplitEdgesButton "Click" SplitEdges
		GeometryPanel.Controls.Add SplitEdgesButton
		
		ConvertToPolyButton = InitButton "ConvertToEditablePoly"
		dotNet.AddEventHandler ConvertToPolyButton "Click" ConvertToEditablePoly
-- 		GeometryPanel.Controls.Add ConvertToPolyButton
		
		ShrinkSelectionButton = InitButton "ShrinkSelection"
		dotNet.AddEventHandler ShrinkSelectionButton "Click" ShrinkSelection
		GeometryPanel.Controls.Add ShrinkSelectionButton
		
		GrowSelectionButton = InitButton "GrowSelection"
		dotNet.AddEventHandler GrowSelectionButton "Click" GrowSelection
		GeometryPanel.Controls.Add GrowSelectionButton
		
		AutoprimitiveButton = InitButton "Autoprimitive"
		dotNet.AddEventHandler AutoprimitiveButton "Click" Autoprimitive
		GeometryPanel.Controls.Add AutoprimitiveButton
		
		CapHolesButton = InitButton "CapHoles"
		CapHolesButton.BackgroundImage = MapImage "CapHoles.bmp"
		ToolTip.SetToolTip CapHolesButton "Cap holes"
		dotNet.AddEventHandler CapHolesButton "Click" CapHoles
		GeometryPanel.Controls.Add CapHolesButton
		
		ShapeFromSelectionButton = InitButton "ShapeFromSelection"
		dotNet.AddEventHandler ShapeFromSelectionButton "Click" ShapeFromSelection
		GeometryPanel.Controls.Add ShapeFromSelectionButton
		
		ZapButton = InitButton "Zap"
		dotNet.AddEventHandler ZapButton "Click" Zap
		GeometryPanel.Controls.Add ZapButton
		
		ToggleXrayButton = InitIconButton()
		ToggleXrayButton.BackgroundImage = MapImage "AD_Xray.bmp"
		ToolTip.SetToolTip ToggleXrayButton "Toggle Xray"
		dotNet.AddEventHandler ToggleXrayButton "Click" ToggleXray
		GeometryPanel.Controls.Add ToggleXrayButton
		
		PropCollisionToolButton = InitButton "PropCollisionTool"
		dotNet.AddEventHandler PropCollisionToolButton "Click" PropCollisionTool
		GeometryPanel.Controls.Add PropCollisionToolButton
		
		ToggleCollisionMeshButton = InitButton "ToggleCollisionMesh"
		dotNet.AddEventHandler ToggleCollisionMeshButton "Click" ToggleCollisionMesh
		GeometryPanel.Controls.Add ToggleCollisionMeshButton
		
		ToggleTexturesButton = InitButton "ToggleTextures"
		dotNet.AddEventHandler ToggleTexturesButton "Click" ToggleTextures
		GeometryPanel.Controls.Add ToggleTexturesButton
		
		ToggleVertexColorsButton = InitButton "ToggleVertexColors"
		dotNet.AddEventHandler ToggleVertexColorsButton "Click" ToggleVertexColors
		GeometryPanel.Controls.Add ToggleVertexColorsButton
		
		ToggleShadedButton = InitButton "ToggleShaded"
		dotNet.AddEventHandler ToggleShadedButton "Click" ToggleShaded
		GeometryPanel.Controls.Add ToggleShadedButton
		
		CollisionDefaultButton = InitUberIcon "CollisionDefault"
		CollisionDefaultButton.Tag = "default"
		dotNet.AddEventHandler CollisionDefaultButton "Click" SetCollisionType
		GeometryPanel.Controls.Add CollisionDefaultButton
		
		CollisionCombiButton = InitUberIcon "CollisionCombi"
		CollisionCombiButton.Tag = "combi"
		dotNet.AddEventHandler CollisionCombiButton "Click" SetCollisionType
		GeometryPanel.Controls.Add CollisionCombiButton
		
		CollisionHiDetailButton = InitUberIcon "CollisionHiDetail"
		CollisionHiDetailButton.Tag = "hidetail"
		dotNet.AddEventHandler CollisionHiDetailButton "Click" SetCollisionType
		GeometryPanel.Controls.Add CollisionHiDetailButton
		
		CollisionPhysicsButton = InitUberIcon "CollisionPhysics"
		CollisionPhysicsButton.Tag = "physics"
		dotNet.AddEventHandler CollisionPhysicsButton "Click" SetCollisionType
		GeometryPanel.Controls.Add CollisionPhysicsButton
		
		CollisionRampButton = InitUberIcon "CollisionRamp"
		CollisionRampButton.Tag = "ramp"
		dotNet.AddEventHandler CollisionRampButton "Click" SetCollisionType
		GeometryPanel.Controls.Add CollisionRampButton
		
		CollisionStairButton = InitUberIcon "CollisionStair"
		CollisionStairButton.Tag = "stair"
		dotNet.AddEventHandler CollisionStairButton "Click" SetCollisionType
		GeometryPanel.Controls.Add CollisionStairButton
		
		NoExportButton = InitIconButton()
		NoExportButton.BackgroundImage = MapImage "AD_NoExportOn.bmp"
		ToolTip.SetToolTip NoExportButton "Set no export flags"
		dotNet.AddEventHandler NoExportButton "Click" NoExport
		GeometryPanel.Controls.Add NoExportButton
		
		ExportButton = InitIconButton()
		ExportButton.BackgroundImage = MapImage "AD_NoExportOff.bmp"
		ToolTip.SetToolTip ExportButton "Remove no export flags"
		dotNet.AddEventHandler ExportButton "Click" Export
		GeometryPanel.Controls.Add ExportButton
		
		ToggleExportButton = InitIconButton()
		ToggleExportButton.BackgroundImage = MapImage "AD_NoExportToggle.bmp"
		ToolTip.SetToolTip ToggleExportButton "Toggle no export flags"
		dotNet.AddEventHandler ToggleExportButton "Click" ToggleExport
		GeometryPanel.Controls.Add ToggleExportButton
		
		UberpointButton = InitUberIcon "Uberpoint"
		dotNet.AddEventHandler UberpointButton "Click" Uberpoint
		GeometryPanel.Controls.Add UberpointButton
		
		MapExportButton = InitUberIcon "Export"
		dotNet.AddEventHandler MapExportButton "Click" MapExport
		GeometryPanel.Controls.Add MapExportButton
		
		HighPolyListButton = InitUberIcon "HighPolyList"
		dotNet.AddEventHandler HighPolyListButton "Click" HighPolyList
		GeometryPanel.Controls.Add HighPolyListButton
		
		CollisionSelectorButton = InitUberIcon "CollisionSelector"
		dotNet.AddEventHandler CollisionSelectorButton "Click" CollisionSelector
		GeometryPanel.Controls.Add CollisionSelectorButton
		
		MayaLoftButton = InitStandardButton "Maya Loft"
		dotNet.AddEventHandler MayaLoftButton "Click" MayaLoft
		GeometryPanel.Controls.Add MayaLoftButton
		
		BackFaceCullButton = InitStandardButton "Backface Cull"
		dotNet.AddEventHandler BackfaceCullButton "Click" BackfaceCull
		GeometryPanel.Controls.Add BackfaceCullButton
		
		MayaLoftButton = InitStandardButton "Maya Loft"
		dotNet.AddEventHandler MayaLoftButton "Click" MayaLoft
		GeometryPanel.Controls.Add MayaLoftButton
		
		BoxPolyToggleButton = InitStandardButton "Box/Poly Toggle"
		dotNet.AddEventHandler BoxPolyToggleButton "Click" BoxPolyToggle
		GeometryPanel.Controls.Add BoxPolyToggleButton
		
		------------------------------------------------------------------------------------------------------------------------------------------
		--TEXTURING PANEL
		------------------------------------------------------------------------------------------------------------------------------------------
		
		TexturePanel = dotNetObject "System.Windows.Forms.FlowLayoutPanel"
		TexturePanel.Dock = DS_Fill
		TexturePanel.BackColor = RGB_Charcoal
		ADT_Tab3.Controls.Add TexturePanel
		
		MatterButton = InitUberIcon "Matter"
		dotNet.AddEventHandler MatterButton "Click" Matter
		TexturePanel.Controls.Add MatterButton
		
		ADT_uvbutton3 = InitIconButton()
		ADT_uvbutton3.BackgroundImage = MapImage "AD_UVTransform.bmp"
		ToolTip.SetToolTip ADT_uvbutton3 "Transform UVs modifier"
		dotNet.AddEventHandler ADT_uvbutton3 "Click" MaxUVTransform
		TexturePanel.Controls.Add ADT_uvbutton3
		
		BoxMapButton = InitUberIcon "BoxMap"
		ToolTip.SetToolTip BoxMapButton "Box map"
		dotNet.AddEventHandler BoxMapButton "Click" BoxMap
		TexturePanel.Controls.Add BoxMapButton
		
		FlipUVsHButton = InitIconButton()
		FlipUVsHButton.BackgroundImage = MapImage "AD_FlipUVsH.bmp"
		ToolTip.SetToolTip FlipUVsHButton "Flip UVs horizontally"
		dotNet.AddEventHandler FlipUVsHButton "Click" FlipUVsH
		TexturePanel.Controls.Add FlipUVsHButton
		
		FlipUVsVButton = InitIconButton()
		FlipUVsVButton.BackgroundImage = MapImage "AD_FlipUVsV.bmp"
		ToolTip.SetToolTip FlipUVsVButton "Flip UVs vertically"
		dotNet.AddEventHandler FlipUVsVButton "Click" FlipUVsV
		TexturePanel.Controls.Add FlipUVsVButton
		
		ToggleVertexColorsButton = InitIconButton()
		ToggleVertexColorsButton.BackgroundImage = MapImage "ToggleVertexColors.bmp"
		ToolTip.SetToolTip ToggleVertexColorsButton "Toggle vertex colors"
		dotNet.AddEventHandler ToggleVertexColorsButton "Click" ToggleVertexColors
		TexturePanel.Controls.Add ToggleVertexColorsButton
		
		ToggleVertexAlphaButton = InitUberIcon "ToggleVertexAlpha"
		dotNet.AddEventHandler ToggleVertexAlphaButton "Click" ToggleVertexAlpha
		TexturePanel.Controls.Add ToggleVertexAlphaButton
		
		ToggleTexturesButton = InitButton "ToggleTextures"
		dotNet.AddEventHandler ToggleTexturesButton "Click" ToggleTextures
		TexturePanel.Controls.Add ToggleTexturesButton
		
		ToggleCollisionMeshButton = InitButton "ToggleCollisionMesh"
		dotNet.AddEventHandler ToggleCollisionMeshButton "Click" ToggleCollisionMesh
		TexturePanel.Controls.Add ToggleCollisionMeshButton
		
		ToggleDefaultLightingButton = InitButton "ToggleDefaultLighting"
		dotNet.AddEventHandler ToggleDefaultLightingButton "Click" ToggleDefaultLighting
		TexturePanel.Controls.Add ToggleDefaultLightingButton
		
		ClearMaterialsButton = InitIconButton()
		ClearMaterialsButton.BackgroundImage = MapImage "AD_ClearMaterials.bmp"
		ToolTip.SetToolTip ClearMaterialsButton "Clear materials"
		dotNet.AddEventHandler ClearMaterialsButton "Click" ClearMaterials
		TexturePanel.Controls.Add ClearMaterialsButton
		
		ShowMapsButton = InitButton "ShowMaps"
		dotNet.AddEventHandler ShowMapsButton "Click" ShowMaps
		TexturePanel.Controls.Add ShowMapsButton
		
		QueryButton = InitUberIcon "Query"
		dotNet.AddEventHandler QueryButton "Click" Query
		QueryButton.tag = "Geometry"
		TexturePanel.Controls.Add QueryButton
		
		--ApplyMatIDPanel
		ApplyMatIDPanel = dotNetObject "TableLayoutPanel"
		ApplyMatIDPanel.Width = 96
		ApplyMatIDPanel.Height = 32
		ApplyMatIDPanel.BackColor = RGB_Transparent
		ApplyMatIDPanel.RowCount = 1
		ApplyMatIDPanel.rowStyles.add (RS_dotNetObject.rowStyleObject "absolute" 26)
		ApplyMatIDPanel.ColumnCount = 2
		ApplyMatIDPanel.ColumnStyles.add (RS_dotNetObject.ColumnStyleObject "absolute" 52)
		ApplyMatIDPanel.ColumnStyles.add (RS_dotNetObject.ColumnStyleObject "absolute" 48)
		ApplyMatIDPanel.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		ApplyMatIDPanel.BackgroundImage = MapImage "Blank.bmp"
		
		ApplyMatIDButton = dotNetObject "Button"
		ApplyMatIDButton.Text = "APPLY MAT ID"
		ApplyMatIDButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Standard
		ApplyMatIDButton.Font = dotNetObject "System.Drawing.Font" "Calibri" 7
		ApplyMatIDButton.Size = dotNetObject "System.Drawing.Size" ButtonSize ButtonSize
		ApplyMatIDButton.Dock = DS_Fill
		ApplyMatIDButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		ToolTip.SetToolTip ApplyMatIDButton "Apply material ID"
		dotNet.AddEventHandler ApplyMatIDButton "Click" ApplyMatID
		ApplyMatIDPanel.Controls.Add ApplyMatIDButton 0 0
		
		ApplyMatIDSlider = dotNetObject "NumericUpDown"
		ApplyMatIDSlider.Dock = DS_Fill
		ApplyMatIDSlider.Maximum = 999
		ApplyMatIDSlider.Minimum = 1
		ApplyMatIDSlider.Margin = dotNetObject "System.Windows.Forms.Padding" 5
		ApplyMatIDSlider.Height = 32
		ApplyMatIDPanel.Controls.Add ApplyMatIDSlider 1 0
		TexturePanel.Controls.Add ApplyMatIDPanel
		
		GetMaterialButton = InitUberIcon "GetMaterial"
		dotNet.AddEventHandler GetMaterialButton "Click" GetMaterial
		TexturePanel.Controls.Add GetMaterialButton
		
		ApplyMaterialButton = InitUberIcon "ApplyMaterial"
		dotNet.AddEventHandler ApplyMaterialButton "Click" ApplyMaterial
		TexturePanel.Controls.Add ApplyMaterialButton
		
		ApplyCollisionShaderButton = InitUberIcon "ApplyCollisionShader"
		dotNet.AddEventHandler ApplyCollisionShaderButton "Click" ApplyCollisionShader
		TexturePanel.Controls.Add ApplyCollisionShaderButton
		
		ApplyGreyShaderButton = InitUberIcon "ApplyGreyShader"
		dotNet.AddEventHandler ApplyGreyShaderButton "Click" ApplyGreyShader
		TexturePanel.Controls.Add ApplyGreyShaderButton
		
		ApplyTestShaderButton = InitButton "ApplyTestShader"
		dotNet.AddEventHandler ApplyTestShaderButton "Click" ApplyTestShader
		TexturePanel.Controls.Add ApplyTestShaderButton
		
		ShowMaterialsButton = InitUberIcon "ShowMaterials"
		dotNet.AddEventHandler ShowMaterialsButton "Click" ShowMaterials
		TexturePanel.Controls.Add ShowMaterialsButton
		
		CopyUVsButton = InitStandardButton "CopyUVs"
		dotNet.AddEventHandler CopyUVsButton "Click" CopyUVs
		TexturePanel.Controls.Add CopyUVsButton
		
		PasteUVsButton = InitStandardButton "PasteUVs"
		dotNet.AddEventHandler PasteUVsButton "Click" PasteUVs
		TexturePanel.Controls.Add PasteUVsButton
		
		CycleUVsButton = InitStandardButton "CycleUVs"
		dotNet.AddEventHandler CycleUVsButton "Click" CycleUVs
-- 		TexturePanel.Controls.Add CycleUVsButton
		
		FixMultimaterialButton = InitUberIcon "FixMultimaterial"
		dotNet.AddEventHandler FixMultimaterialButton "Click" FixMultimaterial
		TexturePanel.Controls.Add FixMultimaterialButton
		
		AutomapButton = InitButton "Automap"
		dotNet.AddEventHandler AutomapButton "Click" Automap
		TexturePanel.Controls.Add AutomapButton
		
		MaterialViewerButton = InitUberIcon "MaterialViewer"
		dotNet.AddEventHandler MaterialViewerButton "Click" MaterialViewer
		TexturePanel.Controls.Add MaterialViewerButton
		
		VABlackButton = InitIconButton()
		VABlackButton.Text = "vert alpha"
		VABlackButton.Font = dotNetObject "System.Drawing.Font" "Futura" 6
		VABlackButton.ForeColor = (dotNetClass "System.Drawing.Color").White
		VABlackButton.BackColor = (dotNetClass "System.Drawing.Color").Black
		VABlackButton.Tag = -2
		ToolTip.SetToolTip VABlackButton "Color vertex alpha black"
		dotNet.AddEventHandler VABlackButton "Click" SetVC
		TexturePanel.Controls.Add VABlackButton
		
		VAGrayButton = InitIconButton()
		VAGrayButton.Text = "vert alpha"
		VAGrayButton.Font = dotNetObject "System.Drawing.Font" "Futura" 6
		VAGrayButton.ForeColor = (dotNetClass "System.Drawing.Color").Black
		VAGrayButton.BackColor = (dotNetClass "System.Drawing.Color").Gray
		VAGrayButton.Tag = -2
		ToolTip.SetToolTip VAGrayButton "Color vertex alpha gray"
		dotNet.AddEventHandler VAGrayButton "Click" SetVC
		TexturePanel.Controls.Add VAGrayButton
		
		VAWhiteButton = InitIconButton()
		VAWhiteButton.Text = "vert alpha"
		VAWhiteButton.Font = dotNetObject "System.Drawing.Font" "Futura" 6
		VAWhiteButton.ForeColor = (dotNetClass "System.Drawing.Color").Black
		VAWhiteButton.BackColor = (dotNetClass "System.Drawing.Color").White
		VAWhiteButton.Tag = -2
		ToolTip.SetToolTip VAWhiteButton "Color vertex alpha white"
		dotNet.AddEventHandler VAWhiteButton "Click" SetVC
		TexturePanel.Controls.Add VAWhiteButton
		
		VCBlackButton = InitIconButton()
		VCBlackButton.Text = "vert color"
		VCBlackButton.Font = dotNetObject "System.Drawing.Font" "Futura" 6
		VCBlackButton.ForeColor = (dotNetClass "System.Drawing.Color").White
		VCBlackButton.BackColor = (dotNetClass "System.Drawing.Color").Black
		VCBlackButton.Tag = 0
		ToolTip.SetToolTip VCBlackButton "Color vertex color black"
		dotNet.AddEventHandler VCBlackButton "Click" SetVC
		TexturePanel.Controls.Add VCBlackButton
		
		VCGrayButton = InitIconButton()
		VCGrayButton.Text = "vert color"
		VCGrayButton.Font = dotNetObject "System.Drawing.Font" "Futura" 6
		VCGrayButton.ForeColor = (dotNetClass "System.Drawing.Color").Black
		VCGrayButton.BackColor = (dotNetClass "System.Drawing.Color").Gray
		VCGrayButton.Tag = 0
		ToolTip.SetToolTip VCGrayButton "Color vertex color gray"
		dotNet.AddEventHandler VCGrayButton "Click" SetVC
		TexturePanel.Controls.Add VCGrayButton
		
		VCLightGrayButton = InitIconButton()
		VCLightGrayButton.Text = "vert color"
		VCLightGrayButton.Font = dotNetObject "System.Drawing.Font" "Futura" 6
		VCLightGrayButton.ForeColor = (dotNetClass "System.Drawing.Color").Black
		VCLightGrayButton.BackColor = (dotNetClass "System.Drawing.Color").fromARGB 216 216 216
		VCLightGrayButton.Tag = 0
		ToolTip.SetToolTip VCLightGrayButton "Color vertex color light gray"
		dotNet.AddEventHandler VCLightGrayButton "Click" SetVC
		TexturePanel.Controls.Add VCLightGrayButton
		
		VCWhiteButton = InitIconButton()
		VCWhiteButton.Text = "vert color"
		VCWhiteButton.Font = dotNetObject "System.Drawing.Font" "Futura" 6
		VCWhiteButton.ForeColor = (dotNetClass "System.Drawing.Color").Black
		VCWhiteButton.BackColor = (dotNetClass "System.Drawing.Color").White
		VCWhiteButton.Tag = 0
		ToolTip.SetToolTip VCWhiteButton "Color vertex color white"
		dotNet.AddEventHandler VCWhiteButton "Click" SetVC
		TexturePanel.Controls.Add VCWhiteButton
		
		TextureFromShaderButton = InitUberIcon "TextureFromShader"
		dotNet.AddEventHandler TextureFromShaderButton "Click" TextureFromShader
		TexturePanel.Controls.Add TextureFromShaderButton
		
		ApplyRandomGrayButton = InitUberIcon "ApplyRandomGray"
		dotNet.AddEventHandler ApplyRandomGrayButton "Click" ApplyRandomGray
		TexturePanel.Controls.Add ApplyRandomGrayButton
		
		ApplyRandomColorButton = InitUberIcon "ApplyRandomYellow"
		dotNet.AddEventHandler ApplyRandomColorButton "Click"  ApplyRandomYellow
		TexturePanel.Controls.Add ApplyRandomColorButton
		
		ApplyRandomRainbowButton = InitUberIcon "ApplyRandomColor"
		dotNet.AddEventHandler ApplyRandomRainbowButton "Click"  ApplyRandomRainbow
		TexturePanel.Controls.Add ApplyRandomRainbowButton
		
		SelectTXDOrphansButton = InitStandardButton "Select TXD Orphans"
		dotNet.AddEventHandler SelectTXDOrphansButton "Click" SelectTXDOrphans
		TexturePanel.Controls.Add SelectTXDOrphansButton
		
		FixMaterialNamesButton = InitStandardButton "Namefix MultiMats"
		dotNet.AddEventHandler FixMaterialNamesButton "Click" FixMaterialNames
		TexturePanel.Controls.Add FixMaterialNamesButton
		
		------------------------------------------------------------------------------------------------------------------------------------------
		--ROCKSTAR PANEL
		------------------------------------------------------------------------------------------------------------------------------------------
		
		RockstarPanel = dotNetObject "System.Windows.Forms.FlowLayoutPanel"
		RockstarPanel.Dock = DS_Fill
		RockstarPanel.BackColor = RGB_Charcoal
		ADT_Tab4.Controls.Add RockstarPanel
		
		LODBakerButton = InitStandardButton "LOD Baker"
		dotNet.AddEventHandler LODBakerButton "Click" LODBaker
		RockstarPanel.Controls.Add LODBakerButton 
		
		LODEditorButton = InitStandardButton "LOD Editor"
		dotNet.AddEventHandler LODEditorButton "Click" LODEditor
		RockstarPanel.Controls.Add LODEditorButton
		
		PT_WirecolorToolButton = InitStandardButton "Wirecolor Tool"
		dotNet.AddEventHandler PT_WirecolorToolButton "Click" PT_WirecolorTool
		RockstarPanel.Controls.Add PT_WirecolorToolButton
		
		PropViewerButton = InitStandardButton "Prop Viewer"
		dotNet.AddEventHandler PropViewerButton "Click" PropViewer
		RockstarPanel.Controls.Add PropViewerButton
		
		CollisionOpsButton = InitStandardButton "Collision Ops"
		dotNet.AddEventHandler CollisionOpsButton "Click" CollisionOps
		RockstarPanel.Controls.Add CollisionOpsButton
		
		TXDOpsButton = InitStandardButton "TXD Ops"
		dotNet.AddEventHandler TXDOpsButton "Click" TXDOps
		RockstarPanel.Controls.Add TXDOpsButton
		
		SimpleLevelCreatorButton = InitStandardButton "Simple Level Creator"
		SimpleLevelCreatorButton.font = dotNetObject "System.Drawing.Font" "Calibri" 7
		dotNet.AddEventHandler SimpleLevelCreatorButton "Click" SimpleLevelCreator
		RockstarPanel.Controls.Add SimpleLevelCreatorButton
		
		SceneStatsButton = InitStandardButton "Scene Stats"
		dotNet.AddEventHandler SceneStatsButton "Click" SceneStats
		RockstarPanel.Controls.Add SceneStatsButton
		
		TextureStatsButton = InitStandardButton "Texture Stats"
		dotNet.AddEventHandler TextureStatsButton "Click" TextureStats
		RockstarPanel.Controls.Add TextureStatsButton
		
		PropTXDOpsButton = InitStandardButton "Prop TXD Ops"
		dotNet.AddEventHandler PropTXDOpsButton "Click" PropTXDOps
		RockstarPanel.Controls.Add PropTXDOpsButton
		
		MaterialLibraryOpsButton = InitStandardButton "Material Library Ops"
		dotNet.AddEventHandler MaterialLibraryOpsButton "Click" MaterialLibraryOps
		RockstarPanel.Controls.Add MaterialLibraryOpsButton
		
		OpenVFav1SEButton = InitStandardButton "v_fav1se"
		dotNet.AddEventHandler OpenVFav1SEButton "Click" OpenVFav1SE
		RockstarPanel.Controls.Add OpenVFav1SEButton
		
		OpenVFav2NEButton = InitStandardButton "v_fav2ne"
		dotNet.AddEventHandler OpenVFav2NEButton "Click" OpenVFav2NE
		RockstarPanel.Controls.Add OpenVFav2NEButton
		
		OpenVNYABGButton = InitStandardButton "v_nya_bg"
		dotNet.AddEventHandler OpenVNYABGButton "Click" OpenVNYABG
		RockstarPanel.Controls.Add OpenVNYABGButton
		
		OpenVNYAGarButton = InitStandardButton "v_nya_gar"
		dotNet.AddEventHandler OpenVNYAGarButton "Click" OpenVNYAGar
		RockstarPanel.Controls.Add OpenVNYAGarButton
		
		OpenVBusdepBGButton = InitStandardButton "v_busdep_bg"
		dotNet.AddEventHandler OpenVBusdepBGButton "Click" OpenVBusdepBG
		RockstarPanel.Controls.Add OpenVBusdepBGButton
		
		OpenBlokButton = InitStandardButton "Blok"
		dotNet.AddEventHandler OpenBlokButton "Click" OpenBlok
		RockstarPanel.Controls.Add OpenBlokButton
		
		OpenBGButton = InitStandardButton "BG"
		dotNet.AddEventHandler OpenBGButton "Click" OpenBG
		RockstarPanel.Controls.Add OpenBGButton
		
		------------------------------------------------------------------------------------------------------------------------------------------
		--INFO PANEL
		------------------------------------------------------------------------------------------------------------------------------------------
		InfoPanel = dotNetObject "Label"
		InfoPanel.Dock = DS_Fill
		InfoPanel.Text = "Welcome to AD Tools"
		InfoPanel.TextAlign = TA_Left
		InfoPanel.Font = Font_Futura
		Table.Controls.Add InfoPanel 0 1
		
		------------------------------------------------------------------------------------------------------------------------------------------
		--SELECT PANEL
		------------------------------------------------------------------------------------------------------------------------------------------
		SelectPanel = dotNetObject "TableLayoutPanel"
		SelectPanel.Dock = DS_Fill
		SelectPanel.RowCount = 1
		SelectPanel.RowStyles.add (RS_dotNetObject.rowStyleObject "percent" 100)
		SelectPanel.ColumnCount = 2
		SelectPanel.ColumnStyles.add (RS_dotNetObject.ColumnStyleObject "percent" 100)
		SelectPanel.ColumnStyles.add (RS_dotNetObject.ColumnStyleObject "absolute" 80)
		
		SelectTextBox = dotNetObject "TextBox"
		SelectTextBox.Text = "enter object name"
		SelectTextBox.Dock = DS_Fill
		SelectTextBox.AcceptsReturn = true
		SelectTextBox.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		dotNet.AddEventHandler SelectTextBox "DoubleClick" ClearSelectTextBox
		dotNet.addEventHandler SelectTextBox "KeyDown" SelectEnterPressed
		SelectPanel.Controls.Add SelectTextBox 0 0
		
		SelectButton = dotNetObject "Button"
		SelectButton.Text = "Select + Frame"
		SelectButton.FlatStyle = (dotNetClass "System.Windows.Forms.FlatStyle").Standard
		SelectButton.Dock = DS_Fill
		SelectButton.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		SelectButton.Font = Font_Calibri
		SelectButton.BackColor = RGB_Transparent
		ToolTip.SetToolTip SelectButton "Select named object"
		dotNet.AddEventHandler SelectButton "Click" SelectObject
		SelectPanel.Controls.Add SelectButton 1 0

		Table.Controls.Add SelectPanel 0 2
		------------------------------------------------------------------------------------------------------------------------------------------
		--DRAW FORM
		------------------------------------------------------------------------------------------------------------------------------------------
		Form.showModeless()
	)
)

----------------------------------------------------------------------------------------------------------------
--RUN TOOL COMMANDS
----------------------------------------------------------------------------------------------------------------
if ADTools != undefined then
(
	ADTools.Form.close()
)
ADTools = ADTools_Struct()
ADTools.CreateUI()
ADTools