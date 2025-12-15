-- filein "rockstar/export/settings.ms" -- This is fast

----Figure out the project
-- theProjectRoot = RsConfigGetProjRootDir()
-- theProject = RSConfigGetProjectName()
-- theWildWest = RsConfigGetWildWestDir()
-- theProjectConfig = RsConfigGetProjBinConfigDir()

----filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_North\\character\\Includes\\FN_Rigging.ms")	
-- filein (RsConfigGetWildWestDir() + "script/3dsMax/_config_files/Wildwest_header.ms")



ThreeLateralGuiFile = (theProjectRoot + "art/peds/Skeletons/Facial/ThreeL_Gui.max")

arcGuiLibraryPath = (theProjectRoot + "art/peds/Skeletons/arcGuiLibrary/")
	debugPrint ("arcGuiLibraryPath = "+arcGuiLibraryPath )
headBone = "SKEL_Head"
helpImagePath = (theProjectRoot + "/art/peds/Skeletons/Facial/images/")

rotDivider = "(0.5 /4)"
transDivider = "(0.005 /4)"
scaleDivider = "(3.0 /4)"

-- createFaceFX = true

--defaultAttrFileM = (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\facialDefaultsM.atr") --male default attributes


--at present it uneccesary to have male and female atr files, so setting them both to use the female.
defaultAttrFileM = (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\facialDefaults_BRig.atr") --female default attributes

defaultAttrFileF = (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\facialDefaults_BRig.atr") --female default attributes


transTrackVal = ("exportTrans = true")
rotationTrackVal = ("exportTrans = false")


threeLatJSFrmaes = #(
"TEXT_lipsNarrowWideL",
"RECT_thinThick_G",
"RECT_thinThick_H",
"RECT_thinThick_F",
"RECT_thinThick_B",
"RECT_stickyLips_E",
"jaw_FRAME",
"jaw_TEXT",
"RECT_thinThick_D",
"tongue_TEXT",
"RECT_thinThick_C",
"tongueMove_FRAME",
"LIPS",
"tongueRoll_FRAME",
"TEXT_openCloseUL",
"tongueInOut_FRAME",
"RECT_openCloseUL",
"TEXT_squintInnerDL",
"RECT_squintInnerDL",
"TEXT_squintInnerUL",
"innerBrow_L_FRAME",
"RECT_squintInnerUL",
"outerBrow_L_FRAME",
"brows_TEXT",
"TEXT_openCloseDL",
"innerBrow_R_FRAME",
"RECT_openCloseDL",
"TEXT_openCloseUR",
"RECT_openCloseUR",
"TEXT_squintInnerDR",
"eye_L_FRAME",
"eyes_TEXT",
"RECT_squintInnerDR",
"eye_C_FRAME",
"TEXT_squintInnerUR",
"RECT_squintInnerUR",
"TEXT_openCloseDR",
"RECT_openCloseUR001",
"nose_L_FRAME",
"TEXT_blinkR",
"nose_R_FRAME",
"nose_TEXT",
"RECT_lipsNarrowWideR001",
"cheek_TEXT",
"TEXT_squeezeL",
"cheek_L_FRAME",
"RECT_squeezeL",
"cheek_R_FRAME",
"FacialAttrGUI",
"Tongue",
"RECT_press",
"TEXT_press",
"RECT_rollIn",
"TEXT_rollIn",
"RECT_narrowWide",
"TEXT_narrowWide",
"JAW",
"RECT_clench",
"TEXT_clench",
"RECT_backFwd",
"TEXT_backFwd",
"NOSE",
"RECT_nasolabialFurrowL",
"TEXT_nasolabialFurrowL",
"RECT_nasolabialFurrowR",
"TEXT_nasolabialFurrowR",
"MOUTH",
"RECT_smileR",
"TEXT_smileR",
"RECT_smileL",
"TEXT_smileL",
"RECT_openSmileR",
"TEXT_openSmileR",
"RECT_openSmileL",
"TEXT_openSmileL",
"RECT_frownR",
"TEXT_frownR",
"RECT_frownL",
"TEXT_frownL",
"RECT_scream",
"TEXT_scream",
"RECT_lipsNarrowWideR",
"TEXT_lipsNarrowWideR",
"RECT_lipsNarrowWideL",
"RECT_stickyLips_A",
"RECT_lipsStretchOpenR",
"TEXT_lipsStretchOpenR",
"RECT_lipsStretchOpenL",
"TEXT_lipsStretchOpenL",
"RECT_chinWrinkle",
"TEXT_chinWrinkle",
"RECT_chinRaiseUpper",
"TEXT_chinRaiseUpper",
"RECT_chinRaiseLower",
"TEXT_chinRaiseLower",
"RECT_closeOuterR",
"TEXT_closeOuterR",
"RECT_closeOuterL",
"TEXT_closeOuterL",
"RECT_puckerR",
"TEXT_puckerR",
"RECT_puckerL",
"TEXT_puckerL",
"RECT_oh",
"TEXT_oh",
"RECT_funnelUR",
"TEXT_funnelUR",
"RECT_funnelDR",
"TEXT_funnelDR",
"RECT_mouthSuckUR",
"TEXT_mouthSuckUR",
"RECT_mouthSuckDR",
"TEXT_mouthSuckDR",
"RECT_pressR",
"TEXT_pressR",
"RECT_pressL",
"TEXT_pressL",
"RECT_dimpleR",
"TEXT_dimpleR",
"RECT_dimpleL",
"TEXT_dimpleL",
"RECT_suckPuffR",
"TEXT_suckPuffR",
"RECT_suckPuffL",
"TEXT_suckPuffL",
"RECT_lipBite",
"TEXT_lipBite",
"RECT_funnelUL",
"TEXT_funnelUL",
"RECT_funnelDL",
"TEXT_funnelDL",
"RECT_funnelDL001",
"TEXT_mouthSuckUL",
"RECT_mouthSuckDL",
"TEXT_mouthSuckDL",
"Eyes",
"RECT_blinkL",
"TEXT_blinkL",
"RECT_squeezeR",
"TEXT_squeezeR",
"cheek_R_OFF",
"cheek_L_OFF",
"cheeks_OFF",
"nose_R_OFF",
"nose_L_OFF",
"nose_OFF",
"eye_R_SDK",
"eye_L_SDK",
"eye_C_OFF",
"eye_L_OFF",
"eye_R_FRAME",
"eye_R_OFF",
"eyes_OFF",
"innerBrow_R_OFF",
"outerBrow_L_OFF",
"innerBrow_L_OFF",
"outerBrow_R_FRAME",
"outerBrow_R_OFF",
"brows_OFF",
"tongueInOut_OFF",
"tongueRoll_OFF",
"tongueMove_OFF",
"tongue_OFF",
"jaw_OFF",
"mouth_TEXT",
"mouth_FRAME",
"mouth_OFF",
"faceControls_FRAME",
"faceControls_OFF"
	
	)

jointCreationArray = #( --index 1 = the node itself index2 == the node we want it to point at
	--if index 2 == "FORWARD then the tool will just point it directly forward of its pivot, if index2 == ""fwdVect" then it will point towards its custom forward vector helper
	#("arcGUI_FB_L_Brow_Out" ,"fwdVect" ),
	#("arcGUI_FB_Brow_Centre" , "fwdVect"),
	#("arcGUI_FB_L_Lid_Upper" , "fwdVect"),
	#("arcGUI_FB_L_Eye" , "fwdVect"),
	#("arcGUI_FB_L_CheekBone" , "fwdVect"),	
	#("arcGUI_FB_UpperLipRoot" , "arcGUI_FB_UpperLip"), --**
	#("arcGUI_FB_UpperLip" ,"fwdVect" ), 
	#("arcGUI_FB_L_Lip_Corner" , "fwdVect"),
	#("arcGUI_FB_LowerLipRoot" , "arcGUI_FB_LowerLip"),
	#("arcGUI_FB_LowerLip" , "fwdVect" ),
	#("arcGUI_FB_Jaw" , "fwdVect"),
	#("arcGUI_FB_L_Lip_Top" , "arcGUI_FB_L_Lip_Mid_Top" ),
	#("arcGUI_FB_L_Lip_Bot" , "arcGUI_FB_L_Lip_Mid_Bot" ),
	#("arcGUI_FB_Tongue" , "fwdVect"),
	#("arcGUI_FB_R_Lid_Upper" , "fwdVect"),
	#("arcGUI_FB_R_Eye" , "fwdVect"),
	#("arcGUI_FB_R_CheekBone" , "fwdVect"),	
	#("arcGUI_FB_R_Brow_Out" , "fwdVect"),
	#("arcGUI_FB_R_Lip_Top" , "arcGUI_FB_R_Lip_Mid_Top" ),
	#("arcGUI_FB_R_Lip_Bot" , "arcGUI_FB_R_Lip_Mid_Bot"),
	#("arcGUI_FB_R_Lip_Corner" , "fwdVect" ),
	
	#("arcGUI_FB_L_Brow_Inn" ,"fwdVect" ),
	#("arcGUI_FB_L_Lid_Lower" , "fwdVect"),
	#("arcGUI_FB_L_CheekBulge" , "fwdVect"),
	#("arcGUI_FB_R_Lid_Lower" , "fwdVect"),
	#("arcGUI_FB_R_CheekBulge" , "fwdVect"),
	#("arcGUI_FB_R_Brow_Inn" , "fwdVect"),

	#("arcGUI_FB_NoseTip" , "fwdVect"),
	#("arcGUI_FB_R_Nostril" , "fwdVect"),
	#("arcGUI_FB_L_Nostril" , "fwdVect"),
	
	#("arcGUI_FB_Masseter" , "fwdVect"),
	#("arcGUI_FB_Chin" , "fwdVect"),
	#("arcGUI_FB_L_Lip_Mid_Top", "arcGUI_FB_L_Lip_Corner"),
	#("arcGUI_FB_L_Lip_Mid_Bot", "arcGUI_FB_L_Lip_Corner"),
	#("arcGUI_FB_R_Lip_Mid_Top", "arcGUI_FB_R_Lip_Corner"),
	#("arcGUI_FB_R_Lip_Mid_Bot", "arcGUI_FB_R_Lip_Corner")
	)
	
--this is the array of all arcGui names. This has to be declared seperately from the arcNameList as arcNameList is semi-dynamic and needs this to evaluate its 2nd dimnension. 
arcNameArray = #( --THIS SHOULD NEVER BE REFERRED TO IN SCRIPT. WE SHOULD ONLY REFERENCE THESE NAMES VIA arcNameList.
	"arcGUI_FB_L_Brow_Out", --1
	"arcGUI_FB_Brow_Centre", --2 ********
	"arcGUI_FB_L_Lid_Upper", --3
	"arcGUI_FB_L_Eye", --4
	"arcGUI_FB_L_CheekBone", --5
	"arcGUI_FB_UpperLipRoot", --6
	"arcGUI_FB_UpperLip", --7
	"arcGUI_FB_L_Lip_Corner", --8
	"arcGUI_FB_LowerLipRoot", --9
	"arcGUI_FB_LowerLip", --10
	"arcGUI_FB_Jaw", --11
	"arcGUI_FB_L_Lip_Top", --12
	"arcGUI_FB_L_Lip_Bot", --13
	"arcGUI_FB_Tongue", --14
	"arcGUI_FB_R_Lid_Upper", --15
	"arcGUI_FB_R_Eye", --16
	"arcGUI_FB_R_CheekBone", --17
	"arcGUI_FB_R_Brow_Out", --18
	"arcGUI_FB_R_Lip_Top", --19
	"arcGUI_FB_R_Lip_Bot", --20
	"arcGUI_FB_R_Lip_Corner", --21

	"arcGUI_FB_L_Brow_Inn", --22
	"arcGUI_FB_L_Lid_Lower", --23
	"arcGUI_FB_L_CheekBulge", --24
	"arcGUI_FB_R_Lid_Lower", --25
	"arcGUI_FB_R_CheekBulge", --26
	"arcGUI_FB_R_Brow_Inn",--27
	
	"arcGUI_FB_NoseTip", --28
	"arcGUI_FB_R_Nostril", --29
	"arcGUI_FB_L_Nostril", --30
	
	"arcGUI_FB_Masseter", --31
	"arcGUI_FB_Chin", --32
	"arcGUI_FB_L_Lip_Mid_Top", --33
	"arcGUI_FB_L_Lip_Mid_Bot", --34
	"arcGUI_FB_R_Lip_Mid_Top", --35
	"arcGUI_FB_R_Lip_Mid_Bot" --36
	)

