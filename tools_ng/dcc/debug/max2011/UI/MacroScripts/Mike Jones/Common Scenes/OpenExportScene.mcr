macroScript OpenExportScene
	category:"CommonScenes"
	toolTip:"Load Player Scene"
	icon:#("JJTools", 13)
(

	--open export scene
		
	query = queryBox "Open Player Scene?" title:"Player Scene"
	if query == true then 
	(	
		loadMaxfile "X:\GTA\gta_art\peds\Player_model\player_may\player[Layered].max" useFileUnits:true quiet:false
	)

)
