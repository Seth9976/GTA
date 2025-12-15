
arcGuiLibraryPath = (theProjectRoot + "art/peds/Skeletons/arcGuiLibrary/")
	debugPrint ("arcGuiLibraryPath = "+arcGuiLibraryPath )
headBone = "SKEL_Head"
helpImagePath = (theProjectRoot + "/art/peds/Skeletons/Facial/images/")

rotDivider = "(0.5 /4)"
transDivider = "(0.005 /4)"
scaleDivider = "(3.0 /4)"

createFaceFX = true

--defaultAttrFileM = (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\facialDefaultsM.atr") --male default attributes


--at present it uneccesary to have male and female atr files, so setting them both to use the female.
defaultAttrFileM = (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\facialDefaults_Human.atr") --female default attributes

defaultAttrFileF = (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\facialDefaults_Human.atr") --female default attributes


transTrackVal = ("exportTrans = true")
rotationTrackVal = ("exportTrans = false")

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
	#("arcGUI_FB_L_Lip_Top" , "fwdVect" ),
	#("arcGUI_FB_L_Lip_Bot" , "fwdVect" ),
	#("arcGUI_FB_Tongue" , "fwdVect"),
	#("arcGUI_FB_R_Lid_Upper" , "fwdVect"),
	#("arcGUI_FB_R_Eye" , "fwdVect"),
	#("arcGUI_FB_R_CheekBone" , "fwdVect"),
	#("arcGUI_FB_R_Brow_Out" , "fwdVect"),
	#("arcGUI_FB_R_Lip_Top" , "fwdVect" ),
	#("arcGUI_FB_R_Lip_Bot" , "fwdVect"),
	#("arcGUI_FB_R_Lip_Corner" , "fwdVect" )
	)

-- guiParentArray = #( --gui, parent
-- 	#("p_arcGUI_FB_R_Lip_Corner", "headRoot"),
-- 	#("p_arcGUI_FB_R_Brow_Out", "headRoot"),
-- 	#("p_arcGUI_FB_R_CheekBone", "headRoot"),
-- 	#("p_arcGUI_FB_R_Eye", "headRoot"),
-- 	#("p_arcGUI_FB_R_Lid_Upper", "headRoot"),
-- 	#("p_arcGUI_FB_Jaw", "headRoot"),
-- 	#("p_arcGUI_FB_LowerLipRoot", "p_arcGUI_FB_Jaw"),
-- 	#("p_arcGUI_FB_Tongue", "p_arcGUI_FB_LowerLipRoot"),
-- 	#("p_arcGUI_FB_LowerLip", "p_arcGUI_FB_LowerLipRoot"),
-- 	#("p_arcGUI_FB_R_Lip_Bot", "p_arcGUI_FB_LowerLip"),
-- 	#("p_arcGUI_FB_L_Lip_Bot", "p_arcGUI_FB_LowerLip"),
-- 	#("p_arcGUI_FB_L_Lip_Corner", "headRoot"),
-- 	#("p_arcGUI_FB_UpperLipRoot", "headRoot"),
-- 	#("p_arcGUI_FB_UpperLip", "p_arcGUI_FB_UpperLipRoot"),
-- 	#("p_arcGUI_FB_R_Lip_Top", "p_arcGUI_FB_UpperLip"),
-- 	#("p_arcGUI_FB_L_Lip_Top", "p_arcGUI_FB_UpperLip"),
-- 	#("p_arcGUI_FB_L_CheekBone", "headRoot"),
-- 	#("p_arcGUI_FB_L_Eye", "headRoot"),
-- 	#("p_arcGUI_FB_L_Lid_Upper", "headRoot"),
-- 	#("p_arcGUI_FB_Brow_Centre", "headRoot"),
-- 	#("p_arcGUI_FB_L_Brow_Out", "headRoot")
-- 	)	
	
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
	"arcGUI_FB_R_Lip_Corner" --21
	)