--array of all arcGui objects 
arcNameList = #( -- first dimension is pulling items defined in arcNameArray, 2nd dimension is defining parenting, 3rd dimension is defualt gui positions
--**************************************************************	**************************************************************	**************************************************************	
--NEED TO REDO THIS SO ITS NOT INDEX DEPENDANT SO WE CAN NICELY ORDER THE LIST AS IT APPEARS IN THE ui	
--**************************************************************	**************************************************************	**************************************************************		
	#( 
	--DIMENSION 1
	arcNameArray[1], --1 arcGUI_FB_L_Brow_Out
	arcNameArray[2], --2 arcGUI_FB_Brow_Centre
	arcNameArray[3], --3 arcGUI_FB_L_Lid_Upper
	arcNameArray[4], --4 arcGUI_FB_L_Eye
	arcNameArray[5], --5 arcGUI_FB_L_CheekBone
	arcNameArray[6],   --6 arcGUI_FB_UpperLipRoot
	arcNameArray[7], --7 arcGUI_FB_UpperLip
	arcNameArray[8], --8 arcGUI_FB_L_Lip_Corner
	arcNameArray[9], --9 arcGUI_FB_LowerLipRoot
	arcNameArray[10], --10 arcGUI_FB_LowerLip
	arcNameArray[11], --11 arcGUI_FB_Jaw
	arcNameArray[12], --12 arcGUI_FB_L_Lip_Top
	arcNameArray[13], --13 arcGUI_FB_L_Lip_Bot
	arcNameArray[14], --14 arcGUI_FB_Tongue
	arcNameArray[15], --15 arcGUI_FB_R_Lid_Upper
	arcNameArray[16], --16 arcGUI_FB_R_Eye
	arcNameArray[17], --17 arcGUI_FB_R_CheekBone
	arcNameArray[18], --18 arcGUI_FB_R_Brow_Out
	arcNameArray[19], --19 arcGUI_FB_R_Lip_Top
	arcNameArray[20], --20 arcGUI_FB_R_Lip_Bot
	arcNameArray[21], --21 arcGUI_FB_R_Lip_Corner
	arcNameArray[22], -- 22 "arcGUI_FB_L_Brow_Inn"
	arcNameArray[23], -- 23 "arcGUI_FB_L_Lid_Lower"
	arcNameArray[24], -- 24 "arcGUI_FB_L_CheekBulge"
	arcNameArray[25], -- 25 "arcGUI_FB_R_Lid_Lower"
	arcNameArray[26], -- 26 "arcGUI_FB_R_CheekBulge"
	arcNameArray[27], -- 27 "arcGUI_FB_R_Brow_Inn"	
	
	arcNameArray[28],-- 28 "arcGUI_FB_NoseTip"
	arcNameArray[29],--29 "arcGUI_FB_R_Nostril"
	arcNameArray[30],--30 "arcGUI_FB_L_Nostril"
	
	arcNameArray[31], --31 "arcGUI_FB_Masseter"
	arcNameArray[32], --32 "arcGUI_FB_Chin"
	arcNameArray[33], --33 "arcGui_FB_L_Lip_Mid_Top" 
	arcNameArray[34], --34 "arcGui_FB_L_Lip_Mid_Bot", 
	arcNameArray[35], --35 "arcGui_FB_R_Lip_Mid_Top",
	arcNameArray[36] --36"arcGui_FB_R_Lip_Mid_Bot" 
	),
	#(	--array of parents for the nodes in the 1st dimension
	--DIMENSION 2
	headBone, --1 arcGUI_FB_L_Brow_Out
	headBone, --2 arcGUI_FB_Brow_Centre
	headBone, --3 arcGUI_FB_L_Lid_Upper
	headBone, --4 arcGUI_FB_L_Eye
	headBone, --5 arcGUI_FB_L_CheekBone
	headBone,   --6 arcGUI_FB_UpperLipRoot
	arcNameArray[6], --7 arcGUI_FB_UpperLip
	headBone, --8 arcGUI_FB_L_Lip_Corner
	arcNameArray[11], --9 arcGUI_FB_LowerLipRoot
	arcNameArray[9], --10 arcGUI_FB_LowerLip
	headBone, --11 arcGUI_FB_Jaw
	arcNameArray[7], --12 arcGUI_FB_L_Lip_Top
	arcNameArray[10], --13 arcGUI_FB_L_Lip_Bot
	arcNameArray[9], --14 arcGUI_FB_Tongue
	headBone, --15 arcGUI_FB_R_Lid_Upper
	headBone, --16 arcGUI_FB_R_Eye
	headBone, --17 arcGUI_FB_R_CheekBone
	headBone, --18 arcGUI_FB_R_Brow_Out
	arcNameArray[7], --19 arcGUI_FB_R_Lip_Top
	arcNameArray[10], --20 arcGUI_FB_R_Lip_Bot
	headBone, --21 arcGUI_FB_R_Lip_Corner
	
	headBone, -- 22 "arcGUI_FB_L_Brow_Inn"
	headBone, -- 23 "arcGUI_FB_L_Lid_Lower"
	headBone, -- 24 "arcGUI_FB_L_CheekBulge"
	headBone, -- 25 "arcGUI_FB_R_Lid_Lower"
	headBone, -- 26 "arcGUI_FB_R_CheekBulge"
	headBone, -- 27 "arcGUI_FB_R_Brow_Inn"		

	headBone, -- 28 "arcGUI_FB_NoseTip"
	arcNameArray[28],--29 "arcGUI_FB_R_Nostril"
	arcNameArray[28], --30 "arcGUI_FB_L_Nostril"

	headBone, --31 arcGUI_FB_Masseter
	arcNameArray[11], --32 arcGUI_FB_Chin
	arcNameArray[12], --33 "arcGui_FB_L_Lip_Mid_Top" 
	arcNameArray[13], --34 "arcGui_FB_L_Lip_Mid_Bot", 
	arcNameArray[19], --35 "arcGui_FB_R_Lip_Mid_Top",
	arcNameArray[20] --36"arcGui_FB_R_Lip_Mid_Bot" 	
	),
	#( --array of initial transform for MALE arcGuis		
	--DIMENSION 3
	".transform = (matrix3 [3.2418,2.03374,-1.16391] [-2.12572,3.38841,0] [0.98595,0.618535,3.82692] [0.00473464,-0.0203682,1.7224])", --arcGUI_FB_L_Brow_Out
	".transform = (matrix3 [4.75001,0,0] [0,4.74998,0.016351] [0,-0.016351,4.74998] [0,-0.013783,1.71742])", --arcGUI_FB_Brow_Centre
	".transform = (matrix3 [0.766093,0.00192746,6.09424e-007] [-0.00192746,0.766093,-8.57013e-007] [-6.45354e-007,8.54751e-007,0.766095] [0.0280133,-0.0857552,1.70037])",--arcGUI_FB_L_Lid_Upper	
	".transform = (matrix3 [0.766093,0.00192755,6.37611e-007] [-0.00192755,0.766093,6.08445e-006] [-6.56076e-007,-6.08671e-006,0.766095] [0.0280133,-0.0857552,1.70037])", --arcGUI_FB_L_Eye
	".transform = (matrix3 [-0.13057,0.975516,0.17698] [-0.936174,-0.180077,0.301913] [0.326391,-0.126263,0.936764] [0.00900013,-0.102942,1.68081])", --arcGUI_FB_L_CheekBone
	".transform = (matrix3 [2.92308,1.39383e-006,9.75682e-006] [-1.31113e-006,2.92297,-0.0247625] [-9.76828e-006,0.0247625,2.92297] [2.66726e-007,-0.0576209,1.64446])", --arcGUI_FB_UpperLipRoot	
	".transform = (matrix3 [0.8661,0,0] [0,0.150006,0.853011] [0,-0.853011,0.150006] [0,-0.116367,1.64612])", --arcGUI_FB_UpperLip
	".transform = (matrix3 [0.259164,0.0919375,0.0261834] [-0.0914718,0.260484,-0.00924139] [-0.0277664,0,0.274833] [0.0239899,-0.106921,1.62078])", --arcGUI_FB_L_Lip_Corner
	".transform = (matrix3 [1.86951,0,0] [0,1.86951,0] [0,0,1.86951] [0,-0.0707809,1.60874])", --arcGUI_FB_LowerLipRoot
	".transform = (matrix3 [0.717688,0,0] [0,0.236624,-0.677558] [0,0.677558,0.236624] [0,-0.109414,1.60536])", --,--arcGUI_FB_LowerLip
	".transform = (matrix3 [4.7539,0,0] [0,3.39577,3.32691] [0,-3.32691,3.39577] [0,-0.0343471,1.65268])", --arcGUI_FB_Jaw
	".transform = (matrix3 [-0.183243,0.317072,0.0153553] [-0.29761,-0.177762,0.119066] [0.110445,0.0470572,0.346317] [0.00607296,-0.11934,1.62985])", --arcGUI_FB_L_Lip_Top
	".transform = (matrix3 [-0.173515,0.476726,0] [-0.469268,-0.170801,-0.0893878] [-0.083997,-0.0305725,0.499385] [0.00177004,-0.116273,1.61693])", --arcGUI_FB_L_Lip_Bot
	".transform = (matrix3 [1.44002,0,0] [0,1.44002,0] [0,0,1.44002] [0,-0.0743201,1.62107])", --arcGui_FB_Tongue
	undefined, --"arcGUI_FB_R_Lid_Upper", --17
	undefined, --"arcGUI_FB_R_Eye", --18
	undefined, --"arcGUI_FB_R_CheekBone", --20
	undefined, --"arcGUI_FB_R_Brow_Out", --21
	undefined, --"arcGUI_FB_R_Lip_Top", --23
	undefined, --"arcGUI_FB_R_Lip_Bot", --24
	undefined, --"arcGUI_FB_R_Lip_Corner", --25 
	".transform = (matrix3 [4.04734,1.09463,-0.576522] [-1.14862,4.05743,-0.359864] [0.459637,0.500613,4.17728] [-0.00656035,-0.0283035,1.72308])", -- 22 "arcGUI_FB_L_Brow_Inn"
	".transform = (matrix3 [0.766093,0.00192746,7.30605e-007] [-0.00192746,0.766093,-7.30605e-007] [-7.32441e-007,7.28765e-007,0.766095] [0.0280133,-0.0857552,1.70037])", -- 23 "arcGUI_FB_L_Lid_Lower"
	".transform = (matrix3 [0.878101,-0.37868,-0.292473] [0.391523,0.920034,-0.015734] [0.275043,-0.100694,0.956144] [0.0308166,-0.0705935,1.65036])", -- 24 "arcGUI_FB_L_CheekBulge"
	undefined, -- 25 "arcGUI_FB_R_Lid_Lower"
	undefined, -- 26 "arcGUI_FB_R_CheekBulge"
	undefined, -- 27 "arcGUI_FB_R_Brow_Inn"	

	".transform = (matrix3 [1,0,0] [0,0.775095,0.631845] [0,-0.631845,0.775095] [0,-0.118259,1.6744])", -- 28 "arcGUI_FB_NoseTip"
	undefined,--29 "arcGUI_FB_R_Nostril"
	".transform = (matrix3 [-0.02998,0.620552,0.00564648] [-0.617225,-0.0304036,0.0642258] [0.0644247,-0.00251031,0.617947] [0.00629824,-0.118825,1.66123])", --30 "arcGUI_FB_L_Nostril"	
	
	".transform = (matrix3 [0.917813,0,0] [0,0.655605,0.64231] [0,-0.64231,0.655605] [0,-0.0343471,1.65268])", --arcGUI_FB_Masseter
	".transform = (matrix3 [1,0,0] [0,0.743236,0.669029] [0,-0.669029,0.743236] [0,-0.0926916,1.59096])", --arcGUI_FB_Chin
	
	".transform = (matrix3 [-0.318565,0.553964,-0.0441444] [-0.532767,-0.289968,0.20588] [0.158066,0.139106,0.604957] [0.014,-0.114154,1.62805])", --fb_L_Lip_Mid_Top
	".transform = (matrix3 [-0.356807,0.503709,0.120135] [-0.516294,-0.334783,-0.129722] [-0.0399496,-0.172233,0.603495] [0.014,-0.114154,1.61884])", --fb_L_Lip_Mid_Bot
	undefined, --fb_R_Lip_Mid_Top
	undefined --fb+R_Lip_Mid_Bot
	),
	#( --dynamically created array of names for items in the listbox - if gui exists then we get a stripped version of its name, otherwise we get the name with warning characters on it.
		--DIMENSION 4
	),
	#(--array of all arcGui help images
		--DIMENSION 5
		(helpImagePath+(substring arcNameArray[1] 11 50)+".jpg"),--1 arcGUI_FB_L_Brow_Out
		(helpImagePath+(substring arcNameArray[2] 11 50)+".jpg"),--2 arcGUI_FB_Brow_Centre
		(helpImagePath+(substring arcNameArray[3] 11 50)+".jpg"),--3 arcGUI_FB_L_Lid_Upper
		(helpImagePath+(substring arcNameArray[4] 11 50)+".jpg"),--4 arcGUI_FB_L_Eye
		(helpImagePath+(substring arcNameArray[5] 11 50)+".jpg"),--5 arcGUI_FB_L_CheekBone
		(helpImagePath+(substring arcNameArray[6] 11 50)+".jpg"),--6 arcGUI_FB_UpperLipRoot
		(helpImagePath+(substring arcNameArray[7] 11 50)+".jpg"),--7 arcGUI_FB_UpperLip
		(helpImagePath+(substring arcNameArray[8] 11 50)+".jpg"),--8 arcGUI_FB_L_Lip_Corner
		(helpImagePath+(substring arcNameArray[9] 11 50)+".jpg"),--9 arcGUI_FB_LowerLipRoot
		(helpImagePath+(substring arcNameArray[10] 11 50)+".jpg"),--10 arcGUI_FB_LowerLip
		(helpImagePath+(substring arcNameArray[11] 11 50)+".jpg"),--11 arcGUI_FB_Jaw
		(helpImagePath+(substring arcNameArray[12] 11 50)+".jpg"),--12 arcGUI_FB_L_Lip_Top
		(helpImagePath+(substring arcNameArray[13] 11 50)+".jpg"),--13 arcGUI_FB_L_Lip_Bot
		(helpImagePath+(substring arcNameArray[14] 11 50)+".jpg"),--14 arcGUI_FB_Tongue
		undefined,--15 arcGUI_FB_R_Lid_Upper
		undefined,--16 arcGUI_FB_R_Eye
		undefined,--17 arcGUI_FB_R_CheekBone
		undefined,--18 arcGUI_FB_R_Brow_Out
		undefined,--19 arcGUI_FB_R_Lip_Top
		undefined,--20 arcGUI_FB_R_Lip_Bot
		undefined, --21 arcGUI_FB_R_Lip_Corner
		
		(helpImagePath+(substring arcNameArray[22] 11 50)+".jpg"), -- 22 "arcGUI_FB_L_Brow_Inn"
		(helpImagePath+(substring arcNameArray[23] 11 50)+".jpg"), -- 23 "arcGUI_FB_L_Lid_Lower"
		(helpImagePath+(substring arcNameArray[24] 11 50)+".jpg"), -- 24 "arcGUI_FB_L_CheekBulge"
		undefined, -- 25 "arcGUI_FB_R_Lid_Lower"
		undefined, -- 26 "arcGUI_FB_R_CheekBulge"
		undefined, -- 27 "arcGUI_FB_R_Brow_Inn"			
		
		(helpImagePath+(substring arcNameArray[28] 11 50)+".jpg"), -- 28 "arcGUI_FB_NoseTip"
		undefined, --29 "arcGUI_FB_R_Nostril"
		(helpImagePath+(substring arcNameArray[30] 11 50)+".jpg"), --30 "arcGUI_FB_L_Nostril"
		
		(helpImagePath+(substring arcNameArray[31] 11 50)+".jpg"), --31 "arcGUI_FB_Masseter"
		(helpImagePath+(substring arcNameArray[32] 11 50)+".jpg"), --32 "arcGUI_FB_Chin"
		
		(helpImagePath+(substring arcNameArray[33] 11 50)+".jpg"), --33 "arcGui_FB_L_Lip_Mid_Top" 
		(helpImagePath+(substring arcNameArray[34] 11 50)+".jpg"), --34 "arcGui_FB_L_Lip_Mid_Bot", 
		undefined, --36 "arcGui_FB_R_Lip_Mid_Top",
		undefined --37"arcGui_FB_R_Lip_Mid_Bot" 	
		),--,
		#(--dynamically created list of all arcGui objects
			--DIMENSION 6
		),
	#( --array of initial transforms for FEMALE arcGuis				
	--DIMENSION 7
	".transform = (matrix3 [3.2418,2.03374,-1.16391] [-2.12572,3.38841,0] [0.98595,0.618535,3.82692] [0.00473464,-0.0203682,1.7224])", --arcGUI_FB_L_Brow_Out
	".transform = (matrix3 [4.75001,0,0] [0,4.74998,0.016351] [0,-0.016351,4.74998] [0,-0.013783,1.71742])", --arcGUI_FB_Brow_Centre
	".transform = (matrix3 [0.766093,0.00192746,6.09424e-007] [-0.00192746,0.766093,-8.57013e-007] [-6.45354e-007,8.54751e-007,0.766095] [0.0280133,-0.0857552,1.70037])",--arcGUI_FB_L_Lid_Upper	
	".transform = (matrix3 [0.766093,0.00192755,6.37611e-007] [-0.00192755,0.766093,6.08445e-006] [-6.56076e-007,-6.08671e-006,0.766095] [0.0280133,-0.0857552,1.70037])", --arcGUI_FB_L_Eye
	".transform = (matrix3 [-0.13057,0.975516,0.17698] [-0.936174,-0.180077,0.301913] [0.326391,-0.126263,0.936764] [0.00900013,-0.102942,1.68081])", --arcGUI_FB_L_CheekBone
	".transform = (matrix3 [2.92308,1.39383e-006,9.75682e-006] [-1.31113e-006,2.92297,-0.0247625] [-9.76828e-006,0.0247625,2.92297] [2.66726e-007,-0.0576209,1.64446])", --arcGUI_FB_UpperLipRoot	
	".transform = (matrix3 [0.8661,0,0] [0,0.150006,0.853011] [0,-0.853011,0.150006] [0,-0.116367,1.64612])", --arcGUI_FB_UpperLip
	".transform = (matrix3 [0.259164,0.0919375,0.0261834] [-0.0914718,0.260484,-0.00924139] [-0.0277664,0,0.274833] [0.0239899,-0.106921,1.62078])", --arcGUI_FB_L_Lip_Corner
	".transform = (matrix3 [1.86951,0,0] [0,1.86951,0] [0,0,1.86951] [0,-0.0707809,1.60874])", --arcGUI_FB_LowerLipRoot
	".transform = (matrix3 [0.717688,0,0] [0,0.236624,-0.677558] [0,0.677558,0.236624] [0,-0.109414,1.60536])", --,--arcGUI_FB_LowerLip
	".transform = (matrix3 [4.7539,0,0] [0,3.39577,3.32691] [0,-3.32691,3.39577] [0,-0.0343471,1.65268])", --arcGUI_FB_Jaw
	".transform = (matrix3 [-0.183243,0.317072,0.0153553] [-0.29761,-0.177762,0.119066] [0.110445,0.0470572,0.346317] [0.00607296,-0.11934,1.62985])", --arcGUI_FB_L_Lip_Top
	".transform = (matrix3 [-0.173515,0.476726,0] [-0.469268,-0.170801,-0.0893878] [-0.083997,-0.0305725,0.499385] [0.00177004,-0.116273,1.61693])", --arcGUI_FB_L_Lip_Bot
	".transform = (matrix3 [1.44002,0,0] [0,1.44002,0] [0,0,1.44002] [0,-0.0743201,1.62107])", --arcGui_FB_Tongue
	undefined, --"arcGUI_FB_R_Lid_Upper", --17
	undefined, --"arcGUI_FB_R_Eye", --18
	undefined, --"arcGUI_FB_R_CheekBone", --20
	undefined, --"arcGUI_FB_R_Brow_Out", --21
	undefined, --"arcGUI_FB_R_Lip_Top", --23
	undefined, --"arcGUI_FB_R_Lip_Bot", --24
	undefined, --"arcGUI_FB_R_Lip_Corner", --25 
	".transform = (matrix3 [4.04734,1.09463,-0.576522] [-1.14862,4.05743,-0.359864] [0.459637,0.500613,4.17728] [-0.00656035,-0.0283035,1.72308])", -- 22 "arcGUI_FB_L_Brow_Inn"
	".transform = (matrix3 [0.766093,0.00192746,7.30605e-007] [-0.00192746,0.766093,-7.30605e-007] [-7.32441e-007,7.28765e-007,0.766095] [0.0280133,-0.0857552,1.70037])", -- 23 "arcGUI_FB_L_Lid_Lower"
	".transform = (matrix3 [0.878101,-0.37868,-0.292473] [0.391523,0.920034,-0.015734] [0.275043,-0.100694,0.956144] [0.0308166,-0.0705935,1.65036])", -- 24 "arcGUI_FB_L_CheekBulge"
	undefined, -- 25 "arcGUI_FB_R_Lid_Lower"
	undefined, -- 26 "arcGUI_FB_R_CheekBulge"
	undefined, -- 27 "arcGUI_FB_R_Brow_Inn"	

	".transform = (matrix3 [1,0,0] [0,0.775095,0.631845] [0,-0.631845,0.775095] [0,-0.118259,1.6744])", -- 28 "arcGUI_FB_NoseTip"
	undefined,--29 "arcGUI_FB_R_Nostril"
	".transform = (matrix3 [-0.02998,0.620552,0.00564648] [-0.617225,-0.0304036,0.0642258] [0.0644247,-0.00251031,0.617947] [0.00629824,-0.118825,1.66123])", --30 "arcGUI_FB_L_Nostril"	
	
	".transform = (matrix3 [0.917813,0,0] [0,0.655605,0.64231] [0,-0.64231,0.655605] [0,-0.0343471,1.65268])", -- 31 arcGUI_FB_Masseter
	".transform = (matrix3 [1,0,0] [0,0.743236,0.669029] [0,-0.669029,0.743236] [0,-0.0926916,1.59096])", -- 32 arcGUI_FB_Chin
	
	".transform = (matrix3 [-0.318565,0.553964,-0.0441444] [-0.532767,-0.289968,0.20588] [0.158066,0.139106,0.604957] [0.014,-0.114154,1.62805])", --fb_L_Lip_Mid_Top
	".transform = (matrix3 [-0.356807,0.503709,0.120135] [-0.516294,-0.334783,-0.129722] [-0.0399496,-0.172233,0.603495] [0.014,-0.114154,1.61884])", --fb_L_Lip_Mid_Bot
	undefined, --fb_R_Lip_Mid_Top
	undefined --fb+R_Lip_Mid_Bot
	)
)
	
