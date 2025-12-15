macroScript OpenMalePed
	category:"CommonScenes"
	toolTip:"Load Male Ped Archetype"
	icon:#("JJTools", 10)
(

	--open export scene
		
	query = queryBox "Open Male Ped Scene?" title:"Male Ped"
	if query == true then 
	(	
		loadMaxfile "X:\gta\gta_art\peds\Base_Stuff\March_2007_base\March_2007_Base_Male[Layered].max" useFileUnits:true quiet:false
	)

)
