filein (RsConfigGetWildWestDir() + "script/max/Rockstar_North/character/includes/FN_oldWWTU.ms")
OldWWCollectToolUsageData (getThisScriptFilename())

-- screengrabbing e2.

actionMan.executeAction 0 "277"  -- Tools: Unhide All
unhide objects

select $p_*
hide $

select $extr*
hide $


select $*roll
hide $

select $FB_*
hide $

try(
	select $etm*
	hide $
	
) catch ()


try(
	select $co*
	hide $
	
) catch ()

select $Char*
$.boxmode = off

viewport.setLayout #layout_2v

viewport.activeViewport = 1
viewport.setType #view_front
viewport.activeViewport = 2
viewport.setType #view_left

biped_ctrl=$char.controller

biped_ctrl.figureMode= true

biped_ctrl.displayBones= true
biped_ctrl.displayobjects= false


actionMan.executeAction 0 "40187"

actionMan.executeAction 0 "331"