--array of all arcGui objects (last item is simply there as a label on final button)
arcNameList = #( -- first dimension is pulling items defined in arcNameArray, 2nd dimension is defining parenting, 3rd dimension is defualt gui positions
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
	arcNameArray[21] --21 arcGUI_FB_R_Lip_Corner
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
	headBone --21 arcGUI_FB_R_Lip_Corner
	),
	#( --array of initial transform for MALE arcGuis		
	--DIMENSION 3
	".transform = (matrix3 [3.2418,2.03373,-1.16391] [-2.12571,3.38842,0] [0.985953,0.618534,3.82692] [0.00337332,-0.0053772,1.639])", --arcGUI_FB_L_Brow_Out
	".transform = (matrix3 [4.75,0,0] [0,4.63582,-1.03524] [0,1.03524,4.63582] [0,0.0028451,1.6281])", --arcGUI_FB_Brow_Centre
	".transform = (matrix3 [0.760285,0.094178,0] [-0.094178,0.760285,0] [0,0,0.766095] [0.0326305,-0.0766324,1.62358])",--arcGUI_FB_L_Lid_Upper	
	".transform = (matrix3 [0.760285,0.094178,0] [-0.094178,0.760285,0] [0,0,0.766095] [0.0326305,-0.0766324,1.62358])", --arcGUI_FB_L_Eye
	".transform = (matrix3 [0.1206,0.991939,-0.0388928] [-0.94406,0.126716,0.304457] [0.306931,-2.19792e-007,0.951732] [0.00900016,-0.0907352,1.61473])", --arcGUI_FB_L_CheekBone
	".transform = (matrix3 [3.26244,1.55565e-006,1.08896e-005] [-1.46335e-006,3.26233,-0.0276377] [-1.09024e-005,0.0276377,3.26233] [2.66726e-007,-0.0576209,1.566])", --arcGUI_FB_UpperLipRoot	
	".transform = (matrix3 [0.75,0,0] [0,0.670304,0.336441] [0,-0.336441,0.670304] [0,-0.103181,1.57133])", --arcGUI_FB_UpperLip
	".transform = (matrix3 [1.26499,0.448747,0.127802] [-0.446474,1.27143,-0.0451069] [-0.135528,-1.65753e-007,1.34147] [0.016821,-0.0745265,1.55262])", --arcGUI_FB_L_Lip_Corner
	".transform = (matrix3 [2.68345,0,0] [0,2.68345,0] [0,0,2.68345] [0,-0.0475958,1.54479])", --arcGUI_FB_LowerLipRoot
	".transform = (matrix3 [0.5,0,0] [0,0.481605,-0.134376] [0,0.134376,0.481605] [0,-0.106863,1.54492])", --,--arcGUI_FB_LowerLip
	".transform = (matrix3 [3.60258,0,0] [0,3.60258,0] [0,0,3.60258] [0,-0.0291086,1.5619])", --arcGUI_FB_Jaw
	".transform = (matrix3 [-0.437481,1.02679,0] [-0.959336,-0.408743,0.397847] [0.36601,0.155946,1.04278] [0.006073,-0.111039,1.56391])", --arcGUI_FB_L_Lip_Top
	".transform = (matrix3 [-0.483214,1.20677,-0.00367074] [-1.20193,-0.481624,-0.114935] [-0.108059,-0.0393303,1.29483] [0,-0.110887,1.54953])", --arcGUI_FB_L_Lip_Bot
	".transform = (matrix3 [1.45473,0,0] [0,1.45473,0] [0,0,1.45473] [0,-0.0639952,1.54521])", --arcGui_FB_Tongue
	undefined, --"arcGUI_FB_R_Lid_Upper", --17
	undefined, --"arcGUI_FB_R_Eye", --18
	undefined, --"arcGUI_FB_R_CheekBone", --20
	undefined, --"arcGUI_FB_R_Brow_Out", --21
	undefined, --"arcGUI_FB_R_Lip_Top", --23
	undefined, --"arcGUI_FB_R_Lip_Bot", --24
	undefined --"arcGUI_FB_R_Lip_Corner", --25 