-- arcNameListCopy = deepcopy arcNameList
-- this is an array of all the 'right' guis. This needs to match with the 'left' list as they are paired together in order to mirror transforms	 
rightGuis = #( 
	arcNameList[1][15], --15 arcGUI_FB_R_Lid_Upper 
	arcNameList[1][16], --16 arcGUI_FB_R_Eye 
	arcNameList[1][17], --17 arcGUI_FB_R_CheekBone 
	arcNameList[1][18], --18 arcGUI_FB_R_Brow_Out 
	arcNameList[1][19], --19 arcGUI_FB_R_Lip_Top 
	arcNameList[1][20], --20 arcGUI_FB_R_Lip_Bot 
	arcNameList[1][21], --21 arcGUI_FB_R_Lip_Corner 

	arcNameList[1][27], -- 27 "arcGUI_FB_R_Brow_Inn"		
	arcNameList[1][25], -- 25 "arcGUI_FB_R_Lid_Lower"
	arcNameList[1][26], -- 26 "arcGUI_FB_R_CheekBulge"

	arcNameList[1][29], --29 "arcGUI_FB_R_Nostril"
	

	arcNameList[1][35], --35 fb_R_Lip_Mid_Top
	arcNameList[1][36] --36 fb+R_Lip_Mid_Bot	
	)	

	
