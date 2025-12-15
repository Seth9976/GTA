macroScript OpenFemalePed
	category:"CommonScenes"
	toolTip:"Load Female Ped Archetype"
	icon:#("JJTools", 48)
(

	--open export scene
		
	query = queryBox "Open Female Ped Scene?" title:"Female Ped"
	if query == true then 
	(	
		loadMaxfile "X:\gta\gta_art\peds\Base_Stuff\March_2007_base\March_2007_Base_Female[Layered].max" useFileUnits:true quiet:false
	)

)