-- 	undefined --"Gui's made"--26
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
		undefined --21 arcGUI_FB_R_Lip_Corner
		),--,
		#(--dynamically created list of all arcGui objects
			--DIMENSION 6
		),
	#( --array of initial transforms for FEMALE arcGuis				
	--DIMENSION 7
	".transform = (matrix3 [3.2418,2.03373,-1.16391] [-2.12571,3.38842,0] [0.985953,0.618534,3.82692] [0.00337332,-0.0053772,1.639])", --arcGUI_FB_L_Brow_Out
	".transform = (matrix3 [4.75,0,0] [0,4.63582,-1.03524] [0,1.03524,4.63582] [0,0.0028451,1.6281])", --arcGUI_FB_Brow_Centre
	".transform = (matrix3 [0.760285,0.094178,0] [-0.094178,0.760285,0] [0,0,0.766095] [0.0326305,-0.0766324,1.62358])", --arcGUI_FB_L_Lid_Upper	
	".transform = (matrix3 [0.760285,0.094178,0] [-0.094178,0.760285,0] [0,0,0.766095] [0.0326305,-0.0766324,1.62358])", --arcGUI_FB_L_Eye		
	".transform = (matrix3 [0.1206,0.991939,-0.0388928] [-0.94406,0.126716,0.304457] [0.306931,-2.19792e-007,0.951732] [0.00900016,-0.0907352,1.61473])", --arcGUI_FB_L_CheekBone
	".transform = (matrix3 [3.26244,1.55565e-006,1.08896e-005] [-1.46335e-006,3.26233,-0.0276377] [-1.09024e-005,0.0276377,3.26233] [2.66726e-007,-0.0576209,1.566])", --arcGUI_FB_UpperLipRoot	
	".transform = (matrix3 [0.75,0,0] [0,0.670304,0.336441] [0,-0.336441,0.670304] [0,-0.103181,1.57133])", --arcGUI_FB_UpperLip
	".transform = (matrix3 [1.26499,0.448747,0.127802] [-0.446474,1.27143,-0.0451069] [-0.135528,-1.65753e-007,1.34147] [0.016821,-0.0745265,1.55262])", --arcGUI_FB_L_Lip_Corner
	".transform = (matrix3 [2.68345,0,0] [0,2.68345,0] [0,0,2.68345] [0,-0.0475958,1.54479])", --arcGUI_FB_LowerLipRoot
	".transform = (matrix3 [0.5,0,0] [0,0.481605,-0.134376] [0,0.134376,0.481605] [0,-0.106863,1.54492])", --arcGUI_FB_LowerLip
	".transform = (matrix3 [4.33453,0,0] [0,3.90752,1.87603] [0,-1.87603,3.90752] [0,-0.0291086,1.5619])", --arcGUI_FB_Jaw
	".transform = (matrix3 [-0.391973,0.919977,0] [-0.895296,-0.381457,0.230078] [0.211667,0.0901845,0.973172] [0.006073,-0.111039,1.56391])", --arcGUI_FB_L_Lip_Top
	".transform = (matrix3 [-0.34202,0.939693,0] [-0.939693,-0.34202,0] [0,0,1] [0,-0.110887,1.54819])", --arcGUI_FB_L_Lip_Bot
	".transform = (matrix3 [1.55148,0,0] [0,1.55148,0] [0,0,1.55148] [0,-0.064756,1.54499])", --arcGui_FB_Tongue
	undefined, --"arcGUI_FB_R_Lid_Upper", --17
	undefined, --"arcGUI_FB_R_Eye", --18
	undefined, --"arcGUI_FB_R_CheekBone", --20
	undefined, --"arcGUI_FB_R_Brow_Out", --21
	undefined, --"arcGUI_FB_R_Lip_Top", --23
	undefined, --"arcGUI_FB_R_Lip_Bot", --24
	undefined --"arcGUI_FB_R_Lip_Corner", --25 
-- 	undefined --"Gui's made"--26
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
	arcNameList[1][21] --21 arcGUI_FB_R_Lip_Corner 
	)	