--list of all arcguis for left side
leftGuis = #( 
	arcNameList[1][3], --3 arcGUI_FB_L_Lid_Upper 
	arcNameList[1][4], --4 arcGUI_FB_L_Eye 
	arcNameList[1][5], --5 arcGUI_FB_L_CheekBone 
	arcNameList[1][1], --1 arcGUI_FB_L_Brow_Out 
	arcNameList[1][12], --12 arcGUI_FB_L_Lip_Top 
	arcNameList[1][13], --13 arcGUI_FB_L_Lip_Bot 
	arcNameList[1][8], --8 arcGUI_FB_L_Lip_Corner
	
	arcNameList[1][22],--22 "arcGUI_FB_L_Brow_Inn"
	arcNameList[1][23], -- 23 "arcGUI_FB_L_Lid_Lower"
	arcNameList[1][24], -- 24 "arcGUI_FB_L_CheekBulge"	
	
	arcNameList[1][30], --30 "arcGUI_FB_L_Nostril"	
	arcNameList[1][33], -- 33 fb_L_Lip_Mid_Top
	arcNameList[1][34] --34 fb_L_Lip_Mid_Bot	
	
	)	
	
arcGuiParentingArray = #( --2d array used for physical objects in the scene and their parenting for arcGuis
		#(),
		#()
		)	

