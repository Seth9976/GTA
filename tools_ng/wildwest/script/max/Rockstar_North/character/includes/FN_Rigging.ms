--  include "rockstar/export/settings.ms"
-- filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_North\\character\\Includes\\FN_Common.ms")	
-- filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_North\\character\\Includes\\FN_Rigging.ms")	

-- filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_North\\character\\Rigging_tools\\gta5_FacialControlsDefinitions.dat")	


-- wire_control_bone variables:
-- The controlling joystick circle, the control axis and then a normalising multiplier 
-- Then the bone to control and the axis to rotate it on, plus a rotation limit (use a minus to reverse direction)




	fn FreezeTransform = 	--freezes transforms. Copied from the max macroscript as this does not like being run from other scripts.
	( 		
		local Obj = Selection as array 	
		suspendEditing which:#motion
		for i = 1 to Obj.count do 		
		( 
			Try
			(	
				local CurObj = Obj[i] 	
	
				if classof CurObj.rotation.controller != Rotation_Layer do
				(

					-- freeze rotation		
					CurObj.rotation.controller = Euler_Xyz() 		
					CurObj.rotation.controller = Rotation_list() 			
					CurObj.rotation.controller.available.controller = Euler_xyz() 		
					
					/* "Localization on" */  
				
					CurObj.rotation.controller.setname 1 "Frozen Rotation" 		
					CurObj.rotation.controller.setname 2 "Zero Euler XYZ" 		
				
					/* "Localization off" */  
					
					CurObj.rotation.controller.SetActive 2 		
				)
				if classof CurObj.position.controller != Position_Layer do
				(

					-- freeze position
					CurObj.position.controller = Bezier_Position() 			
					CurObj.position.controller = position_list() 			
					CurObj.position.controller.available.controller = Position_XYZ() 	
		
					/* "Localization on" */  
							
					CurObj.position.controller.setname 1 "Frozen Position" 	
					CurObj.position.controller.setname 2 "Zero Pos XYZ" 			
					
					/* "Localization off" */  
					
					CurObj.position.controller.SetActive 2 		
		
					-- position to zero
					CurObj.Position.controller[2].x_Position = 0
					CurObj.Position.controller[2].y_Position = 0
					CurObj.Position.controller[2].z_Position = 0
				)
				if classof CurObj.scale.controller != Scale_Layer do
				(

					-- freeze scale
					CurObj.scale.controller = Bezier_Scale() 			
					CurObj.scale.controller = scale_list() 			
					CurObj.scale.controller.available.controller = ScaleXYZ() 	
		
					/* "Localization on" */  
							
					CurObj.scale.controller.setname 1 "Frozen Scale" 	
					CurObj.scale.controller.setname 2 "Zero Scale XYZ" 			
					
					/* "Localization off" */  
					
					CurObj.scale.controller.SetActive 2 		
		
					-- scale to zero
					CurObj.scale.controller[2].x_Scale = 100
					CurObj.scale.controller[2].y_Scale = 100
					CurObj.scale.controller[2].z_Scale = 100
				)				
				
			)	
			/* "Localization on" */  
					
			Catch( messagebox "A failure occurred while freezing an object's transform." title:"Freeze Transform")
					
			/* "Localization off" */  	
		)
		resumeEditing which:#motion
	)




-- Also, set up numeric versions of each axis
-- 1 = x axis, 2= y axis, 3 = z axis
x = 1
y = 2
z = 3




rollout progBar "Progress..." --rollout for progress bar
(
	progressbar prog pos:[10,10] color:red
)


--function to generate an expression
fn generateExpression expObj expCont scalarNames scalarConts expString=
(
	/*
	need to pass in:
		1) name of object the expression is for
		2) controller the expression is on (as a string)
		3) name of scalars - do this as an array (of strings) so we cna loop through multiple scalars
		4) controller the scalars point to - do this as array (of strings) with an entry for each item in the scalarNames array
		5) full expression string
	*/

	fcStr = ( "$"+expObj.name+expCont+" = Float_Expression() ")
		execute fcStr

	fcStr = ( "$"+expObj.name+expCont) --rebuild the string so it can be used below	
		local newfcStr = execute fcStr
	print ("newfcStr = "+(fcStr as string))
-- 		showProperties newfcStr
		
	for i = 1 to scalarNames.count do --this should loop through the array of scalars and their controllers and create a scalar for each
	(
		
		SVN = scalarNames[i]
		print ("SVN = "+(SVN as string))
		
		scalContStr = (scalarConts[i] as string)
			print ("scalCont  = "+scalContStr)
			scalCont = execute scalContStr
			
		
		newfcStr.AddScalarTarget SVN scalCont --add scalar pointing to the controller of the scalar object
	)
		
	print ("setting expression to :\r\n")
	print expString
		newfcStr.SetExpression expString
			
			print ("Expression created on "+expObj.name+" for "+expCont)
			print "```````````````````````````````````````````````````````"
	
)

-- ********************************************************************************************************************* 
-- *********************************************************************************************************************
-- Joysticks and controlling bones with them



fn joystickClamp obj cont limitVal axis mult=
(
-- 	print ("obj = "+(obj as string))
-- 	print ("cont = "+(cont as string))
-- 	print ("limitVal = "+(limitVal as string))
				
			newfcStr = undefined
			SVN = undefined
				
---------------------------------------------------------------------------------------------	
			fcStr = ("$'"+obj.name+"'.pos.controller.Zero_Pos_XYZ.controller."+axis+"_Position.controller."+cont+".controller = Float_Expression ()")

-- 				print ("_______SETTING "+fcStr+"_________________")
				execute fcStr
			fcStr =  ("$'"+obj.name+"'.pos.controller.Zero_Pos_XYZ.controller."+axis+"_Position.controller."+cont+".controller ")
-- 			print ("fcStr = "+fcStr)
				newfcStr = execute fcStr
-- 				showProperties newfcStr
				
			SVN = "LimitValue"
		
		if axis != "Z" then
		(
			
		--TURN THIS INTO AN IF EXPRESSION SO WE CAN CLAMP WIDTH BELOW A CERTAIN THRESHOLD.
			if (limitVal.value /2) == obj.radius then
			(
				newfcStr.SetExpression	("("+"0.0"+" /2)"+mult)--set the expression here
			)
			else
			(
				newfcStr.AddScalarTarget SVN limitVal --add scalar pointing to the translation of the joystick object
				newfcStr.SetExpression	("("+SVN+" /2)"+mult)--set the expression here
			)
		)
		else
		(
			newfcStr.SetExpression	("("+"0.0"+" /2)"+mult)--set the expression here
		)

-- 			print "```````````````````````````````````````````````````````"

)

