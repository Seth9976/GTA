--function mp3ViewportLayout = (
	viewport.resetAllViews()
	viewport.setLayout #layout_1
	viewport.setLayout #layout_2v
	viewport.activeViewport = 2
	viewport.setType #view_front
	if ($FacialAttrGUI != undefined) then (select #($FacialAttrGUI,$faceControls_FRAME))
	--if ($IM_AltGui_text != undefined) then (select #($con_jaw_c,$con_browRaise_l,$IM_AltGui_text))
	actionMan.executeAction 0 "311"
	actionMan.executeAction 0 "311"
	viewport.activeViewport = 1
	viewport.setType #view_persp_user
/*
	
	if ($IM_MP3_renderCam != undefined) then (viewport.setCamera $IM_MP3_renderCam)
		else (
			viewport.setType #view_front
			viewport.setType #view_persp_user
			select $*head*
			if selection.count != 0 then (
				actionMan.executeAction 0 "311"	
				actionMan.executeAction 0 "311"
			)
		)
*/
	actionMan.executeAction 0 "272"
	viewport.activeViewport = 1
	viewport.SetTransparencyLevel 3
	clearSelection()
--)