--this is the array of all faceBone names. This has to be declared seperately from the faceBoneList as faceBoneList is semi-dynamic 
--and needs this to evaluate its 2nd dimnension. 	
faceBoneNameList = #( --THIS SHOULD NEVER BE REFERRED TO IN SCRIPT. WE SHOULD ONLY REFERENCE THESE NAMES VIA faceBoneList.
	"FB_L_Brow_Out", --1
	"FB_Brow_Centre", --2
	"FB_L_Lid_Upper", --3
	"FB_L_Eye", --4
	"FB_L_CheekBone", --5
	"FB_UpperLipRoot", --6
	"FB_UpperLip", --7
	"FB_L_Lip_Corner", --8
	"FB_LowerLipRoot", --9
	"FB_LowerLip", --10
	"FB_Jaw", --11
	"FB_L_Lip_Top", --12
	"FB_L_Lip_Bot", --13
	"FB_Tongue", --14
	"FB_R_Lid_Upper", --15
	"FB_R_Eye", --16
	"FB_R_CheekBone", --17
	"FB_R_Brow_Out", --18
	"FB_R_Lip_Top", --19
	"FB_R_Lip_Bot", --20
	"FB_R_Lip_Corner", --21

	"FB_L_Brow_Inn", -- 22 
	"FB_L_Lid_Lower", -- 23 
	"FB_L_CheekBulge", -- 24 
	"FB_R_Lid_Lower", -- 25 
	"FB_R_CheekBulge", -- 26 
	"FB_R_Brow_Inn", -- 27 
	
	"FB_NoseTip", -- 28 
	"FB_R_Nostril", --29
	"FB_L_Nostril", --30
	
	"FB_Masseter", --31
	"FB_Chin", --32
	
	"FB_L_Lip_Mid_Top", --33 FB_L_Lip_Mid_Top
	"FB_L_Lip_Mid_Bot", --34 fb_L_Lip_Mid_Bot
	"FB_R_Lip_Mid_Top", --35 fb_R_Lip_Mid_Top
	"FB_R_Lip_Mid_Bot" --36 fb+R_Lip_Mid_Bot	
	)
	
