
-- wire_control_bone variables:
-- The controlling joystick circle, the control axis and then a normalising multiplier 
-- Then the bone to control and the axis to rotate it on, plus a rotation limit (use a minus to reverse direction)



--got this from onmline very VERY fast hierarchy selector
--http://forums.cgsociety.org/archive/index.php/t-734159.html
fn getAllChildren obj &arr:#() =
(
	for c in obj.children do
	(
		append arr c
		--append hierArray c
		getAllChildren c arr:arr
	)
	arr
)

fn debugPrint printStr = --this is a little function to replace the --print command. This allows us then to be able to globally turn on and off --print cstatements.
(
	if debugPrintVal == true do
	(
		--print printStr
		print "this function is old, please update to RSTA_debugPrint printStr instead  "
	)
)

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
				
		Catch( messagebox ("A failure occurred while freezing "+CurObj.name+"'s transform." title:"Freeze Transform")
			print ("A failure occurred while freezing "+CurObj.name+"'s transform." )
			)
				
		/* "Localization off" */  	
	)
	resumeEditing which:#motion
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
	throwStr = ( "$"+expObj.name+expCont+".throwOnError = true ")
		execute throwStr
	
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
	--print ("obj = "+(obj as string))
	--print ("cont = "+(cont as string))
	--print ("limitVal = "+(limitVal as string))
				
		newfcStr = undefined
		SVN = undefined
			
---------------------------------------------------------------------------------------------	
		fcStr = ("$'"+obj.name+"'.pos.controller.Zero_Pos_XYZ.controller."+axis+"_Position.controller."+cont+".controller = Float_Expression ()")

			--print ("_______SETTING "+fcStr+"_________________")
			execute fcStr
		fcStr =  ("$'"+obj.name+"'.pos.controller.Zero_Pos_XYZ.controller."+axis+"_Position.controller."+cont+".controller ")
		--print ("fcStr = "+fcStr)
			newfcStr = execute fcStr
			showProperties newfcStr
			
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

			--print "```````````````````````````````````````````````````````"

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
		if tempJSN == "CTRL_" then
		(
			ss1 = 6
-- 			ss2 = 18
			ss2 = 200
		)
		else
		(
			ss1 = 1
-- 			ss2 = 12
			ss2 = 200
		)
		
		-- Create bounding box for the joystick, keep it selected		 
		jsbox = Rectangle length:jsl width:jsw cornerRadius:jscor position:jpos name: ("RECT_"+( substring (jsn) ss1 ss2)) wirecolor:(color 250 230 100) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0]) isselected:on
		jsBox.render_displayRenderMesh = true
		jsBox.thickness = 0.1
		jsBox.sides = 3
		setUserProp jsBox "knownObjectType" "joystickSurround"
			
		-- Add the caption, parent it to the bounding box  
		jscaption = Text text: ( substring (jsn) ss1 ss2) size: jscap wirecolor:(color 20 20 255) name: ("TEXT_" +( substring (jsn) ss1 ss2)) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0])
		jsCaption.render_displayRenderMesh = true
		jsCaption.thickness = 0.025
		jsCaption.sides = 3
		setUserProp jsCaption "knownObjectType" "joystickText"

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
		setUserProp jsCircle "knownObjectType" "joystick"
		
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


-- Returns list including obj and all its children
fn RsGetFlatHierarchy obj = 
(
	local outList = #(obj)
	
	local objNum = 0
	while (objNum < outList.count) do 
	(
		objNum += 1
		
		local thisObj = outList[objNum]
		
		if (isValidNode thisObj) do 
		(			
			join outList thisObj.children
		)
	)
	
	outList = for obj in outList where (isValidNode obj) collect obj

	return outList		
)