-- fn that builds a joystick - Rick Stirling
-- Takes the name, style (Square =1, Vertical=2, Horizontal=3), screen position and the eventual scale
--   createJoystick "TestJoy"  2 jpos 1
fn createJoystick jsn jstyle jpos scaleit =
(
	--QUICK hacky way to ensure we dont have selection locked
	testObj = Circle radius: 1 name: "testCir" wirecolor:(color 20 20 255) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0]) 
	select testObj
	selArr = selection as array
	if selArr[1] == testObj then
	(
		
		-- Be sensible and make sure that there are no spaces in the joystick name
		--local jsn = replacespace jsn -- change any spaces to underbars
		
		-- Setup our default sizes
		-- These are the ones that work on our character scale.
		local jsl = conjsl = 2 as float		-- bounding box length
		local jsw = conjsw = 2 as float		-- bounding box width
		local jscor = 0.15 as float 				-- rounded corners
		local jscir = 0.2  as float				-- and the circle size
		local jscap = 0.4 as float				-- caption text size
		--local jstxsp = jsl - 0.3 as float		-- caption text offset
		local jstxsp = jsl - 3.4 as float		-- caption text offset

		
		-- The size of the bounding box will depend on the style chosen, so adjust variables now
		-- Vertical style stick
		if jstyle == 2 then 
		(
			jsw = 0.4 as float
			conjsw=0
		)
		
		-- Horizontal style stick	
		else if jstyle == 3 then 
		(
			jsl = 0.4 as float
			conjsl=0
			jstxsp = jsl + 0.5 as float		-- caption text offset
		)
		
		--lets define the substring values
		--if the jsn begins with ctrl_ then we'll ignore that part of the name
		tempJSN = substring jsn 1 5
		--tempJSN = uppercase tempJSN
		tempJSN = toUpper tempJSN
		
-- 		facefXJS = true
		
		if tempJSN == "CTRL_" then
		(
			ss1 = 6
			ss2 = 36
		)
		else
		(
			if (substring jsn 1 9) == "FFX_CTRL_" then
			(
				ss1 = 10
				ss2 = 100
				facefXJS = true				
			)
			else
			(
				ss1 = 1
				ss2 = 100
			)
		)
		
		
		
		-- Create bounding box for the joystick, keep it selected	
		if faceFXJS == true then
		(
-- 			messagebox "found a ffx js"
			rectName = ("FFX_RECT_"+( substring (jsn) ss1 ss2))
			textName = ("FFX_TEXT_" +( substring (jsn) ss1 ss2)) 
		)
		else
		(
			rectName = ("RECT_"+( substring (jsn) ss1 ss2))
			textName = ("TEXT_" +( substring (jsn) ss1 ss2)) 
		)
		
		jsbox = Rectangle length:jsl width:jsw cornerRadius:jscor position:jpos name: rectName wirecolor:(color 250 230 100) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0]) isselected:on
		jsBox.render_displayRenderMesh = true
		jsBox.thickness = 0.1
		jsBox.sides = 3
			
		-- Add the caption, parent it to the bounding box  
		jscaption = Text text: ( substring (jsn) ss1 ss2) size: jscap wirecolor:(color 20 20 255) name: textName transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0])
		jsCaption.render_displayRenderMesh = true
		jsCaption.thickness = 0.025
		jsCaption.sides = 3

		jscaption.parent = jsbox
		in coordsys parent jscaption.position = [0,jstxsp,0] 
	--COMMENTED OUT NEXT SECTION AS GOING TO USE LAYERS INSTEAD
		--	freeze jscaption -- I freeze it
		jscaption.showFrozenInGray = off
			
		
		-- Create the circle controller, parent it to the bounding box 
		jsCircle = Circle radius: (jscir) name: (jsn) wirecolor:(color 20 20 255) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0]) 
		jsCircle.render_displayRenderMesh = true
		jsCircle.thickness = 0.1
		jsCircle.sides = 3

		jsCircle.parent = jsbox
		in coordsys parent jsCircle.position = [0,0,0]
		
			--NOW FREEZE THE CIRCLE
			select jsCircle
		
				FreezeTransform()
			
			-- I need to limit the controller circle to the bounding box edges. 
			-- Use float limits based on cgtalk ideas
			
			--****************************************************************************
			--need to modify this to use a clamp inside a float expression so we use no wires
			--****************************************************************************
			
			xfl=float_limit()
		-- 	jsCircle.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller = float_limit ()
			jsCircle.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller = xfl
				joystickClamp jsCircle ((#upper_limit) as string) jsbox.baseObject[#width] "X" " * 1"
				joystickClamp jsCircle ((#lower_limit) as string) jsbox.baseObject[#width] "X" " * -1"
				
			yfl=float_limit()
			jsCircle.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller = yfl
				joystickClamp jsCircle ((#upper_limit) as string) jsbox.baseObject[#length] "Y" " * 1"
				joystickClamp jsCircle ((#lower_limit) as string) jsbox.baseObject[#length] "Y" " * -1"
				
			zfl=float_limit()
			jsCircle.pos.controller.Zero_Pos_XYZ.controller.Z_Position.controller = zfl
				joystickClamp jsCircle ((#upper_limit) as string) jsbox.baseObject[#length] "Z" " * 1"
				joystickClamp jsCircle ((#lower_limit) as string) jsbox.baseObject[#length] "Z" " * -1"
				
			-- Box is too big for peds by default, scale down by a factor 20, also take in scaleit factor.
			defaultsize = 0.05
			scale jsbox ([defaultsize,defaultsize,defaultsize] * scaleit)
		-- 	
			jsbox


	)
	else
	(
		messageBox ("Please ensure you do NOT have selection locked.") beep:true
	)
	
	delete testObj
	
	print ("Joystick "+jsn+" made")
)







-- normalise joystick
-- get the size of the boundingbox, create a normalise multiplier
fn joystick_normalise stickcontrol = 
(
	nmx = 1/($.parent.width)
	nmy = 1/($.parent.length)
	
	xyra = [nmx, nmy]
	return xyra
)





fn resetControllers ControlList =
( 
	-- Recentre the controllers
	for i=1 to ControlList.count do
		(
			in coordsys parent ControlList[i].pos = [0,0,0]
		)
)



fn selectHierarchy =
(
	for p in selection do (
		if p.children != undefined do (
			selectmore p.children
		)
    )
)






fn OLD_GTA_forwardsbiped = (
	-- already in figure mode
	ls = getObjPos $'Char L UpperArm'

	if (ls[1] < 0) then
	
	     (
	        select $Char
	        toolMode.coordsys #local
	        rotate $ (angleaxis -180 [0,0,1])
	    )

)		



-- Set figure mode to true
fn OLD_GTA_figmodetrue = (
	biped_ctrl=$char.controller
	biped_ctrl.figureMode= true	
)





fn OLD_GTA_reparentClavicles = (
	select $'Char L Clavicle'
	$.parent = $'Char Spine3'

	select $'Char R Clavicle'
	$.parent = $'Char Spine3'
)




-- Build a bone with name, tag, start and endpoints, size, fins and colour
-- Combined two fns into 1
-- This should become a struct?
fn buildNewBoneRA bname btag sourcePos destPos bonewidth bfinsize bcolour parentbone xrot alignto= (
	
	zaxis = [0,-1,0]
	
	newBone = BoneSys.createBone sourcePos destPos zaxis
	newBone.height = bonewidth
	newbone.width = bonewidth
	newBone.taper = 90.0
	newBone.parent = undefined
	newBone.sidefins = on
	newBone.sidefinssize = bfinsize
	newBone.wirecolor = bcolour
	newBone.name = bname
	newbone.parent = parentbone
	setUserPropBuffer newBone ("tag = " + btag)
	select newbone
	$.boxmode = off
	

	
	-- set the rotation, we may override
	in coordsys local rotate newbone (angleaxis xrot [1,0,0])
	
	-- Align it to another bone and then fix the position again
	if alignto != -1 then
	(	
		$.transform = alignto.transform
		$.pos = sourcepos
		--modification here to ensure we dont get gimbal - Matt Rennie Nov 2010
		$.rotation.controller = tcb_rotation ()
		FreezeTransform()
	)
	newbone
)






fn getBoneEnd theBone = (
	startpoint = getObjPos theBone
	midpoint = theBone.center
	endpoint = startpoint + ((midpoint - startpoint)*2)
)








-- FECTwistBone
-- Float Expression Control Twist bones
-- takes the bone to drive, the driving bone, and an x, y, z rotation

fn FECTwistBone theRollbone theDriver xr yr zr startExp endExp= (


	-- For the variable, grab the name of the rollbone
	rollname = theRollbone.name as string

	-- X is the most common, used for twists/rolls.
	if xr != 0 then
	(	
		-- Set a float controller on the X rotation
		fc = theRollBone.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller = Float_Expression () -- ZERO'd
		SVN = rollname + "_X" -- Name of Scalar Variable.	
		-- fc.AddScalarTarget SVN theDriver.'Local_Euler_X'.controller -- If using ETMs
		fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller
		if startExp == undefined then
		(
			fc.SetExpression (svn + " * " + xr as string)
		)
		else
		(
			fc.SetExpression (startexp + " * " + (xr as string) + endexp)
		)
	)
	
	
	if yr != 0 then
	(	
		-- Set a float controller on the Y rotation
		fc = theRollBone.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller = Float_Expression () -- ZERO'd
		SVN = rollname + "_Y" -- Name of Scalar Variable.	
		-- fc.AddScalarTarget SVN theDriver.'Local_Euler_Y'.controller -- If using ETMs
		fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller
		if startExp == undefined then
		(
			fc.SetExpression (svn + " * " + yr as string)
		)
		else
		(
			fc.SetExpression (startexp + " * " + (yr as string) + endexp)
		)
	)
	
	
	if zr != 0 then
	(	
		-- Set a float controller on the Z rotation
		fc = theRollBone.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller = Float_Expression () -- ZERO'd
		SVN = rollname + "_Z" -- Name of Scalar Variable.	
		-- fc.AddScalarTarget SVN theDriver.'Local_Euler_Y'.controller -- If using ETMs
		fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller
		if startExp == undefined then
		(
			fc.SetExpression (svn + " * " + zr as string)
		)
		else
		(
			fc.SetExpression (startexp + " " + SVN + " * " + (zr as string) + endexp)
		)
	)
	
	--theRollBone.rotation.controller.average = on -- if using etms
)




-- x, y, z rotation and flag for Keep Initial Offset.
-- fn FECTwistBoneClamp theRollbone theDriver xr yr zr startexp endexp= (

-- 	rollname = theRollbone.name as string

-- 	
-- 	-- X is the most common, used for twists/rolls.
-- 	if xr != 0 then
-- 	(	
-- 		-- Set a float controller on the X rotation
-- 		fc = theRollbone.rotation.controller.X_Rotation.controller = Float_Expression ()	
-- 		SVN = rollname + "_X" -- Name of Scalar Variable.	
-- 		-- Link the variable to the driver bone
-- 		-- fc.AddScalarTarget SVN theDriver.'Local_Euler_X'.controller -- If using ETMs
-- 		fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller
-- 		fc.SetExpression (startexp + " * " + (xr as string) + endexp)
-- 	)
-- 	
-- 	
-- 	if yr != 0 then
-- 	(	
-- 		-- Set a float controller on the Y rotation
-- 		fc = theRollbone.rotation.controller.Y_Rotation.controller = Float_Expression ()	
-- 		SVN = rollname + "_Y" -- Name of Scalar Variable.	
-- 		-- Link the variable to the driver bone
-- 		-- fc.AddScalarTarget SVN theDriver.'Local_Euler_Y'.controller -- If using ETMs
-- 		fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller
-- 		fc.SetExpression (startexp + " * " + (yr as string) + endexp)
-- 	)
-- 	
-- 	
-- 	if zr != 0 then
-- 	(	
-- 		-- Set a float controller on the Z rotation
-- 		fc = theRollBone.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller = Float_Expression () -- ZERO'd
-- 		SVN = rollname + "_Z" -- Name of Scalar Variable.	
-- 		-- Link the variable to the driver bone
-- 		-- fc.AddScalarTarget SVN theDriver.'Local_Euler_Z'.controller -- If using ETMs
-- 		fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller
-- 		fc.SetExpression (startexp + " " + SVN + " * " + (zr as string) + endexp)
-- 	)
-- 	
-- 	theRollBone.rotation.controller.average = on
-- )





-- horible hack
-- make this more elegant!
-- I want X to be twisted by Y
fn FECTwistBoneSpecificAxis theRollbone rollaxis theDriver driverAxis twistamount = (

	-- For the variable, grab the name of the rollbone
	rollname = theRollbone.name as string

	x = 1
	y = 2
	z = 3
	
	-- X is the most common, used for twists/rolls.
	if (rollaxis ==1) and (twistamount != 0) then
	(	
		-- Set a float controller on the X rotation
		fc = theRollBone.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller = Float_Expression () -- ZERO'd
		SVN = rollname + "_X" -- Name of Scalar Variable.	
		
		/*
		-- ETMS
		if driverAxis == 1 then fc.AddScalarTarget SVN theDriver.'Local_Euler_X'.controller
		if driverAxis == 2 then fc.AddScalarTarget SVN theDriver.'Local_Euler_Y'.controller
		if driverAxis == 3 then fc.AddScalarTarget SVN theDriver.'Local_Euler_Z'.controller
		*/	
		
		if driverAxis == 1 then fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller
		if driverAxis == 2 then fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller
		if driverAxis == 3 then fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller
		
		
		
		fc.SetExpression (svn + " * -" + twistamount as string)
	)
	
	if (rollaxis ==2) and (twistamount != 0) then
	(	
		-- Set a float controller on the X rotation
		fc = theRollBone.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller = Float_Expression () -- ZERO'd
		SVN = rollname + "_Y" -- Name of Scalar Variable.	
		
		/*
		-- ETMS
		if driverAxis == 1 then fc.AddScalarTarget SVN theDriver.'Local_Euler_X'.controller
		if driverAxis == 2 then fc.AddScalarTarget SVN theDriver.'Local_Euler_Y'.controller
		if driverAxis == 3 then fc.AddScalarTarget SVN theDriver.'Local_Euler_Z'.controller
		*/	
		
		if driverAxis == 1 then fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller
		if driverAxis == 2 then fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller
		if driverAxis == 3 then fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller
		
		
		fc.SetExpression (svn + " * -" + twistamount as string)
	)	

	-- X is the most common, used for twists/rolls.
	if (rollaxis ==3) and (twistamount != 0) then
	(	
		-- Set a float controller on the X rotation
		fc = theRollBone.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller = Float_Expression () -- ZERO'd
		SVN = rollname + "_Z" -- Name of Scalar Variable.	
		
		/*
		-- ETMS
		if driverAxis == 1 then fc.AddScalarTarget SVN theDriver.'Local_Euler_X'.controller
		if driverAxis == 2 then fc.AddScalarTarget SVN theDriver.'Local_Euler_Y'.controller
		if driverAxis == 3 then fc.AddScalarTarget SVN theDriver.'Local_Euler_Z'.controller
		*/	
		
		if driverAxis == 1 then fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller
		if driverAxis == 2 then fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller
		if driverAxis == 3 then fc.AddScalarTarget SVN theDriver.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller
		
		
		fc.SetExpression (svn + " * -" + twistamount as string)
	)
	
	
	theRollBone.rotation.controller.average = on
)













fn FECSliderToBone fectype theBone theControl theBoneaxis theControlAxis theLimit1 theLimit2 sliderflip zeroflag reverseDirection = (

	debugtext = stringstream ""
	format "FECSliderToBone % % % % % % % % % %" fectype theBone.name theControl.name theBoneaxis theControlAxis theLimit1 theLimit2 sliderflip zeroflag reverseDirection to:debugtext
	print debugtext
	
	if reversedirection== 1 then sliderflip = sliderflip * -1
	
	-- Need to store the initial rotations and translations.
	-- This information isn't needed for zero'd bones, but doesn't do anything adverse
	rx = in coordsys parent thebone.rotation.x_rotation 
	ry = in coordsys parent thebone.rotation.y_rotation 
	rz = in coordsys parent thebone.rotation.z_rotation 
	angleoffset = rx -- pick any as the default, we'll update later.
	
	tx = in coordsys parent thebone.position.x
	ty = in coordsys parent thebone.position.x
	tz = in coordsys parent thebone.position.x
	translationoffset = tx
	
	-- We need a name for the scalar variable, so lets use the bone name as a base
	SVName = replacespace (theBone.name as string)
	
	fc = 0 -- will be used later when creating the float expression controller

	-- Create the full variable name and set up the expression on the correct axis
	-- X Axis on the bone/dummy
	if theBoneAxis == 1 then
	(	
		angleoffset = rx
		translationoffset = tx

		-- Create the float expression on the bone/dummy
		-- Rotations
		if fectype =="R" then 
		(

			-- ZERO'd bone rotation
			if zeroflag == true then (
				try (fc = theBone.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller = Float_Expression () ) 
				catch (
					messagebox "Couldn't find Zero transforms on select bone"
					return 0
				) 
			)
			
			-- Non ZERO'd bone rotation
			if zeroflag == false then (
				try (fc = theBone.rotation.controller.X_Rotation.controller = Float_Expression () )
				catch (
					messagebox "Was expecting Zero transforms on select bone"
					return 0
				) 
			) 
			
			SVName = SVName  + "_rot_X" as string -- Name of Scalar Variable.	
		)
		
		--Translations	
		if fectype =="T" then 
		(
			if zeroflag == true then (
				try (fc = theBone.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller = Float_Expression ())
				catch()
			)
					
			if zeroflag == false then (
				try (fc = theBone.pos.controller.X_Position.controller = Float_Expression () )
				catch()
			)
		
			SVName = SVName  + "_trans_X" as string -- Name of Scalar Variable.
		)
	)
	
	
	
	-- Y Axis on the bone/dummy
	if theBoneAxis == 2 then
	(	
		angleoffset = ry
		translationoffset = ty

		-- Create the float expression on the bone/dummy
		-- Rotations
		if fectype =="R" then 
		(

			-- ZERO'd bone rotation
			if zeroflag == true then (
				try (fc = theBone.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller = Float_Expression () ) 
				catch (
					messagebox "Couldn't find Zero transforms on select bone"
					return 0
				) 
			)
			
			-- Non ZERO'd bone rotation
			if zeroflag == false then (
				try (fc = theBone.rotation.controller.Y_Rotation.controller = Float_Expression () )
				catch (
					messagebox "Was expecting Zero transforms on select bone"
					return 0
				) 
			) 
			
			SVName = SVName  + "_rot_Y" as string -- Name of Scalar Variable.	
		)
		
		--Translations	
		if fectype =="T" then 
		(
			
			if zeroflag == true then (
				try (fc = theBone.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller = Float_Expression ())
				catch()
			)
				
			if zeroflag == false then (
				try (fc = theBone.pos.controller.Y_Position.controller = Float_Expression ())
				catch()
			)
			SVName = SVName  + "_trans_Y" as string -- Name of Scalar Variable.
		)
	)

	
	
	-- Z Axis on the bone/dummy
	if theBoneAxis == 3 then
	(	
		angleoffset = rz
		translationoffset = tz

		-- Create the float expression on the bone/dummy
		-- Rotations
		if fectype =="R" then 
		(

			-- ZERO'd bone rotation
			if zeroflag == true then (
				try (fc = theBone.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller = Float_Expression () ) 
				catch (
					messagebox "Couldn't find Zero transforms on select bone"
					return 0
					) 
			)
			
			-- Non ZERO'd bone rotation
			if zeroflag == false then (
				try (fc = theBone.rotation.controller.Z_Rotation.controller = Float_Expression () )
				catch (
					messagebox "Was expecting Zero transforms on select bone"
					return 0
					) 
			) 
			
			SVName = SVName  + "_rot_Z" as string -- Name of Scalar Variable.	
		)
		
		
		
		
		--Translations	
		if fectype =="T" then 
		(
			
			if zeroflag == true then (
				try (fc = theBone.pos.controller.Zero_Pos_XYZ.controller.Z_Position.controller = Float_Expression ())
				catch()
			)
			
			if zeroflag == false then (
				try (fc = theBone.pos.controller.Z_Position.controller = Float_Expression ())
				catch()
			)
			SVName = SVName  + "_trans_Z" as string -- Name of Scalar Variable.
		)
	)
	
	
	
	-- Link the variable to the driver slider, this will be either vertical or horizontal
	if theControlAxis == 1 then (fc.AddScalarTarget SVName theControl.pos.controller.'X Position'.controller)
	if theControlAxis == 2 then (fc.AddScalarTarget SVName theControl.pos.controller.'Y Position'.controller)	
	
	
	
	-- ****************************************************************************************************************************************
	-- Build and set the expression	
	-- First, pull in the variable and perform any axis flip that is required
	ExpressionDirection = SVName + (" * " + (sliderflip as string))

	
	-- If this was a rotation connection, I need to mke a few adjustments
	-- rotations are done in radians,  artists prefer degrees, so convert the incoming angle limits and drop them into the equation.
	-- Also apply the initial angleoffset to the equation (0 with Zero'd bones)
	if fectype =="R" then
	(
		RadAnglelimit1 = (degtorad theLimit1) as string
		RadAnglelimit2 = (degtorad theLimit2) as string
		
		myExpression1 = ExpressionDirection + " * " + RadAnglelimit1
		myExpression2 = ExpressionDirection + " * " + RadAnglelimit2
		
		RadAngleoffset = (degtorad angleoffset) as string		
		
		if zeroflag == false then myExpression1 = myExpression1 + " + " + RadAngleoffset -- Not required on Zero'd bones!
		if zeroflag == false then myExpression2 = myExpression2 + " + " + RadAngleoffset -- Not required on Zero'd bones!
			
		
		finalExpression = "min("  + myExpression1 + "," + myExpression2 + ")"
		-- do we change the direction of the rotation?
		if reversedirection== 1 then (finalExpression = "max("  + myExpression1 + "," + myExpression2 + ")")
		
		fc.SetExpression finalExpression
	)
		
	
	
	
	if fectype =="T" then
	(
		
		-- DEBUGGING
		print "**********************"
		print "debugging"
		print thelimit1
		print expressionDirection
		print translationoffset
		
		-- add in our move limit, and convert it from meters to centimetres
		RangeLimit = (theLimit1 * 0.01) as string
		myExpression = ExpressionDirection + " * " + RangeLimit
		
		-- Tranlsation offset (zero bones shold have this set to zero anyway.)
		temptto = ""
		
		finalExpression = myExpression + temptto
		
		fc.SetExpression finalExpression
	)

	

	
)

















fn FECBoneToSlider fectype theBone theControl theBoneaxis theControlAxis AngleLimit1 AngleLimit2 flipit zeroflag RotationFlip = (

	debugtext = stringstream ""
	format "FECBoneToSlider % % % % % % % % % %" 	fectype theBone.name theControl.name theBoneaxis theControlAxis AngleLimit1 AngleLimit2 flipit zeroflag RotationFlip to:debugtext
	print debugtext
	
	-- Need to store the initial rotations (in case we are rotating)
	-- This information isn't needed for zero'd bones
	rx = in coordsys parent thebone.rotation.x_rotation 
	ry = in coordsys parent thebone.rotation.y_rotation 
	rz = in coordsys parent thebone.rotation.z_rotation 
		
	angleoffset = rx -- pick any as the default, we'll update later.

	SVName = replacespace (theBone.name as string)
	fc = 0 -- initialise a floatexpression holder

	-- What control axis are we adding the float expression to?
	if theControlAxis == 1 then fc = theControl.pos.controller.X_Position.controller = Float_Expression ()
	if theControlAxis == 2 then fc = theControl.pos.controller.Y_Position.controller = Float_Expression ()

	
	
	-- X Axis on the bone/dummy controls the slider
	if theBoneAxis == 1 then
	(	
		angleoffset = rx
		
		-- Create the float expression on the slider
		if fectype =="R" then SVName = SVName  + "_rot_X" as string -- Name of Scalar Variable.	
		if fectype =="T" then SVName = SVName  + "_trans_X" as string -- Name of Scalar Variable.
			
		-- Link the variable to the driver bone
		if zeroflag == true then (
			try (fc.AddScalarTarget SVName theBone.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller)
			catch (
				messagebox "Couldn't find Zero transforms on select bone"
				
			) 
		)
		
		if zeroflag == false then (
			try (fc.AddScalarTarget SVName theBone.rotation.controller.X_Rotation.controller)
			catch (messagebox "Zero transforms seem to be on selected bone") 
		)
	)
	
	
	--Y Axis on the bone/dummy controls the slider
	if theBoneAxis == 2 then
	(	
		angleoffset = ry
		
		-- Create the float expression on the slider
		if fectype =="R" then SVName = SVName  + "_rot_Y" as string -- Name of Scalar Variable.	
		if fectype =="T" then SVName = SVName  + "_trans_Y" as string -- Name of Scalar Variable.
			
		-- Link the variable to the driver bone
		if zeroflag == true then (
			try (fc.AddScalarTarget SVName theBone.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller)
			catch (messagebox "Couldn't find Zero transforms on select bone") 
		)
		
		if zeroflag == false then (
			try (fc.AddScalarTarget SVName theBone.rotation.controller.Y_Rotation.controller)
			catch (messagebox "Zero transforms seem to be on selected bone") 
		)
	)
	
	
	-- Z Axis on the bone/dummy controls the slider
	if theBoneAxis == 3 then
	(	
		angleoffset = rz
		
		-- Create the float expression on the slider
		if fectype =="R" then SVName = SVName  + "_rot_Z" as string -- Name of Scalar Variable.	
		if fectype =="T" then SVName = SVName  + "_trans_Z" as string -- Name of Scalar Variable.
			
		-- Link the variable to the driver bone
		if zeroflag == true then (
			try (fc.AddScalarTarget SVName theBone.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller)
			catch (messagebox "Couldn't find Zero transforms on select bone") 
		)
		
		if zeroflag == false then (
			try (fc.AddScalarTarget SVName theBone.rotation.controller.Z_Rotation.controller)
			catch (messagebox "Zero transforms seem to be on selected bone") 
		)
	)

	
	
	if fectype =="R" then 
	(
		RadAngleoffset = 0
		if zeroflag == false then RadAngleoffset = (degtorad angleoffset) as string	-- To counteract the bone offset on non-zero'd bones
		RadAnglelimit1 = (degtorad AngleLimit1) as string -- We'll use this a multiplier for the anglelimit	
		RadAnglelimit2 = (degtorad AngleLimit2) as string -- We'll use this a multiplier for the anglelimit			
	)

	
	-- Build and set the expression	
	myExpression = "(" + (rotationflip as string) + " * " + SVName + " - " + (RadAngleoffset as string)+ ") * " + ((flipit * -1) as string) -- We use the variable we created earlier for a 1:1 link between bone and controller
	
	

	if fectype =="R" then
	(
		myExpression =  myExpression + " / " + RadAnglelimit1
	)
	
	-- Probably don't need to do this
	minvalue = (1.0 * (-flipit as float)) as string
	maxvalue = (1.0 * (flipit as float)) as string
	
	-- Probably better		
	minvalue = (1) as string
	maxvalue = (-1) as string
	
	-- try clamping 	
	minvalue = (0) as string
	maxvalue = (-1) as string	
		
		
	-- experiments here			
	-- bundle the max and min values around the expression	
	myexpression = "(max (" + maxvalue + ", min (" +minvalue +", (" + myexpression + "))))" 
	
	-- stick on the control inverter
	myexpression = myexpression + " * " + (flipit) as string
		
	-- Set the expression	
	fc.SetExpression myExpression
	
)


-- Function to create LOOKAT constraints, used on the Trap muscles.
-- Its very simple for now, I'm not setting any upnode/source alignment axis through this function because the default is good enough in the Traps case.
fn LookAtCons theBone BonesToLook upNode =
(
	fc = theBone.rotation.controller.available.controller = Lookat_Constraint ()
	fc.pickUpNode = UpNode
	fc.upnode_world = false
	fc.viewline_length_abs = false
	for o in BonesToLook do
	(
		fc.appendTarget o 50
	)
	theBone.rotation.controller.SetActive 3 	
)

-- This fn will build helper bones like muscle bulges
-- It is simplere than it looks, I'm just passing in a lot of variables
-- This could possiby be tidied up by using a struct
fn buildMassDeformerBone massbonename sPos ePos yOff zOff parentbone driverbone driveraxis moveStruct rotateStruct = (
	
	
	debugtext = stringstream ""
	format "buildMassDeformerBone % % % % % % % % % %  "  massbonename sPos ePos yoff zoff parentbone driverbone driveraxis moveStruct rotateStruct  to:debugtext
	print debugtext
	
	

	
	
	-- Derive the position of the new bone
	offset = [0,(-(parentbone.length)* yOff),(-(parentbone.length)* zOff)]
	deformerBoneStartPos=  (inbetweenpoint (getObjPos parentbone) (getObjPos driverbone) sPos) + offset 
	deformerBoneEndPos=  (inbetweenpoint (getObjPos parentbone) (getObjPos driverbone) ePos) + offset 
	
	-- Create the bone align and parent it
	MDbone = buildNewBoneRA massbonename (findBoneTag massbonename) deformerBoneStartPos deformerBoneEndPos thinbone defaultfinsize bulgehelpercolour parentbone 0 parentbone
	MDbone.boneEnable=false -- This bone will translate, so switch off bone mode.
	
	
	-- Set it up to translate	
	tag = ("tag = " + (findBoneTag massbonename)) + "\r\n" + "exportTrans = true"
	setUserPropBuffer MDbone tag
		
	-- Freeze it!	
	select MDbone 
	FreezeTransform()	
	
	-- set up the expression
	if driveraxis == 1 then drivercontroller = driverbone.rotation.controller.Zero_Euler_XYZ.controller.X_rotation.controller 	
	if driveraxis == 2 then drivercontroller = driverbone.rotation.controller.Zero_Euler_XYZ.controller.Y_rotation.controller 	
	if driveraxis == 3 then drivercontroller = driverbone.rotation.controller.Zero_Euler_XYZ.controller.Z_rotation.controller 	
		
		
	-- x pos
	if moveStruct.Xval != 0 then (
		exprname = massbonename  + "_Xm"
		fc = MDbone.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller = Float_Expression ()
		fc.AddScalarTarget exprname drivercontroller
		theExpression =  (exprname + " * " + moveStruct.Xval as string)	
		
		-- apply clamping
		theExpression = "min (max (" + (moveStruct.clampXmin as string) +", "+ theExpression
		theExpression = theExpression + "), " +  (moveStruct.clampXmax as string)  +")"
		
		fc.SetExpression theExpression
	)	
		

	-- y pos
	if moveStruct.Yval != 0 then (
		exprname = massbonename  + "_Ym"
		fc = MDbone.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller = Float_Expression ()
		fc.AddScalarTarget exprname drivercontroller
		theExpression =  (exprname + " * " + moveStruct.Yval as string)	
		
		-- apply clamping
		theExpression = "min (max (" + (moveStruct.clampYmin as string) +", "+ theExpression
		theExpression = theExpression + "), " +  (moveStruct.clampYmax as string)  +")"
		
		fc.SetExpression theExpression
	)	
	
	
	-- z pos
	if moveStruct.Zval != 0 then (
		exprname = massbonename  + "_Zm"
		fc = MDbone.pos.controller.Zero_Pos_XYZ.controller.Z_Position.controller = Float_Expression ()
		fc.AddScalarTarget exprname drivercontroller
		theExpression =  (exprname + " * " + moveStruct.Zval as string)	
		
		-- apply clamping
		theExpression = "min (max (" + (moveStruct.clampZmin as string) +", "+ theExpression
		theExpression = theExpression + "), " +  (moveStruct.clampZmax as string)  +")"
		
		fc.SetExpression theExpression
	)	
	


	
	-- x rotation
	if rotateStruct.xval != 0 then (
		
		exprname = massbonename  + "_Xr"
		fc = MDbone.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller = Float_Expression ()
		fc.AddScalarTarget exprname drivercontroller
		theExpression =  (exprname + " * " + (degtorad rotateStruct.Xval) as string)	
		
		-- apply clamping
		theExpression = "min (max (" + ((degtorad rotateStruct.clampXmin)  as string) +", "+ theExpression
		theExpression = theExpression + "), " +  ((degtorad rotateStruct.clampXmax) as string)  +")"
		
		fc.SetExpression theExpression
	)	


	-- y rotation
	if rotateStruct.yval != 0 then (
		exprname = massbonename  + "_Yr"
		
		fc = MDbone.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller = Float_Expression ()
		fc.AddScalarTarget exprname drivercontroller
		theExpression =  (exprname + " * " + (degtorad rotateStruct.Yval) as string)	
		
		-- apply clamping
		theExpression = "min (max (" + ((degtorad rotateStruct.clampYmin)  as string) +", "+ theExpression
		theExpression = theExpression + "), " +  ((degtorad rotateStruct.clampYmax) as string)  +")"
		
		fc.SetExpression theExpression
	)		

	-- z rotation
	if rotateStruct.zval != 0 then (
		
		exprname = massbonename  + "_Zr"
		fc = MDbone.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller = Float_Expression ()
		fc.AddScalarTarget exprname drivercontroller
		theExpression =  (exprname + " * " + (degtorad rotateStruct.Zval) as string)	
		
		-- apply clamping
		theExpression = "min (max (" + ((degtorad rotateStruct.clampZmin)  as string) +", "+ theExpression
		theExpression = theExpression + "), " +  ((degtorad rotateStruct.clampZmax) as string)  +")"
		
		fc.SetExpression theExpression
	)		
	
	
)















-- OLD_GTA_

-- *******************************************************************
-- *******************************************************************
-- THIS IS GTA 4 STUFF


fn OLD_GTA_mergeFaceBones =(

	-- Are they already there?
	try (
		select $PointFB_R_LipUpper
		messagebox "Face bones already exist - merge manually to override existing bones"
		)
	catch (
		--load them 
		fobj_names = #("FB_C_Brow", "FB_C_Cheeks", "FB_L_Brow", "FB_L_Crn_Mouth", "FB_L_Eyeball", "FB_L_Eyelid", "FB_R_Brow", "FB_R_Crn_Mouth", "FB_R_Eyeball", "FB_R_Eyelid", "PointFB_C_Jaw", "FB_C_Jaw", "PointFB_R_LipLower", "FB_R_LipLower", "PointFB_L_LipLower", "FB_L_LipLower", "PointFB_L_LipUpper", "FB_L_LipUpper", "PointFB_R_LipUpper", "FB_R_LipUpper")

		
		bonefile = "x:\GTA\gta_art\peds\Base_Stuff\March_2007_base\Base Male Face Rig.max"
		mergemaxfile bonefile fobj_names #select
		
	)

)





fn OLD_GTA_addskinbones =
(
	-- is an object selected, is it a head? 
	obj = selection.count
	if obj > 0 then
	(
		-- get head name
		chn = $.name as string
		
		-- is this a head?
		checkit = substring chn 1 1
		
		if (checkit =="H" or checkit =="h") then
		(
			-- Add face bones to the selected head
			
			skinOps.addBone $.modifiers[#Skin] $'FB_C_Brow' 1
			skinOps.addBone $.modifiers[#Skin] $'FB_C_Cheeks' 1
			skinOps.addBone $.modifiers[#Skin] $'FB_C_Jaw' 1
			
			skinOps.addBone $.modifiers[#Skin] $'FB_L_Brow' 1
			skinOps.addBone $.modifiers[#Skin] $'FB_L_Crn_Mouth' 1
			skinOps.addBone $.modifiers[#Skin] $'FB_L_Eyeball' 1
			skinOps.addBone $.modifiers[#Skin] $'FB_L_Eyelid' 1
			
			skinOps.addBone $.modifiers[#Skin] $'FB_R_Brow' 1
			skinOps.addBone $.modifiers[#Skin] $'FB_R_Crn_Mouth' 1
			skinOps.addBone $.modifiers[#Skin] $'FB_R_Eyeball' 1
			skinOps.addBone $.modifiers[#Skin] $'FB_R_Eyelid' 1
			
			skinOps.addBone $.modifiers[#Skin] $'FB_L_LipUpper' 1
			skinOps.addBone $.modifiers[#Skin] $'FB_L_LipLower' 1
			
			skinOps.addBone $.modifiers[#Skin] $'FB_R_LipUpper' 1
			skinOps.addBone $.modifiers[#Skin] $'FB_R_LipLower' 1
			
		)
		
		else 
		(
			messagebox "No head selected"
		)
	) -- it was a valid object
	
	else 		
	(
		messagebox "No object selected (A head would be a good choice)"
	)


)







-- OLD GTA STUFF
fn OLD_GTA_saveFaceBones =
(
	-- is an object selected, is it a head? 
	obj = selection.count
	if obj > 0 then
	(
		-- get head name
		chn = $.name as string
		
		-- is this a head?
		checkit = substring chn 1 1
		
		if (checkit =="H" or checkit =="h") then
		(
			
			-- get filename
			-- GTA 
			thename = maxfilename as string
			thepath = maxfilepath as string
			shortname = filterstring thename "."
			
			headname = shortname[1]+"_"+chn
			
			xafp = thepath+"xaf"
			xafn = xafp +"\\" + headname + ".xaf"
			
			-- create folder if needed
			try 
			(
				makedir xafp
			) catch()
			
			-- select the facebones
			select #($FB_C_Brow, $FB_C_Cheeks, $FB_L_Brow, $FB_L_Crn_Mouth, $FB_L_Eyeball, $FB_L_Eyelid, $FB_R_Brow, $FB_R_Crn_Mouth, $FB_R_Eyeball, $FB_R_Eyelid, $FB_R_LipUpper, $FB_C_Jaw, $FB_L_LipUpper, $FB_R_LipLower, $FB_L_LipLower, $PointFB_L_LipUpper, $PointFB_R_LipLower, $PointFB_R_LipUpper, $PointFB_C_Jaw, $PointFB_L_LipLower)
				
			-- this is a bugfix from a forum
			attArray = #()
			usrArray = #()
			
			-- save out the animation
			LoadSaveAnimation.saveanimation xafn $ attArray usrArray segInterval: (interval 0f 100f)
		)
		
		else 
		(
			messagebox "No head selected"
		)
	) -- it was a valid object
	
	else 		
	(
		messagebox "No object selected (A head would be a good choice)"
	)


)



fn OLD_GTA_loadCurrentFaceBones =(

	-- is an object selected, is it a head?
	obj = selection.count
	if obj >0 then
		(
		-- get head name
		chn = $.name as string
		
		-- is this a head?
		checkit = substring chn 1 1
		
		if (checkit =="H" or checkit =="h") then
		(
			
			-- get filename
			-- GTA 
			thename = maxfilename as string
			thepath = maxfilepath as string
			shortname = filterstring thename "."
			
			headname = shortname[1]+"_"+chn
			
			xafp = thepath+"xaf"
			xafn = xafp +"\\" + headname + ".xaf"
			
			
			-- select the facebones
			select #($FB_C_Brow, $FB_C_Cheeks, $FB_L_Brow, $FB_L_Crn_Mouth, $FB_L_Eyeball, $FB_L_Eyelid, $FB_R_Brow, $FB_R_Crn_Mouth, $FB_R_Eyeball, $FB_R_Eyelid, $FB_R_LipUpper, $FB_C_Jaw, $FB_L_LipUpper, $FB_R_LipLower, $FB_L_LipLower, $PointFB_L_LipUpper, $PointFB_R_LipLower, $PointFB_R_LipUpper, $PointFB_C_Jaw, $PointFB_L_LipLower)
			
			-- load animation onto them
			LoadsaveAnimation.loadanimation xafn $
		)
		
		else 
		(
			messagebox "No head selected"
		)
	) -- it was a valid object
	else 		
	(
		messagebox "No object selected (A head would be a good choice)"
	)

)



fn OLD_GTA_loadAllFaceBones =(

	-- Look for all xaf files.
	-- load them at offsets onto the heads in the scene
	
	headmatch=#()
	thename = maxfilename as string
	thepath = maxfilepath as string
	shortname = filterstring thename "."
			
	xafp = thepath+"xaf\\*.xaf"
	xfiles = getFiles xafp
	xfcount = xfiles.count
	
	-- ok, filter the string to read the head names
	for i = 1 to xfcount do
	(
		-- split filename by \, take the last one.
		meh = filterstring xfiles[i] "\\"
		anim = uppercase (meh[8]) 
		
		-- lets rip off the model name from the front
		ripoff = shortname[1].count + 2 
		
		hm = substring anim ripoff 100
		hm = (filterstring hm ".")[1]
		append headmatch hm
		
		-- now we have an array of animation files, and a matching list of head objects
	)
	
	-- right, now load the animations
	frameoffset = 0
	
	for i = 1 to xfcount do
	(
		print xfiles[i]
		print headmatch[i]
		
		
		
		-- select the bones
		select #($FB_C_Brow, $FB_C_Cheeks, $FB_L_Brow, $FB_L_Crn_Mouth, $FB_L_Eyeball, $FB_L_Eyelid, $FB_R_Brow, $FB_R_Crn_Mouth, $FB_R_Eyeball, $FB_R_Eyelid, $FB_R_LipUpper, $FB_C_Jaw, $FB_L_LipUpper, $FB_R_LipLower, $FB_L_LipLower, $PointFB_L_LipUpper, $PointFB_R_LipLower, $PointFB_R_LipUpper, $PointFB_C_Jaw, $PointFB_L_LipLower)

		-- load the animation onto them at given frame
		xafn = xfiles[i]
		LoadsaveAnimation.loadanimation xafn $ insertTime: frameoffset
		
		-- ofset a further 100 frame away
		frameoffset = frameoffset + 100

	)
	

)



-- Stolen from the Freezetransform that came with max.
-- fn FreezeTransform = 	
-- ( 		
-- 	local Obj = Selection as array 	
-- 	suspendEditing which:#motion
-- 	for i = 1 to Obj.count do 		
-- 	( 
-- 		Try
-- 		(	
-- 			local CurObj = Obj[i] 	

-- 			if classof CurObj.rotation.controller != Rotation_Layer do
-- 			(
-- 					-- freeze rotation		
-- 				CurObj.rotation.controller = Euler_Xyz() 		
-- 				CurObj.rotation.controller = Rotation_list() 			
-- 				CurObj.rotation.controller.available.controller = Euler_xyz() 		
-- 				
-- 				/* "Localization on" */  
-- 			
-- 				CurObj.rotation.controller.setname 1 "Frozen Rotation" 		
-- 				CurObj.rotation.controller.setname 2 "Zero Euler XYZ" 		
-- 			
-- 				/* "Localization off" */  
-- 				
-- 				CurObj.rotation.controller.SetActive 2 		
-- 			)
-- 			if classof CurObj.position.controller != Position_Layer do
-- 			(
-- 					-- freeze position
-- 				CurObj.position.controller = Bezier_Position() 			
-- 				CurObj.position.controller = position_list() 			
-- 				CurObj.position.controller.available.controller = Position_XYZ() 	
-- 	
-- 				/* "Localization on" */  
-- 						
-- 				CurObj.position.controller.setname 1 "Frozen Position" 	
-- 				CurObj.position.controller.setname 2 "Zero Pos XYZ" 			
-- 				
-- 				/* "Localization off" */  
-- 				
-- 				CurObj.position.controller.SetActive 2 		
-- 	
-- 				-- position to zero
-- 				CurObj.Position.controller[2].x_Position = 0
-- 				CurObj.Position.controller[2].y_Position = 0
-- 				CurObj.Position.controller[2].z_Position = 0
-- 			)
-- 		)	
-- 					
-- 		Catch( messagebox "A failure occurred while freezing an object's transform." title:"Freeze Transform")	
-- 	)
-- 	resumeEditing which:#motion
-- )
-- 	


-- *******************************************************************
-- *******************************************************************
-- IK STUFF

-- Used for IK fixup
fn pointPlaneProj pA pB pC pD = (
	local nABC=normalize (cross (pB-pA) (pC-pA)) 
		pD+((dot (pA-pD) nABC)*nABC)
)




fn createIKlink IK_name IK_start IK_end =
(
	newIK = IKSys.ikchain ik_start ik_end "IKHISolver"
	newIK.transform.controller.goalSize = 0.2
	newIK.transform.controller.posThresh = 0.001
	newIK.name = IK_Name
)



-- *******************************************************************
-- *******************************************************************









-- DEPRECIATED ************************************************************
-- ***************************************************************************

-- A bunch of this stuff only worked in the GTA engine, but need to keep it around for a while.

-- allow a controller to control other controllers
fn OLD_GTA_wire_control_control Cinput ciaxis ctarget ctaxis theamount=
(

	-- which axis is the controller changing on?
	-- 1 = x axis, 2= y axis
	if ciaxis == 1 then
	(
		pwcontrol = Cinput.pos.controller.X_Position.controller[#Limited_Controller__Bezier_Float]
	)
	
	else if ciaxis == 2 then
	(
		pwcontrol = Cinput.pos.controller.Y_Position.controller[#Limited_Controller__Bezier_Float]
	)
	
	-- which axis is the target changing on?
	-- 1 = x axis, 2= y axis
	if ctaxis == 1 then
	(
		pwtarget = ctarget.pos.controller.X_Position.controller[#Limited_Controller__Bezier_Float]
	)	
	
	else if ctaxis == 2 then
	(
		pwtarget = ctarget.pos.controller.Y_Position.controller[#Limited_Controller__Bezier_Float]
	)	
	
	-- setup the rotation expression
	controlexp = "(Limited_Controller__Bezier_Float * " + (theamount as string) + ")"

	
	-- do the connecting
	paramWire.connect pwcontrol pwtarget controlexp

)







-- Wire up a Local rotation rollbone given a bone to roll, a controller object
-- and a roll amount per axis. 
-- If any of x, y or z are 0, skip the wiring for that axis (inherits parent rotation)
fn OLD_GTA_wireRoll theRollbone theDriver xr yr zr = (

	if xr != 0 then
	(
		controlExp = "Local_Euler_X *" + (xr as string)
		paramWire.connect theDriver.baseObject[#Local_Euler_X] theRollBone.rotation.controller[#X_Rotation] controlexp
	)
	
	if yr != 0 then
	(
		controlExp = "Local_Euler_Y*" + (yr as string)
		paramWire.connect theDriver.baseObject[#Local_Euler_Y] theRollBone.rotation.controller[#Y_Rotation] controlexp
	)
	
	if zr != 0 then
	(
		controlExp = "Local_Euler_Z*" + (zr as string)
		paramWire.connect theDriver.baseObject[#Local_Euler_Z] theRollBone.rotation.controller[#Z_Rotation] controlexp
	)
)








-- A fn to wire joystick controllers to bone rotation
fn OLD_GTA_wireRot_control_bone thecontrol caxis thebone boneaxis anglelimit flipvalue = 
(
	-- Sometimes the bone can flip.

	-- Need to store the initial rotations
	rx = thebone.rotation.x_rotation in coordsys parent
	ry = thebone.rotation.y_rotation in coordsys parent
	rz = thebone.rotation.z_rotation in coordsys parent
	
	
	-- which axis is the controller changing on?
	-- 1 = x axis, 2= y axis
	if caxis == 1 then pwcontrol = thecontrol.pos.controller.X_Position.controller[#Limited_Controller__Bezier_Float]
	if caxis == 2 then pwcontrol = thecontrol.pos.controller.Y_Position.controller[#Limited_Controller__Bezier_Float]
		

	-- which axis is the bone to rotate on?
	-- 1 = x axis, 2= y axis, 3 = z axis
	if boneaxis == 1 then
	(
		pwtarget = thebone.rotation.controller[#X_Rotation]
		angleoffset = rx
	)	
	
	else if boneaxis == 2 then
	(
		pwtarget = thebone.rotation.controller[#Y_Rotation]
		angleoffset = ry
	)	
	
	else if boneaxis == 3 then
	(
		pwtarget = thebone.rotation.controller[#Z_Rotation]
		angleoffset = rz
	)		

	
	-- We need adjust the slider value to take into account
	-- the scale of the slider and angle limits
	
	--print "Angle limit deg"
	--print anglelimit
	
	-- anglelimit > 0.0
	Ranglelimit = degtorad anglelimit
	
	--print "Angle limit rad"
	--print Ranglelimit


	-- setup the rotation expression as a string
	-- Limited_Controller__Bezier_Float is between -0.05 and 0.05
	-- controlexp is between -ranglelimit and ranglelimit
	controlexp = "((Limited_Controller__Bezier_Float * " + ") * -" + (Ranglelimit as string) + " * " + (flipvalue as string) + ")"
		
	-- add the rotational offset to keep the bone in the right place
	
	--print "Angleoffset"
	--print angleoffset
	
	angleoffset = (degtorad angleoffset) as string
	
	--print "Angleoffset"
	--print angleoffset
	
	-- What is going to happen if a + b is > 3.14 or < -3.14?
	controlexp = controlexp + " + " + angleoffset

	
	--print "Control EXP"
	--print controlexp
	
	-- do the connecting
	paramWire.connect pwcontrol pwtarget controlexp
	

	
)







-- A fn to wire joystick controllers to bone translation
fn wireTrans_control_bone thecontrol caxis thebone boneaxis distancelimit flipvalue = 
(

	print thecontrol 
	print caxis 
	print thebone 
	print boneaxis 
	print distancelimit 
	print flipvalue


	-- multiply normaliser with angle limit to get amount to rotate
	theamount = distancelimit as string
	
	print theamount

	-- which axis is the controller changing on?
	-- 1 = x axis, 2= y axis
	if caxis == 1 then pwcontrol = thecontrol.pos.controller.X_Position.controller[#Limited_Controller__Bezier_Float]
	if caxis == 2 then pwcontrol = thecontrol.pos.controller.Y_Position.controller[#Limited_Controller__Bezier_Float]
	
	print pwcontrol
	
	-- which axis is the bone to rotate on?
	-- 1 = x axis, 2= y axis, 3 = z axis
	if boneaxis == 1 then
	(
		pwtarget = thebone.pos.controller[#X_Position]
	)	
	
	else if boneaxis == 2 then
	(
		pwtarget = thebone.pos.controller[#Y_Position]
	)	
	
	else if boneaxis == 3 then
	(
		pwtarget = thebone.pos.controller[#Z_Position]
	)		
	
	print pwtarget
	
	-- setup the rotation expression as a string
	controlexp = "((Limited_Controller__Bezier_Float * " + (theamount as string) + ") * " + (flipvalue as string) + ")"

	print controlexp
	
	-- do the connecting
	paramWire.connect pwcontrol pwtarget controlexp

)





fn unwireController = 
(
	messagebox "Will unwire current controller"
	messagebox "...but it doesn't work. Need more booze."
	
	-- Recentre the controllers
	resetFaceControllers faceControls
	
	--for c in selection do
	--(
	--	try (paramWire.disconnect c.rotation.controller.X_Rotation.controller) catch()
	--	try (paramWire.disconnect c.rotation.controller.Y_Rotation.controller) catch()
	--	try (paramWire.disconnect c.rotation.controller.Z_Rotation.controller) catch()
	--)
)




	
fn BuildRigRootDummy  = (
	
	therigroot = $
	thedummyname = "Dummy_" +therigroot.name
		
	thedummy = buildDummyHelper "Dummy01" [0,0,0] 0.02
	$Dummy01.transform = therigroot.transform
	therigroot.parent = $Dummy01
	$Dummy01.name = "Dummy_" + thedummyname
	
	clearSelection()
	select therigroot 
)	




fn BoneEditModeToggle boneList boneState boneColour = (
	
	try (
		for b in bonelist do (
			b.boneEnable = boneState
			b.wirecolor = boneColour
		)
	) 
	catch ()
)	



------------------------------------------------------------------------------------------------------------
-- TOOLS USEFUL FOR QUICK RE-WEIGHTING AND QUICK SAVING OF SKINNING
------------------------------------------------------------------------------------------------------------

global isGeoSkinnedArray = undefined
global boneList = undefined

fn outputBones obj = 
(
		if ((progBar != undefined) and (progBar.isDisplayed)) do
		(destroyDialog progBar)
		CreateDialog progBar width:300 Height:30
		progBar.prog.color = [10,210,10] --green
	
	print ("obj = "+obj.name)
	select obj
	setCommandPanelTaskMode #modify
	
	skinMod = obj.modifiers[#Skin]
	for modIndex = 1 to obj.modifiers.count do
	(
		if (obj.modifiers[modIndex] as string) == "Skin:Skin" do
		(
			print ((modIndex as string)+" == index for skin modifier")
			skinModIndex = modIndex
		)
	)
	
	
	boneList = #()

	modPanel.setCurrentObject obj.modifiers[#Skin]
	totalSkinModBones = skinOps.getNumberBones skinMod

	if totalSkinModBones > 0 then 
	(
		print "making sure subfolder exists"
		subfolder = (filterstring (maxfilename as string) ".")[1] --need to ensure this isnt a full blahblah.max name	
			print ("subfolder = "+(subfolder as string))
		boneFolder = "c:/skins/bones/" + subfolder +"/"
-- 		boneFolder = "c:/skins/bones/"
		doesFolderExist = getDirectories boneFolder

		if doesFolderExist.count == 0 do
		(
			makeDir boneFolder all:true
		)
		
		fileName = subfolder
		fName = (fileName+"_"+obj.name+".bon")
		output_name = (boneFolder + fName)

		if output_name != undefined then 
		(
			output_file = createfile output_name		

			for i = 1 to totalSkinModBones do 
			(	
-- 				iVal = finditem totalSkinModBones i
				iVal = i
				geoCount = totalSkinModBones
				thebonename = skinOps.getBoneName skinMod  i 1
				appendIfUnique boneList theBoneName
				format ((theBoneName as string)+"\n") to:output_file
				
				progBar.prog.value = (100.*iVal/totalSkinModBones)
			)
			close output_file
			
			if ((progBar != undefined) and (progBar.isDisplayed)) do
			(destroyDialog progBar)
			
		)--end if
	)--end if
)	-- End function



fn saveSkinWeightsSO skinDataPath currentModelNameToUse = (
	
	-- Put the selected objects into an array
	objSelectedArray = getCurrentSelection()
	objCount = objSelectedArray.count
	
	
	-- Do we copy the array of parts into the global array?	
-- 	if skelatorbool == 1 then skelator = objSelectedArray
	
	selObj = objSelectedArray[1]
	outputBones selObj --save out a bone list
	
	-- for each selected skinned object, bake the weights
	-- then save them out.
	for i = 1 to objCount do  (
		obj = objSelectedArray[i] -- pick an object out of the array.
		select obj
		
		skobj = (skinDataPath + currentModelNameToUse +"_" + $.name +".env") as string
						
		max modify mode
		modPanel.setCurrentObject obj.modifiers[#Skin]
		
		-- Skin edit mode, select all the verts
		subobjectLevel = 1
		obj.modifiers[#Skin].Filter_Vertices = on
		theSkin = selection[1].modifiers[#Skin]
		nsv = skinOps.getNumberVertices theSkin
		skinOps.SelectVertices obj.modifiers[#Skin] #{1..nsv}
		
		-- Now bake these weights
		-- Baking is a good thing to do. MMMM cookies
		skinOps.bakeSelectedVerts obj.modifiers[#Skin]
					
		-- And save the weights out to the weight folder	
		skinOps.saveEnvelope obj.modifiers[#Skin] skobj
		
		clearSelection()
	) -- object selection loop
)


-- Build an array of all the skinned geometry in the scene
-- fn isGeoSkinned selectedObject =
fn findSkinnedGeo selectedObject =
(
	subfolder = (filterstring (maxfilename as string) ".")[1] 
	skinDataPath = "C:/skins/"
	try (makedir skinDataPath) catch()--Try to makes a skin data folder if it doesn't already exist.
	makeBoneDataPath = "C:/skins/bones/" + subFolder +"/"
	try (makedir makeBoneDataPath ) catch()	--Try to makes a skin data folder if it doesn't already exist.

	isGeoSkinnedArray = #()
-- 	tmpGeoArray = (geometry as Array)
-- 	print ("tmpGeoArray count = "+(tmpGeoArray.count as string))
-- 	for obj in geometry do 
-- 	(
		if selectedObject.modifiers[#Skin] != undefined do 
		(
			appendIfUnique isGeoSkinnedArray selectedObject.name
			print ("appended "+selectedObject.name+" to isGeoSkinnedArray.")
		)
-- 	)
	
	-- Write out a bone lists for the skin modifier of one of these objects
	
	for geo = 1 to isGeoSkinnedArray.count do
	(
		print ("outputting bones on "+isGeoSkinnedArray[geo])
		currBone = (getNodeByName isGeoSkinnedArray[geo])
		outputBones currBone
	)
	
	for obj in isGeoSkinnedArray do 
	(
		currObj = (getNodeByName obj)
		select currObj
		
		doesFolderExist = getDirectories "c:/skins/"
		if doesFolderExist.count == 0 do
		(
			makeDir boneFolder all:true
		)
		
		SaveSkinWeightsSO "c:/skins/" maxFilename
		deselect currObj
	)
)	

fn runSkelTransfer selectedObject= --run this to output bone data and skinning data to disk
(
	currentModelName = (filterstring (maxfilename as string) ".")[1]
	currentModelNameToUse = (filterstring (maxfilename as string) ".")[1]
	currentModelLocation = maxfilepath
	
	clearListener()
-- 	isGeoSkinned selectedObject
	findSkinnedGeo selectedObject
-- 	SaveAllSkinnedGeoWeights()
)


--------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- use a callback to press the buttons
-- I found this here: http://forums.cgsociety.org/showthread.php?t=485300
fn LSW_EnvelopeCallbackFunction =
(
	WindowHandle = DialogMonitorOPS.GetWindowHandle()
	theDialogName = UIAccessor.GetWindowText WindowHandle

	if theDialogName != undefined and matchpattern theDialogName pattern:"*Load Envelopes*" do
		UIAccessor.PressButtonByName WindowHandle "Match by Name"	
		
	if theDialogName != undefined and matchpattern theDialogName pattern:"*Load Envelopes*" do
		UIAccessor.PressButtonByName WindowHandle "OK"

	true
)

fn loadWeightsBack obj skinFile =
(
			-- Load the skin weights back on.
		-- Need to use completeRedraw() or the weights wont load when in a loop. Madness.
		-- Fix was from here: http://tech-artists.org/forum/showthread.php?p=4034
		-- Use a callback to press the buttons
		-- I found this here: http://forums.cgsociety.org/showthread.php?t=485300
	
--**************************************************************************************************
--**************************************************************************************************	
-- THE STUFF BELOW IN THIS FUNCTION CAUSES MAX TO CRASH ON EXIT.
--**************************************************************************************************
--**************************************************************************************************		
		DialogMonitorOPS.RegisterNotification LSW_EnvelopeCallbackFunction ID:#ANoon_Envelopes
		DialogMonitorOPS.Enabled = true
		
		modPanel.setCurrentObject obj.modifiers[#Skin]
-- 	
		completeRedraw()	
		skinOps.loadEnvelope obj.modifiers[#Skin] skinFile
	
			
		DialogMonitorOPS.Enabled = false
		DialogMonitorOPS.UnRegisterNotification ID:#ANoon_Envelopes

	print ("Weights loaded onto "+obj.name)
)

fn updateSkinModifier boneFileName = 
(
	print "Updating skin modifier"
	inputData = #() -- define as array
	boneList = #()
	currentBonesArray = #()
	
	--this section strips out the nameof the object this bonefile is used for which we can then use to ensure we are adding the bones back onto the correct bone
	currentObjectName = (filterstring boneFileName "\\")
	sceneName = currentObjectName[4] 
	currentObjectName = (filterstring currentObjectName[5] "." )
	finalObjectName = (substring currentObjectName[1] (sceneName.count +2) 50)
	print ("We're looking for object: "+finalObjectName)
	obj = (getNodeByName finalObjectName)
	
	modPanel.setCurrentObject obj.modifiers[#Skin]
	
	if boneFileName != undefined then 
	(
		print ("found "+boneFileName)
		-- Parse the input file and populate the inputdata array
		f = openfile boneFileName
		while not eof f do append inputData ((readLine f)) 
		close f
	)
	for i in inputData do
	(
		currBonename = (i as string)
		currBone = (getNodeByName currBoneName)
			if currBone != undefined then	
			(
				appendIfUnique boneList currBone
			)
			else
			(
				print ("Couldn't find "+currBone.name+" in this scene.")
			)
	)

	if obj != undefined then
	(
		select obj
		SetCommandPanelTaskMode mode:#modify
		modPanel.setCurrentObject obj.modifiers[#Skin]		
		
		--now check the existing skin modifier and build an array of currently present bones so we can ensure we dont add them multiple times
		noOfBones = skinops.GetNumberBones obj.modifiers[#Skin]
		for i = 1 to noOfBones do
		(
			currentBone = skinOps.getBoneName obj.modifiers[#Skin] i 1
			appendIfUnique currentBonesArray currentBone
		)
		
		--now compare the boneList generated from the bonefile with this list of present bones and if a match is found in the boneList we remove it so it doesnt get added in multiple times
		-- this means we have to loop backwards through the arrays
		for cb = currentBonesArray.count to 1 by -1 do
		(
			for bl = boneList.count to 1 by -1 do
			(
				if boneList[bl] == currentBonesArray[cb] do
				(
					print ("removing "+boneList[bl]+" from boneList as its already present.")
					deleteItem boneList bl
				)
			)
		)
		
		for i = 1 to boneList.count do
		(
			boneToAdd = getNodeByName bonelist[i].name
			if boneToAdd != undefined do
			(
				skinOps.addbone obj.modifiers[#Skin] boneList[i] 0
			)
		)
	)
	else
	(
		print ("Couldnt find "+finalObjectName)
	)
)

fn importBonesAndWeights currentObj = --run this to reload skinning and bones
(
	print "Attempting bone and weight import"
	if ((progBar != undefined) and (progBar.isDisplayed)) do
		(destroyDialog progBar)
		CreateDialog progBar width:300 Height:30
		progBar.prog.color = [210,10,10] --red
	--FIRSTLY UNHIDE ALL GEO
	max unhide all
	
	currentModelNameToUse = maxFilename
	
	-- Loop though each bit of geo that needs to be skinned and load the weights back on
	for item in isGeoSkinnedArray do
	(
		iVal = finditem isGeoSkinnedArray item
		print ("doing "+item)
	
		obj = (getNodeByName item)
		geoName = obj.name
		geoName = (currentModelNameToUse+"_"+geoName)
		sceneName = (filterstring currentModelNameToUse "." )
		-- Does it have a skin file?
		
		skinFileExists = doesFileExist ("c:\\skins\\"+geoName+".env")
		skinFile = ("c:\\skins\\"+geoName+".env")
		boneFile = ("C:\\skins\\bones\\"+sceneName [1]+"\\"+sceneName [1]+"_"+obj.name+".bon")
		
		
		if obj.modifiers[#Skin] != undefined then
		(
			print ("Adding bones from "+(bonefile as string))
			updateSkinModifier boneFile
		
			print ("loading envelopes from "+(skinfile as string))
			loadWeightsBack obj skinFile 
			progBar.prog.value = (100.*iVal/isGeoSkinnedArray.count)
		)
		else
		(
			print (obj.name+" didnt have skin mod so skipping...")
		)
	)
	if ((progBar != undefined) and (progBar.isDisplayed)) do
	(destroyDialog progBar)
print ("Post Merge completed!")	
)


-------------------------------------------------------------------------------------------------------------------
-- end of skin re-weighting functions
-------------------------------------------------------------------------------------------------------------------