faceBoneList = #(
	#(--DIMENSION 1
		faceBoneNameList[1], --1  = FB_L_Brow_Out
	faceBoneNameList[2], --2  = FB_Brow_Centre
	faceBoneNameList[3], --3  = FB_L_Lid_Upper
	faceBoneNameList[4], --4  = FB_L_Eye
	faceBoneNameList[5], --5  = FB_L_CheekBone
	faceBoneNameList[6],   --6  = FB_UpperLipRoot
	faceBoneNameList[7], --7  = FB_UpperLip
	faceBoneNameList[8], --8  = FB_L_Lip_Corner
	faceBoneNameList[9], --9  = FB_LowerLipRoot
	faceBoneNameList[10], --10  = FB_LowerLip
	faceBoneNameList[11], --11  = FB_Jaw
	faceBoneNameList[12], --12  = FB_L_Lip_Top
	faceBoneNameList[13], --13  = FB_L_Lip_Bot
	faceBoneNameList[14], --14  = FB_Tongue 
	faceBoneNameList[15], --15  = FB_R_Lid_Upper
	faceBoneNameList[16], --16  = FB_R_Eye
	faceBoneNameList[17], --17  = FB_R_CheekBone
	faceBoneNameList[18], --18  = FB_R_Brow_Out
	faceBoneNameList[19], --19  = FB_R_Lip_Top
	faceBoneNameList[20], --20  = FB_R_Lip_Bot
	faceBoneNameList[21], --21  = FB_R_Lip_Corner
	
	faceBoneNameList[22],-- 22 "FB_L_Brow_Inn"
	faceBoneNameList[23],-- 23 "FB_L_Lid_Lower"
	faceBoneNameList[24],-- 24 "FB_L_CheekBulge"
	faceBoneNameList[25],-- 25"FB_R_Lid_Lower"
	faceBoneNameList[26],-- 26 "FB_R_CheekBulge"
	faceBoneNameList[27],-- 27 "FB_R_Brow_Inn"
	
	faceBoneNameList[28],-- 28 "FB_NoseTip"
	faceBoneNameList[29],--29 "FB_R_Nostril"
	faceBoneNameList[30], --30 "FB_L_Nostril"	
	
	faceBoneNameList[31], --31 FB_Masseter
	faceBoneNameList[32], --32 FB_Chin
	
	faceBoneNameList[33], --33 FB_L_Lip_Mid_Top
	faceBoneNameList[34], --34 fb_L_Lip_Mid_Bot
	faceBoneNameList[35], --35 fb_R_Lip_Mid_Top
	faceBoneNameList[36] --36 fb+R_Lip_Mid_Bot		
	),
	#(--dynamically populated array of actual bones we want to parent, generated via querying headRoot node and bones udp tag
		--populated via the parentFaceBones function in facerigger_faceRigCreation.ms
		--DIMENSION 2
		),

	#(		--array of parents for the nodes in the 1st dimension. "headRootBone" is declared as a string as this is dependant on the number of them we have in the scene.
		--this array gets re-populated during faceRigCreation
		--DIMENSION 3
		"headRootBone", --1 arcGUI_FB_L_Brow_Out
		"headRootBone", --2 arcGUI_FB_Brow_Centre
		"headRootBone", --3 arcGUI_FB_L_Lid_Upper
		"headRootBone", --4 arcGUI_FB_L_Eye
		"headRootBone", --5 arcGUI_FB_L_CheekBone
		"headRootBone",   --6 arcGUI_FB_UpperLipRoot
		faceBoneNameList[6], --7 arcGUI_FB_UpperLip *****************
		faceBoneNameList[33], --8 arcGUI_FB_L_Lip_Corner
		faceBoneNameList[11], --9 arcGUI_FB_LowerLipRoot ************
		faceBoneNameList[9], --10 arcGUI_FB_LowerLip ************
		"headRootBone", --11 arcGUI_FB_Jaw
		faceBoneNameList[7], --12 arcGUI_FB_L_Lip_Top ********
		faceBoneNameList[10], --13 arcGUI_FB_L_Lip_Bot ***************
		faceBoneNameList[9], --14 arcGUI_FB_Tongue ***************
		"headRootBone", --15 arcGUI_FB_R_Lid_Upper
		"headRootBone", --16 arcGUI_FB_R_Eye
		"headRootBone", --17 arcGUI_FB_R_CheekBone
		"headRootBone", --18 arcGUI_FB_R_Brow_Out
		faceBoneNameList[7], --19 arcGUI_FB_R_Lip_Top ************
		faceBoneNameList[10], --20 arcGUI_FB_R_Lip_Bot *************
		faceBoneNameList[35], --21 arcGUI_FB_R_Lip_Corner
		
		"headRootBone",-- 22 "arcGUI_FB_L_Brow_Inn"
		"headRootBone",-- 23 "arcGUI_FB_L_Lid_Lower"
		"headRootBone",-- 24 "arcGUI_FB_L_CheekBulge"
		"headRootBone",-- 25 "arcGUI_FB_R_Lid_Lower"
		"headRootBone",-- 26 "arcGUI_FB_R_CheekBulge"
		"headRootBone", -- 27 "arcGUI_FB_R_Brow_Inn"	

		"headRootBone", -- 28 "arcGUI_FB_NoseTip"
		faceBoneNameList[28], --29 "arcGUI_FB_R_Nostril"
		faceBoneNameList[28], --30 "arcGUI_FB_L_Nostril"
		
		"headRootBone", --31 arcGUI_FB_Masseter
		faceBoneNameList[11], --32 arcGui_FB_Chin
		
		faceBoneNameList[12], --33 FB_L_Lip_Mid_Top
		faceBoneNameList[13], --34 fb_L_Lip_Mid_Bot
		faceBoneNameList[19], --35 fb_R_Lip_Mid_Top
		faceBoneNameList[20] --36 fb+R_Lip_Mid_Bot		
		
	)		
)

-- jsfb_faceBone = bone driven by this joystick
--jsfb_Type - 1 = vert 2 = sq
--jsfb_Square - 1 = vert 2 = sq
-- jsfb_fbAxisTX = bone trsans axis driven by X trans of joystick
-- jsfb_fbAxisTY = bone trans axis driven by Y trans of joystick
--  jsfb_fbAxisRX = bone rot axis driven by X trans of joystick
-- jsfb_fbAxisRY = bone rot axis driven by Y trans of joystick
struct jsfb_Settings (jsfb_faceBone, jsfb_Type, jsfb_fbAxisTX, jsfb_fbAxisTY, jsfb_fbAxisTZ, jsfb_fbAxisRX, jsfb_fbAxisRY, jsfb_fbAxisSX, jsfb_fbAxisSY, jsfb_Square)


multiJS_list = #( --multi dimensional array storing pointers to which face bones are used by which joystick. THESE ARE INDEXED TO MATCH THE FACIALJOYSTICKS STRUCT BELOW

	#(-- array of bones used by the mouth_CTRL joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:"X"		 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z"			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"X"			jsfb_Square:2), -- Upperlip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:"Z"				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined		 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"X"			jsfb_Square:2), -- LowerLip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Y"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Y"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot 
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --R_Cheekbone
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][5] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Cheekbone		
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][28] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- NoseTip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][32] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Chin	
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot 						
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot				
	),
	#(-- array of bones used by the jaw_CTRL joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][11] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Jaw
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot ***
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][26] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"Y"			jsfb_Square:2), -- R_CheekBulge
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][24] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"Y"			jsfb_Square:2), -- L_CheekBulge
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][31] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"Y"			jsfb_Square:2), -- Masseter
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][32] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Chin	
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot 						
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot		
	),
		#(-- array of bones used by the tongueMove_CTRL joystick
			
		),
		#(-- array of bones used by the tongueRoll_CTRL joystick
			
		),
		#(-- array of bones used by the tongueInOut_CTRL joystick
			
		),
		#(-- array of bones used by the outerBrow_R_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][2] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Brow_Centre
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][18] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Brow_Out
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][27] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Brow_Inn	
		),
		#(-- array of bones used by the innerBrow_L_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][2] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Brow_Centre
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][27] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Brow_Inn
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][22] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Brow_Inn	
		),
		#(-- array of bones used by the outerBrow_L_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][2] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Brow_Centre
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][1] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Brow_Out
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][22] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Brow_Inn			
		),
		#(-- array of bones used by the innerBrow_R_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][2] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Brow_Centre
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][27] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Brow_Inn
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][22] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Brow_Inn		
		),
		#(-- array of bones used by the eye_C_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][16] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Eye	
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][4] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Eye ***
		),
		#(-- array of bones used by the eye_L_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][4] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Eye ***	
		),
		#(-- array of bones used by the eye_R_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][16] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Eye	
		),
		#(-- array of bones used by the nose_L_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][30] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:"X"			jsfb_Square:2), -- L_Nostril
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][5]  jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --L_Cheekbone			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][24] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"Y"			jsfb_Square:2) -- L_CheekBulge			
		),
		#(-- array of bones used by the nose_R_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][29] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:"X"			jsfb_Square:2), -- R_Nostril
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --R_Cheekbone			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][26] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"Y"			jsfb_Square:2) -- R_CheekBulge			
		),
		#(-- array of bones used by the cheek_L_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][5] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --l_cheekbone
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --L_Lip_Corner
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][24] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"Y"			jsfb_Square:2) --l_cheekBulge	
		),
		#(-- array of bones used by the cheek_R_CTRL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Cheekbone
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][26] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"Y"			jsfb_Square:2) -- R_Cheekbulge	
		),