-- Build a bone with name, tag, start and endpoints, size, fins and colour
-- Combined two fns into 1
-- This should become a struct?
fn buildNewBoneRA bname btag sourcePos destPos bonewidth bfinsize bcolour parentbone xrot alignto= (
	
-- 	bname = name of bone
-- 	btag = bone udp tag
-- 	sourcePos = start position
-- 	destPos = end position
-- 	bonewidth = bone width
-- 	bfinsize = fin size
-- 	bcolour = colour of joint
-- 	parentbone =joint parent
-- 	xrot = **** NOT SURE WHAT THIS IS!
-- 	alignto = a joint we can align this to
	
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












-- Bring in a data collection as a struct to connect bones and sliders
fn FECBoneSliderConnect boneSliderData = (

		
	-- Need to store the initial rotations (in case we are rotating)
	-- This information isn't needed for zero'd bones
	rx = in coordsys parent boneSliderData.BoneObject.rotation.x_rotation 
	ry = in coordsys parent boneSliderData.BoneObject.rotation.y_rotation 
	rz = in coordsys parent boneSliderData.BoneObject.rotation.z_rotation 
		
	tx = in coordsys parent boneSliderData.BoneObject.position.x
	ty = in coordsys parent boneSliderData.BoneObject.position.x
	tz = in coordsys parent boneSliderData.BoneObject.position.x
		
	-- Initialise some variables for this function
	angleoffset = rx 
	translationoffset = tx

	-- Construct the controllers for the bone and the slider
	theBoneRotController = undefined
	theBoneTransController = undefined
	theSliderTransController = undefined

	
	-- Currently uses a flag for setting the zero state, this should be autodetected. Maat has already done this i nsome of his scripts.
	-- The bone might have the traslation or rotation controlled/controlling, so grab all the data now
	-- Might need to handle scale at some point.
	case boneSliderData.BoneAxis of 
	(
		"X": (
				angleoffset = rx
				translationoffset = tx
				if boneSliderData.ZeroBoneBool  == true  then theBoneTransController =  boneSliderData.BoneObject.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller
				if boneSliderData.ZeroBoneBool  == false then theBoneTransController =  boneSliderData.BoneObject.pos.controller.X_Position.controller
				if boneSliderData.ZeroBoneBool  == true  then theBoneRotController  =  boneSliderData.BoneObject.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller 
				if boneSliderData.ZeroBoneBool  == false then theBoneRotController  = boneSliderData.BoneObject.rotation.controller.X_Rotation.controller
			)
		"Y": (
				angleoffset = ry
				translationoffset = ty
				if boneSliderData.ZeroBoneBool  == true  then theBoneTransController =  boneSliderData.BoneObject.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller
				if boneSliderData.ZeroBoneBool  == false then theBoneTransController =  boneSliderData.BoneObject.pos.controller.Y_Position.controller
				if boneSliderData.ZeroBoneBool  == true  then theBoneRotController  =  boneSliderData.BoneObject.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller 
				if boneSliderData.ZeroBoneBool  == false then theBoneRotController  =  boneSliderData.BoneObject.rotation.controller.Y_Rotation.controller
			)
		"Z": (
				angleoffset = rz
				translationoffset = tz
				if boneSliderData.ZeroBoneBool  == true  then theBoneTransController =  boneSliderData.BoneObject.pos.controller.Zero_Pos_XYZ.controller.Z_Position.controller
				if boneSliderData.ZeroBoneBool  == false then theBoneTransController = boneSliderData.BoneObject.pos.controller.Z_Position.controller
				if boneSliderData.ZeroBoneBool  == true  then theBoneRotController =  boneSliderData.BoneObject.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller 
				if boneSliderData.ZeroBoneBool  == false then theBoneRotController  = boneSliderData.BoneObject.rotation.controller.Z_Rotation.controller
			)	
	)
	
	
	
	-- Sliders are unlikey to use Z, but grab it anyway.
	-- Sliders are always zero'd now
	case boneSliderData.SliderAxis of 
	(
		"X": (
				theSliderTransController = boneSliderData.SliderObject.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller
			)
		"Y": (
				theSliderTransController = boneSliderData.SliderObject.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller
			)
		"Z": (
				theSliderTransController = boneSliderData.SliderObject.pos.controller.Zero_Pos_XYZ.controller.Z_Position.controller
			)	
	)
	
	
	-- Which one is the driver, the slider or the bone?
	-- Check the driver object from the input data
	-- Set the master/slave
	theDriver  = boneSliderData.DriverObject
	theSlave = undefined
	theDriverAxis = undefined
	theSlaveAxis = undefined
	theDriverController = undefined
	theSlaveController = undefined
	theExpressionOperand = undefined
	theScalarSuffix = undefined
	finalExpressionFormat = undefined
	
	-- Look at the driver object from the input data and set the varaibles based on that.
	-- Currently nly set up for rotation, add translation!
	-- Need to use exprForMaxObject command to get the controller as a text string since setting Float_Expressions can use variables
	if theDriver == boneSliderData.BoneObject then 
	(	
		-- Bone is the driver
		theDriver = boneSliderData.BoneObject 
		theDriverAxis = boneSliderData.BoneAxis
		theSlave = boneSliderData.SliderObject
		theSlaveAxis = boneSliderData.SliderAxis
		if boneSliderData.BoneControlType == "R" then theDriverController = (exprForMAXObject theBoneRotController) else theDriverController = (exprForMAXObject theBonetransController)
		theSlaveController = (exprForMAXObject theSliderTransController)
		theExpressionOperand = " / "
		theScalarSuffix = "Rot"
		finalExpressionFormat = "BDS"
	)
	
	else 
	(
		-- slider is the driver
		theDriver = boneSliderData.SliderObject 
		theDriverAxis = boneSliderData.SliderAxis
		theSlave = boneSliderData.BoneObject
		theSlaveAxis = boneSliderData.BoneAxis
		theDriverController = (exprForMAXObject theSliderTransController)
		if boneSliderData.boneControlType == "R" then theSlaveController = (exprForMAXObject theBoneRotController) else theSlaveController = (exprForMAXObject theBonetransController)
		theExpressionOperand = " * "
		theScalarSuffix = "Trans"
		finalExpressionFormat = "SDB"
	)
	

	
	-- Build a scalar variable name based on the inputs
	SVName = replacespace (theDriver.name as string)
	SVName = SVName  + "_"  +  theDriverAxis + "_" + theScalarSuffix 
	
	-- Add a Float Expression Controller to the slave object
	fec = execute (theSlaveController + "= Float_Expression ()")

	-- Add the scalar
	try (fec.AddScalarTarget SVName (execute theDriverController))
	catch (messagebox "Failed to add the expression to the controller") 

	
	
	
	-- ****************************************************************************************************************************************
	-- Build and set the expression	
	-- Varaible to hold carriage returns for expressions.	
	formattingStr = ("\r\n")
	tabformattingStr  =  ("\r\n\t")

	--Add a flip if required
	sliderFlipMultiplier = ""
	if boneSliderData.sliderFlipToggle == true then sliderFlipMultiplier = "-"

	
	-- If this was a rotation connection, I need to mke a few adjustments
	-- rotations are done in radians,  artists prefer degrees, so convert the incoming angle limits and drop them into the equation.
	-- Also apply the initial angleoffset to the equation (0 with Zero'd bones)
	if boneSliderData.BoneControlType=="R" then
	(
		RadAnglelimit1 = (degtorad boneSliderData.Limit1) as string
		RadAnglelimit2 = (degtorad boneSliderData.Limit2) as string
		
		myExpression1 = SVName + theExpressionOperand + sliderFlipMultiplier + RadAnglelimit1
		myExpression2 = SVName + theExpressionOperand + sliderFlipMultiplier + RadAnglelimit2
		
		if RadAnglelimit1 == "0.0" then myExpression1 = "0"
		if RadAnglelimit2 == "0.0" then myExpression2 = "0"
		
		-- On non-zero bones we need to apply the angle offset
		if boneSliderData.ZeroBoneBool == false then 
		(	
			RadAngleoffset = (degtorad angleoffset) as string		
			myExpression1 = myExpression1 + " + " + RadAngleoffset -- Not required on Zero'd bones!
			myExpression2 = myExpression2 + " + " + RadAngleoffset -- Not required on Zero'd bones!
		)	
		
		
		if finalExpressionFormat == "BDS" then finalExpression = "min (1, \r\n\t(max (-1, \r\n\t\t min(\r\n\t\t" + myExpression1 + ",\r\n\t\t" + myExpression2 + "\r\n\t\t)\r\n\t\t)\r\n\t)\r\n)"
		if finalExpressionFormat == "SDB" then finalExpression = "min (\r\n\t\t" + myExpression1 + ",\r\n\t\t" + myExpression2 + "\r\n\t\t)"
			
		if  boneSliderData.rotationFlipToggle == true then finalExpression = finalExpression  + " * -1 "
		
		-- Set the expresssion
		fec.SetExpression finalExpression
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











-- DEPRECIATED CODE FUNCTION!
fn FECSliderDrivesBone fectype theBone theControl theBoneaxis theControlAxis theLimit1 theLimit2 sliderflip zeroflag reverseDirection = (


	if reversedirection== 1 then sliderflip = sliderflip * -1
		
	-- Need to store the initial rotations (in case we are rotating)
	-- This information isn't needed for zero'd bones
	rx = in coordsys parent thebone.rotation.x_rotation 
	ry = in coordsys parent thebone.rotation.y_rotation 
	rz = in coordsys parent thebone.rotation.z_rotation 
		
	tx = in coordsys parent thebone.position.x
	ty = in coordsys parent thebone.position.x
	tz = in coordsys parent thebone.position.x
		
	angleoffset = rx -- pick any as the default, we'll update later.
	translationoffset = tx

	
	theController = undefined

	case theControlAxis of 
	(
		"X": (
			angleoffset = rx
			translationoffset = tx
			if zeroflag == true  then theController = theControl.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller
			if zeroflag == false then theController = theControl.pos.controller.X_Position.controller
			)
		"Y": (
			angleoffset = ry
			translationoffset = ty
			if zeroflag == true  then theController = theControl.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller
			if zeroflag == false then theController = theControl.pos.controller.Y_Position.controller
			)
		"Z": (
			angleoffset = rz
			translationoffset = tz
			if zeroflag == true  then theController = theControl.pos.controller.Zero_Pos_XYZ.controller.Z_Position.controller
			if zeroflag == false then theController = theControl.pos.controller.Z_Position.controller
			)	
	)
	
	
	-- Build a scalar variable name based on the inputs
	SVName = replacespace (theControl.name as string)
	SVName = SVName  + "_trans_" +  theControlAxis as string -- Name of Scalar Variable.

	
	fc = 0 -- will be used later when creating the float expression controller

	-- What control axis are we adding the float expression to?
	if zeroflag == true then 
	(	
		if fectype == "R" then 
		(		
			case theBoneAxis of
			(
				"X": fc = theBone.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller = Float_Expression ()
				"Y": fc = theBone.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller = Float_Expression ()
				"Z": fc = theBone.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller = Float_Expression ()
			)	
		)
	)
	
	
	if zeroflag == false then 
	(	
		if fectype == "R" then 
		(		
			case theBoneAxis of
			(
				"X": fc = theBone.rotation.controller.X_Rotation.controller = Float_Expression ()
				"Y": fc = theBone.rotation.controller.Y_Rotation.controller = Float_Expression ()
				"Z": fc = theBone.rotation.controller.Z_Rotation.controller= Float_Expression ()
			)	
		)
	)
	

	try (fc.AddScalarTarget SVName thecontroller)
	catch (messagebox "Failed to add the expression to the controller") 

	
	
	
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







-- DEPRECIATED CODE FUNCTION!
fn FECBoneDrivesSlider fectype theBone theControl theBoneaxis theControlAxis AngleLimit1 AngleLimit2 flipit zeroflag RotationFlip = (

	
	-- Need to store the initial rotations (in case we are rotating)
	-- This information isn't needed for zero'd bones
	rx = in coordsys parent thebone.rotation.x_rotation 
	ry = in coordsys parent thebone.rotation.y_rotation 
	rz = in coordsys parent thebone.rotation.z_rotation 
		
	tx = in coordsys parent thebone.position.x
	ty = in coordsys parent thebone.position.x
	tz = in coordsys parent thebone.position.x	
		
	angleoffset = rx -- pick any as the default, we'll update later.
	translationoffset = tx


	theController = undefined

	case theBoneaxis of 
	(
		"X": (
			angleoffset = rx
			translationoffset = tx
			if zeroflag == true then theController = theBone.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller 
			if zeroflag == false then theController = theBone.rotation.controller.X_Rotation.controller
			)
		"Y": (
			angleoffset = ry
			translationoffset = ty
			if zeroflag == true then theController = theBone.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller 
			if zeroflag == false then theController = theBone.rotation.controller.Y_Rotation.controller
			)
		"Z": (
			angleoffset = rz
			translationoffset = tz
			if zeroflag == true then theController = theBone.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller 
			if zeroflag == false then theController = theBone.rotation.controller.Z_Rotation.controller
			)	
	)
	
		
	-- Build a scalar variable name based on the inputs
	SVName = replacespace (theBone.name as string)
	if fectype =="R" then SVName = SVName  + "_rot_"  +  theBoneaxis as string -- Name of Scalar Variable.	
	
	fc = 0 -- initialise a floatexpression holder

	-- What control axis are we adding the float expression to?
	if theControlAxis == "X" then fc = theControl.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller = Float_Expression ()
	if theControlAxis == "Y" then fc = theControl.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller = Float_Expression ()


	try (fc.AddScalarTarget SVName thecontroller)
	catch (messagebox "Failed to add the expression to the controller") 

	
	
	if fectype =="R" then 
	(
		RadAngleoffset = 0
		if zeroflag == false then RadAngleoffset = (degtorad angleoffset) as string	-- To counteract the bone offset on non-zero'd bones
		RadAnglelimit1 = (degtorad AngleLimit1) as string -- We'll use this a multiplier for the anglelimit	
		RadAnglelimit2 = (degtorad AngleLimit2) as string -- We'll use this a multiplier for the anglelimit			
	)

	
	-- Build and set the expression	
	myExpression = "(" + (rotationflip as string) + " * " + SVName + " - " + (RadAngleoffset as string)+ ") * " + ((flipit * -1) as string) -- We use the variable we created earlier for a 1:1 link between bone and controller
	
	
	if fectype =="R" then (myExpression =  myExpression + " / " + RadAnglelimit1)
	

	-- try clamping 	
	minvalue = (0) as string
	maxvalue = (-1) as string	
		

	-- bundle the max and min values around the expression	
	myexpression = "(max (" + maxvalue + ", min (" +minvalue +", (" + myexpression + "))))" 
	
	-- stick on the control inverter
	myexpression = myexpression + " * " + (flipit) as string
		
	-- Set the expression	
	fc.SetExpression myExpression
	
)



--*****************************
-- builds a lookat constraint for a bone and sets up targets and upnode.
fn LookAtCons RDum RbonesToLook RUPnode =
(
	LAC = LookAt_Constraint()
	LAC.viewline_length_abs= false
	LAC.pickUpNode = RUPnode
	LAC.upnode_world=false
	
	for i=1 to RbonesToLook.count do
	(
		LAC.appendTarget RbonesToLook[i] 50
	)
	RDum.rotation.controller.available.controller = LAC
	RDum.rotation.controller.setActive RDum.rotation.controller.count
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

fn outputBones modelname obj = 
(
	print ("obj = "+(obj as string))
	obj = getNodeByName obj
	select obj
	setCommandPanelTaskMode #modify
	
	skinMod = obj.modifiers[#Skin]
	for modIndex = 1 to obj.modifiers.count do
	(
		if (obj.modifiers[modIndex] as string) == "Skin:Skin" do
		(
			skinModIndex = modIndex
		)
	)
	
	boneList = #()

	modPanel.setCurrentObject obj.modifiers[#Skin]
	totalSkinModBones = skinOps.getNumberBones skinMod

	if totalSkinModBones > 0 then 
	(
		fName = (modelname +"" +".bonelist")
-- 		output_name = (pedSkinData + fName)
		
-- 		obj = (getNodeByName item)
		currentModelNameToUse = (filterstring maxfileName ".")
		currentModelNameToUse  = currentModelNameToUse [1]
		geoName = obj.name
		geoName = (currentModelNameToUse+"_"+geoName)
		sceneName = (filterstring maxfileName ".")
		-- Does it have a skin file?
		
		skinFileExists = doesFileExist ("c:\\skins\\"+geoName+".env")
		skinFile = ("c:\\skins\\"+geoName+".env")
		output_name  = ("C:\\skins\\bones\\"+sceneName[1]+"\\"+obj.name+".bon")	

		--print ("outputBones using "+output_name)

		if output_name != undefined then 
		(
			output_file = createfile output_name		

			for i = 1 to totalSkinModBones do 
			(	
				iVal = i
				geoCount = totalSkinModBones
				thebonename = skinOps.getBoneName skinMod  i 1
				appendIfUnique boneList theBoneName
				format ((theBoneName as string)+"\n") to:output_file
			)
			close output_file
						
		)--end if 
	)--end if
	
	--print ("Skinned "+obj.name)
)	-- End function







-- Populate the bonelist
fn importbones modelname obj = 
(	
	fName = (modelname +".bonelist")
-- 	boneDataFile= (pedSkinData + fName)
	
	boneList = #() -- empty the bone array
	inputData = #() -- define as array

		geoName = obj.name
			currentModelNameToUse = (filterstring maxfileName ".")
		currentModelNameToUse  = currentModelNameToUse [1]
		geoName = (currentModelNameToUse+"_"+geoName)
		sceneName = (filterstring maxfileName ".")
		-- Does it have a skin file?
		
		skinFileExists = doesFileExist ("c:\\skins\\"+geoName+".env")
		skinFile = ("c:\\skins\\"+geoName+".env")
		boneDataFile  = ("C:\\skins\\bones\\"+sceneName [1]+"\\"+obj.name+".bon")			
	
	print ("importBones using "+boneDataFile)
	if boneDataFile != undefined do (
		-- Parse the input file and populate the inputdata array
		print ("importBones using "+boneDataFile )
		
		f = openfile boneDataFile
		while not eof f do append inputData ((readLine f)) 
		close f
	)


	
--*** NOW LOOK AT ALL BONES IN NEW SKELETON (BUILD AN ARRAY ON IMPORT?) & IF THEY ARE NOT PRESENT IN INPUTDATA ARRAY APPEND THEM TO IT
-- Rick :  NO IDEA WAHT THIS BIT DOES  (apart from breaking shit)
-- 	for i = 1 to inputData.count do
-- 	(
-- 		for b = 1 to importedBonesArray.count do
-- 		(
-- 			if importedBonesArray[b].name != inputData[i] do
-- 			(
-- 				importedName = importedBonesArray[b].name
-- 				importedNameLength = importedName.count
-- 				fromInt = (importedNameLength  - 3)

-- 				if (substring importedName fromInt importedNameLength) != "_NUB" do --checks to ensure that we dont add nubs in
-- 				(
-- 					appendIfUnique inputData importedBonesArray[b].name
-- 				)
-- 			)
-- 		)
-- 	)
	
	boneList = inputData as array
	
	totalSkinModBones = skinOps.getNumberBones obj.modifiers[#Skin]
	skinMod = obj.modifiers[#Skin]
	existingBoneArray = #()
	
	for sb =  1 to totalSkinModBones do (
		thebonename = skinOps.getBoneName skinMod sb 1
		append existingBoneArray theBoneName
	)
		
	for eb = 1 to existingBoneArray.count do (
		for b = BoneList.count to 1 by -1 do (
			if existingBoneArray[eb] == BoneList[b] do (
				deleteItem BoneList b
			)
		)
	)
	
	bonelist -- return the final bonelist
)







fn saveSkinWeightsSO skinDataPath currentModelNameToUse pedCheck= (
	
	
	-- Put the selected objects into an array
	objSelectedArray = getCurrentSelection()
	
-- 	print "*****skinned object name next"
-- 	print objSelectedArray 
	
	objCount = objSelectedArray.count
	
	-- NEED TO CHECK THAT THE OBJECT IS A SKINNED MESH HERE!
	
	selObj = objSelectedArray[1]
	
	if selObj.modifiers[#Skin] != undefined then (
		outputBones currentModelNameToUse selObj.name 
			
		-- for each selected skinned object, bake the weights
		-- then save them out.
		for i = 1 to objCount do  
		(
			obj = objSelectedArray[i] -- pick an object out of the array.
			select obj
			
-- 			skobj = (pedSkinData + currentModelNameToUse +"_" + $.name +".env") as string
			
-- 			skobj = ("c:\\skins\\"+currentModelNameToUse+".env")
			maxName = (filterstring maxfileName ".")
			skObj = (skinDataPath+currentModelNameToUse+".env")
			--now need ot make the file path
			makeDir (skinDataPath)
			
--messagebox ("saving skin to "+skobj)
			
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
			
	else messagebox "No skin modifier found on first object - can't get bone list"
	
)


fn importBonesAndWeights = 
(
	skinDataPath = "C:/skins/"
	
	for o in objects do 
	(
		currentModelNameToUse = o
		LoadSkinWeightsSO skinDataPath currentModelNameToUse pedcheck
	)
)

-- This bit loads weights for selected objects
fn LoadSkinWeightsSO skinDataPath currentModelNameToUse pedcheck= (
	
	-- Put the selected objects into an array
	objSelectedArray = getCurrentSelection()
	objCount = objSelectedArray.count
	
	-- Do we overide the new array with the global one?
	if skelatorbool == 1 then 
	(
		objSelectedArray = skelator
	)

	
	-- for each selected skinned object, load and apply the weights
	for i = 1 to objCount do 
	(
		obj = objSelectedArray[i] -- pick an object out of the array.
		select obj
		
		-- compare the master bone list with the ones in this object
		-- only append what we need.
		appendBoneList = importbones currentModelNameToUse obj
		
		skobj = (pedSkinData + currentModelNameToUse +"_" + $.name +".env") as string


		-- This part adds a skin modifier, sets the bone limit, adds the bones
		if obj.modifiers[#Skin] == undefined do (
			modPanel.addModToSelection (XForm ()) ui:on
			collapseStack obj

			modPanel.addModToSelection (Skin ()) ui:on
				
			obj.modifiers[#Skin].bone_Limit = 4
			obj.modifiers[#Skin].showNoEnvelopes = on
		)

			
		-- Use the bone ordering that we loaded in
		-- Add each bone to the skin modifier, using try/catch each time since not all bones will be used 
		
		for bc = 1 to appendBoneList.count do (
			try (skinOps.addBone obj.modifiers[#Skin] (getnodebyname BoneList[bc]) 1) catch()
		)
		
		
		-- Load the skin weights back on.
		-- Need to use completeRedraw() or the weights wont load when in a loop. Madness.
		-- Fix was from here: http://tech-artists.org/forum/showthread.php?p=4034
		-- Use a callback to press the buttons
		-- I found this here: http://forums.cgsociety.org/showthread.php?t=485300
		DialogMonitorOPS.RegisterNotification LSW_EnvelopeCallbackFunction ID:#ANoon_Envelopes
		DialogMonitorOPS.Enabled = true
		
		completeRedraw()
		skinOps.loadEnvelope obj.modifiers[#Skin] skobj
		
		DialogMonitorOPS.Enabled = false
		DialogMonitorOPS.UnRegisterNotification ID:#ANoon_Envelopes
		
		
	) -- object selection loop
) -- End function




-- Build an array of all the skinned geometry in the scene
-- fn isGeoSkinned selectedObject =
fn findSkinnedGeo selectedObject =
(
	--print ("Running findSkinnedGeo. Selected object:"+(selectedObject as string))
	subfolder = (filterstring (maxfilename as string) ".")[1] 
	skinDataPath = "C:/skins/"
	try (makedir skinDataPath) catch()--Try to makes a skin data folder if it doesn't already exist.
	makeBoneDataPath = "C:/skins/bones/" + subFolder +"/"
	try (makedir makeBoneDataPath ) catch()	--Try to makes a skin data folder if it doesn't already exist.

	isGeoSkinnedArray = #()
		
		boneFolder = "c:/skins/"
		doesFolderExist = getDirectories boneFolder
		if doesFolderExist.count == 0 do
		(
			makeDir boneFolder all:true
		)
		
		
		outputBones selectedObject.name selectedObject.name
		
		sceneName = (filterstring maxfileName ".")

		--skinFilePath = ("C:\\skins\\"+sceneName [1]+"\\"+selectedObject.name+"\\")	
		skinFilePath = ("C:\\skins\\"+sceneName [1]+"\\")
--pass in:		
--saveSkinWeightsSO skinDataPath currentModelNameToUse pedCheck
-- 		SaveSkinWeightsSO skinFilePath maxFilename true
		SaveSkinWeightsSO skinFilePath selectedObject.name true
-- 		SaveSkinWeightsSO "c:/skins/" maxFilename true
-- 		deselect currObj
-- 	)
)	




fn runSkelTransfer selectedObject= --run this to output bone data and skinning data to disk
(
	currentModelName = (filterstring (maxfilename as string) ".")[1]
	currentModelNameToUse = (filterstring (maxfilename as string) ".")[1]
	currentModelLocation = maxfilepath
	
-- 	clearListener()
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
	
	--need to modify the boneFileName to replace any \ chars with /
	
print ("initial bonefilename = "+boneFileName)
	filteredName = (filterstring  boneFileName "\\")
	startStr = filteredName[1]	
	for c = 2 to filteredName.count do
	(
		startStr = (startStr+"/"+filteredName[c])
		print ("updated path to "+startStr)
	)
	boneFileName = startStr
	
print ("Final bonefilename = "+boneFileName)
	
	if boneFileName != undefined then 
	(
		boneFileName = (("\""+"'"+boneFileName+"'"+"\"") as string)
		print ("found "+boneFileName)
		-- Parse the input file and populate the inputdata array
		f = openfile (boneFileName as string)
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
		print ("doing "+item as string)
	
		obj = (getNodeByName item)
		geoName = obj.name
		geoName = (currentModelNameToUse+"_"+geoName)
		sceneName = (filterstring currentModelNameToUse "." )
		-- Does it have a skin file?
		
		skinFileExists = doesFileExist ("c:\\skins\\"+geoName+".env")
		skinFile = ("c:\\skins\\"+geoName+".env")
		boneFile = ("C:\\skins\\bones\\"+sceneName [1]+"\\"+obj.name+".bon")
		
		print ("importBonesAndWeights using "+boneFile)
		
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






-- Populate mapping lookup arrays from a project specific XML file
fn populateMappingArrays = (
	
	-- Make sure the predefined arrays are empty
	boneTagArray =#()
	BoneNameArray=#()
	
	-- boneMapList =#() -- safe to delete?
	
	
	-- Define the XML file
	mappingXmlFile = RsConfigGetContentDir() + "animconfig/bone_tags.xml" 
	xmlDoc = XmlDocument()	
	xmlDoc.init()
	xmlDoc.load mappingXmlFile
	xmlRoot = xmlDoc.document.DocumentElement
	
	
	-- Parse the XML
	-- This could be looped I suspect
	if xmlRoot != undefined then (
		dataElems = xmlRoot.childnodes
	
		for i = 0 to (dataElems.Count - 1 ) do (
			dataElement = dataElems.itemof(i)
			
			-- Look for ped bones
			if dataelement.name == "peds" then (
				-- Look for the bones ids
				boneElems = dataelement.childnodes
				
				for b = 0 to (boneElems.Count - 1 ) do (
					boneElement = boneElems.itemof(b)
					
					-- If we've found the bone ids, populate the struct
					if boneElement.name == "boneids" then (
						
						boneTagElems = boneElement.childnodes
						
						for bt = 0 to (BoneTagElems.Count - 1 ) do (
						
							boneTagElement = boneTagElems.itemof(bt)
							
							nameattr = boneTagElement.Attributes.ItemOf("name")
							tagattr = boneTagElement.Attributes.ItemOf("id")
							
							append BoneNameArray nameattr.value
							append boneTagArray tagattr.value	
							
						)
					) -- end bone elements
				)
			)-- end ped data elements
		)		
	)-- end xmlfound
	
	print ("Mapping Arrays populated using "+mappingXmlFile+".")
)




-- Populate mapping lookup arrays from a project specific XML file  NOT USED/INCORRECT NAME
/*fn populatePedBoneTagMappingArrays = (
	
	-- Define a the ped bonetag lookup XML file and make the path safe:
	theXMLfile = RsConfigGetContentDir() + "animconfig/bone_tags.xml" 
	theXMLfile = RSMakeSafeSlashes theXMLfile 
	
	
	-- Sync that file from Perforce 
	try 
	(
		depotPath = gRsPerforce.local2depot theXMLfile 
		gRsPerforce.p4.run "sync" #(depotPath) silent:true
	)
	catch(print "Couldnt sync the XML file")
	 

	-- Initialise the XML file for processing using Xpath
	ExpClass = dotNetClass "System.Xml.XPath.XPathExpression"
	stream = dotNetObject "System.IO.StreamReader" theXMLfile
	xmldoc = dotNetObject "System.Xml.XmlDocument"
	xmldoc.load stream
	xmlroot = xmldoc.documentElement
	 
	
	searchstring = "//peds/boneids/param"
	nodelist = xmlroot.Selectnodes (searchstring)
	nodelist.count 

	
	-- Make sure the predefined arrays are empty
	boneTagArray =#()
	BoneNameArray=#()
	
	for nlindex = 0 to (nodelist.count-1)  do
	(
		thenode = nodelist.item[nlindex]
				   
		innerSearchstring = "@name"
		innernodelist = thenode.Selectnodes (innerSearchstring)
		innernode = innernodelist.itemof[0]
		innernodeNameValue =  innernode.value
		
		innerSearchstring = "@id"
		innernodelist = thenode.Selectnodes (innerSearchstring)
		innernode = innernodelist.itemof[0]
		innernodeIDValue =  innernode.value
		
		append BoneNameArray innernodeNameValue
		append boneTagArray innernodeIDValue	
	)  


	print ("Mapping Arrays populated using "+mappingXmlFile+".")
)*/




-- Given a bone name string, perform a lookup to find the bonetag.
-- This lets us assign sensible project specific bone tags
fn findBoneTag bonename = (

	foundtag ="UNKNOWN" -- Set the default bonetag to be unknown. This is useful for bug tracking
	
	for bonecount = 1 to boneTagArray.count do (
		if boneNameArray[bonecount] == bonename then foundtag=boneTagArray[bonecount]
	)	
	
	foundtag -- return the tag.
)	


-- Function to test if an object is skinned and return true or false
fn isMeshSkinned MyObject = 
(
	isSkinned = undefined
	
	if MyObject.modifiers[#Skin] != undefined do
	(
		isSkinned = true
	)
		
	if MyObject.modifiers[#Skin] == undefined do
	(
		isSkinned = false
	)
		
	return isSkinned
)


-- Generates a Mover-Axis geometry-object, 
global gRsMoverAxisMesh = undefined
fn RsCreateMoverAxisMesh = 
(
	-- Generate mesh:
	if (gRsMoverAxisMesh == undefined) do 
	(
		local meshFilename = (RsConfigGetWildWestDir() + "assets/mesh_moverAxis.txt")
		local newMesh = (createInstance Editable_mesh).Mesh
		
		-- Load model-data
		local dataFile = openFile meshFilename
		local dataList = #()
		while not eof dataFile do 
		(
			skipToNextLine dataFile
			append dataList (execute (readLine dataFile))
		)
		close dataFile
		
		local vp = dataList[1]
		local fl = dataList[2]
		local fs = dataList[3]
		local fe = dataList[4]
		
		-- Create mesh for buildMesh
		setmesh newMesh vertices:vp faces:fl
		
		-- Apply additional face data
		for i = 1 to fs.count do setFaceSmoothGroup newMesh i fs[i]
		for i = 1 to fe.count do (for j = 1 to 3 do (setEdgeVis newMesh i j fe[i][j]))
			
		gRsMoverAxisMesh = newMesh
	)
	
	local newObj = Editable_mesh name:(uniqueName "MoverAxis")
	newObj.mesh = gRsMoverAxisMesh
	convertToPoly newObj
	
	-- Set appropriate attribute values for object:
	setAttr newObj (GetAttrIndex "Gta Object" "Dont Export") True
	setAttr newObj (GetAttrIndex "Gta Object" "Dont Add To IPL") True
	
	return newObj
)

--************************************************************************************************************************************************
-- Build a root system for a selected mesh
-- 	transformMaster: the object we take the transform information from
-- 	fn buildRigRootSystem transformMaster =
-- 	(
-- 		local masterName = transformMaster.name
-- 		
-- 		local theDummyName = ("Dummy_" + masterName)
-- 		local theRootName = ("Root_" + masterName)
-- 		local theMainBoneName = ("Main_" + masterName)
-- 		local theMoverName = ("Mover_" + masterName)
-- 		
-- 		local buildAtPos = transformMaster.pos
-- 		
-- 		-- Create a Root bone
-- 		local theRoot =  buildPointHelper theRootname buildatPos 0.1 (color 255 128 0)
-- 		theRoot.transform = transformMaster.transform
-- 		theRoot.cross = off
-- 		theRoot.axistripod = off
-- 		theRoot.Box = on
-- 		theRoot.centermarker = on
-- 		
-- 		-- Create a Main bone
-- 		local theMainBone =  buildPointHelper theMainBoneName buildatPos 0.4 (color 255 128 255)
-- 		theMainBone.transform = transformMaster.transform

-- 		-- Create a dummy object
-- 		local thedummy = buildDummyHelper theDummyname buildatPos  0.05
-- 		theDummy.transform = transformMaster.transform
-- 		
-- 		-- Get the mover into the scene
-- 		local theMover = RsCreateMoverAxisMesh()
-- 		themover.name = theMoverName
-- 		theMover.transform = transformMaster.transform
-- 		
-- 		-- Set up hierarchy:
-- 		theMainBone.parent = theRoot
-- 		theRoot.parent = theMover
-- 		theMover.parent = theDummy
-- 		
-- 		local builtBones = #(theRoot, theMainBone)
-- 		local builtHelpers = #(theDummy, theMover)
-- 		
-- 		return #(builtBones, builtHelpers)
-- 	)--end buildRigRootSystem



--************************************************************************************************************************************************
--find out a bone node from the bone name in the skin modifier
fn getBoneFromSkin theSkin boneID=
--function from http://forums.cgsociety.org/showpost.php?p=5949761&postcount=2
--theSkin = skinned mesh and modifier
--boneID = boneID
(
	SetCommandPanelTaskMode #Modify
	local boneArray=for o in objects where (refs.dependencyLoopTest theSkin o) collect o
	local boneName=(skinOps.GetBoneName theSkin boneID 1)
	local notFound=true
	local i=0
	while notFound and i<boneArray.count do
	(
		i+=1
		if boneArray[i].name==boneName then notFound=false
	)
	if notFound then undefined else boneArray[i]
)--end getBoneFromSkin



--************************************************************************************************************************************************
fn outputBonesData geo output_Name = 
(
	max modify mode
-- 	Geo = selection

	local boneList = #()
	
	skinMod = geo.modifiers[#Skin]
	modPanel.setCurrentObject skinMod
	totalSkinModBones = skinOps.getNumberBones skinMod

		if totalSkinModBones > 0 then
		(	
			if output_name != undefined then 
			(
				output_file = createfile output_name		

				for i = 1 to totalSkinModBones do
				(
					thebonename = skinOps.getBoneName skinMod  i 1
					append boneList theBoneName
					format ((theBoneName as string)+"\n") to:output_file
				)
				
				close output_file
			)--end if
		)--end if
)

--************************************************************************************************************************************************
FN outputSkinningData geo =
(
	thisSkin = geo.modifiers[#Skin]
	if thisSkin != undefined do
	(
		modPanel.setCurrentObject thisSkin

		thisSkinFolder = "c:\\skins\\"
		thisSkinSubFolder = (filterstring maxfilename ".")
		thisSkinSubFolder = (thisSkinSubFolder[1]+"\\")
		makeDir (thisSkinFolder+thisSkinSubFolder)
		max modify mode
		select geo
		skinFileName = (thisSkinFolder+thisSkinSubFolder+geo.name+".env")
		--now we'll try and delete the existing env file first
		skinFiles = getFiles (thisSkinFolder+thisSkinSubFolder+"*.env")
		for i = skinFiles.count to 1 by -1 do 
		(
			if skinFiles[i] == skinFileName do
			(
				--ok we delete the existing file
				deleteFile skinFiles[i]
			)
		)

		modPanel.setCurrentObject thisSkin
		skinOps.saveEnvelope thisSkin skinFileName
		output_name = ("c:/skins/"+thisSkinSubFolder+geo.name+".bon")
		outputBonesData geo output_name 
		print ("Bone data output for "+geo.name+". Saved in "+output_Name)
		print ("Skin data output for "+geo.name+". Saved in "+(thisSkinFolder+thisSkinSubFolder+geo.name+".env"))
	)
)

--************************************************************************************************************************************************
fn inputBonesData geo input_name = 
(
	if geo.modifiers[#Skin] != undefined do
	(
		skinMod = geo.modifiers[#Skin]

		boneList = #() --reinitialise to empty
		
		if input_name != undefined then
		(
			f = openfile input_name
			inputData = #() -- define as array
			
			while not eof f do
			(
			append inputData (filterstring (readLine f) ",")
			)
			close f

			for i in inputData do --read in all the bone name data to an array
			(
				currBonename = (i as string)
				currBoneLength = currBonename.count
				currBone = ((substring currBonename 4 (currBonelength - 5)))
					
					currentBone = getNodeByName currBone
					if currentBone != undefined then	
					(
						appendIfUnique boneList currentBone
					)
					else
					(
						print ("Couldn't find "+currBone+" in this scene.")
					)
			)
			
			select geo
			SetCommandPanelTaskMode mode:#modify			
			modPanel.setCurrentObject $.modifiers[#Skin]
			
			for i = 1 to boneList.count do --add the bones into the skin modifier
			(				
				boneToAdd = bonelist[i]
				
				boneUpdateInt = undefined
				if i != bonelist.count then
				(
					boneUpdateInt = 0
				)
				else
				(
					--ok we're at the count so we need to refresh
					boneUpdateInt = 1
				)
				
				if boneToAdd != undefined do
				(
					skinOps.addbone skinMod boneToAdd boneUpdateInt
				)
				
			)
		)
		print ("Loaded Bones:"+input_name+" on to "+geo.name)
	)
)

--************************************************************************************************************************************************
fn applySkinning geo envFile = 
(
	DialogMonitorOPS.RegisterNotification LSW_EnvelopeCallbackFunction ID:#ANoon_Envelopes
	DialogMonitorOPS.Enabled = true
	
	completeRedraw()
	setCommandPanelTaskMode #modify
	skinOps.loadEnvelope geo.modifiers[#Skin] envFile
	completeRedraw()

	DialogMonitorOPS.Enabled = false
	DialogMonitorOPS.UnRegisterNotification ID:#ANoon_Envelopes	
	
	
	print ("Loaded Skin: "+envFile+" onto "+geo.name)
)

--************************************************************************************************************************************************
fn inputSkinningData geo =
(
	thisSkinFolder = "c:\\skins"
	maxName = (filterString maxfileName ".")
	maxName = maxName[1]
	thisSkinSubFolder = (geo.name)
	
	slashChar = "\\"
	
	boneFileName = (thisSkinFolder+slashChar+maxName+slashChar+thisSkinSubFolder+".bon")
	skinFileName = (thisSkinFolder+slashChar+maxName+slashChar+thisSkinSubFolder+".env")
	
	bonFiles = getFiles (thisSkinFolder+slashChar+maxName+slashChar+"*.bon")
	skinFiles = getFiles (thisSkinFolder+slashChar+maxName+slashChar+"*.env")
	
	--first clear off existing mod
	if geo.modifiers[#Skin] != undefined do 
	(
		for i = geo.modifiers.count to 1 by -1 do
		(
			if classOf geo.modifiers[i] as string == "Skin" do 
			(
				deleteModifier geo geo.modifiers[i]
			)
		)
	)
	
	--now add a new skin modifier
	addModifier geo (Skin ())
	geo.modifiers[#Skin].bone_Limit = 4
	geo.modifiers[#Skin].showNoEnvelopes = on		
	
	--now we'll see if we can find the relevant bon file
	boneFile = undefined 
	for i = 1 to bonFiles.count do 
	(
		if bonFiles[i] == boneFileName do --ok inut the bone data
		(
			--print ("Found bone: "+boneFileName)
			boneFile = bonFiles[i]
			inputBonesData geo boneFile
		)
	)
	
	skinFile = undefined
	for i = 1 to skinFiles.count do --ok input the skin data
	(
		if skinFiles[i] == skinFileName do 
		(
			--print ("Found skin: "+skinFileName)
			skinFile = skinFiles[i]
			applySkinning geo skinFile
		)
	)	
)

-- Function to dump the skin data to disk
-- Takes an object and the collected skin data
fn ST_output_skin_data theMeshObject skinnedVertListData skinDataFileName =
(

	output_file = createfile skinDataFileName		
	
	for vertEntryIndex = 1 to skinnedVertListData.count do 
	(	
		outputLine = skinnedVertListData[vertEntryIndex]
		format ((outputLine as string)+ "\n") to:output_file
	)
	close output_file
	
	format ("Skinning output to "+skinDataFileName+" "+"\n")
)




-- Load data from ASCII file into a data structure
fn ST_input_skin_data theMeshObject skinDataFileName =
(
	
	-- Create empty array to hold the incoming data
	local skinnedVertListData = #()
	
	--Does the file exist?
	skinFileExists = doesFileExist skinDataFileName 
	
	if skinFileExists == true then
	(
		theFilestream = openfile skinDataFileName 
		while not eof theFilestream do 
		(	
			append skinnedVertListData (readValue theFilestream) 
-- 			append skinnedVertListData (filterstring (readLine theFilestream) "\n")
-- 			append skinnedVertListData (filterstring (readValue theFilestream) "\n")
		)
		close theFilestream
	)
	
	else
	(
		theErrorMessage = "Could not find a saved skin data for object:" + theObject.name
		messagebox theErrorMessage
	)
	
	format ("Skin data loaded into memory..."+"\n")
	skinnedVertListData -- return the loaded data	
)




-- Get the skin weights from an object and store then in an array
fn ST_get_skin_weights theMeshObject  =
(
	-- Create array to store the data
	local skinnedVertListData = #()
	
	-- Verify that the object has a skin modifier applied
	if theMeshObject.modifiers[#Skin] != undefined then 
	(
		-- Store the skin modifier in a varaible for ease of access
		local theObjectSkinModifer = theMeshObject.modifiers[#skin]
		max modify mode -- I need to have the modifier panel open ???
		modPanel.setCurrentObject theObjectSkinModifer
		local numObjectVerts = skinOps.getNumberVertices theObjectSkinModifer 
		
		-- Are Verts selected?
		-- Loop through all the verts and see if they are selected
		local selectedSkinVerts=#()
		for vertIndex = 1 to numObjectVerts do 
		(
			if (skinops.isVertexSelected theObjectSkinModifer vertIndex  == 1) then 
			(
				append selectedSkinVerts vertIndex 
			)
		)	

		-- At this stage we either have a list of selected verts, or just a skin modifier on the object
		-- If no verts are selected then grab all the verts
		if selectedSkinVerts.count == 0 then
		(
			for vertIndex = 1 to numObjectVerts do append selectedSkinVerts vertIndex 
		)
		
		
		-- Go through the vert list and grab the weights for those bone indexes
		for vertIndex = 1 to selectedSkinVerts.count do 
		(
			theSkinnedVert = selectedSkinVerts[vertIndex]
			-- How many bones is this vert skinned to?
			numberWeights = skinOps.getVertexWeightCount theObjectSkinModifer theSkinnedVert 
			
			-- Create an array to hold the vertindex and then an array of weights
			vertSkinContainer = #(theSkinnedVert)
			vertSkinData = #()
			
			-- For each bone in the weight list, grab the weight data
			-- Get the name of the bone too, useful for debugging
			for weightIndex = 1 to numberWeights do
			(
				boneID = skinOps.getVertexWeightBoneId theObjectSkinModifer theSkinnedVert weightIndex 
				boneName = skinOps.GetBoneName theObjectSkinModifer boneID 1
				boneWeight = skinOps.getVertexWeight theObjectSkinModifer theSkinnedVert weightIndex

				-- Store this data
				append vertSkinData #(boneName, boneWeight)
			) -- End bone loop
			
			-- Append the weight data to the vertex index, giving a 2 index array
			append vertSkinContainer vertSkinData
			
			-- Store this vert data with all the other verts
			append skinnedVertListData vertSkinContainer
		) -- End vertex loop
		
		
	)
	
	
	
	-- Object doesn't have a skin modifier
	else
	(
		theErrorMessage = "Could not find a skin modifier on object:" + theObject.name
		messagebox theErrorMessage
	)
			

	format ("Skinning array generated..."+"\n")
	skinnedVertListData -- Return the data structure

)


-- Take a skinned object and apply skin data
-- Needs a skinned mesh and a skin weight file
fn ST_apply_skin_weights theMeshObject skinDataFileName =
(
	
-- ADDED BY MATT 	
	local skinnedVertListData = ST_input_skin_data theMeshObject skinDataFileName
	
	local vertsToSelect = #()
	
	vertC = 0
	for i = 1 to skinnedVertListData.count do 
	(
		--print ("Storing "+(skinnedVertListData[i][1] as string))
		vertC = vertC + 1
		append vertsToSelect skinnedVertListData[i][1]
	)	
	
	format ("Stored a total of "+(vertC as string)+" verts."+"\n")
	
--END ADDED BY MATT
	
	-- Verify that the object has a skin modifier applied
	if theMeshObject.modifiers[#Skin] != undefined then 
	(
		-- Store the skin modifier in a varaible for ease of access
		local theObjectSkinModifer = theMeshObject.modifiers[#skin]
		max modify mode -- I need to have the modifier panel open ???
		modPanel.setCurrentObject theObjectSkinModifer
		local numObjectVerts = skinOps.getNumberVertices theObjectSkinModifer 
		
		--now select any verts necessary
		skinOps.SelectVertices theObjectSkinModifer vertsToSelect
		
		-- Are Verts selected?
		-- Loop through all the verts and see if they are selected
		local selectedSkinVerts=#()
		for vertIndex = 1 to numObjectVerts do 
		(
			if (skinops.isVertexSelected theObjectSkinModifer vertIndex  == 1) then 
			(
				append selectedSkinVerts vertIndex 
			)
		)	

		-- At this stage we either have a list of selected verts, or just a skin modifier on the object
		-- If no verts are selected then grab all the verts
		if selectedSkinVerts.count == 0 then
		(
			for vertIndex = 1 to numObjectVerts do append selectedSkinVerts vertIndex 
		)
		
		
		-- To make searching easier, make a 1d copy of the input data containing just the vert index
		simpleskinnedVertListData = #()
		for b = 1 to skinnedVertListData.count do (append simpleskinnedVertListData skinnedVertListData[b][1])			
	
		--now store all bones in the skin mod in order of index for matchign to later
		skinModBones = #(--store a list of all the bones in the skin modifier
			) 
			
		noBones = skinOps.GetNumberBones theObjectSkinModifer
		for bon = 1 to noBones do 
		(
			boneName = skinOps.getBoneName theObjectSkinModifer bon 1
			
			append skinModBones boneName
			--format ("boneName "+(boneName)+" id: "+(bon as string)+"\n")
		)
		
		-- Go through the vert list and apply the weights for those bone indexes
		-- This data comes from the input array
		for vertIndex = 1 to selectedSkinVerts.count do 
		(
			--format ("Skinning vert "+(selectedSkinVerts[vertIndex] as string)+"\n")			
			theVertToWeight = selectedSkinVerts[vertIndex]
			
			-- Find that vert in the saved data
			matchPos = findItem simpleskinnedVertListData theVertToWeight
			inputWeights = skinnedVertListData[matchPos][2]
			
			local BoneArray = #()
			local WeightArray = #()
				

			for incomingBoneIndex = 1 to inputWeights.count do
			(
				boneName =  inputWeights[incomingBoneIndex][1]
				--format ("boneName: "+(boneName as string)+"\n")
					
				
				boneWeight =  inputWeights[incomingBoneIndex][2]
				--format ("boneWeight: "+(boneWeight as string)+"\n")
					
				-- Do the lookup of the incoming bone name to the current name here to get the correct skin modifier index
				boneID = undefined
				--now we need to find the matching boneName in the skinModBonesArray and also get it's index
				for bon = 1 to skinModBones.count do 
				(
					if skinModBones[bon] == boneName do 
					(
						boneID = bon
					)
				)
					
				append BoneArray boneID
				append WeightArray boneWeight
			)	

			-- apply the weights
			
			--format ("vertIndex: "+(vertIndex as string)+"\n")
			--format ("theVertToWeight: "+(theVertToWeight as string)+"\n")
			--format ("boneArray: "+(BoneArray as string)+"\n")
			--format ("weightArray: "+(weightArray as string)+"\n")
		
					
			skinOps.ReplaceVertexWeights theObjectSkinModifer theVertToWeight BoneArray WeightArray
		) -- End vertex loop
		
		
	)
	
	
	
	-- Object doesn't have a skin modifier
	else
	(
		theErrorMessage = "Could not find a skin modifier on object:" + theObject.name
		messagebox theErrorMessage
	)
			
	
	format ("Skin data loaded onto mesh"+"\n")
	
)	






-- Swap the bones in a skin weight list
-- Works on a vert selection
fn ST_swap_skin_weights theMeshObject copyBoneName pasteBoneName =
(
	-- Add error checking to make sure there are selected verts
	-- Also check that there are not too many verts being pasted, that probably an error
)	



-- Mirror the skin weights
fn ST_mirror_skin_weights theMeshObject  =
(
	-- Add error checking to make sure there are selected verts
	-- Also check that there are not too many verts being pasted, that probably an error
)


-- Returns skin-modifier, if used on obj:
fn RsGetSkinModifier obj = 
(
	local skinMod = undefined
	
	for thisMod in obj.modifiers while (skinMod == undefined) do 
	(
		if (isKindOf thisMod skin) do 
		(
			skinMod = thisMod
		)
	)
	
	return skinMod
)
