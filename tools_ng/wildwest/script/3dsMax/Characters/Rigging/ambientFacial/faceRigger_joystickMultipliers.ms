-- joystickMultipliers.ms
-- Rockstar North
--Part of the facial rigging tools
--script which builds multipliers on joysticks then creates the expressions connecting these to their bones
--Matt Rennie Sept 2010
-------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------
isPairedController = false
pairedControlData = #(
	#(), -- facebone
	#() --axis
	)
	
pairedContStarted = undefined	
-------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------

fn addResetButton JoystickName = (

	if faceType == "Human B-Rig" then
	(
		paramReset = Joystickname.name
		
		ResetButtons = attributes ResetFacialCA
		(
			parameters main rollout:paramReset
			(
				--bone1XPos type:#float ui:bone1XPos default:1
				--bone1XNeg type:#float ui:bone1XNeg default:-1
			)
			
			rollout paramReset "Reset"
			(
				button btn_ResetJoysticks "Reset all Joysticks"
				button btn_ResetThisJoystick "Reset this Joystick"
				
				on btn_ResetJoysticks pressed do
				(
					undo on
					(
						if $mouth_CTRL != undefined do ( in coordsys parent $mouth_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $mouth_CTRL != undefined do ( in coordsys parent $mouth_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $jaw_CTRL != undefined do ( in coordsys parent $jaw_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $jaw_CTRL != undefined do ( in coordsys parent $jaw_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $tongueMove_CTRL != undefined do ( in coordsys parent $tongueMove_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $tongueMove_CTRL != undefined do ( in coordsys parent $tongueMove_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $tongueRoll_CTRL != undefined do ( in coordsys parent $tongueRoll_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $tongueRoll_CTRL != undefined do ( in coordsys parent $tongueRoll_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $tongueInOut_CTRL != undefined do ( in coordsys parent $tongueInOut_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $tongueInOut_CTRL != undefined do ( in coordsys parent $tongueInOut_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $outerBrow_R_CTRL != undefined do ( in coordsys parent $outerBrow_R_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $outerBrow_R_CTRL != undefined do ( in coordsys parent $outerBrow_R_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $innerBrow_L_CTRL != undefined do ( in coordsys parent $innerBrow_L_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $innerBrow_L_CTRL != undefined do ( in coordsys parent $innerBrow_L_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $outerBrow_L_CTRL != undefined do ( in coordsys parent $outerBrow_L_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $outerBrow_L_CTRL != undefined do ( in coordsys parent $outerBrow_L_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $innerBrow_R_CTRL != undefined do ( in coordsys parent $innerBrow_R_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $innerBrow_R_CTRL != undefined do ( in coordsys parent $innerBrow_R_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $eye_C_CTRL != undefined do ( in coordsys parent $eye_C_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $eye_C_CTRL != undefined do ( in coordsys parent $eye_C_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $eye_L_CTRL != undefined do ( in coordsys parent $eye_L_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $eye_L_CTRL != undefined do ( in coordsys parent $eye_L_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $eye_R_CTRL != undefined do ( in coordsys parent $eye_R_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $eye_R_CTRL != undefined do ( in coordsys parent $eye_R_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $nose_L_CTRL != undefined do ( in coordsys parent $nose_L_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $nose_L_CTRL != undefined do ( in coordsys parent $nose_L_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $nose_R_CTRL != undefined do ( in coordsys parent $nose_R_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $nose_R_CTRL != undefined do ( in coordsys parent $nose_R_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $cheek_L_CTRL != undefined do ( in coordsys parent $cheek_L_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $cheek_L_CTRL != undefined do ( in coordsys parent $cheek_L_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $cheek_R_CTRL != undefined do ( in coordsys parent $cheek_R_CTRL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $cheek_R_CTRL != undefined do ( in coordsys parent $cheek_R_CTRL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_stickyLips_A != undefined do ( in coordsys parent $CIRC_stickyLips_A.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_stickyLips_A != undefined do ( in coordsys parent $CIRC_stickyLips_A.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_thinThick_B != undefined do ( in coordsys parent $CIRC_thinThick_B.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_thinThick_B != undefined do ( in coordsys parent $CIRC_thinThick_B.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_thinThick_C != undefined do ( in coordsys parent $CIRC_thinThick_C.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_thinThick_C != undefined do ( in coordsys parent $CIRC_thinThick_C.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_thinThick_D != undefined do ( in coordsys parent $CIRC_thinThick_D.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_thinThick_D != undefined do ( in coordsys parent $CIRC_thinThick_D.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_stickyLips_E != undefined do ( in coordsys parent $CIRC_stickyLips_E.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_stickyLips_E != undefined do ( in coordsys parent $CIRC_stickyLips_E.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_thinThick_F != undefined do ( in coordsys parent $CIRC_thinThick_F.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_thinThick_F != undefined do ( in coordsys parent $CIRC_thinThick_F.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_thinThick_G != undefined do ( in coordsys parent $CIRC_thinThick_G.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_thinThick_G != undefined do ( in coordsys parent $CIRC_thinThick_G.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_thinThick_H != undefined do ( in coordsys parent $CIRC_thinThick_H.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_thinThick_H != undefined do ( in coordsys parent $CIRC_thinThick_H.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_smileR != undefined do ( in coordsys parent $CIRC_smileR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_smileR != undefined do ( in coordsys parent $CIRC_smileR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_smileL != undefined do ( in coordsys parent $CIRC_smileL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_smileL != undefined do ( in coordsys parent $CIRC_smileL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_openSmileR != undefined do ( in coordsys parent $CIRC_openSmileR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_openSmileR != undefined do ( in coordsys parent $CIRC_openSmileR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_openSmileL != undefined do ( in coordsys parent $CIRC_openSmileL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_openSmileL != undefined do ( in coordsys parent $CIRC_openSmileL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_frownR != undefined do ( in coordsys parent $CIRC_frownR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_frownR != undefined do ( in coordsys parent $CIRC_frownR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_frownL != undefined do ( in coordsys parent $CIRC_frownL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_frownL != undefined do ( in coordsys parent $CIRC_frownL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_scream != undefined do ( in coordsys parent $CIRC_scream.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_scream != undefined do ( in coordsys parent $CIRC_scream.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_lipsNarrowWideR != undefined do ( in coordsys parent $CIRC_lipsNarrowWideR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_lipsNarrowWideR != undefined do ( in coordsys parent $CIRC_lipsNarrowWideR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_lipsNarrowWideL != undefined do ( in coordsys parent $CIRC_lipsNarrowWideL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_lipsNarrowWideL != undefined do ( in coordsys parent $CIRC_lipsNarrowWideL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_lipsStretchOpenR != undefined do ( in coordsys parent $CIRC_lipsStretchOpenR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_lipsStretchOpenR != undefined do ( in coordsys parent $CIRC_lipsStretchOpenR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_lipsStretchOpenL != undefined do ( in coordsys parent $CIRC_lipsStretchOpenL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_lipsStretchOpenL != undefined do ( in coordsys parent $CIRC_lipsStretchOpenL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_chinWrinkle != undefined do ( in coordsys parent $CIRC_chinWrinkle.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_chinWrinkle != undefined do ( in coordsys parent $CIRC_chinWrinkle.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_chinRaiseUpper != undefined do ( in coordsys parent $CIRC_chinRaiseUpper.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_chinRaiseUpper != undefined do ( in coordsys parent $CIRC_chinRaiseUpper.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_chinRaiseLower != undefined do ( in coordsys parent $CIRC_chinRaiseLower.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_chinRaiseLower != undefined do ( in coordsys parent $CIRC_chinRaiseLower.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_closeOuterR != undefined do ( in coordsys parent $CIRC_closeOuterR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_closeOuterR != undefined do ( in coordsys parent $CIRC_closeOuterR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_closeOuterL != undefined do ( in coordsys parent $CIRC_closeOuterL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_closeOuterL != undefined do ( in coordsys parent $CIRC_closeOuterL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_puckerR != undefined do ( in coordsys parent $CIRC_puckerR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_puckerR != undefined do ( in coordsys parent $CIRC_puckerR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_puckerL != undefined do ( in coordsys parent $CIRC_puckerL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_puckerL != undefined do ( in coordsys parent $CIRC_puckerL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_oh != undefined do ( in coordsys parent $CIRC_oh.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_oh != undefined do ( in coordsys parent $CIRC_oh.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_blinkR != undefined do ( in coordsys parent $CIRC_blinkR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_blinkR != undefined do ( in coordsys parent $CIRC_blinkR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_blinkL != undefined do ( in coordsys parent $CIRC_blinkL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_blinkL != undefined do ( in coordsys parent $CIRC_blinkL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_funnelUR != undefined do ( in coordsys parent $CIRC_funnelUR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_funnelUR != undefined do ( in coordsys parent $CIRC_funnelUR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_funnelUL != undefined do ( in coordsys parent $CIRC_funnelUL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_funnelUL != undefined do ( in coordsys parent $CIRC_funnelUL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_funnelDR != undefined do ( in coordsys parent $CIRC_funnelDR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_funnelDR != undefined do ( in coordsys parent $CIRC_funnelDR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_funnelDL != undefined do ( in coordsys parent $CIRC_funnelDL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_funnelDL != undefined do ( in coordsys parent $CIRC_funnelDL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_mouthSuckUR != undefined do ( in coordsys parent $CIRC_mouthSuckUR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_mouthSuckUR != undefined do ( in coordsys parent $CIRC_mouthSuckUR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_mouthSuckUL != undefined do ( in coordsys parent $CIRC_mouthSuckUL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_mouthSuckUL != undefined do ( in coordsys parent $CIRC_mouthSuckUL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_mouthSuckDR != undefined do ( in coordsys parent $CIRC_mouthSuckDR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_mouthSuckDR != undefined do ( in coordsys parent $CIRC_mouthSuckDR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_mouthSuckDL != undefined do ( in coordsys parent $CIRC_mouthSuckDL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_mouthSuckDL != undefined do ( in coordsys parent $CIRC_mouthSuckDL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_openCloseUR != undefined do ( in coordsys parent $CIRC_openCloseUR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_openCloseUR != undefined do ( in coordsys parent $CIRC_openCloseUR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_openCloseDR != undefined do ( in coordsys parent $CIRC_openCloseDR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_openCloseDR != undefined do ( in coordsys parent $CIRC_openCloseDR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_openCloseUL != undefined do ( in coordsys parent $CIRC_openCloseUL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_openCloseUL != undefined do ( in coordsys parent $CIRC_openCloseUL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_openCloseDL != undefined do ( in coordsys parent $CIRC_openCloseDL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_openCloseDL != undefined do ( in coordsys parent $CIRC_openCloseDL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_suckPuffR != undefined do ( in coordsys parent $CIRC_suckPuffR.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_suckPuffR != undefined do ( in coordsys parent $CIRC_suckPuffR.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_suckPuffL != undefined do ( in coordsys parent $CIRC_suckPuffL.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_suckPuffL != undefined do ( in coordsys parent $CIRC_suckPuffL.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_backFwd != undefined do ( in coordsys parent $CIRC_backFwd.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_backFwd != undefined do ( in coordsys parent $CIRC_backFwd.position.controller.Zero_Pos_XYZ.Y_Position = 0)
						if $CIRC_clench != undefined do ( in coordsys parent $CIRC_clench.position.controller.Zero_Pos_XYZ.X_Position = 0)
						if $CIRC_clench != undefined do ( in coordsys parent $CIRC_clench.position.controller.Zero_Pos_XYZ.Y_Position = 0)					
					)
				)
				on btn_ResetThisJoystick pressed do
				(
					undo on
					(
					$.position.controller.Zero_Pos_XYZ.X_Position = 0
					$.position.controller.Zero_Pos_XYZ.Y_Position = 0
					)
				)		
			)
		)

		custAttributes.add JoyStickname.modifiers[#'Attribute holder'] ResetButtons		
	)
	else
	(
		paramReset = Joystickname.name
		
		ResetButtons = attributes ResetFacialCA
		(
			parameters main rollout:paramReset
			(
				--bone1XPos type:#float ui:bone1XPos default:1
				--bone1XNeg type:#float ui:bone1XNeg default:-1
			)
			
			rollout paramReset "Reset"
			(
				button btn_ResetJoysticks "Reset all Joysticks"
				button btn_ResetThisJoystick "Reset this Joystick"

				on btn_ResetJoysticks pressed do
				(
					undo on
					(
						-- HAD TO HARDCODE THESE AS TRYING TO DO THEM VIA ARRAY NAMES MEANS THEY COCK UP LATER WHEN THE ARRAY IS NO LONGER DEFINED :(
						if $CTRL_R_Blink != undefined do ($CTRL_R_Blink.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_R_Blink
						if $CTRL_L_Blink != undefined do ($CTRL_L_Blink.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_L_Blink
	-- 					if != undefined do ($CTRL_LookAT_Activator.position.controller.Zero_Pos_XYZ.Y_Position = 0 --CTRL_LookAT_Activator
						if $CTRL_L_Cheek != undefined do ($CTRL_L_Cheek.position.controller.Zero_Pos_XYZ.X_Position = 0 )--CTRL_L_Cheek
						if $CTRL_L_Cheek != undefined do ($CTRL_L_Cheek.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_L_Cheek
						if $CTRL_R_Cheek != undefined do ($CTRL_R_Cheek.position.controller.Zero_Pos_XYZ.X_Position = 0 )--CTRL_R_Cheek
						if $CTRL_R_Cheek != undefined do ($CTRL_R_Cheek.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_R_Cheek
						if $CTRL_UpperLip_Curl != undefined do ($CTRL_UpperLip_Curl.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_UpperLip_Curl
						if $CTRL_LowerLip_Curl != undefined do ($CTRL_LowerLip_Curl.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_LowerLip_Curl
						--if != undefined do ($CTRL_Tongue_In_Out.position.controller.Zero_Pos_XYZ.X_Position = 0 --CTRL_Tongue_In_Out
						if $CTRL_Tongue_In_Out != undefined do ($CTRL_Tongue_In_Out.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_Tongue_In_Out
						if $Ctrl_C_Brow != undefined do ($Ctrl_C_Brow.position.controller.Zero_Pos_XYZ.X_Position = 0 )--Ctrl_C_Brow
						if $Ctrl_C_Brow != undefined do ($Ctrl_C_Brow.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--Ctrl_C_Brow
						if $CTRL_R_Brow != undefined do ($CTRL_R_Brow.position.controller.Zero_Pos_XYZ.X_Position = 0 )--CTRL_R_Brow
						if $CTRL_R_Brow != undefined do ($CTRL_R_Brow.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_R_Brow
						if $CTRL_L_Brow != undefined do ($CTRL_L_Brow.position.controller.Zero_Pos_XYZ.X_Position = 0 )--CTRL_L_Brow
						if $CTRL_L_Brow != undefined do ($CTRL_L_Brow.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_L_Brow
						if $CTRL_R_Eye != undefined do ($CTRL_R_Eye.position.controller.Zero_Pos_XYZ.X_Position = 0 )--CTRL_R_Eye
						if $CTRL_R_Eye != undefined do ($CTRL_R_Eye.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_R_Eye
						if $CTRL_L_Eye != undefined do ($CTRL_L_Eye.position.controller.Zero_Pos_XYZ.X_Position = 0 )--CTRL_L_Eye
						if $CTRL_L_Eye != undefined do ($CTRL_L_Eye.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_L_Eye
						if $CTRL_R_Mouth != undefined do ($CTRL_R_Mouth.position.controller.Zero_Pos_XYZ.X_Position = 0) --CTRL_R_Mouth
						if $CTRL_R_Mouth != undefined do ($CTRL_R_Mouth.position.controller.Zero_Pos_XYZ.Y_Position = 0) --CTRL_R_Mouth
						if $CTRL_Mouth != undefined do ($CTRL_Mouth.position.controller.Zero_Pos_XYZ.X_Position = 0) --CTRL_Mouth
						if $CTRL_Mouth != undefined do ($CTRL_Mouth.position.controller.Zero_Pos_XYZ.Y_Position = 0) --CTRL_Mouth
						if $CTRL_L_Mouth != undefined do ($CTRL_L_Mouth.position.controller.Zero_Pos_XYZ.X_Position = 0) --CTRL_L_Mouth
						if $CTRL_L_Mouth != undefined do ($CTRL_L_Mouth.position.controller.Zero_Pos_XYZ.Y_Position = 0) --CTRL_L_Mouth
						if $CTRL_UpperLip != undefined do ($CTRL_UpperLip.position.controller.Zero_Pos_XYZ.X_Position = 0) --CTRL_UpperLip
						if $CTRL_UpperLip != undefined do ($CTRL_UpperLip.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_UpperLip
						if $CTRL_LowerLip != undefined do ($CTRL_LowerLip.position.controller.Zero_Pos_XYZ.X_Position = 0 )--CTRL_LowerLip
						if $CTRL_LowerLip != undefined do ($CTRL_LowerLip.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_LowerLip
						if $CTRL_Jaw != undefined do ($CTRL_Jaw.position.controller.Zero_Pos_XYZ.X_Position = 0 )--CTRL_Jaw
						if $CTRL_Jaw != undefined do ($CTRL_Jaw.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_Jaw
						if $CTRL_Tongue != undefined do ($CTRL_Tongue.position.controller.Zero_Pos_XYZ.X_Position = 0 )--CTRL_Tongue
						if $CTRL_Tongue != undefined do ($CTRL_Tongue.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--CTRL_Tongue
						if $FFX_CTRL_Blink_Left != undefined do ($FFX_CTRL_Blink_Left.position.controller.Zero_Pos_XYZ.Y_Position = 0 )--
						if $FFX_CTRL_Blink_Right != undefined do ($FFX_CTRL_Blink_Right.position.controller.Zero_Pos_XYZ.Y_Position = 0) --
						if $CTRL_MouthPinch != undefined do ($CTRL_MouthPinch.position.controller.Zero_Pos_XYZ.Y_Position = 0) --
					)
				)
				
				on btn_ResetThisJoystick pressed do
				(
					undo on
					(
					$.position.controller.Zero_Pos_XYZ.X_Position = 0
					$.position.controller.Zero_Pos_XYZ.Y_Position = 0
					)
				)		
			)
		)

		custAttributes.add JoyStickname.modifiers[#'Attribute holder'] ResetButtons
	)
)


fn createEarExpression joystick boneName axisUsed joystickAxis transType geo =
(
	
	-- 	joystick = joystick object e.g. CTRL_UpperLip
	-- 	boneName = bone currently having expresion added to it
	-- 	axisUsed = axis of bone we are adding expression to
	-- 	attrNamePos = name of positive custom attribute e.g. X Positive 
	-- 	attrNameNeg = name of negative custom attribute e.g. X Negative
	-- 	joystickAxis	= axis of joystick which is driving this expression
	--	transType = is this joystick expression for translation or rotation
	-- 	squareOrVert = 2 for square joystick, 1 for vert
	
	
	controllerName = (substring (joystick.name) 6 100) --this strips off the first 5 characters i,e. CTRL_ off the beginning of the name stored.	
			
-- 			print ("boneName = "+(boneName as string))
-- 			print ("transType = "+(transType as string))
-- 			print ("joystick = "+(joystick as string))
-- 			print ("axisUsed = "+axisUsed)
-- 			print ("controllerName = "+controllerName)
-- 			print ("geo suffix = "+(substring geo.name 5 4))
-- 			print "==================================================="
				
			newfcStr = undefined
			SVN = undefined
			SVN2 = undefined
			SVN3 = undefined
			fjString = undefined
			fjStr = undefined
			mXPos = undefined
			multXPos = undefined
			mXNeg =  undefined
			multXNeg = undefined
			expCond = undefined
			expTrue = undefined
			expFalse	= undefined
				
---------------------------------------------------------------------------------------------				
---------------------------------------------------------------------------------------------				
--MODIFICATION NOV 2011				
		fcStr = undefined
		newfcStr = undefined
		



---------------------------------------------------------------------------------------------								
---------------------------------------------------------------------------------------------		

-- 			fcStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller = Float_Expression() ")
			fcStr = ( "$"+bonename+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller = Float_Expression() ")
-- 					print ("_______SETTING "+fcStr+"_________________")
				execute fcStr

-- 			fcStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller.throwOnError = true") --turn off throwonerror control
			fcStr = ( "$"+bonename+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller.throwOnError = true") --turn off throwonerror control
				execute fcStr
-- 					print ("_______SETTING "+fcStr+"_________________")
			
-- 			fcStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller") --rebuild the string so it can be used below
			fcStr = ( "$"+bonename+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller") --rebuild the string so it can be used below
-- 				print ("_______FCSTR = "+fcStr+"_________________")
		
	

	newfcStr = execute fcStr
				
	SVN = (controllerName + "_" +joystickAxis) -- Name of Scalar Variable.	
	fjStr = undefined
	
	if transType == "Rotation" then
	(
		fjStr = ("$"+joystick.Name+".Rotation.controller.Zero_Euler_XYZ."+"controller."+joystickAxis+"_Rotation.controller" )
-- 		print ("Creating scalar to "+fjStr)	
	
	)
	else
	(
		fjStr = ("$"+joystick.Name+".Position.controller.Zero_Pos_XYZ."+"controller."+joystickAxis+"_Position.controller" )
	)
		fjStr = execute fjStr

-- 	bName = (substring (bonename ) 4 30) --strip off the fb_prefix from the start of the bone name

		
		newfcStr.AddScalarTarget SVN fjStr --add scalar pointing to the rotation of the joystick object
		
		preStr = ""
		postStr = ""
			
		newfcStr.SetExpression	(preStr+SVN+postStr) --set the expression here
			
-- 			print ("Expression created on "+boneName+" for "+joystick.name)
-- 			print "```````````````````````````````````````````````````````"

)

-- joystick = currentJoystick 
-- boneName = joystickArraytoUse[index].jsfb_faceBone 
-- axisUsed = joystickArraytoUse[index].jsfb_fbAxisTX 
-- attrNamePos = uiNameXPosTrans 
-- attrNameNeg = uiNameXNegTrans
-- joystickAxis = "X"
-- transType = "Position"
-- squareOrVert =  joystickArraytoUse[index].jsfb_Type 
-- geo = geo
-- multVal = transDivider
-- isPairedController = 
--createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
fn createExpression joystick boneName axisUsed attrNamePos attrNameNeg joystickAxis transType squareOrVert geo multVal isPairedController=
(
	--need to first pass a test to ensure that no params are undefined
	debugPrint "--------------------------------------------------------------"
	debugPrint ("joystick: "+(joystick as string))
	debugPrint ("boneName: "+(boneName as string))
	debugPrint ("axisUsed: "+(axisUsed as string))
	debugPrint ("attrNamePos: "+(attrNamePos as string)) 
	debugPrint ("attrNameNeg: "+(attrNameNeg as string))
	debugPrint ("joystickAxis: "+(joystickAxis as string))
	debugPrint ("transType: "+(transType as string))
	debugPrint ("squareOrVert: "+(squareOrVert as string))
	debugPrint ("geo: "+(geo as string))
	debugPrint ("multVal: "+(multVal as string))
	debugPrint ("isPairedController: "+(isPairedController as string))
		
	if axisUsed != undefined do 	
	(	
			-- 	joystick = joystick object e.g. CTRL_UpperLip
			-- 	boneName = bone currently having expresion added to it
			-- 	axisUsed = axis of bone we are adding expression to
			-- 	attrNamePos = name of positive custom attribute e.g. X Positive 
			-- 	attrNameNeg = name of negative custom attribute e.g. X Negative
			-- 	joystickAxis	= axis of joystick which is driving this expression
			--	transType = is this joystick expression for translation or rotation
			-- 	squareOrVert = 2 for square joystick, 1 for vert
			
			if transType == "Scale" then
			(
				
				--now we need to see if theres a scaleOffset node and if not create it
				scaleJs = undefined
				scaleJs = getNodeByName "ScaleOffset"
				
				if scaleJs == undefined do 
				(
					createJoystick "ScaleOffset" 2 [-0.189876,0,2] 1
					
					in coordsys parent $ScaleOffset.position.controller[2].Y_position = -1
					
					scaleJs = getNodeByName "ScaleOffset"
					
					--messagebox "Built ScaleOffset slider"
				)
				
		-- 		messagebox ("AttrnamePos: "+(attrNamePos as string)+" WRITE THIS DOWN!") BEEP:TRUE
		-- 		break()
		-- 		messagebox ("Scale expression") beep:true
			)
			else
			(
		-- 		messagebox ("AttrnamePos: "+(attrNamePos as string)+" WRITE THIS DOWN!") BEEP:TRUE
		-- 		break()
			)
			
			controllerName = (substring (joystick.name) 6 100) --this strips off the first 5 characters i,e. CTRL_ off the beginning of the name stored.	
					
					debugPrint ("boneName = "+(boneName as string))
					debugPrint ("transType = "+(transType as string))
					debugPrint ("joystick = "+(joystick as string))
					debugPrint ("axisUsed = "+axisUsed)
					debugPrint ("controllerName = "+controllerName)
					debugPrint ("geo suffix = "+(substring geo.name 5 4))
					debugPrint "==================================================="
						
					newfcStr = undefined
					SVN = undefined
					SVN2 = undefined
					SVN3 = undefined
					fjString = undefined
					fjStr = undefined
					mXPos = undefined
					multXPos = undefined
					mXNeg =  undefined
					multXNeg = undefined
					expCond = undefined
					expTrue = undefined
					expFalse	= undefined
						
		---------------------------------------------------------------------------------------------				
		---------------------------------------------------------------------------------------------				
		--MODIFICATION NOV 2011				
				fcStr = undefined
				newfcStr = undefined
				
-- 			if transType == "Scale" then --bit hacky this
-- 			(
-- 				--get the number of controllers
-- 				cCount = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller.count")
-- 					cCount = execute cCount
-- 				
-- 				--check to see if there is a existing controller with this joystick name
-- 				foundit = undefined 
-- 				for fC = 1 to cCount do 
-- 				(
-- 					testStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller.getName "+((fC) as string))
-- 					this = execute testStr
-- 					
-- 					if this == joystick.name do ( foundIt = true)
-- 				)
-- 				
-- 				if foundIt != true do --ok the main root controller (joystick name) not found so we need to make it
-- 				(
-- 					fcStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller.available.controller = ScaleXYZ ()")
-- 						execute fcStr
-- 					
-- 					--now set the name
-- 		-- 			ctName = (substring joystick.name 6 -1)
-- 					thisCntStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller.setName "+((cCount + 1) as string)+" "+"\""+controllerName+"\"")
-- 						execute thisCntStr
-- 				)
-- 				
-- 				--now we need to add the sub x y or z float expression
-- 				fcStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller = Float_Expression ()")
-- 					execute fcStr
-- 			)	
-- 			else
-- 			(	

AorB = undefined
				if isPairedController == true do	--this adds a float list instead of a simple float expression so we can then add 'paired' sub controllers so multiple axes from one joysitck can drive the same bone axis 
				(
-- 					if transType == "Scale" do (messageBox ("Trying to setup paired controller on scale") beep:true)
					
					--ok we need to figure out the data for the pairing
					--check if this controller is a float list
					initStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller")

						initStr = execute initStr
					
					if (initStr as string) != "Controller:Float_List" do --if controller isnt a float list then add one
					(
-- 	if transType == "Scale" do (messageBox ("Setting up initial Scale Float List") beep:true)
						--set the controller to be a float list
						fcStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller = Float_List() ")
						debugprint ("executing "+fcStr)
						--if transType == "Scale" do (print ("executing "+fcStr))
						
						execute fcStr
						debugprint ("that executed ok")
						pairedContStarted = true
					)
				)

				if isPairedController == false then
				(
					--add a float expression to the relevant joystick axis
					fcStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller = Float_Expression() ")
						execute fcStr
					
					--try to turn off throwonerror control
					fcStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller.throwOnError = true") 
						execute fcStr
					
					--rebuild pointer to the controller so it can be used below
					fcStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller") --rebuild the string so it can be used below
					
				)
				else
				(
					AorB = undefined --used to track which part of the pair this is
					
					thisCntStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller.getName 1")
					
					thisCntStr = execute thisCntStr
					
					cntCount = ("$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller.count")
						cntCount = execute cntCount
					if cntCount == 1 then
					(
						AorB = "1" --used to derive the index of the paired controller
						thisName = joystickAxis
-- if transType == "Scale" do (print ("Setting controller 1 to Float_Expresison"))
						debugprint ("Setting controller 1 to Float_Expresison")
						thisCntStr =  ("$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller[1].controller = Float_Expression()")
							
-- if transType == "Scale" do (print ("Attempting to execute "+thisCntStr ))
						debugprint ("Attempting to execute "+thisCntStr )
							execute thisCntStr
	
						throwStr = ("$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller[1].controller.throwOnError = true")
							execute throwStr
						
-- if transType == "Scale" do (print ("Attempting to set name to A"))
						debugprint ("Attempting to set name to A")
						thisCntStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller.setName"+" 1 "+" "+"\""+joystickAxis+"\"")

-- if transType == "Scale" do (print ("Attempting to execute "+thisCntStr ))
						debugprint ("Attempting to execute "+thisCntStr )					
							execute thisCntStr				
	
						debugprint ("Set name to A")
-- if transType == "Scale" do (print ("Set name to A"))	
						--now prep 2nd controller for next time round
						thisCntStr =  ("$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller.available.controller = Float_Expression()")
-- if transType == "Scale" do (print ("Attempting to execute "+thisCntStr ))
						debugprint ("Attempting to execute "+thisCntStr )					
						execute thisCntStr					
						throwStr = ("$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller.available.controller.throwOnError = true")
						
						
					)
					else
					(
						
						AorB = "2"
						thisName = undefined
						
						existingCnt = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller.getName 1")
						existingCnt  = execute existingCnt 
						
						if existingCnt == joystickAxs then
						(
							thisName = (joystickAxis+"_B")
						)
						else
						(
							thisName = joystickAxis
						)
-- if transType == "Scale" do (print ("Setting controller 2 to Float_Expresison"))
						debugprint ("Setting controller 2 to Float_Expresison")
-- if transType == "Scale" do (print ("Attempting to set name to B"))
						debugprint ("Attempting to set name to B")
						thisCntStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller.setName"+" 2 "+" "+"\""+joystickAxis+"\"")
						
							execute thisCntStr										
-- if transType == "Scale" do (print ("Set name to B"))
						debugprint ("Set name to B")
	
-- 	break()
					)

					fcStr = ( "$"+bonename+(substring geo.name 5 4)+"."+transType+".controller."+controllerName+"."+axisUsed+"_"+transType+".controller["+AorB+"]")
					

					

				)
-- 			)

			newfcStr = execute fcStr
						
			SVN = (controllerName + "_" +joystickAxis) -- Name of Scalar Variable.	
				
			SVN2 = (controllerName+"_Mult_Pos"+joystickAxis) --name of pos multiplier
				
			SVN3 = (controllerName+"_Mult_Neg"+joystickAxis) --name of neg multiplier
			
			fjStr = ("$"+joystick.Name+".position.controller.Zero_Pos_XYZ."+joystickAxis+"_Position.controller.upper_limit" )
				execute fjStr

			bName = (substring (bonename ) 4 30) --strip off the fb_prefix from the start of the bone name

			if (substring attrNamePos 1 bName.count) == bName do
			(
		-- 		if squareOrVert == 2 then
		-- 		(
					debugPrint (joystick.name +" == square")
					
					--bnCount = bName.count
					--bnC = bnCount - 4
					--bName = (substring (bName) 1 (bnC)) 

					mXPos = ("$"+joystick.name+".modifiers[#Attribute_Holder]."+bName+"."+attrNamePos+".controller") --need to change uiNameXPos by querying which are the names of the custom attributes
					Print ("mXPos = "+(mXPos as string))
					Print ("trying to set multXPos to "+joystick.name+" with "+bname+"."+attrNamePos)
					multXPos = undefined
						try(
								multXPos = execute mXPos
						)catch(format ("Unable to run "+mxPos+"\n"))
					if multXPos == undefined do
					(
						Print "multXPos failed to assign"
					)
					mXNeg =  ("$"+joystick.name+".modifiers[#Attribute_Holder]."+bName+"."+attrNameNeg+".controller") 
					debugPrint ("mXNeg = "+(mXNeg as string))
					debugPrint ("trying to set multXNeg to "+joystick.name+" with "+bname+"."+attrNameNeg)
					multXNeg = undefined
						try(
								multXNeg = execute mXNeg
						)catch(format ("Unable to run "+mXNeg+"\n"))						
						
					if multXNeg == undefined do
					(
						Print "multXNeg failed to assign"
					)		

					
				fjString = ("$"+joystick.name+".position.controller.Zero_Pos_XYZ."+joystickAxis+"_Position.controller" )
				fjStr = execute fjString
				
				newfcStr.AddScalarTarget SVN fjStr --add scalar pointing to the translation of the joystick object
				newfcStr.AddScalarTarget SVN2 multXPos --add scalar pointing to the positive attribute on the FacialUI object
				newfcStr.AddScalarTarget SVN3 multXNeg --add scalar pointing to the negative attribute on the FacialUI object

		-- 		expCond = "("+SVN +" >= 0)," --Conditional for expression
		-- 		expTrue = "("+ SVN +" * " +"("+multVal+"*"+SVN2+")"+")," --True condition for expression
		-- 		expFalse = "(" +SVN +" * "+"("+multVal+"*"+SVN3+")" +")" --False condition for expression
				
				expCond = SVN +" >= 0," --Conditional for expression
				expTrue =  SVN +" * " +"("+multVal+"*"+SVN2+")," --True condition for expression
				expFalse = SVN +" * "+"("+multVal+"*"+SVN3+")" --False condition for expression
				
				preStr = ""
				postStr = ""
					
				if transType == "Scale" do --scale fixup
				(
					--now we need to add a scaleoffset scalar
					--messagebox ("Starting scale setup for "+boneName)
					scalJsStr = ("$"+scaleJs.name+".position.controller.Zero_Pos_XYZ."+"Y"+"_Position.controller" )
					scalJsStr = execute scalJsStr 
					SVN = "scaleOffset"
					newFcStr.AddScalarTarget SVN scalJsStr
					
		-- 			preStr = ("(scaleOffset * - 1) + ("+"\r\n")
					
					if AorB != "2" then
					(
						--messagebox ("AorB == "+(AorB as string))
						
						preStr = ("(if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1)) + ("+"\r\n")
						postStr = ("\r\n"+")")
					)
					else
					(
						preStr = ""
						postStr = ("\r\n"+"")
					)
					
					--messagebox ("Finished scale setup for "+boneName)
				)
					
				newfcStr.SetExpression	(preStr+"if "+"\r\n" +"(" +"\r\n" +"\t"+expCond+"\r\n" +"\t"+expTrue+"\r\n"+"\t"+expFalse +"\r\n" +")"+postStr) --set the expression here
					
					debugPrint ("Expression created on "+boneName+" for "+joystick.name)
					
		-- 			if transType == "Scale" do 
		-- 			(
		-- 				messagebox ("Expression created on "+boneName+" for "+joystick.name) beep:true
		-- 			)
					debugPrint "```````````````````````````````````````````````````````"
			)
	)		
)

fn setupPairedController thisFaceBone fbAxisX fbAxisY = --checks if this controller axis is driven by multiple joystick axes i.e. if y pos of joystick and x pos of joystick both drive x axis of bone
(
	
	--pass in
	--thisFaceBone = joystickArraytoUse[index].jsfb_faceBone 
	--fbAxisX = joystickArraytoUse[index].jsfb_fbAxisRx
	--fbAxisY = joystickArraytoUse[index].jsfb_fbAxisRY 	
	
	xv = 0
	yv = 0
	
	if fbAxisX == undefined do ( xv = 1)
	if fbAxisY == undefined do ( yv = 1)
	
	fv = xv + yv
	
	if fbAxisX == fbAxisY then
	(
		if fv != 2 then
		(
			isPairedController = true
			pairedControlData[1] = thisFaceBone
			pairedControlData[2] = fbAxisX
		)
		else
		(
			isPairedController = false
			pairedControlData[1] = undefined
			pairedControlData[2] = undefined				
		)
	)
	else
	(
		isPairedController = false
		pairedControlData[1] = undefined
		pairedControlData[2] = undefined	
	)
)

fn findPairedController aXisA axisB axisC = 
(
	finalVal = undefined
	if axisA == axis B then
	(
		finalVal  = 12
	)
	else
	(
		if AxisA == AxisC then
		(
			finalVal = 13
		)
		else
		(
			if AxisB == AxisC then
			(
				finalVal = 23
			)
			else
			(
				finalVal = undefined
			)
		)
	)
	return finalVal
)

fn evalUateStructData structData fbName js_Type currentJoystick geo boneName nameXPos nameXNeg uiNameXPos uiNameXNeg uiNameYPos uiNameYNeg nameXPosTrans nameXNegTrans	nameYPosTrans nameYNegTrans	nameXPosScale nameXNegScale	nameYPosScale nameYNegScale	nameZPosTrans nameZNegTrans	uiNameXPosTrans	uiNameXNegTrans	uiNameYPosTrans	uiNameYNegTrans	uiNameXPosScale	uiNameXNegScale	uiNameYPosScale	uiNameYNegScale	=
(
	isPairedController = false
	if structData[1] == structData[2] do
	(
		isPairedController = true
	)
	
	
	
	uiNamePos = undefined
	uiNameNeg = undefined
	transType = undefined

	jsAxis = undefined	
	multVal = undefined
	
	indexes = #(1,2)
	
-- 	for i = 1 to 2 do
	for i in indexes do
	(
		if i == 1 then 
		(	
			--"we're X"
			jsAxis = "X"
			axisData = structData[1]
			if structData[3] == "T" then
			(
				--"were pos"
				uiNamePos = uiNameXPosTrans
				uiNameNeg = uiNameXNegTrans
				transType = "Position"
				multVal = transDivider
				
-- 				print ("def1")
			)
			else
			(
				if structData[3] == "R" then
				(
					--we're Rot
					uiNamePos = uiNameXPos
					uiNameNeg = uiNameXNeg
					transType = "Rotation"		
					multVal = rotDivider
-- 					print ("def2")
				)
				else
				(
					if structData[3] == "S" then
					(
						--we're Scale
						uiNamePos = uiNameXPosScale
						uiNameNeg = uiNameXNegScale
						transType = "Scale"
						multVal = scaleDivider
-- 						print ("def3")
					)
				)
			)			
		)
		else 
		(
			--"we're Y"
			jsAxis = "Y"
			axisData = structData[2]
			if structData[3] == "T" then
			(
				--"were pos"
				uiNamePos = uiNameYPosTrans
				uiNameNeg = uiNameYNegTrans
				transType = "Position"
				multVal = transDivider
-- 				print ("def4")
			)
			else
			(
				if structData[3] == "R" then
				(
					--we're Rot
					uiNamePos = uiNameYPos
					uiNameNeg = uiNameYNeg
					transType = "Rotation"			
					multVal = rotDivider
-- 					print ("def5")
				)
				else
				(
					if structData[3] == "S" then
					(
						--we're Scale
						uiNamePos = uiNameYPosScale
						uiNameNeg = uiNameYNegScale
						transType = "Scale"
						multVal = scaleDivider
-- 						print ("def6")
					)
				)
			)			
			
		)
		
		
		
		if structData[i] != undefined do
		(
			--createExpression joystick boneName axisUsed attrNamePos attrNameNeg joystickAxis transType squareOrVert geo multVal isPairedController=
			
			if currentJoystick == undefined or fbName == undefined or structData[i] == undefined or uiNamePos == undefined or uiNameNeg == undefined or jsAxis == undefined or transType == undefined or js_Type == undefined or geo == undefined or multVal == undefined or isPairedController == undefined then
			(
				format ("-----------------------------------------------------------------------------------------------"+"\n")
				format ("i: "+(i as string)+"\n"+(""))
				format ("boneName: "+(boneName as string)+"\n"+(""))	
				format ("currentJoystick: "+(currentJoystick as string)+"\n")
				format ("fbName: "+(fbName  as string)+"\n")
				format ("structData[i]: "+(structData[i]  as string)+"\n") 
				format ("uiNamePos: "+(uiNamePos  as string)+"\n")
				format ("uiNameNeg: "+(uiNameNeg as string)+"\n")
				format ("jsAxis: "+(jsAxis  as string)+"\n")
				format ("transType: "+(transType as string)+"\n")
				format ("js_Type: "+(js_Type as string)+"\n")
				format ("geo: "+(geo as string)+"\n")
				format ("multVal: "+(multVal as string)+"\n")
				format ("isPairedController: "+(isPairedController as string)+"\n")
				format ("-----------------------------------------------------------------------------------------------"+"\n")
				break()
			)
			else
			(
				createExpression currentJoystick fbName structData[i] uiNamePos uiNameNeg jsAxis transType js_Type geo multVal isPairedController
			)
		)
		
	)	
)


fn genExpression currentJoystick joystickArraytoUse geo =	
(
		nameXPos = "X Pos (R)" --name as seen in the ui
		nameXNeg = "X Neg (R)"

		
		nameYPos = "Y Pos (R)"
		nameYNeg = "Y Neg (R)"	
			
		nameXPosTrans = "X Positive (T)" --name as seen in the ui
		nameXNegTrans = "X Negative (T)"
		nameYPosTrans = "Y Positive (T)" --name as seen in the ui
		nameYNegTrans = "Y Negative (T)"
	
		nameXPosScale = "X Positive (S)" --name as seen in the ui
		nameXNegScale = "X Negative (S)"
		nameYPosScale = "Y Positive (S)" --name as seen in the ui
		nameYNegScale = "Y Negative (S)"		
	
-- 	for itemIn = 1 to joystickArrayToUse.count do 
-- 	(				
-- 		for index = 1 to joystickArraytoUse[itemIn].count do
-- 		(
	
-- 			jsa = joystickArrayToUse[itemIn]
			jsa = joystickArrayToUse
		
-- print (jsa as string)		
			fbName = jsa.jsfb_faceBone
			js_Type = jsa.jsfb_Type
			
			traNodes = #(jsa.jsfb_fbAxisTX, jsa.jsfb_fbAxisTY, "T")
-- print (traNodes as string)		
			rotNodes = #(jsa.jsfb_fbAxisRX, jsa.jsfb_fbAxisRY, "R")
-- print (rotNodes as string)				
			scaNodes = #(jsa.jsfb_fbAxisSX, jsa.jsfb_fbAxisSY, "S")
-- print (scaNodes as string)				
			if js_Type == 1 do
			(
-- 				print ("currentJoystick:"+(currentJoystick as string))
-- 				print ("boneName: "+(boneName as string))
				if traNodes[1] != undefined or rotNodes[1] != undefined or scaNodes[1] != undefined do 
				(
					print ("Warning! Variables file is trying to set an X axis expression on a vertical only joystick ("+(currentJoystick as string)+") for bone "+(boneName as string))
					--break()
				)
			)
				
			boneName = (substring (fbName) 4 -1)	
			
			--have to have these here so we know the bone name			
			uiNameXPos = (boneName+"_XPos_R") --name as seen inside the code and track view
			uiNameXNeg = (boneName+"_XNeg_R")
			uiNameYPos = (boneName+"_YPos_R")
			uiNameYNeg = (boneName+"_YNeg_R")			

			uiNameXPosTrans = (boneName+"_XPos_T") --name as seen inside the code and track view
			uiNameXNegTrans = (boneName+"_XNeg_T")
			uiNameYPosTrans = (boneName+"_YPos_T") --name as seen inside the code and track view
			uiNameYNegTrans = (boneName+"_YNeg_T")

			uiNameXPosScale = (boneName+"_XPos_S") --name as seen inside the code and track view
			uiNameXNegScale = (boneName+"_XNeg_S")
			uiNameYPosScale = (boneName+"_YPos_S") --name as seen inside the code and track view
			uiNameYNegScale = (boneName+"_YNeg_S")	

			uiNameYPosTrans = (boneName+"_YPos_T") --name as seen inside the code and track view
			uiNameYNegTrans = (boneName+"_YNeg_T")
			uiNameZPosTrans = (boneName+"_ZPos_T") --name as seen inside the code and track view
			uiNameZNegTrans = (boneName+"_ZNeg_T")

			uiNameXPosScale = (boneName+"_XPos_S") --name as seen inside the code and track view
			uiNameXNegScale = (boneName+"_XNeg_S")
			uiNameYPosScale = (boneName+"_YPos_S") --name as seen inside the code and track view
			uiNameYNegScale = (boneName+"_YNeg_S")	

	
			evalUateStructData traNodes fbName js_Type currentJoystick geo boneName nameXPos nameXNeg uiNameXPos uiNameXNeg	uiNameYPos uiNameYNeg nameXPosTrans nameXNegTrans nameYPosTrans nameYNegTrans nameXPosScale nameXNegScale nameYPosScale nameYNegScale nameZPosTrans nameZNegTrans uiNameXPosTrans uiNameXNegTrans uiNameYPosTrans uiNameYNegTrans uiNameXPosScale uiNameXNegScale uiNameYPosScale uiNameYNegScale	
				
			evalUateStructData rotNodes fbName js_Type currentJoystick geo boneName nameXPos nameXNeg uiNameXPos uiNameXNeg	uiNameYPos uiNameYNeg nameXPosTrans nameXNegTrans nameYPosTrans nameYNegTrans nameXPosScale nameXNegScale nameYPosScale nameYNegScale nameZPosTrans nameZNegTrans uiNameXPosTrans uiNameXNegTrans uiNameYPosTrans uiNameYNegTrans uiNameXPosScale uiNameXNegScale uiNameYPosScale uiNameYNegScale	
			
			evalUateStructData scaNodes fbName js_Type currentJoystick geo boneName nameXPos nameXNeg uiNameXPos uiNameXNeg	uiNameYPos uiNameYNeg nameXPosTrans nameXNegTrans nameYPosTrans nameYNegTrans nameXPosScale nameXNegScale nameYPosScale nameYNegScale nameZPosTrans nameZNegTrans uiNameXPosTrans uiNameXNegTrans uiNameYPosTrans uiNameYNegTrans uiNameXPosScale uiNameXNegScale uiNameYPosScale uiNameYNegScale	
-- 		)
-- 	)
)

fn OLDgenExpression currentJoystick facialMultipliersCA boneName index joystickArraytoUse geo =	
(
-- 	break()
	
	--these variables are always required
	nameYPos = "Y Pos (R)"
	nameYNeg = "Y Neg (R)"	
	uiNameYPos = (boneName+"_YPos_R")
	uiNameYNeg = (boneName+"_YNeg_R")
	posVal = "0.5"
	negval = "0.5"	
	

	
	if joystickArraytoUse[index].jsfb_Square != 1 then --if we are not 1 then we are square so we add X attrs for rotation by default
	(
		debugPrint (facialJoysticks[index].jsName +" = 2d")
		nameXPos = "X Pos (R)" --name as seen in the ui
		nameXNeg = "X Neg (R)"
		uiNameXPos = (boneName+"_XPos_R") --name as seen inside the code and track view
		uiNameXNeg = (boneName+"_XNeg_R")

			debugPrint (joystickArraytoUse[index].jsfb_faceBone+" is square with Trans")
			
			nameXPosTrans = "X Positive (T)" --name as seen in the ui
			nameXNegTrans = "X Negative (T)"
			nameYPosTrans = "Y Positive (T)" --name as seen in the ui
			nameYNegTrans = "Y Negative (T)"
		
			nameXPosScale = "X Positive (S)" --name as seen in the ui
			nameXNegScale = "X Negative (S)"
			nameYPosScale = "Y Positive (S)" --name as seen in the ui
			nameYNegScale = "Y Negative (S)"		
		
			nameZPosTrans = "Z Positive (T)" --name as seen in the u
			nameZNegTrans = "Z Negative (T)" --name as seen in the u
			uiNameXPosTrans = (boneName+"_XPos_T") --name as seen inside the code and track view
			uiNameXNegTrans = (boneName+"_XNeg_T")
			uiNameYPosTrans = (boneName+"_YPos_T") --name as seen inside the code and track view
			uiNameYNegTrans = (boneName+"_YNeg_T")
			uiNameZPosTrans = (boneName+"_ZPos_T") --name as seen inside the code and track view
			uiNameZNegTrans = (boneName+"_ZNeg_T")

			uiNameXPosScale = (boneName+"_XPos_S") --name as seen inside the code and track view
			uiNameXNegScale = (boneName+"_XNeg_S")
			uiNameYPosScale = (boneName+"_YPos_S") --name as seen inside the code and track view
			uiNameYNegScale = (boneName+"_YNeg_S")			


			if joystickArraytoUse[index].jsfb_fbAxisTX != undefined then
			(
				debugPrint "we have X"
				debugPrint "ok see if Y is undefined "
				if joystickArraytoUse[index].jsfb_fbAxisTY != undefined then
				(
					debugPrint "we have Y"
					debugPrint "ok see if Z is undefined"
					if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then --create wiuth x y and z
					(
						if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x y z trans and x and Y scale
							(
								--print (currentJoystick.name+" 1b")
								-- createExpression joystick boneName axisUsed attrNamePos attrNameNeg joystickAxis transType squareOrVert geo multVal isPairedController=

								-- 	joystick = joystick object e.g. CTRL_UpperLip 1
								-- 	boneName = bone currently having expresion added to it 2
								-- 	axisUsed = axis of bone we are adding expression to 3
								-- 	attrNamePos = name of positive custom attribute e.g. X Positive  4
								-- 	attrNameNeg = name of negative custom attribute e.g. X Negative 5
								-- 	joystickAxis	= axis of joystick which is driving this expression 6
								--	transType = is this joystick expression for translation or rotation 7 
								-- 	squareOrVert = 2 for square joystick, 1 for vert				8
								
								pairedVal = findPairedController joystickArraytoUse[index].jsfb_fbAxisTx joystickArraytoUse[index].jsfb_fbAxisTy joystickArraytoUse[index].jsfb_fbAxisTz
								
								isPairedController = undefined
								debugPrint "create with x y and z trans and x & y rot and x y scale"
									isPairedController = false
-- 									if 
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTx joystickArraytoUse[index].jsfb_fbAxisTY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
-- 									isPairedController = false
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTx joystickArraytoUse[index].jsfb_fbAxisTY 	
									if joystickArraytoUse[index].jsfb_fbAxisTY == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTZ == joystickArraytoUse[index].jsfb_fbAxisTY do (isPairedController = true)
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									isPairedController = false
									--setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									--setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRX do (isPairedController = true)
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisSY == joystickArraytoUse[index].jsfb_fbAxisSX do (isPairedController = true)								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController

							)
							else -- create with xyz trans and x scale
							(
								--print (currentJoystick.name+" 2b")
								debugPrint "create with x y and z trans and x & y rot"
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTY == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTZ == joystickArraytoUse[index].jsfb_fbAxisTZ do (isPairedController = true)
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									isPairedController = false
									--setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)
									--setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController							
							)
						)
						else
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x y z trans and y scale
							(	
								--print (currentJoystick.name+" 3b")								
								debugPrint "create with x y and z trans and x & y rot"
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTY == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTZ == joystickArraytoUse[index].jsfb_fbAxisTY do (isPairedController = true)
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									isPairedController = false
									--setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)								
									--setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
								

									createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController							
							)
							else --create with x y z trans and no scale
							(
								--print (currentJoystick.name+" 4b")
								debugPrint "create with x y and z trans and x & y rot"
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTY == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTZ == joystickArraytoUse[index].jsfb_fbAxisTY do (isPairedController = true)
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									--setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRX == joystickArraytoUse[index].jsfb_fbAxisRY do (isPairedController = true)
								--setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

							)
						)
					)
					else--create with x and y
					(
						debugPrint "create with x and y trans and x & y rot"
						
						if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x y z trans, x y rot and x y scale
							(
								--print (currentJoystick.name+" 5b")
								--doesnt have z
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTY == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									--setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)								
									--setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisSY == joystickArraytoUse[index].jsfb_fbAxisSx do (isPairedController = true)								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with x y z trans and x y rot and x scale
							(		
								--print (currentJoystick.name+" 6b")
								--doesnt have z
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTY == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
							)
						)	
						else
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with xyz trans xy rot and y scale
							(
								--print (currentJoystick.name+" 7b")
								--doesnt have z
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTY == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with xyz trans and xy rot and no scale
							(
								--print (currentJoystick.name+" 8b")
								--doesnt have z
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTY == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

							)
						)
					)
				)
				else
				(
					debugPrint "doesnt have Y"
					if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then--create with just x and z
					(
						if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x and z trans and x and y scale
							(	
								--print (currentJoystick.name+" 9b")								
								debugPrint "create with just x and z trans and x & y rot"
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTZ == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisSY == joystickArraytoUse[index].jsfb_fbAxisSx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
							)
							else --create with x and z trans and x scale
							(
								--print (currentJoystick.name+" 10b")
								debugPrint "create with just x and z trans and x & y rot"
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTZ == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
							)
						)					
						else
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x and z trans and y scale
							(
								--print (currentJoystick.name+" 11b")
								debugPrint "create with just x and z trans and x & y rot"
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTZ == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with x and z trans and no rot and no scale
							(
								--print (currentJoystick.name+" 12b")
								debugPrint "create with just x and z trans and x & y rot"
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisTZ == joystickArraytoUse[index].jsfb_fbAxisTx do (isPairedController = true)								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

							)
						)
					)
					else--create with just X
					(
						debugPrint "create with just X trans and x & y rot"
						
						if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x trans, x & y rot and x & y scale
							(
								--print (currentJoystick.name+" 13b")

								--doesnt have Z
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
-- 									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisRY == joystickArraytoUse[index].jsfb_fbAxisRx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
									isPairedController = false
									if joystickArraytoUse[index].jsfb_fbAxisSY == joystickArraytoUse[index].jsfb_fbAxisSx do (isPairedController = true)																
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with x trans, x y rot and x scale
							(
								--print (currentJoystick.name+" 14b")
								--doesnt have Z
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
								
							)
						)
						else
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x trans, x & y rot and y scale
							(
								--print (currentJoystick.name+" 15b")
								--doesnt have Z
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with x trans, x y rot and no scale
							(
								--print (currentJoystick.name+" 16b")
								--doesnt have Z
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTX uiNameXPosTrans uiNameXNegTrans "X" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

							)
						)
					)
				)
			)
			else
			(
				debugPrint "doesnt have x"
				if joystickArraytoUse[index].jsfb_fbAxisTY != undefined then
				(
					--see if z is undefined
					if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then --create with Y and Z
					(			
						debugPrint "create with Y and Z trans and y rot"
						
						if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y and z trans, y rot and x and y scale
							(
								--print (currentJoystick.name+" 17b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
								
							)
							else --create with y and z trans, y rot and x scale
							(
								--print (currentJoystick.name+" 18b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
						)	
						else
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y and z trans and y rot and y scale
							(
								--print (currentJoystick.name+" 19b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with y and z trans and y rot and no scale
							(
								--print (currentJoystick.name+" 20b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

							)
						)
					)
					else--create with just y
					(
						debugPrint "create with just y trans and y rot"
						
						if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y trans and y rot and x and y scale
							(
								--print (currentJoystick.name+" 21b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with y trans and y rot and x scale
							(
								--print (currentJoystick.name+" 22b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
							)
						)
						else
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y trans and y rot and y scale
							(
								--print (currentJoystick.name+" 23b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with y trans and y rot and no scale
							(
								--print (currentJoystick.name+" 24b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

							)
						)
					)
				)
				else
				(
					--doesnt have x or y
					if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then --create with just Z
					(
						debugPrint "create with just Z trans and y rot"
						
						if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with z trans and y rot and x and y scale
							(
								--print (currentJoystick.name+" 25b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
								
							)
							else --create with z trans and y rot and x scale
							(
								--print (currentJoystick.name+" 26b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
							)
						)
						else
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with z trans and y rot and y scale
							(
								--print (currentJoystick.name+" 27b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with z trans and y rot and no scale
							(
								--print (currentJoystick.name+" 28b")
									isPairedController = false
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

							)
						)
					)
					else			--create with no Trans
					(
						if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with no trans x y rot and x y scale
							(
								--print (currentJoystick.name+" 29b")
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
								
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with no trans, x y rot and x scale
							(
								print (currentJoystick.name+" 30b")
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "X" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
						)
						else
						(
							if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with no trans, x y rot and y scale
							(
								print (currentJoystick.name+" 31b")
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController								
							)
							else --create with no trans, x y rot and no scale
							(
								print (currentJoystick.name+" 32b")
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRX uiNameXPos uiNameXNeg "X" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
									setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
								createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController

							)
						)
					)
				)
			)
	)
	else --ok we are a 1d joystick
	(
		debugPrint (facialJoysticks[index].jsName +" = 1d")

		nameYPosTrans = "Y Positive (T)" --name as seen in the ui
		nameYNegTrans = "Y Negative (T)"
		nameZPosTrans = "Z Positive (T)" --name as seen in the u
		nameZNegTrans = "Z Negative (T)" --name as seen in the u
	
		nameXPosScale = "X Positive (S)" --name as seen in the ui
		nameXNegScale = "X Negative (S)"
		nameYPosScale = "Y Positive (S)" --name as seen in the u
		nameYNegScale = "Y Negative (S)" --name as seen in the u		
	
		uiNameYPosTrans = (boneName+"_YPos_T") --name as seen inside the code and track view
		uiNameYNegTrans = (boneName+"_YNeg_T")
		uiNameZPosTrans = (boneName+"_ZPos_T") --name as seen inside the code and track view
		uiNameZNegTrans = (boneName+"_ZNeg_T")

		uiNameXPosScale = (boneName+"_XPos_S") --name as seen inside the code and track view
		uiNameXNegScale = (boneName+"_XNeg_S")
		uiNameYPosScale = (boneName+"_YPos_S") --name as seen inside the code and track view
		uiNameYNegScale = (boneName+"_YNeg_S")		
	
		debugPrint "doesnt have x"
		if joystickArraytoUse[index].jsfb_fbAxisTY != undefined then
		(
			--see if z is undefined
			if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then --create with Y and Z
			(			
				debugPrint "create with Y and Z"
				
				if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with Y and Z trans and x and y scale
					(
						print (currentJoystick.name+" 33b")
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController						

						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController						
					)
					else --create with y and z trans and x scale
					(
						print (currentJoystick.name+" 34b")
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController						

						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController						
					)
				)	
				else
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y and z trans and y scale
					(
						print (currentJoystick.name+" 35b")
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController						

						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
					)
					else --create with y and z trans AND NO SCALE
					(
						print (currentJoystick.name+" 36b")
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController						

					)
				)
			)
			else--create with just  y
			(
				if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with Y and x and y scale
					(
						print (currentJoystick.name+" 37b")
						debugPrint "create with y"
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController			

						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController						
					)
					else --create with y and x scale
					(
						print (currentJoystick.name+" 38b")
						debugPrint "create with y"
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController			

						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
					)
				)	
				else
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with Y and Y scale
					(
						print (currentJoystick.name+" 39b")
						debugPrint "create with y"
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController			

						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController						
					)
					else --create with Y and no scale
					(
						print (currentJoystick.name+" 40b")
						debugPrint "create with y"
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTY uiNameYPosTrans uiNameYNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController			

					)
				)				
			)
		)
		else 
		(
			--doesnt have x or y
			if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then --create with just Z
			(
				debugPrint "create with just Z"
				
				if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with Z and x and y scale
					(
						print (currentJoystick.name+" 41b")
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController			

						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController						
					)
					else --create with Z and just x scale
					(
						print (currentJoystick.name+" 42b")
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController			

						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController						
					)
				)
				else 
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with just Z and just Y scale
					(
						print (currentJoystick.name+" 43b")
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController			

						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController						
					)
					else --create with Z and no scale
					(
						print (currentJoystick.name+" 44b")
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisTZ uiNameZPosTrans uiNameZNegTrans "Y" "Position" joystickArraytoUse[index].jsfb_Type geo transDivider isPairedController--this one has to have Y as joystickAxis
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController			

					)
				)
			)
			else			--create with no Trans
			(
				debugPrint "create with no Trans"
				debugPrint "starting rollout creation..."
				
				if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create no trans and just x and y scale
					(
						print (currentJoystick.name+" 45b")
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
						debugPrint "no trans for Y created"

	-- 	joystick = joystick object e.g. CTRL_UpperLip
	-- 	boneName = bone currently having expresion added to it
	-- 	axisUsed = axis of bone we are adding expression to
	-- 	attrNamePos = name of positive custom attribute e.g. X Positive 
	-- 	attrNameNeg = name of negative custom attribute e.g. X Negative
	-- 	joystickAxis	= axis of joystick which is driving this expression
	--	transType = is this joystick expression for translation or rotation
	-- 	squareOrVert = 2 for square joystick, 1 for vert						
						
							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController
-- 											joystick 						boneName 						axisUsed 							    attrNamePos        attrNameNeg joystickAxis transType 	squareOrVert
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController						
					)
					else --create with no trans and just x scale
					(
						print (currentJoystick.name+" 46b")
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
						debugPrint "no trans for Y created"

							isPairedController = false
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSX uiNameXPosScale uiNameXNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController						
					)
				)	
				else
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with no trans and just y scale
					(
						print (currentJoystick.name+" 47b")
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
						debugPrint "no trans for Y created"

						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisSY uiNameYPosScale uiNameYNegScale "Y" "Scale" joystickArraytoUse[index].jsfb_Type geo scaleDivider isPairedController						
					)
					else --create with no trans and no scales
					(
						print (currentJoystick.name+" 48b")
							setupPairedController joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRx joystickArraytoUse[index].jsfb_fbAxisRY 	
						createExpression currentJoystick joystickArraytoUse[index].jsfb_faceBone joystickArraytoUse[index].jsfb_fbAxisRY uiNameYPos uiNameYNeg "Y" "Rotation" joystickArraytoUse[index].jsfb_Type geo rotDivider isPairedController
						debugPrint "no trans for Y created"
					)
				)
			)
		)
	)

)

fn genMultipliers currentJoystick facialMultipliersCA boneName index joystickArraytoUse geo =	
(
	--these variables are always required
	nameYPos = "Y Pos (R)"
	nameYNeg = "Y Neg (R)"	
	uiNameYPos = (boneName+"_YPos_R")
	uiNameYNeg = (boneName+"_YNeg_R")
	posVal = "0.0"
	negval = "0.0"	
	
debugPrint "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
	
	if joystickArraytoUse[index].jsfb_Square != 1 then --if we are not 1 then we are square so we add X attrs for rotation by default
	(
		debugPrint (facialJoysticks[index].jsName +" = 2d")
		nameXPos = "X Pos (R)" --name as seen in the ui
		nameXNeg = "X Neg (R)"
		uiNameXPos = (boneName+"_XPos_R") --name as seen inside the code and track view
		uiNameXNeg = (boneName+"_XNeg_R")

			debugPrint (joystickArraytoUse[index].jsfb_faceBone+" is square with Trans")
			
			nameXPosTrans = "X Positive (T)" --name as seen in the ui
			nameXNegTrans = "X Negative (T)"
			nameYPosTrans = "Y Positive (T)" --name as seen in the ui
			nameYNegTrans = "Y Negative (T)"
			nameZPosTrans = "Z Positive (T)" --name as seen in the u
			nameZNegTrans = "Z Negative (T)" --name as seen in the u
			nameXPosScale = "X Positive (S)"
			nameXNegScale = "X Negative (S)"
			nameYPosScale = "Y Positive (S)"
			nameYNegScale = "Y Negative (S)"
			nameZPosScale = "Z Positive (S)"
			nameZNegScale = "Z Negative (S)"
		
			uiNameXPosTrans = (boneName+"_XPos_T") --name as seen inside the code and track view
			uiNameXNegTrans = (boneName+"_XNeg_T")
			uiNameYPosTrans = (boneName+"_YPos_T") --name as seen inside the code and track view
			uiNameYNegTrans = (boneName+"_YNeg_T")
			uiNameZPosTrans = (boneName+"_ZPos_T") --name as seen inside the code and track view
			uiNameZNegTrans = (boneName+"_ZNeg_T")

			uiNameXPosScale = (boneName+"_XPos_S") --name as seen inside the code and track view
			uiNameXNegScale = (boneName+"_XNeg_S")
			uiNameYPosScale = (boneName+"_YPos_S") --name as seen inside the code and track view
			uiNameYNegScale = (boneName+"_YNeg_S")
			uiNameZPosScale = (boneName+"_ZPos_S") --name as seen inside the code and track view
			uiNameZNegScale = (boneName+"_ZNeg_S")

		if joystickArraytoUse[index].jsfb_fbAxisTX != undefined then
		(
			debugPrint "we have X"
			debugPrint "ok see if Y is undefined "
			if joystickArraytoUse[index].jsfb_fbAxisTY != undefined then
			(
				debugPrint "we have Y"
				debugPrint "ok see if Z is undefined"
				if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then --create wiuth x y and z
				(
					if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then --create with x yz z trans and x scale
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create wiuth x y and z trans and x & y scale
						(
-- 							print (currentJoystick.name+" 1")
							
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with x y z trans and x scale
						(
-- 							print (currentJoystick.name+" 2")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
					)
					else
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create wiuth x y and z trans and y scale
						(
-- 							print (currentJoystick.name+" 3")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with x y and z trans and no scales
						(
-- 							print (currentJoystick.name+" 4")
							debugPrint "create with x y and z trans"
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg
							
							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg								
						)
					)
				)
				else--create with x and y trans
				(
					debugPrint "create with x and y"
					--doesnt have z
					
					if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then --create wiuth x y trans and x scale
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x y trans and x y scale
						(
-- 							print (currentJoystick.name+" 5")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with x y trans and x scale
						(
-- 							print (currentJoystick.name+" 6")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
					)
					else
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x y trans and Y scale
						(
-- 							print (currentJoystick.name+" 7")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with x y trans and no scale
						(
-- 							print (currentJoystick.name+" 8")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg
							
							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								debugPrint bzYPos	
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								debugPrint bzYNeg	
								execute bzYNeg								
						)
					)	
				)
			)
			else
			(
				debugPrint "doesnt have Y"
				if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then--create with just x and z
				(
					if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then --create with x z trans and X scale
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x z trans and  x and Y scale
						(
-- 							print (currentJoystick.name+" 9")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with x z trans and x scale
						(
-- 							print (currentJoystick.name+" 10")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
					)
					else
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x and z trans and y scale
						(
-- 							print (currentJoystick.name+" 11")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --crate with x and z trans and no scale
						(
-- 							print (currentJoystick.name+" 12")
							debugPrint "create with just x and z"
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg
							
							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								debugPrint bzYPos	
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								debugPrint bzYNeg	
								execute bzYNeg								
						)
					)
				)
				else--create with just X
				(
					debugPrint "create with just X"
					--doesnt have Z
					
					if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x trans and x and y scale
						(
-- 							print (currentJoystick.name+" 13")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --crate with x trans and x scale
						(
-- 							print (currentJoystick.name+" 14")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
					)
					else
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with x trans and y scale
						(
-- 							print (currentJoystick.name+" 15")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with x trans and no scale
						(
-- 							print (currentJoystick.name+" 16")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg
							
							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								debugPrint bzYPos	
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								debugPrint bzYNeg
								execute bzYNeg									
						)
					)
				)
			)
		)
		else
		(
			debugPrint "doesnt have x"
			if joystickArraytoUse[index].jsfb_fbAxisTY != undefined then
			(
				--see if z is undefined
				if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then --create with Y and Z trans
				(			
					if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then --create with y and z trans and x scale
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y and z trans and x and y scale
						(
-- 							print (currentJoystick.name+" 17")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)								
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with y and z trans and x scale
						(
-- 							print (currentJoystick.name+" 18")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
					)
					else
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y and z trans and Y scale
						(
-- 							print (currentJoystick.name+" 19")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with y and z trans and no scale
						(
-- 							print (currentJoystick.name+" 20")
							debugPrint "create with Y and Z"
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg
						
							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								debugPrint bzYPos	
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								debugPrint bzYNeg
								execute bzYNeg								
						)
					)
				)
				else--create with just y
				(
					debugPrint "create with just y"
					
					if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then --create with y trans and x scale
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y trans and x and y scale
						(
-- 							print (currentJoystick.name+" 21")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with y trans and x scale
						(
-- 							print (currentJoystick.name+" 22")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
					)
					else
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y trans and y scale
						(
-- 							print (currentJoystick.name+" 23")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint	bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with y trans and no scale
						(
-- 							print (currentJoystick.name+" 24")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosTrans +" type:#float ui:" +uiNameXposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegTrans +" type:#float ui:" +uiNameXnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposTrans +" \"" +nameXPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegTrans +" \"" +nameXNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							bzXPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosTrans+".controller = bezier_float ()")
								debugPrint bzXPosTrans
								execute bzXPosTrans
							bzXNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegTrans+".controller = bezier_float ()")
								debugPrint bzXNegTrans
								execute bzXNegTrans

							bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
								debugPrint bzYPosTrans
								execute bzYPosTrans
							bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
								debugPrint bzYNegTrans
								execute bzYNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg
						
							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								debugPrint bzYPos	
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								debugPrint bzYNeg
								execute bzYNeg									
						)
					)
				)
			)
			else
			(
				--doesnt have x or y trans
				if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then --create with just Z
				(
					debugPrint "create with just Z"
					
					if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then --create with z trans and x scale
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with z trans and x and y scale
						(
-- 							print (currentJoystick.name+" 25")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)								
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with z trans and x scale
						(
-- 							print (currentJoystick.name+" 26")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
					)
					else
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with z trans and y scale
						(
-- 							print (currentJoystick.name+" 27")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with just z trans
						(
-- 							print (currentJoystick.name+" 28")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
								debugPrint bzZPosTrans
								execute bzZPosTrans
							bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
								debugPrint bzZNegTrans
								execute bzZNegTrans

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg
							
							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								debugPrint bzYPos
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								debugPrint bzYNeg
								execute bzYNeg								
						)
					)
				)
				else	--create with no Trans
				(
					debugPrint "create with no Trans"
					debugPrint "starting rollout creation..."
					
					if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then --create with no trans and x scale
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with no trans and x and y scale
						(
-- 							print (currentJoystick.name+" 29")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with no trans and x scale
						(
-- 							print (currentJoystick.name+" 30")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
								debugPrint bzXPosScale
								execute bzXPosScale
							bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
								debugPrint bzXNegScale
								execute bzXNegScale

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
					)	
					else
					(
						if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with no trans and Y scale
						(
-- 							print (currentJoystick.name+" 31")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							
							bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
								debugPrint	bzYPosScale
								execute bzYPosScale
							bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
								debugPrint bzYNegScale
								execute bzYNegScale

							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg

							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								execute bzYNeg									
						)
						else --create with no trans and no scale
						(
-- 							print (currentJoystick.name+" 32")
							rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+"\"" +"\n"+"\t" +"(" +"\n"+"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n"+"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
								execute rolloutCreation
							debugPrint "rollout creation done!"
							bzXPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPos+".controller = bezier_float ()")
								debugPrint bzXPos
								execute bzXPos
							bzXNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNeg+".controller = bezier_float ()")
								debugPrint bzXNeg
								execute bzXNeg
							
							bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
								debugPrint bzYPos
								execute bzYPos	
							bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
								debugPrint bzYNeg	
								execute bzYNeg									
						)
					)
				)
			)
		)
	)
	else --ok we are a 1d joystick
	(
-- 		if currentJoystick.name == "CTRL_MouthPinch" do 
-- 		(
-- 			messagebox ("CTRL_MouthPinch jsfb_fbAxisSY: "+(joystickArraytoUse[index].jsfb_fbAxisSY as string)+" index:"+(index as string) ) beep:true
-- 		)
		
		debugPrint (facialJoysticks[index].jsName +" = 1d")

		debugPrint (joystickArraytoUse[index].jsfb_faceBone+" is vert with Trans")

		nameYPosTrans = "Y Positive (T)" --name as seen in the ui
		nameYNegTrans = "Y Negative (T)"
		nameZPosTrans = "Z Positive (T)" --name as seen in the u
		nameZNegTrans = "Z Negative (T)" --name as seen in the u
		uiNameYPosTrans = (boneName+"_YPos_T") --name as seen inside the code and track view
		uiNameYNegTrans = (boneName+"_YNeg_T")
		uiNameZPosTrans = (boneName+"_ZPos_T") --name as seen inside the code and track view
		uiNameZNegTrans = (boneName+"_ZNeg_T")
	
		nameXPosScale = "X Positive (S)" --name as seen in the ui
		nameXNegScale = "X Negative (S)"
		nameYPosScale = "Y Positive (S)" --name as seen in the u
		nameYNegScale = "Y Negative (S)" --name as seen in the u
		uiNameXPosScale = (boneName+"_XPos_S") --name as seen inside the code and track view
		uiNameXNegScale = (boneName+"_XNeg_S")
		uiNameYPosScale = (boneName+"_YPos_S") --name as seen inside the code and track view
		uiNameYNegScale = (boneName+"_YNeg_S")		

		debugPrint "doesnt have x"
		if joystickArraytoUse[index].jsfb_fbAxisTY != undefined then
		(
			--see if z is undefined
			if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then --create with Y and Z
			(	
				if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with Y and Z trans And x and y scale
					(
-- 						print (currentJoystick.name+" 33")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"	+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYnegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation

						bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
							debugPrint bzYPosTrans
							execute bzYPosTrans
						bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
							debugPrint bzYNegTrans
							execute bzYNegTrans

						bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
							debugPrint bzZPosTrans
							execute bzZPosTrans
						bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
							debugPrint bzZNegTrans
							execute bzZNegTrans

						bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzXPosScale
						bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
							debugPrint bzXNegScale
							execute bzXNegScale

						bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzYPosScale
						bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
							debugPrint bzYNegScale
							execute bzYNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
					else --create with y and z trans and x scale
					(
-- 						print (currentJoystick.name+" 34")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation
						
						bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
							debugPrint bzYPosTrans
							execute bzYPosTrans
						bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
							debugPrint bzYNegTrans
							execute bzYNegTrans

						bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
							debugPrint bzZPosTrans
							execute bzZPosTrans
						bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
							debugPrint bzZNegTrans
							execute bzZNegTrans

						bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzXPosScale
						bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
							debugPrint bzXNegScale
							execute bzXNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
				)
				else
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y and z trans and y scale
					(
-- 						print (currentJoystick.name+" 35")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"	+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYnegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation
						
						bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
							debugPrint bzYPosTrans
							execute bzYPosTrans
						bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
							debugPrint bzYNegTrans
							execute bzYNegTrans

						bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
							debugPrint bzZPosTrans
							execute bzZPosTrans
						bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
							debugPrint bzZNegTrans
							execute bzZNegTrans

						bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzYPosScale
						bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
							debugPrint bzYNegScale
							execute bzYNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
					else -- create with y and z trans and no scale
					(
-- 						print (currentJoystick.name+" 36")
						debugPrint "create with Y and Z"
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation
						bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
							debugPrint bzYPosTrans
							execute bzYPosTrans
						bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
							debugPrint bzYNegTrans
							execute bzYNegTrans

						bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
							debugPrint bzZPosTrans
							execute bzZPosTrans
						bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
							debugPrint bzZNegTrans
							execute bzZNegTrans
						
						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg									
					)
				)
			)
			else--create with just  y
			(
				debugPrint "create with y"
				
				if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y trans and x and y scale
					(
-- 						print (currentJoystick.name+" 37")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"	+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYnegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation
						
						bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
							debugPrint bzYPosTrans
							execute bzYPosTrans
						bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
							debugPrint bzYNegTrans
							execute bzYNegTrans

						bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzXPosScale
						bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
							debugPrint bzXNegScale
							execute bzXNegScale

						bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzYPosScale
						bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
							debugPrint bzYNegScale
							execute bzYNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
					else --create with y trans and x scale
					(
-- 						print (currentJoystick.name+" 38")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation
						
						bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
							debugPrint bzYPosTrans
							execute bzYPosTrans
						bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
							debugPrint bzYNegTrans
							execute bzYNegTrans

						bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzXPosScale
						bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
							debugPrint bzXNegScale
							execute bzXNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
				)
				else
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with y trans and y scale
					(
-- 						print (currentJoystick.name+" 39")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"	+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYnegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation
						
						bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
							debugPrint bzYPosTrans
							execute bzYPosTrans
						bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
							debugPrint bzYNegTrans
							execute bzYNegTrans

						bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzYPosScale
						bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
							debugPrint bzYNegScale
							execute bzYNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
					else --create with y trans and no scale
					(
-- 						print (currentJoystick.name+" 40")
-- break()						
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosTrans +" type:#float ui:" +uiNameYposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegTrans +" type:#float ui:" +uiNameYnegTrans +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposTrans +" \"" +nameYPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNegTrans +" \"" +nameYNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation

						bzYPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosTrans+".controller = bezier_float ()")
							debugPrint bzYPosTrans
							execute bzYPosTrans
						bzYNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegTrans+".controller = bezier_float ()")
							debugPrint bzYNegTrans
							execute bzYNegTrans
						
						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg									
					)
				)
			)
		)
		else 
		(
			--doesnt have x or y
			if joystickArraytoUse[index].jsfb_fbAxisTZ != undefined then --create with just Z
			(
				debugPrint "create with just Z"
				
				if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with z trans and x and y scale
					(
-- 						print (currentJoystick.name+" 41")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"	+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYnegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation

						bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
							debugPrint bzZPosTrans
							execute bzZPosTrans
						bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
							debugPrint bzZNegTrans
							execute bzZNegTrans

						bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzXPosScale
						bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
							debugPrint bzXNegScale
							execute bzXNegScale

						bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzYPosScale
						bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
							debugPrint bzYNegScale
							execute bzYNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
					else --create with z trans and x scale
					(
-- 						print (currentJoystick.name+" 42")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)								
							execute rolloutCreation
						
						bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
							debugPrint bzZPosTrans
							execute bzZPosTrans
						bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
							debugPrint bzZNegTrans
							execute bzZNegTrans

						bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzXPosScale
						bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
							debugPrint bzXNegScale
							execute bzXNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
				)
				else
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with z trans and y scale
					(
-- 						print (currentJoystick.name+" 43")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"	+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYnegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation
						
						bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
							debugPrint bzZPosTrans
							execute bzZPosTrans
						bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
							debugPrint bzZNegTrans
							execute bzZNegTrans

						bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzYPosScale
						bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
							debugPrint bzYNegScale
							execute bzYNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
					else --create with z trans and no scale
					(
-- 						print (currentJoystick.name+" 44")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameZPosTrans +" type:#float ui:" +uiNameZposTrans +" default:" +posVal +"\n"+"\t" +"\t" +uiNameZNegTrans +" type:#float ui:" +uiNameZnegTrans +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZposTrans +" \"" +nameZPosTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameZnegTrans +" \"" +nameZNegTrans+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation
						bzZPosTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZPosTrans+".controller = bezier_float ()")
							debugPrint bzZPosTrans
							execute bzZPosTrans
						bzZNegTrans = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameZNegTrans+".controller = bezier_float ()")
							debugPrint bzZNegTrans
							execute bzZNegTrans

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
				)
			)
			else			--create with no Trans
			(
				debugPrint "create with no Trans"
				debugPrint "starting rollout creation..."
				
				if joystickArraytoUse[index].jsfb_fbAxisSX != undefined then 
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with no trans and x and y scale
					(
-- 						messageBox ("uiNameXPosScale: "+(uiNameXPosScale as string))
-- 							break()
						
-- 						print (currentJoystick.name+" 45")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"	+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYnegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation		

						bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzXPosScale
						bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
							debugPrint bzXNegScale
							execute bzXNegScale

						bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzYPosScale
						bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
							debugPrint bzYNegScale
							execute bzYNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
					else --create with no trans and x scale
					(
-- 						print (currentJoystick.name+" 46")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameXPosScale +" type:#float ui:" +uiNameXposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameXNegScale +" type:#float ui:" +uiNameXnegScale +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXposScale +" \"" +nameXPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameXNegScale +" \"" +nameXNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation
						
						bzXPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzXPosScale
						bzXNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameXNegScale+".controller = bezier_float ()")
							debugPrint bzXNegScale
							execute bzXNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
				)
				else
				(
					if joystickArraytoUse[index].jsfb_fbAxisSY != undefined then --create with no trans and Y scale
					(
-- 						print (currentJoystick.name+" 47")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t" +"\t" +uiNameYPosScale +" type:#float ui:" +uiNameYposScale +" default:" +posVal +"\n"+"\t" +"\t" +uiNameYNegScale +" type:#float ui:" +uiNameYnegScale +" default:" +negVal +"\n"	+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYposScale +" \"" +nameYPosScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYnegScale +" \"" +nameYNegScale+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation
						
						bzYPosScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPosScale+".controller = bezier_float ()")
							debugPrint bzYPosScale
							execute bzYPosScale
						bzYNegScale = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNegScale+".controller = bezier_float ()")
							debugPrint bzYNegScale
							execute bzYNegScale

						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos	
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg
							execute bzYNeg								
					)
					else --create with no trans and no scale
					(
-- 						print (currentJoystick.name+" 48")
						rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n"+"(" +"\n"+"\t" +"parameters main rollout:params"+"\n"+"\t"+"(" +"\n"+"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n"+"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n"+"\t"+")" +"\n"+"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n"+"\t" +"(" +"\n"+"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,0.5] type:#float" +"\n"+"\t" +")" +"\n"+")"+"\n"+"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
							execute rolloutCreation 
						
						debugPrint "rollout creation done!"
						
						bzYPos = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYPos+".controller = bezier_float ()")
							debugPrint bzYPos
							execute bzYPos	
						bzYNeg = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+boneName+"."+uiNameYNeg+".controller = bezier_float ()")
							debugPrint bzYNeg	
							execute bzYNeg								
					)
					
-- 					IF CURRENTjOYSTICK.NAME == "CTRL_MouthPinch" do 
-- 					(
-- 						messagebox ("joystickArraytoUse[index].jsfb_fbAxisSX: "+(joystickArraytoUse[index].jsfb_fbAxisSX as string ))
-- 						messagebox ("joystickArraytoUse[index].jsfb_fbAxisSY: "+(joystickArraytoUse[index].jsfb_fbAxisSY as string))
-- 							
-- 						break()
-- 					)					
				)
				

			)
		)
	)


-- 	)
	debugPrint "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~"
)


fn createMultipliers geo = 
(
-- 	initialControllers()
	
	debugPrint "begginning mult create..."

	if ((progBar != undefined) and (progBar.isDisplayed)) do
		(destroyDialog progBar)
		CreateDialog progBar width:300 Height:30
		progBar.prog.color = [240,10,10] --red
	
	for i = 1 to facialJoysticks.count do
	(
		currentJoystick = getNodeByName facialJoysticks[i].jsName
		debugprint "============================================================================================="
		print ("                                  STARTING MULTIPLIER CREATION FOR "+currentJoystick.name)
		debugprint "============================================================================================="
		joystickArrayToUse = multiJS_list[i]
		
	 	debugPrint joystickArraytoUse
		
		facialMultipliersCA = (currentJoystick.name +"_facialMultCA")
		
			if currentJoystick.modifiers[#Attribute_Holder] == undefined do
			(
				select currentJoystick
				modPanel.addModToSelection (EmptyModifier ()) ui:on
				clearSelection()
			)
		
		addResetButton currentJoystick --add a reset Button to the top of the CA paarmeters
			
			--ok we need to add Trans attributes
			for index = 1 to joystickArraytoUse.count do --loop thru each bone in the joystick array to use
			(
				boneName = (substring (joystickArraytoUse[index].jsfb_faceBone) 4 25) --strip off the fb_prefix from the start of the bone name
				
					debugPrint ("currentJoystick = "+currentJoystick.name )
					debugPrint ("facialMultipliersCA = "+facialMultipliersCA )
					debugPrint ("boneName = "+boneName )
					genMultipliers currentJoystick facialMultipliersCA boneName index joystickArraytoUse geo
			)
			progBar.prog.value = (100.*i/facialJoysticks.count)
	)
	
		if ((progBar != undefined) and (progBar.isDisplayed)) do
		(destroyDialog progBar)
	
		hasMult = 5
		debugprint "============================================================================================="
		print "                                  MULTIPLIER CREATION COMPLETED."
		debugprint "============================================================================================="	
	

)