-- 		#(-- array of bones used by the CIRC_stickyLips_A joystick
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 			 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot 			
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 						
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Bot
-- 		),
-- 		#(-- array of bones used by the CIRC_thinThick_B joystick
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 			 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Top
-- 		),
-- 		#(-- array of bones used by the CIRC_thinThick_C joystick
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 			 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot 						
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot 						
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top			
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot
-- 		),
-- 		#(-- array of bones used by the CIRC_thinThick_D joystick
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip		
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot
-- 		),
-- 		#(-- array of bones used by the CIRC_stickyLips_E joystick
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot
-- 		),
-- 		#(-- array of bones used by the CIRC_thinThick_F joystick
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot		
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot 												
-- 		),
-- 		#(-- array of bones used by the CIRC_thinThick_G joystick
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 			 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot 			
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot 						
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot 									
-- 		),
-- 		#(-- array of bones used by the CIRC_thinThick_H joystick
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 			 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot 			
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 						
-- 			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 			jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Bot 						
-- 		),		
		#(-- array of bones used by the CIRC_smileR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot 			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y"			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --R_Cheekbone			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Corner
		),		
		#(-- array of bones used by the CIRC_smileL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][5]  jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Y"		 	jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --l_cheekbone
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Corner
		),
		#( --array of bones used by the CIRC_openSmileR joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot 			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Bot
		),
		#( --array of bones used by the CIRC_openSmileL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Bot			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Bot			
		),
		#( --array of bones used by the CIRC_frownR joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot 			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Bot		
		),
		#(--array of bones used by the CIRC_frownL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot					
		),
		#( --array of bones used by the CIRC_scream joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7]  jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot 			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Bot						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --R_Cheekbone
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][5]  jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Cheekbone					
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:Undefined		jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Corner
		),
		#( --array of bones used by the CIRC_lipsNarrowWideR joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Bot 			
		),
		#(--array of bones used by the CIRC_lipsNarrowWideL joystick
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Bot 					
		),
		#( --array of bones used by CIRC_lipsStretchOpenR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Bot			
		),
		#( --array of bones used by CIRC_lipsStretchOpenL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot			
		),
		#(--array of bones used by CTRL_chinWrinkle
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][32] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- Chin
		),
		#( --CIRC_chinRaiseUpper
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7]  jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Top 						
		),
		#( --CIRC_chinRaiseLower
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9]  jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot	
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot 
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][32] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- Chin
		),
		#( --CIRC_closeOuterR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Bot						
		),
		#( --CIRC_closeOuterL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot						
		),
		#(--CIRC_puckerR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"Y"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"Y"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Bot
		),
		#(--CIRC_puckerL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"Y"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"Y"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot
		),
		#( --CIRC_oh
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7]  jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"X"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"X"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lip_Mid_Bot									
		),
		#( --CIRC_blinkR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][15] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lid_Upper
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][25] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lid_Lower
		),
		#( --CIRC_blinkL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][3] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lid_Upper
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][23] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Lid_Lower
		),		
		#(--CTRL_funnelUR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6]  jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip	
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7]  jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip		
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"X"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y"			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --R_Cheekbone			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][26] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_CheekBulge	
		),
		#(--CTRL_funnelUL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6]  jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperlipRoot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7]  jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip		
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"X"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][5] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y"			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --L_Cheekbone			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][24] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_CheekBulge	
		),
		#(--CTRL_funnelDR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9]  jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerlipRoot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10]  jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Lowerlip		
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"X"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Bot 
		),
		#(--CTRL_funnelDL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9]  jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerlipRoot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10]  jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Lowerlip		
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"X"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Bot 
		),
		#(--CIRC_mouthSuckUR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6]  jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip	
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7]  jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip		
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"X"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][35] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Top 
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y"			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) --R_Cheekbone						
		),
		#(--CIRC_mouthSuckUL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6]  jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperlipRoot	
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7]  jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip		
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"X"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][33] jsfb_Type:2 	jsfb_fbAxisTX:"Z"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Top 
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][5] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y"			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) --L_Cheekbone						
		),
		#(--CIRC_mouthSuckDR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9]  jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerlipRoot	
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"X"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Bot 
		),		
		#(--CIRC_mouthSuckDL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9]  jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerlipRoot	
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"X"			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Mid_Bot 
		),
		#( --CIRC_openCloseUR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][15] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lid_Upper
		),
		#( --CIRC_openCloseDR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][25] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lid_Lower
		),
		#( --CIRC_openCloseUL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][3] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lid_Upper
		),
		#( --CIRC_openCloseDL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][23] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lid_Lower
		),
		#( --CIRC_suckPuffR
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][26] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_CheekBulge	
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y"			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) --R_Cheekbone
		),
		#( --CIRC_suckPuffL
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][24] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_CheekBulge	
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][5] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y"			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) --L_Cheekbone									
		),
		#( --CIRC_backFwd (jaw)
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][11] jsfb_Type:2 	jsfb_fbAxisTX:"Y"			jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:undefined 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- Jaw
		),
		#( --CIRC_clench
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][9]  jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerlipRoot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][6]  jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperlipRoot			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][7]  jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"X"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip			
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][36] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Mid_Bot						
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Z"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot					
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][34] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Mid_Bot												
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][31] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Masseter
			(jsfb_Settings jsfb_faceBone:faceBoneList[1][32] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:undefined		jsfb_fbAxisSX:"Y"			jsfb_fbAxisSY:undefined		jsfb_Square:2) -- Chin			
		)
)


----------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------


-- jsName = name of joystick
-- jsShape -  1 = vertical 2 = square
--jsType - 1 = trans 2 = nonetrans
--jsPos = position of joysticks 'Rect' object
struct js_Params ( jsName, jsShape, jsType, jsPos )
	