--list of all arcguis for left side
leftGuis = #( 
	arcNameList[1][3], --3 arcGUI_FB_L_Lid_Upper 
	arcNameList[1][4], --4 arcGUI_FB_L_Eye 
	arcNameList[1][5], --5 arcGUI_FB_L_CheekBone 
	arcNameList[1][1], --1 arcGUI_FB_L_Brow_Out 
	arcNameList[1][12], --12 arcGUI_FB_L_Lip_Top 
	arcNameList[1][13], --13 arcGUI_FB_L_Lip_Bot 
	arcNameList[1][8] --8 arcGUI_FB_L_Lip_Corner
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
"FB_R_Lip_Corner" --21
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
	faceBoneNameList[21] --21  = FB_R_Lip_Corner
	),
	#(--dynamically populated array of actual bones we want to parent, generated via querying headRoot node and bones udp tag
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
	"headRootBone", --8 arcGUI_FB_L_Lip_Corner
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
	"headRootBone" --21 arcGUI_FB_R_Lip_Corner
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
-- **********************************************************************************************************************************************************************************************************************
-- **********************************************************************************************************************************************************************************************************************
-- I SHOULD TURN THIS INTO A STRUCT THEN I CAN DEFINE ON A JOYSTICK AND BONE BASIS IF WE WANT TO DO TRANS AND ROTATION.
-- **********************************************************************************************************************************************************************************************************************
-- **********************************************************************************************************************************************************************************************************************

	--this gets used by joystickMultipliers.ms
		#	( --array of bones used by the R_Blink joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][15] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:"X"		 	 	jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- r_lid_Upper
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"X" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1) --r_cheekbone
		),
	#( --array of bones used by the L_Blink joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][3] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:"X"		 	 	jsfb_fbAxisRX:undefined 	jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), --L_Lid_Upper
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][5] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"X" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1) --L_Cheekbone
		),
	#(), --array of bones used by lookat activator	
	#( --array of bones used by the L_Cheek joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][5] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), --l_cheekbone
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:1 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1) --L_Lip_Corner
		),
	#( --array of bones used by the R_Cheek joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- R_Cheekbone
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:1 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1) -- R_Lip_Corner
		),	
		#( --array of bones used by the UpperLip_Curl joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		 jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- UpperlipRoot **
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		 jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- Upperlip ***
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		 jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- R_Lip_Corner ***
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		 jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- L_Lip_Corner ***
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:1 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		 jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- L_Lip_Top 
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:1 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		 jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1) -- R_Lip_Top
		),
	#( --array of bones used by the LowerLip_Curl joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- LowerLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- Lowerlip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- R_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- L_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- L_Lip_Bot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1) -- R_Lip_Bot
		
		),
	#( --array of bones used by the Tongue_In_out Joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][14] jsfb_Type:1 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:"X"				jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1) -- Tongue
		),	
	#(  --array of bones used by the C_Brow joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][2] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- Brow_Centre
		),
	#( --array of bones used by the R_Brow joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][2] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Brow_Centre
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][18] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Brow_Out
		),
	#	( --array of bones used by the L_Brow joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][2] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Brow_Centre
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][1] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Brow_Out
		),	
	#( --array of bones used by the R_Eye joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][16] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Eye
		),
	#( --array of bones used by the L_Eye joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][4] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Eye ***
		),
	#( --array of bones used by the R_Mouth joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) --R_Cheekbone
		),
	#( --array of bones used by the Mouth joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 			 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Z" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Bot 
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][17] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), --R_Cheekbone
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][5] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Cheekbone
		),		
	#( --array of bones used by the L_Mouth joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][5] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- L_Cheekbone
		),
	#( --array of bones used by the UpperLip joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 			 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Top
		),
	#( --array of bones used by the LowerLip joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 			 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"Z" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Bot ***
		),
	#( --array of bones used by the Jaw joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][11] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Jaw
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][6] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- UpperLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][7] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- Upperlip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][9] jsfb_Type:2 	jsfb_fbAxisTX:undefined 	jsfb_fbAxisTY:undefined 	 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLipRoot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][10] jsfb_Type:2 	jsfb_fbAxisTX:"Y" 			jsfb_fbAxisTY:"Z" 			 	jsfb_fbAxisRX:"X" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- LowerLip
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"X" 			 	jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"X" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- L_Lip_Bot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Y" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2), -- R_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:2 	jsfb_fbAxisTX:"X" 			jsfb_fbAxisTY:"Z" 				jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- R_Lip_Bot ***
		),
	#( --array of bones used by the Tongue joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][14] jsfb_Type:2 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:undefined			jsfb_fbAxisRX:"Z" 			jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:2) -- Tongue
		),
	#( --array of bones used by the MouthPinch joystick
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][21] jsfb_Type:1 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"Z"		 	 	jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Z" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- R_Lip_Corner
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][8]  jsfb_Type:1 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"Z"				jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Z" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:undefined		jsfb_Square:1), -- L_Lip_Corner		
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][12] jsfb_Type:1 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"X"				jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"X"			jsfb_Square:1), --L_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][13] jsfb_Type:1 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"X"				jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"X"			jsfb_Square:1), -- L_Lip_Bot
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][19] jsfb_Type:1 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"X"				jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"X"			jsfb_Square:1), -- R_Lip_Top
		(jsfb_Settings jsfb_faceBone:faceBoneList[1][20] jsfb_Type:1 	jsfb_fbAxisTX:undefined		jsfb_fbAxisTY:"X"				jsfb_fbAxisRX:undefined		jsfb_fbAxisRY:"Y" 	jsfb_fbAxisSX:undefined		jsfb_fbAxisSY:"X"			jsfb_Square:1) -- R_Lip_Bot ***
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
	(js_Params jsName:"CTRL_R_Blink" jsShape:1 jsType:2 jsPos:[-5.0,-4.5,0]),
 	(js_Params jsName:"CTRL_L_Blink" jsShape:1 jsType:2 jsPos:[5.0,-4.5,0]),
	(js_Params jsName:"CTRL_LookAT_Activator" jsShape:1 jsType:2 jsPos:[0,-4.5,0]),
	(js_Params jsName:"CTRL_L_Cheek" jsShape:1 jsType:2 jsPos:[5,-7.5,0]),
	(js_Params jsName:"CTRL_R_Cheek" jsShape:1 jsType:2 jsPos:[-5,-7.5,0]),
	(js_Params jsName:"CTRL_UpperLip_Curl" jsShape:1 jsType:2 jsPos:[2.5,-7.5,0]),
	(js_Params jsName:"CTRL_LowerLip_Curl" jsShape:1 jsType:2 jsPos:[2.5,-13.5,0]),
	(js_Params jsName:"CTRL_Tongue_In_Out" jsShape:1 jsType:2 jsPos:[-5,-13.5,0]),
	(js_Params jsName:"CTRL_C_Brow" jsShape:2 jsType:2 jsPos:[0,-1.7,0]),
	(js_Params jsName:"CTRL_R_Brow" jsShape:2 jsType:2 jsPos:[-3.0,-1.7,0]),
	(js_Params jsName:"CTRL_L_Brow" jsShape:2 jsType:2 jsPos:[3.0,-1.7,0]),
	(js_Params jsName:"CTRL_R_Eye" jsShape:2 jsType:2 jsPos:[-3,-4.5,0]),
	(js_Params jsName:"CTRL_L_Eye" jsShape:2 jsType:2 jsPos:[3,-4.5,0]),
	(js_Params jsName:"CTRL_R_Mouth" jsShape:2 jsType:2 jsPos:[-3,-10.5,0]),
	(js_Params jsName:"CTRL_Mouth" jsShape:2 jsType:2 jsPos:[0,-10.5,0]),
	(js_Params jsName:"CTRL_L_Mouth" jsShape:2 jsType:2 jsPos:[3,-10.5,0]),
	(js_Params jsName:"CTRL_UpperLip" jsShape:2 jsType:2 jsPos:[0,-7.5,0]),
	(js_Params jsName:"CTRL_LowerLip" jsShape:2 jsType:2 jsPos:[0,-13.5,0]),
	(js_Params jsName:"CTRL_Jaw" jsShape:2 jsType:2 jsPos:[0,-16.5,0]),
	(js_Params jsName:"CTRL_Tongue" jsShape:2 jsType:2 jsPos:[-3,-13.5,0]),
	(js_Params jsName:"CTRL_MouthPinch" jsShape:1 jsType:2 jsPos:[-5,-10.5,0])
)

controlNames = #( --gets populated dynamically by the main user interface 'facial' window when the multipliers button is pressed.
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