facialJoysticks = #(--array of all joystic strcuts 
	(js_Params jsName:"CTRL_Mouth" 				jsShape:1 jsType:2 jsPos:[-5.0,-4.5,0]),
	(js_Params jsName:"CTRL_Jaw" 				jsShape:1 jsType:2 jsPos:[5.0,-4.5,0]),
	(js_Params jsName:"CTRL_tongueMove" 		jsShape:1 jsType:2 jsPos:[0,-4.5,0]),
	(js_Params jsName:"CTRL_tongueRoll" 		jsShape:1 jsType:2 jsPos:[5,-7.5,0]),
	(js_Params jsName:"CTRL_tongueInOut" 		jsShape:1 jsType:2 jsPos:[-5,-7.5,0]),
	(js_Params jsName:"CTRL_R_outerBrow" 		jsShape:1 jsType:2 jsPos:[2.5,-7.5,0]),
	(js_Params jsName:"CTRL_L_innerBrow" 		jsShape:1 jsType:2 jsPos:[2.5,-13.5,0]),
	(js_Params jsName:"CTRL_L_outerBrow" 		jsShape:1 jsType:2 jsPos:[-5,-13.5,0]),
	(js_Params jsName:"CTRL_R_innerBrow" 		jsShape:2 jsType:2 jsPos:[0,-1.7,0]),
	(js_Params jsName:"CTRL_C_eye" 				jsShape:2 jsType:2 jsPos:[-3.0,-1.7,0]),
	(js_Params jsName:"CTRL_L_eye" 				jsShape:2 jsType:2 jsPos:[3.0,-1.7,0]),
	(js_Params jsName:"CTRL_R_eye" 				jsShape:2 jsType:2 jsPos:[-3,-4.5,0]),
	(js_Params jsName:"CTRL_L_nose" 			jsShape:2 jsType:2 jsPos:[3,-4.5,0]),
	(js_Params jsName:"CTRL_R_nose" 			jsShape:2 jsType:2 jsPos:[-3,-10.5,0]),
	(js_Params jsName:"CTRL_L_cheek" 			jsShape:2 jsType:2 jsPos:[0,-10.5,0]),
	(js_Params jsName:"CTRL_R_cheek" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
-- 	(js_Params jsName:"CTRL_stickyLips_A" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
-- 	(js_Params jsName:"CTRL_thinThick_B" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
-- 	(js_Params jsName:"CTRL_thinThick_C" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
-- 	(js_Params jsName:"CTRL_thinThick_D" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
-- 	(js_Params jsName:"CTRL_stickyLips_E" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
-- 	(js_Params jsName:"CTRL_thinThick_F" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
-- 	(js_Params jsName:"CTRL_thinThick_G" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
-- 	(js_Params jsName:"CTRL_thinThick_H" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_smileR" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_smileL" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_openSmileR" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),		
	(js_Params jsName:"CTRL_openSmileL" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),		
	(js_Params jsName:"CTRL_frownR" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_frownL" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_scream" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_lipsNarrowWideR" 	jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_lipsNarrowWideL" 	jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_lipsStretchOpenR" 	jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_lipsStretchOpenL" 	jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_chinWrinkle" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_chinRaiseUpper" 	jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_chinRaiseLower" 	jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_closeOuterR" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_closeOuterL" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_puckerR" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_puckerL" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_oh" 				jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_blinkR"				jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_blinkL"				jsShape:2 jsType:2 jsPos:[3,-10.5,0]),	
	(js_Params jsName:"CTRL_funnelUR" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_funnelUL" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_funnelDR" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_funnelDL" 			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_mouthSuckUR" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_mouthSuckUL" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_mouthSuckDR" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_mouthSuckDL" 		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	
	(js_Params jsName:"CTRL_openCloseUR"		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_openCloseDR"		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_openCloseUL"		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_openCloseDL"		jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	
	(js_Params jsName:"CTRL_suckPuffR"			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_suckPuffL"			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	
	(js_Params jsName:"CTRL_backFwd"			jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_clench"				jsShape:2 jsType:2 jsPos:[3,-10.5,0])
	
)

ThreeLatJSNaming = #( --so we can use the 3l gui im going to rename the joysticks to match the ambient setup then rename back at the end. 
	--1st element is 3L name, 2nd element is Ambient name
#("mouth_CTRL", "CTRL_Mouth"),
#("jaw_CTRL", "CTRL_Jaw"),
#("tongueMove_CTRL", "CTRL_tongueMove"),
#("tongueRoll_CTRL", "CTRL_tongueRoll"),
#("tongueInOut_CTRL", "CTRL_tongueInOut"),
#("outerBrow_R_CTRL", "CTRL_R_outerBrow"),
#("innerBrow_L_CTRL", "CTRL_L_innerBrow"),
#("outerBrow_L_CTRL", "CTRL_L_outerBrow"),
#("innerBrow_R_CTRL", "CTRL_R_innerBrow"),
#("eye_C_CTRL", "CTRL_C_eye"),
#("eye_L_CTRL", "CTRL_L_eye"),
#("eye_R_CTRL", "CTRL_R_eye"),
#("nose_L_CTRL", "CTRL_L_nose"),
#("nose_R_CTRL", "CTRL_R_nose"),
#("cheek_L_CTRL", "CTRL_L_cheek"),
#("cheek_R_CTRL", "CTRL_R_cheek"),
-- #("CIRC_stickyLips_A", "CTRL_stickyLips_A"),
-- #("CIRC_thinThick_B", "CTRL_thinThick_B"),
-- #("CIRC_thinThick_C", "CTRL_thinThick_C"),
-- #("CIRC_thinThick_D", "CTRL_thinThick_D"),
-- #("CIRC_stickyLips_E", "CTRL_stickyLips_E"),
-- #("CIRC_thinThick_F", "CTRL_thinThick_F"),
-- #("CIRC_thinThick_G", "CTRL_thinThick_G"),
-- #("CIRC_thinThick_H", "CTRL_thinThick_H"),
#("CIRC_smileR", "CTRL_smileR"),
#("CIRC_smileL", "CTRL_smileL"),
#("CIRC_openSmileR", "CTRL_openSmileR"),
#("CIRC_openSmileL", "CTRL_openSmileL"),
#("CIRC_frownR", "CTRL_frownR"),
#("CIRC_frownL", "CTRL_frownL"),
#("CIRC_scream", "CTRL_scream"),
#("CIRC_lipsNarrowWideR", "CTRL_lipsNarrowWideR"),
#("CIRC_lipsNarrowWideL", "CTRL_lipsNarrowWideL"),
#("CIRC_lipsStretchOpenR", "CTRL_lipsStretchOpenR"),
#("CIRC_lipsStretchOpenL", "CTRL_lipsStretchOpenL"),
#("CIRC_chinWrinkle", "CTRL_chinWrinkle"),
#("CIRC_chinRaiseUpper", "CTRL_chinRaiseUpper"),
#("CIRC_chinRaiseLower", "CTRL_chinRaiseLower"),
#("CIRC_closeOuterR", "CTRL_closeOuterR"),
#("CIRC_closeOuterL", "CTRL_closeOuterL"),
#("CIRC_puckerR", "CTRL_puckerR"),
#("CIRC_puckerL", "CTRL_puckerL"),
#("CIRC_oh", "CTRL_oh"),
#("CIRC_blinkR", "CTRL_blinkR"),
#("CIRC_blinkL", "CTRL_blinkL"),
#("CIRC_funnelUR", "CTRL_funnelUR"),
#("CIRC_funnelUL", "CTRL_funnelUL"),
#("CIRC_funnelDR", "CTRL_funnelDR"),
#("CIRC_funnelDL", "CTRL_funnelDL"),
#("CIRC_mouthSuckUR", "CTRL_mouthSuckUR"),
#("CIRC_mouthSuckUL", "CTRL_mouthSuckUL"),
#("CIRC_mouthSuckDR", "CTRL_mouthSuckDR"),
#("CIRC_mouthSuckDL", "CTRL_mouthSuckDL"),

#("CIRC_openCloseUR", "CTRL_openCloseUR"),
#("CIRC_openCloseDR", "CTRL_openCloseDR"),
#("CIRC_openCloseUL", "CTRL_openCloseUL"),
#("CIRC_openCloseDL", "CTRL_openCloseDL"),
#("CIRC_suckPuffR", "CTRL_suckPuffR"),
#("CIRC_suckPuffL", "CTRL_suckPuffL"),
#("CIRC_backFwd", "CTRL_backFwd"),
#("CIRC_clench", "CTRL_clench")
	)

controlNames = #( --gets populated dynamically by the main user interface 'facial' window when the multipliers button is pressed. Has to match the count of facialJoysticks array
-- 	undefined,
-- 	undefined,
-- 	undefined,
-- 	undefined,
-- 	undefined,
-- 	undefined,
-- 	undefined,
-- 	undefined,
	undefined,
	undefined,
	undefined,
	undefined,	
	undefined,
	undefined,	
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,	
	undefined,
	undefined,
	undefined,
	undefined,	
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,	
	undefined,
	undefined,
	undefined,
	undefined,		
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,
	undefined,	
	undefined,		
	undefined,		
	undefined,	
	undefined,		
	undefined,
	undefined,
	undefined,
	undefined,
	
	undefined,
	undefined,
	undefined,
	undefined	
)

lyrNames = #( --list of layers
		"FacialUI_Controls", 
		"FacialUI_Visuals"
		)	
		
runCleanUpFN = true

nodesToKill = #( --joystick nodes to remove
"LookAT_Activator"	
)		