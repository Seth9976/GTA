
-- RSV_CoverLineUitls.ms
--
-- Used for general functions involving CoverLines.
-- Copyright Rockstar Games, 2009
-- by Dustin Sutherland

-- Inlcuded for the ability to change cover normal directions.
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\Utils\\RSV_BuildArrowMesh.ms");



global g_HeightMeshMaterial = undefined;

function RSCL_GetSideAKey=
(
	return "SideA"
)

function RSCL_GetSideBKey=
(
	return "SideB"
)

function RSCL_GetBothSideKey=
(
	return "Both"
)

function HasCustomAttribute obj attributeName=
(
	local returnVal = false;
	if obj != undefined then
	(
		attributeCount = custAttributes.count obj

		for i = 1 to attributeCount do
		(
			local theName = (custAttributes.get obj i).name;
			
			if theName == attributeName then
			(
				returnVal = true;
			)
		)
	)
	returnVal;
)

-- Purpose: Auto Generate all the normals for a spline based on the first line.
-- Params:  Nothing, is done based on the current Cover_line
-- Returns: n/a
function AutoGenerateCoverLineNormals coverLine =
(
	local returnVal = false;

	if classOf (coverLine) == Cover_Line then
	(
		-- Dot Prod both the line vector and the normal. If the angle is negative
		PointA = Cover_Line.GetKnot coverLine 1
		PointB = Cover_Line.GetKnot coverLine 2

		initialEdgeVector = PointB - PointA
		normInitEdgeVector = normalize initialEdgeVector

		lineNormal = Cover_Line.GetEdgeNormal coverLine 1
		
		-- Get the crossproduct vector from straight up and the line vector to get the left side normal of the edge
		straightUpVector = [0,0,1]
		testVector = cross straightUpVector normInitEdgeVector
		testVector = normalize testVector

		-- Dot the testVector with the first manually assigned vector to compare. If the dot result is negative then,
		-- the normal is on the right side of the line.
		initialDotValue = dot lineNormal testVector
		
		-- Go through all the remaining edges in the spline.
		splineEdgeCount = Cover_Line.GetEdgeCount coverLine
		for i = 2 to splineEdgeCount do
		(
			-- If it's the last Spline and it's closed then the last edge is indicated by the the last
			-- and first knot in the spline.

			if (i == splineEdgeCount) and (Cover_Line.IsClosed coverLine) then
			(
				PointA = Cover_Line.GetKnot coverLine i
				PointB = Cover_Line.GetKnot coverLine 1
			)
			else
			(
				PointA = Cover_Line.GetKnot coverLine i
				PointB = Cover_Line.GetKnot coverLine (i+1)
			)


			
			initialEdgeVector = PointB - PointA
			normInitEdgeVector = normalize initialEdgeVector

			tempNormal = cross straightUpVector normInitEdgeVector
			tempNormal = normalize tempNormal

			-- If the normal is on the right side, just invert the normal to create the negate vector.
			if (initialDotValue) < 0 then
			(
				tempNormal = -tempNormal
			)

			Cover_Line.SetEdgeNormal coverLine i tempNormal
		)

		returnVal = true;
	)
	returnVal;
)

-- Purpose: Auto Generate all the normals for a spline based on the first line.
-- Params:  Nothing, is done based on the current Cover_line
-- Returns: n/a
function AutoGenerateGrabLineNormals coverLine =
(
	local returnVal = false;

	if classOf (coverLine) == GrabSpline then
	(
		-- Dot Prod both the line vector and the normal. If the angle is negative
		PointA = GrabSpline.GetKnot coverLine 1
		PointB = GrabSpline.GetKnot coverLine 2

		initialEdgeVector = PointB - PointA
		normInitEdgeVector = normalize initialEdgeVector

		lineNormal = GrabSpline.GetNormal coverLine 1
		
		-- Get the crossproduct vector from straight up and the line vector to get the left side normal of the edge
		straightUpVector = [0,0,1]
		testVector = cross straightUpVector normInitEdgeVector
		testVector = normalize testVector

		-- Dot the testVector with the first manually assigned vector to compare. If the dot result is negative then,
		-- the normal is on the right side of the line.
		initialDotValue = dot lineNormal testVector
		
		-- Go through all the remaining edges in the spline.
		splineEdgeCount = GrabSpline.GetEdgeCount coverLine
		for i = 2 to splineEdgeCount do
		(
			-- If it's the last Spline and it's closed then the last edge is indicated by the the last
			-- and first knot in the spline.

			if (i == splineEdgeCount) and ( GrabSpline.IsClosed coverLine ) then
			(
				PointA = GrabSpline.GetKnot coverLine i
				PointB = GrabSpline.GetKnot coverLine 1
			)
			else
			(
				PointA = GrabSpline.GetKnot coverLine i
				PointB = GrabSpline.GetKnot coverLine (i+1)
			)


			
			initialEdgeVector = PointB - PointA
			normInitEdgeVector = normalize initialEdgeVector

			tempNormal = cross straightUpVector normInitEdgeVector
			tempNormal = normalize tempNormal

			-- If the normal is on the right side, just invert the normal to create the negate vector.
			if (initialDotValue) < 0 then
			(
				tempNormal = -tempNormal
			)

			GrabSpline.SetNormal coverLine i tempNormal
		)
		returnVal = true;
	)
	
	returnVal;
)

--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==
-- PURPOSE:	Function to Initialize a CoverLine.
-- PARAMS:	<obj>	The line to init.
-- RETURNS:	True on Sucess, False on Failure.
fn InitializeCoverLine obj=
(
	-- Check if we care about this object.
	if classOf ( obj ) == Cover_line then
	(
		-- Check to see if it's already initialized.
		if ( not Cover_Line.CoverDataIsInitialized obj ) then
		(
			Cover_Line.InitCoverLine ( obj );

			local firstKnot = Cover_Line.GetKnot obj 1
			local secondKnot = Cover_Line.GetKnot obj 2

			local normVector = [0,0,1]
			local axisRotVec = (secondKnot - firstKnot)
			axisRotVec = normalize axisRotVec 
			normVector = cross axisRotVec normVector
			normVector = normalize normVector 

			Cover_Line.SetEdgeNormal obj 1 normVector

			AutoGenerateCoverLineNormals ( obj );
		)
	)

	true;
)

fn InitializeGrabline obj=
(
	local returnVal = false;
	if classOf( obj ) == GrabSpline then
	(
		GrabSpline.InitLine ( obj );

		local firstKnot = GrabSpline.GetKnot obj 1
		local secondKnot = GrabSpline.GetKnot obj 2

		local normVector = [0,0,1]
		local axisRotVec = (secondKnot - firstKnot)
		axisRotVec = normalize axisRotVec 
		normVector = cross axisRotVec normVector
		normVector = normalize normVector 

		GrabSpline.SetNormal obj 1 normVector

		AutoGenerateGrabLineNormals ( obj );
		returnVal = true;
	)

	returnVal;
)

--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==
-- PURPOSE:	Recursively looks through an objects parents to find a cover_line and will return that.
-- PARAMS:	<obj>	The object to test.
-- RETURNS:	The cover_line it has found or undefined if it can't find one.
fn FindCoverLineInParents obj=
(
	local returnVal = undefined;

	if ( obj == undefined ) or ( classOf ( obj ) == Cover_line ) then
	(
		returnVal = obj;
	)
	else
	(
		returnVal = FindCoverLineInParents ( obj.parent );
	)

	returnVal;
)

fn FindGrabLineInParents obj=
(
	local returnVal = undefined;

	if ( obj == undefined ) or ( classOf ( obj ) == GrabSpline ) then
	(
		returnVal = obj;
	)
	else
	(
		returnVal = FindGrabLineInParents( obj.parent );
	)

	returnVal;
)


fn IsTempCoverHeightMesh obj=
(
	local returnVal = HasCustomAttribute ( obj ) ( CoverMeshIndexATTR.name );
	returnVal;	
)

fn IsTempCoverLineArrowMesh obj=
(
	local returnVal = HasCustomAttribute ( obj ) ( Cover_LineNormalMeshATTR.name );
	returnVal;

)

fn IsTempCoverObject obj=
(
	local returnVal = ( IsTempCoverHeightMesh ( obj ) ) or ( IsTempCoverLineArrowMesh ( obj ) );
	returnVal;
)

function FindChildHeightMesh coverLine index =
(
	local findChildStart = timestamp()
	local returnVal = undefined;

	if classOf ( coverLine ) == Cover_Line then
	(
		local i = 1;

		while ( i <= coverLine.children.count ) and ( returnVal == undefined ) do
		(
			if IsTempCoverHeightMesh ( coverLine.children[i] ) then
			(
				if coverLine.children[i].MeshIndex == index then
				(
					returnVal = coverLine.children[i];
				)
			)
			i = i + 1;
		)

	)
	
	local findChildEnd = timestamp()
	--format "Find Child took % milliseconds\n" (findChildEnd - findChildStart)
	returnVal;
)

--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==
-- PURPOSE:	Looks at the current selection for a coverline and will return the first one it finds. If there is no instance of a cover_line in the selection, 
--			it will check all the parents of all the objects to find one.
-- PARAMS:	None.
-- RETURNS:	Undefined if no object is found, or the object.
fn GetCoverLineObjectFromSelection=
(
	-- check if any objects in the selection are coverlines.
	for obj in selection do
	(
		if classOf ( obj ) == Cover_Line then
		(
			-- Return the first one it finds in the array of coverlines.
			return obj;
		)
	)

	-- If it can't find one in the current selection, it should go through all the parents of the objects in the selection until it finds something.
	for obj in selection do
	(
		local currentLine = FindCoverLineInParents ( obj );
		if currentLine != undefined then
		(
			return currentLine;
		)
	)

	return undefined;
)

--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==
-- PURPOSE:	Will destroy the cover height meshes associated with the cover line.
-- PARAMS:	<obj	The Line to generate cover Height meshes for.
-- RETURNS:	True on Success, False on failure.
function DeleteLineHeightMeshes obj=
(
	--format "DeleteLineHeightMeshes is being Called\n"
	if obj != undefined then
	(
		if ( classOf ( obj ) == Cover_line ) then
		(
			for child in obj.children do
			(
				if IsTempCoverHeightMesh ( child ) then
				(
					try
					(
						delete child
					)
					catch 
					(
						format "Error: Failed to Delete Line Height Mesh!\n"
					)
				)
			)
		)
	)

	true;
)

--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==
-- PURPOSE:	Will destroy the cover height meshes associated with the cover line.
-- PARAMS:	<obj	The Line to generate cover Height meshes for.
-- RETURNS:	True on Success, False on failure.
function DeleteNormalMeshes obj=
(
	if obj != undefined then
	(
		if ( classOf ( obj ) == Cover_line ) or ( classOf ( obj ) == GrabSpline )  then
		(
			for child in obj.children do
			(
				if IsTempCoverLineArrowMesh ( child ) then
				(
					try
					(
						delete child
					)
					catch 
					(
						format "Error: Failed to Delete Arrow Mesh!\n"
					)

				)
			)
		)
	)

	true;
)
--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==
-- PURPOSE:	Will Generate Normal Meshes for each segment.
-- PARAMS:	<coverLine>	The line to add coverlines to.
-- RETURNS:	True on Success, False on failure.
function DrawCoverLineNormalMeshes coverLine angularThreshold: =
(
	if ( classOf ( coverLine ) == Cover_Line ) or ( classOf ( coverLine ) == GrabSpline ) then
	(

		local isGrabSpline = (classOf ( coverLine ) == GrabSpline );

		DeleteNormalMeshes coverLine;

		if ( angularThreshold != unsupplied ) then
		(
			local dotResult = dot ( coverLine.transform[3] ) ( [0,0,1] );
			local angularDifference = acos ( dotResult );

			if ( abs(angularDifference) >= abs(angularThreshold) ) then
			(
				return false;
			)

		)

		if isGrabSpline then
		(
			splineEdgeCount = GrabSpline.GetEdgeCount coverLine
		)
		else
		(
			splineEdgeCount = Cover_Line.GetEdgeCount coverLine
		)

		for i = 1 to splineEdgeCount do
		(

			if isGrabSpline then
				currentNormal = GrabSpline.GetNormal coverLine i
			else
				currentNormal = Cover_line.GetEdgeNormal coverLine i
			
			local bLineIsClosed = false;
			if isGrabSpline then
			(
				bLineIsClosed = GrabSpline.IsClosed  ( coverLine );
			)
			else
			(
				bLineIsClosed = Cover_Line.IsClosed  ( coverLine );
			)

			-- if the current vector is zero... Who gives a darn.
			if( ( length ( currentNormal )) == 0 ) then
				continue
			
			if (i == splineEdgeCount) and  (bLineIsClosed) then
			(
				if isGrabSpline then
				(
					PointA = GrabSpline.GetKnot coverLine i
					PointB = GrabSpline.GetKnot coverLine 1
				)
				else
				(
					PointA = Cover_line.GetKnot coverLine i
					PointB = Cover_line.GetKnot coverLine 1
				)
			)
			else
			(
				if isGrabSpline then
				(
					PointA = GrabSpline.GetKnot coverLine i
					PointB = GrabSpline.GetKnot coverLine (i + 1)
				)
				else
				(
					PointA = Cover_line.GetKnot coverLine i
					PointB = Cover_line.GetKnot coverLine (i + 1)
				)
			)

			-- Take the Vector from i to i-1, half it and then add it to i-1
			splineMidPoint = ((PointB - PointA)/2)+ PointA
			
			theArrow = BuildArrowMesh ( splineMidPoint * coverLine.transform  ) ( currentNormal *  coverLine.transform.rotation );

			if theArrow != undefined then
			(
				local newName = "TEMP_" + coverLine.name + "_NORM_" + ( i as string );
				theArrow.name = newName;
				theArrow.parent = coverLine;
				
				if ( isGrabSpline ) then
				(
					theArrow.wirecolor = yellow;
				)

				local attempts = 0;
				local MAX_ATTEMPTS = 10;
				local bUnderMaxAttempts = true;

				while( not ( IsTempCoverLineArrowMesh ( theArrow ) ) ) and bUnderMaxAttempts do
				(
					if (attempts > 1 )then
					(
						print "Took Multiple attempts to attach an attribute definition!"
					)

					if ( attempts > MAX_ATTEMPTS ) then
					(
						bUnderMaxAttempts
					)
					custAttributes.add theArrow Cover_LineNormalMeshATTR #unique
					attempts = attempts + 1;
				)
				

				if (  IsTempCoverLineArrowMesh ( theArrow )  ) then
				(
					theArrow.KnotIndex = i
					theArrow.ParentCoverLine = coverLine;
					layer = layermanager.getLayerFromName "TempCoverNormalMesh"
					if layer == undefined then
					(
						layer = LayerManager.newLayerFromName "TempCoverNormalMesh"
					)
					layer.addnode theArrow;
				)

			)
			else
			(
				format "Warning: Failed to Build Arrow Mesh!\n"
			)
		)
	)

	return true;
)

--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==
-- PURPOSE:	Will Generate a mesh for every edge, which will represent the height of the cover.
-- PARAMS:	currentCoverLine	The Line to generate cover Height meshes for.
-- RETURNS:	True on Success, False on failure.
function GenerateCoverHeightMeshes currentCoverLine ignoreInvalidFlag angularThreshold: =
(
	gc();
	local theStartTime = timeStamp();

	--local currentCoverLine = GetCoverLineObjectFromSelection();
	if ( currentCoverLine == undefined ) then
	(
		format "Error: GenerateCoverHeightMeshes() - Failed to get cover_line from active selection!\n"
		return false;
	)

	if ( classOf ( currentCoverLine ) != Cover_line ) then
	(
		format "Error: GenerateCoverHeightMeshes() - Failed to create cover meshes on a non cover object!\n"
		return false;
	)

	if ( angularThreshold != unsupplied ) then
	(
		local dotResult = dot ( currentCoverLine.transform[3] ) ( [0,0,1] );
		local angularDifference = acos ( dotResult );

		if ( abs(angularDifference) >= abs(angularThreshold) ) then
		(
			return false;
		)

	)

	if ( ignoreInvalidFlag ) then
	(
		DeleteLineHeightMeshes ( currentCoverLine );
	)

	---------------------------
	-- 1. Create Height Mesh
	---------------------------
	-- For all edges in the spline create a quad with two verts that are the same as the edge and two that are the same xy, but with the z + the height.

	--create an array of verts for the current edge
	currentEdgeVerts = #()

	knotCount = Cover_line.GetKnotCount currentCoverLine
	currentCoverLine.wirecolor = blue

	-- Put every object created in there just to be sure.
	-- Also append all the objects to the array we have 

	splineEdgeCount = Cover_Line.GetEdgeCount currentCoverLine
	local StartTime = 0; 
	local EndTime = 0;

	for i = 1 to splineEdgeCount do
	(
		
		--format "Endtime = %\n" EndTime
		if EndTime < 0 then
		(
			EndTime = timeStamp();
			--format "Broke Early, One Loop Iteration took % milliseconds\n" (EndTime - StartTime)
			--format "==========================================\n"
		)
		--format "START LOOP!\n"
		StartTime = timeStamp();

		local currentMesh = undefined;
		local shouldContinue = true;
		if not ( ignoreInvalidFlag ) then
		(

			currentMesh = FindChildHeightMesh currentCoverLine i

			if not currentMesh.INVALID then
			(
				EndTime = -30;
--				continue;
				shouldContinue = false;
			)
			-- delete currentMesh;
		)
		
		if( shouldContinue ) then
		(
			currentNormal = Cover_line.GetEdgeNormal currentCoverLine i

			if (i == splineEdgeCount) and (Cover_Line.IsClosed currentCoverLine) then
			(
				PointA = Cover_line.GetKnot currentCoverLine i
				PointB = Cover_line.GetKnot currentCoverLine 1
			)
			else
			(
				PointA = Cover_line.GetKnot currentCoverLine i
				PointB = Cover_line.GetKnot currentCoverLine (i + 1)
			)

			PointAHeight = Cover_line.GetEdgeHeight currentCoverLine i 1

			PointAHeightPoint = copy PointA
			PointAHeightPoint.z = PointAHeightPoint.z + PointAHeight

			PointBHeight = Cover_line.GetEdgeHeight currentCoverLine i 2
			PointBHeightPoint = copy PointB
			PointBHeightPoint.z = PointBHeightPoint.z + PointBHeight

			-- Create the Mesh here
			currentEdgeVerts[1] = PointA
			currentEdgeVerts[2] = PointB
			currentEdgeVerts[3] = PointAHeightPoint
			currentEdgeVerts[4] = PointBHeightPoint

			-- Move it a tiny bit forward, so we don't get that weird flickering
			LineNormal = Cover_Line.GetEdgeNormal (currentCoverLine) (i)
			for i = 1 to currentEdgeVerts.count do
			(
				currentEdgeVerts[i] = currentEdgeVerts[i] + (LineNormal* 0.01)
			)

			if( currentMesh != undefined ) then
			(
				local UpdateMeshStart = timeStamp();
				for i = 1 to currentEdgeVerts.count do
				(
					currentEdgeVerts[i] = currentEdgeVerts[i] * currentCoverLine.transform;
					setVert ( currentMesh ) ( i ) ( currentEdgeVerts[i] );
				)
				temp = currentMesh;
				update ( temp );
				local UpdateMeshEnd = timeStamp();
				--format "Updating Mesh took % milliseconds\n" (UpdateMeshEnd - UpdateMeshStart)
			)
			else
			(
				local CreateObjectTime = timeStamp();

				temp = mesh vertices:currentEdgeVerts faces:#([1,2,3],[2,4,3])		
				temp.transform = copy currentCoverLine.transform
			
				temp.wirecolor = green
			
				-- Stuff to make it look pretty.

				if g_HeightMeshMaterial == undefined then
				(
					g_HeightMeshMaterial = standardMaterial()
					g_HeightMeshMaterial.opacity = 40
					g_HeightMeshMaterial.opacityFallOff = 0.4
					g_HeightMeshMaterial.diffuse = green
					g_HeightMeshMaterial.opacityType = 2
				)
			
				temp.material = g_HeightMeshMaterial

				-- Add the Item to the temp layer so it can get purged in the case of weird tool errors.
				local layer = undefined
				layer = layermanager.getLayerFromName "TempCoverHeightMesh"
				if layer == undefined then
				(
					layer = LayerManager.newLayerFromName "TempCoverHeightMesh"
				)
				layer.addnode theArrow;
				
				-- Append Custom Attribute to cover object.
				
				-- Globally defined in "X:\tools\dcc\current\max2009\scripts\startup\Placement_Attributes.ms"

				custAttributes.add temp CoverMeshIndexATTR #unique
		
				temp.MeshIndex = i
				temp.ParentCoverLine = currentCoverLine;

				layer.addnode temp
				temp.parent = currentCoverLine;
				
				local newName = "TEMP_" + currentCoverLine.name + "_HEIGHTMESH_" + ( i as string );

				temp.name = newName;
				local FinishCreateObjectTime = timeStamp();
				--format "Object Creation took % milliseconds\n" (FinishCreateObjectTime - CreateObjectTime)
			)

			EndTime = timeStamp();
			--format "One Loop iteration took % milliseconds\n" (EndTime - StartTime)
			--format "==========================================\n"
		) -- if( shouldContinue ) then
		
	)

	local theEndTime = timeStamp();
	--format "GenerateCoverHeightMeshes took % milliseconds\n" (theEndTime - theStartTime)
)

fn FlipCoverLineNormals coverLine = 
(
	if ( ( classOf (coverLine) != Cover_Line ) and ( classOf (coverLine) != GrabSpline ) ) then
	(
		return false;
	)

	local bIsGrabSpline = ( classOf (coverLine) == GrabSpline );

	-- Go through all the remaining edges in the spline.
	if ( bIsGrabSpline ) then
	(
		splineEdgeCount = GrabSpline.GetEdgeCount coverLine
	)
	else
	(
		splineEdgeCount = Cover_Line.GetEdgeCount coverLine
	)


	for i = 1 to splineEdgeCount do
	(
		local lineNormal = undefined;
		if ( bIsGrabSpline ) then
		(
			lineNormal = GrabSpline.GetNormal coverLine i;
		)
		else
		(
			lineNormal = Cover_Line.GetEdgeNormal coverLine i;
		)

		if ( lineNormal != undefined ) then
		(
			lineNormal = -lineNormal

			if ( bIsGrabSpline ) then
			(
				GrabSpline.SetNormal coverLine i lineNormal
			)
			else
			(
				Cover_Line.SetEdgeNormal coverLine i lineNormal
			)
		)
	)
)



-- Purpose: Called when directly setting the cover heights.
function SetSelectedCoverHeights heightValue sideKey linkAdjacentHeights angularThreshold: =
(
	-- For every item in the selection Check if the mesh is a cover mesh
	-- If it is, set it's cover height.
	tempObj = undefined
	tempMeshIndex = undefined

	local	heightMeshList = #();
	local	coverEdgeList	= #();

	local	selectionList	= #();


	for obj in selection do 
	(
		if ( IsTempCoverHeightMesh ( obj ) ) then
		(
			-- Build a record of what mesh sections were selected so that we can rebuild the selection
			local temp = #();
			append temp obj.ParentCoverLine;
			append temp obj.MeshIndex;
			append selectionList temp;

			append ( heightMeshList ) ( obj );
		)
		if ( classOf ( obj ) == Cover_Line ) then
		(
			local temp = #();
			append temp obj;
			append temp -1;
			append selectionList temp;

			append ( coverEdgeList ) ( obj );
		)
	)

	local affectedObjectList = #();

	-- When we have meshes selected, the meshes are going to be deleted so we should just 
	local FullRebuildOfLineRequired = false;

	-- If there are height Meshes process only those parts.
	if heightMeshList.count > 0 then
	(
		for hMesh in heightMeshList do
		(
			local parentCoverLine = hMesh.ParentCoverLine;
			hMesh.INVALID = true;

			arrayIndex = findItem affectedObjectList parentCoverLine;
			if arrayIndex < 1 then
			(
				append affectedObjectList parentCoverLine;
			)
			-- The Heights will only be set based on the first item in the selection array.
			-- When multiple selection is occuring, it might not be 100% intuitive in how
			-- it functions.
			tempMeshIndex = hMesh.MeshIndex

			if ( sideKey == RSCL_GetSideAKey() ) or ( sideKey == RSCL_GetBothSideKey() ) then
			(
				Cover_Line.SetEdgeHeight parentCoverLine tempMeshIndex 1 heightValue
				local segmentCount = ( Cover_line.GetKnotCount ( parentCoverLine ) - 1 );
				if ( linkAdjacentHeights ) and (segmentCount > 1) then
				(
					-- If we're the first one in the line we actually need to change the last one in the line, in the event we are a closed spline.
					if( Cover_Line.IsClosed parentCoverLine ) and ( tempMeshIndex == 1 ) then
					(
						format "Dealing with Closed Splines.\n"
						Cover_Line.SetEdgeHeight parentCoverLine ( Cover_line.GetKnotCount ( parentCoverLine ) ) 2 heightValue
						local HeightMesh = FindChildHeightMesh parentCoverLine ( Cover_line.GetKnotCount ( parentCoverLine ) );
						HeightMesh.INVALID = true;
					)
					else
					(
						if tempMeshIndex > 1 then
						(
							Cover_Line.SetEdgeHeight parentCoverLine ( tempMeshIndex - 1 ) 2 heightValue
							local HeightMesh = FindChildHeightMesh parentCoverLine ( tempMeshIndex - 1 ) ;
							HeightMesh.INVALID = true;
						)
					)
				)
			)

			if sideKey == RSCL_GetSideBKey() or ( sideKey == RSCL_GetBothSideKey() ) then
			(
				Cover_Line.SetEdgeHeight parentCoverLine hMesh.MeshIndex 2 heightValue
				local segmentCount = ( Cover_line.GetKnotCount ( parentCoverLine ) - 1 );
				if ( linkAdjacentHeights ) and (segmentCount > 1) then
				(
					-- If we're the first one in the line we actually need to change the last one in the line, in the event we are a closed spline.
					if( Cover_Line.IsClosed parentCoverLine ) and ( tempMeshIndex == ( Cover_line.GetKnotCount ( parentCoverLine ) ) ) then
					(
						format "Dealing with Closed Splines.\n"
						Cover_Line.SetEdgeHeight parentCoverLine 1 1 heightValue
						local HeightMesh = FindChildHeightMesh parentCoverLine ( 1 )  ;
						HeightMesh.INVALID = true;
					)
					else
					(
						if tempMeshIndex < ( ( Cover_line.GetKnotCount ( parentCoverLine ) ) - 1 ) then
						(
							Cover_Line.SetEdgeHeight parentCoverLine ( tempMeshIndex + 1 ) 1 heightValue
							local HeightMesh = FindChildHeightMesh parentCoverLine ( tempMeshIndex + 1 )  ;
							HeightMesh.INVALID = true;
						)
					)
				)
			)
		)
	)
	else
	(

		for coverEdge in coverEdgeList do
		(

			FullRebuildOfLineRequired = true;
			arrayIndex = findItem affectedObjectList coverEdge;
			if arrayIndex < 1 then
			(
				append affectedObjectList coverEdge;
			)

			if sideKey == RSCL_GetSideAKey() or ( sideKey == RSCL_GetBothSideKey() ) then
			(
				for i = 1 to Cover_line.GetKnotCount ( coverEdge ) do
				(
					Cover_Line.SetEdgeHeight coverEdge i 1 heightValue
					local segmentCount = ( Cover_line.GetKnotCount ( coverEdge ) - 1 );
					if ( linkAdjacentHeights ) and (segmentCount > 1) then
					(
						Cover_Line.SetEdgeHeight coverEdge i 2 heightValue
					)
				)
			)

			if ( sideKey == RSCL_GetSideBKey() ) or ( sideKey == RSCL_GetBothSideKey() ) then
			(
				for i = 1 to Cover_line.GetKnotCount ( coverEdge ) do
				(
					Cover_Line.SetEdgeHeight coverEdge i 2 heightValue
					local segmentCount = ( Cover_line.GetKnotCount ( coverEdge ) - 1 );
					if ( linkAdjacentHeights ) and (segmentCount > 1) then
					(
						Cover_Line.SetEdgeHeight coverEdge i 1 heightValue
					)
				)
			)
		)
	)


	-- If there First we check for height Meshs in the selection.
	-- They will take prescident over 
	for obj in affectedObjectList do
	(
		--local startTime = timeStamp();
		-- If we're adjusting the entire line, then nuke the whole line.
		if ( angularThreshold == unsupplied ) then
		(
			GenerateCoverHeightMeshes( obj ) ( FullRebuildOfLineRequired );
		)
		else
		(
			GenerateCoverHeightMeshes( obj ) ( FullRebuildOfLineRequired ) ( angularThreshold );
		)
		--local endTime = timeStamp();
		--format "GenerateCoverHeightMeshes took % milliseconds\n" (endTime - startTime)
	)
)

fn BuildGrabLineListFromSelection=
(
	local lineList = #();
	for obj in selection do
	(
		local parentGrabLine = FindGrabLineInParents( obj );

		if parentGrabLine != undefined then
		(
			local arrayIndex = findItem ( lineList ) ( parentGrabLine );
			if arrayIndex < 1 then
			(
				append lineList parentGrabLine;
			)
		)
	)

	if lineList.count <= 0 then
	(
		undefined;
	)
	else
	(
		lineList;
	)
)

fn BuildCoverLineListFromSelection=
(
	local lineList = #();
	for obj in selection do
	(
		local parentCoverLine = FindCoverLineInParents( obj );

		if parentCoverLine != undefined then
		(
			local arrayIndex = findItem (lineList) (parentCoverLine);
			if arrayIndex < 1 then
			(
				append lineList parentCoverLine;
			)
		)
	)

	if lineList.count <= 0 then
	(
		undefined;
	)
	else
	(
		lineList;
	)
)


fn RecursiveShowAllCoverLineMeshes obj angularDiff: =
(
	for child in obj.children do
	(
		if ( angularDiff == unsupplied ) then
		(
			RecursiveShowAllCoverLineMeshes ( child );
		)
		else
		(
			RecursiveShowAllCoverLineMeshes ( child ) angularDiff:angularDiff;
		)
	)

	if classOf(obj) == Cover_Line then
	(
		if ( angularDiff == unsupplied ) then
		(
			GenerateCoverHeightMeshes ( obj ) ( true );
		)
		else
		(
			GenerateCoverHeightMeshes ( obj ) ( true ) angularThreshold:angularDiff;
		)
	)

)

fn RecursiveShowAllCoverNormalMeshes obj angularDiff: =
(
	for child in obj.children do
	(
		if ( angularDiff == unsupplied ) then
		(
			RecursiveShowAllCoverNormalMeshes ( child );
		)
		else
		(
			RecursiveShowAllCoverNormalMeshes ( child ) angularDiff:angularDiff;
		)
	)

	if classOf(obj) == Cover_Line or classOf(obj) == GrabSpline then
	(
		DrawCoverLineNormalMeshes ( obj ) angularThreshold:angularDiff;
	)

)

fn RecursiveDestroyHeightMeshes obj =
(
	for child in obj.children do
	(
		RecursiveDestroyHeightMeshes ( child );
		if IsTempCoverHeightMesh  ( child ) then
		(
			delete child;
		)
	)
)

fn RecursiveDestroyNormalMeshes obj =
(
	for child in obj.children do
	(
		RecursiveDestroyNormalMeshes ( child );
		if IsTempCoverLineArrowMesh ( child ) then
		(
			delete child;
		)
	)
)

fn DeleteChildrenCoverCorners obj=
(
	for child in obj.children do
	(
		if classOf( child ) == Payne_CornerPopout then
		(
			try
			(
				for subchild in child do
				(
					subchild.parent = obj;
				)

				delete (child);
			)
			catch
			(
				format "Couldn't Delete a Corner Cover!\n"
			)
		)
	)
)

fn AdjustLineFromHeightMesh heightMesh =
(
	if IsTempCoverHeightMesh ( heightMesh ) then
	(
		PointA = getVert heightMesh 1
		PointATop = getVert heightMesh 3
		PointB = getVert heightMesh 2
		PointBTop = getVert heightMesh 4

		local SideAVector = PointATop - PointA;
		local SideBVector = PointBTop - PointB;

		local PointAHeight = length ( SideAVector );
		local PointBHeight = length ( SideBVector );

		local parentCoverLine = heightMesh.ParentCoverLine;
		Cover_Line.SetEdgeHeight parentCoverLine heightMesh.MeshIndex 1 PointAHeight
		Cover_Line.SetEdgeHeight parentCoverLine heightMesh.MeshIndex 2 PointBHeight
		heightMesh.INVALID = true;
	)

)

fn CreateCornerPosition wallMatrix isRightCover height: meshindex: sideindex: name: color: =
(	
	if (	( height == unsupplied ) and  ( meshindex == unsupplied ) and ( sideindex == unsupplied ) ) or
	   (	( height != unsupplied ) and  (( meshindex != unsupplied ) or ( sideindex != unsupplied )) ) or
		( ( meshindex != unsupplied ) and ( sideindex == unsupplied ) ) or
		( ( meshindex == unsupplied ) and ( sideindex != unsupplied ) ) then
	(
		messageBox "Incorrect Usage of CreateCornerPosition() Parameters!"
		return undefined;
	)

	local cornerObject = Payne_CornerPopout pos:[0,0,0];
	cornerObject.isrightside = isRightCover;
	cornerObject.transform = wallMatrix;


	if ( height != unsupplied ) then
	(
		cornerObject.height = height;
	)
	else
	(
		cornerObject.height = -1000000.0;
		cornerObject.SegmentIndex = meshindex;
		cornerObject.SideIndex = sideindex;
	)

	if color == unsupplied then
	(
		color = blue;
	)
	cornerObject.wirecolor = color;

	if name != unsupplied then
		cornerObject.name = name;
	

	cornerObject;
)

fn AddCornersToCoverLine coverLine angularDelta placeOnEnds minimumWallLength=
(
	local cornerCount = 1;

	DeleteChildrenCoverCorners coverLine;
	-- for every edge in the line
	local splineKnotCount = Cover_Line.GetKnotCount coverLine

	for i = 1 to splineKnotCount do
	(
		--format "===============================\n"
		--format "DEBUG: Starting Spline Segment!\n"
		local PrevPoint = undefined;
		local PointA = undefined;
		local PointB = undefined;
		local NextPoint = undefined;

		if ( i == splineKnotCount ) and ( not Cover_Line.IsClosed (coverLine) ) then
		(
			--format "DEBUG: Reached Last Knot, and It is not a closed Spline!\n"
			continue;
		)

		-- The case of one line segment is a special case.
		if splineKnotCount == 2 then
		(
			--format "DEBUG: splineKnotCount == 2\n"
			PointA = Cover_Line.GetKnot coverLine 1;
			PointB = Cover_Line.GetKnot coverLine 2;
		)
		-- If the line has two or more segments.
		else
		(
			--format "DEBUG: splineKnotCount > 2\n"
			if i == 1 then
			(
				--format "DEBUG: On the First Knot ( % )\n" ( i as string )
				if ( Cover_Line.IsClosed (coverLine) ) then
				(
					PrevPoint = Cover_Line.GetKnot coverLine splineKnotCount;	
				)

				PointA = Cover_Line.GetKnot coverLine i;
				PointB = Cover_Line.GetKnot coverLine ( i + 1 );
				NextPoint = Cover_Line.GetKnot coverLine ( i + 2 );
			)
			else if ( i == ( splineKnotCount - 1 ) ) then
			(
				--format "DEBUG: On the Second To Last Knot ( % )\n" ( i as string )
				PrevPoint = Cover_Line.GetKnot coverLine ( i - 1 );	
				PointA = Cover_Line.GetKnot coverLine i;
				PointB = Cover_Line.GetKnot coverLine ( i + 1 );
				if ( Cover_Line.IsClosed (coverLine) ) then
				(
					NextPoint = Cover_Line.GetKnot coverLine 1;	
				)
			)
			else if ( i == splineKnotCount ) then
			(
				--format "DEBUG: On the Last Knot ( % )\n" ( i as string )
				if ( Cover_Line.IsClosed (coverLine) ) then
				(
					PrevPoint = Cover_Line.GetKnot coverLine ( i - 1 );
					PointA = Cover_Line.GetKnot coverLine i;
					PointB = Cover_Line.GetKnot coverLine ( 1 );
					NextPoint = Cover_Line.GetKnot coverLine 2;	
				)
			)
			else
			(
				--format "DEBUG: On knot %\n" ( i as string )
				PrevPoint = Cover_Line.GetKnot coverLine ( i - 1 );
				PointA = Cover_Line.GetKnot coverLine i;
				PointB = Cover_Line.GetKnot coverLine ( i + 1 );
				NextPoint = Cover_Line.GetKnot coverLine ( i + 2 );
			)
		)

		--format "Transforming points to worldspace.\n"

		if PrevPoint != undefined then
		(
			PrevPoint = PrevPoint * coverLine.transform;
		)
	
		if PointA != undefined then
		(
			PointA = PointA * coverLine.transform;
		)

		if PointB != undefined then
		(
			PointB = PointB * coverLine.transform;
		)

		if NextPoint != undefined then
		(
			NextPoint = NextPoint * coverLine.transform;
		)

		-- Check minimum wall length.
		local lineLength = length ( PointB - PointA );
		lineLength = abs lineLength

		local LineIsToolSmall = false;
		if ( LineLength < minimumWallLength ) then
		(
			LineIsToolSmall = true;
		)
		
		local wallNormal = Cover_Line.GetEdgeNormal coverLine i;
		wallNormal = wallNormal * coverLine.transform.rotation;
		wallNormal = normalize wallNormal;

		-- compare the wallnormal to what we expect right is. If right is backwards, then just reverse the order of the knots.
		local upDir = [0,0,1];
		local expectedRight = cross wallNormal upDir;

		local actualRightVector = PointB - PointA;
		actualRightVector = normalize actualRightVector;
		
		local dotResult = dot expectedRight actualRightVector;

		local flippedKnotOrder = false;

		-- if they are facing the opposite directions. Reverse the knot order.
		if dotResult > 0.0 then
		(
			--format "WARNING!: INVERTING KNOT ORDER!\n"
			local tempVar = copy PointA;
			PointA = copy PointB;
			PointB = copy tempVar;

			tempVar = copy NextPoint;
			NextPoint = copy PrevPoint;
			PrevPoint = copy tempVar;

			flippedKnotOrder = true;
		)

		--format "Angular Threshold: <%>\n" angularDelta
		--format "DEBUG: Processing SideA\n"
		-- Test and create PointA Side
		local placeCornerObject = false;

		-- Test if it's an end point
		if ( PrevPoint == undefined ) then
		(
			--format "Found a leaf Node at A!\n"
			placeCornerObject = placeOnEnds;
		)
		else if ( not LineIsToolSmall ) then
		(	
			-- First test if this is actually a corner.	
			local cornerLine = PointA - PrevPoint;
			cornerLine = normalize cornerLine;

			local flatCornerLine = copy cornerLine;
			flatCornerLine.z = 0.0;
			flatCornerLine = normalize flatCornerLine; 

			local flatWallNormal = copy wallNormal;
			flatWallNormal.z = 0.0;
			flatWallNormal = normalize flatWallNormal; 

			local wallVsCornerDot = dot flatCornerLine flatWallNormal;

			-- If the dot is positive, then there is no valid corner, since the wall is corner is acute.
			if wallVsCornerDot > 0 then
			(
				--format "Found Corner! Dot Result: (%)\n" wallVsCornerDot
				--format "DEBUG: Corner is not Convex! Elligible To Place!\n"
				local lineNormal = PointB - PointA;
				lineNormal.z = 0.0;
				lineNormal = normalize lineNormal;

				-- Since we have trimmed off the acute angle, we will always know that the dot product angle will be our 
				-- corner angle.
				local dotProduct = dot lineNormal flatCornerLine;
				local angularDifference = acos ( dotProduct );

				angularDifference = 180.0 - angularDifference;

				--format "DEBUG: Angular Difference: (%)\n" (angularDifference as string);
				--format "DEBUG: Angular Delta: (%)\n" (angularDelta as string);

				--format "A AngularDifference <%>\n" angularDifference

				if abs( angularDifference ) <= abs ( angularDelta ) then
				(
					--format "PLACING OBJECT\n"
					placeCornerObject = true;
				)
			)
			--else
			--(
			--	format "Side A is an inside corner! <%>\n" wallVsCornerDot
			--)
		)

		if placeCornerObject then
		(
			--format "DEBUG: Creating Corner Object!\n"

			local wallMatrix = matrix3 1;
			wallMatrix.row2 = wallNormal;
			wallMatrix.row2 = normalize wallMatrix.row2;

			local lineNormal = PointB - PointA;
			lineNormal = normalize -lineNormal;

			wallMatrix.row3 = cross lineNormal wallMatrix.row2;
			wallMatrix.row3 = normalize wallMatrix.row3;

			wallMatrix.row1  = cross wallMatrix.row2 wallMatrix.row3;
			wallMatrix.row1 = normalize wallMatrix.row1;

			wallMatrix.row4 = PointA;

			local newName = "COVER_CORNER_" + ( cornerCount as string );

			local wallHeight = Cover_Line.GetEdgeHeight coverLine i 1;

			local sideIndex = 1;
			if flippedKnotOrder then
			(
				sideIndex = 2;
			)
			local cornerObject = CreateCornerPosition wallMatrix false meshindex:i sideindex:sideIndex name:newName color:red;
			cornerObject.parent = coverLine;
			--local cornerObject = Payne_CornerPopout pos:PointA;

			cornerCount = cornerCount + 1;
		)

		--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==
		--format "DEBUG: Processing SideB\n"
		-- Test and create PointB Side
		placeCornerObject = false;
		
		if ( NextPoint == undefined ) then
		(
			--format "DEBUG: Leaf Node, Placing Corner at Point B!\n"
			--format "Found a leaf Node at B!\n"
			placeCornerObject = placeOnEnds;
		)
		else if ( not LineIsToolSmall ) then
		(	
			-- Flatten to XY


			-- First test if this is actually a corner.	
			local cornerLine = NextPoint - PointB;
			cornerLine = normalize cornerLine;

			local flatCornerLine = copy cornerLine;
			flatCornerLine.z = 0.0;
			flatCornerLine = normalize flatCornerLine; 

			local flatWallNormal = copy wallNormal;
			flatWallNormal.z = 0.0;
			flatWallNormal = normalize flatWallNormal; 

			local wallVsCornerDot = dot flatCornerLine flatWallNormal;

			-- If the dot is positive, then there is no valid corner, since the wall is corner is acute.
			if wallVsCornerDot < 0 then
			(
				--format "Found Corner! Dot Result: (%)\n" wallVsCornerDot
				--format "DEBUG: Corner is not Convex! Elligible To Place!\n"
				local lineNormal = PointB - PointA;
				lineNormal.z = 0.0;
				lineNormal = normalize lineNormal;

				-- Since we have trimmed off the acute angle, we will always know that the dot product angle will be our 
				-- corner angle.
				local dotProduct = dot lineNormal cornerLine;
				local angularDifference = acos ( dotProduct );

				angularDifference = 180.0 - angularDifference;

				--format "DEBUG: Angular Difference: (%)\n" (angularDifference as string);
				--format "DEBUG: Angular Delta: (%)\n" (angularDelta as string);

				--format "B AngularDifference <%>\n" angularDifference

				if abs( angularDifference ) <= abs ( angularDelta ) then
				(
					--format "PLACING OBJECT\n"
					placeCornerObject = true;
				)
			)
			--else
			--(
			--	format "Side B is an inside corner! <%>\n" wallVsCornerDot
			--)
		)

		if placeCornerObject then
		(
			--format "DEBUG: Creating Corner Object!\n"

			local wallMatrix = matrix3 1;
			wallMatrix.row2 = wallNormal;
			wallMatrix.row2 = normalize wallMatrix.row2;

			local lineNormal = PointB - PointA;
			lineNormal = normalize -lineNormal;

			wallMatrix.row3 = cross lineNormal wallMatrix.row2;
			wallMatrix.row3 = normalize wallMatrix.row3;

			wallMatrix.row1  = cross wallMatrix.row2 wallMatrix.row3;
			wallMatrix.row1 = normalize wallMatrix.row1;

			wallMatrix.row4 = PointB;

			local newName = "COVER_CORNER_" + ( cornerCount as string );

			local wallHeight = Cover_Line.GetEdgeHeight coverLine i 2;

			local sideIndex = 2;
			if flippedKnotOrder then
			(
				sideIndex = 1;
			)
			local cornerObject = CreateCornerPosition wallMatrix true meshindex:i sideindex:sideIndex name:newName color:blue;
			--local cornerObject = CreateCornerPosition wallMatrix true wallHeight name:newName color:blue;
			cornerObject.parent = coverLine;

			cornerCount = cornerCount + 1;
			--local cornerObject = Payne_CornerPopout pos:PointA;
		)
		
		
		--format "DEBUG: Completed Segment!\n"
	)
	-- Determine the angular difference between the previous segment and the next one.
	-- If the angular difference is > the the angular delta put a corner box there and then parent it to the cover Line.
	
)

function CreateCoverCornerFromCornerBox obj=
(
	if ( classOf (obj) != Cover_Box ) then
	(
		format "CreateCoverCornerFromCornerBox() - obj is not a Cover_Box!\n"
		return undefined;
	)

	local wallMatrix = obj.transform;

	center = [0.0, 0.0, 0.0]

	PointA = copy center
	PointA.y = PointA.y - (obj.length / 2)
	PointA.x = PointA.x - (obj.width / 2)
	PointA = PointA * obj.transform;

	PointB = copy center
	PointB.y = PointB.y - (obj.length / 2)
	PointB.x = PointB.x + (obj.width / 2)
	PointB = PointB * obj.transform;

	local CornerPosition = undefined;

	if Cover_Box.IsLeftCover obj then
	(
		CornerPosition = copy PointB;
	)
	else
	(
		CornerPosition = copy PointA;
	)

	wallMatrix.row4 = copy CornerPosition;

	local cornerObject = CreateCornerPosition wallMatrix ( not Cover_Box.IsLeftCover ( obj ) ) height:obj.height name:obj.name color:orange;
	cornerObject.parent = obj.parent;

	cornerObject;
)

function RecurseAndFindUnInitedCoverLines obj badObjectList =
(
	for child in obj.children do
	(
		RecurseAndFindUnInitedCoverLines ( child ) ( badObjectList );
	)

	if classOf ( obj ) == Cover_Line then
	(
		if not Cover_Line.CoverDataIsInitialized ( obj ) then
		(
			append badObjectList obj;
		)
	)
)

function RecurseAndFindDanglingCorners obj badObjectList =
(
	for child in obj.children do
	(
		RecurseAndFindDanglingCorners ( child ) ( badObjectList );
	)

	if classOf(obj) == Payne_CornerPopout then
	(
		if ( classOf ( obj.parent ) != Cover_line ) and ( obj.height <= 0.0 ) then
		(
			append badObjectList obj;
		)
	)
)

function GetAllSceneCoverLines currentNode coverLineList=
(
	if( classOf ( currentNode ) == Cover_Line ) then
	(
		append coverLineList currentNode;
	)

	for child in currentNode.children do
	(
		GetAllSceneCoverLines child coverLineList;
	)
)

function BuildCoverLineList CoverLineList=
(
	GetAllSceneCoverLines ( rootNode ) ( CoverLineList );
)

function GetAllSceneCoverPopouts currentNode CoverPopoutList=
(
	if( classOf ( currentNode ) == Payne_CornerPopout ) then
	(
		append CoverPopoutList currentNode;
	)

	for child in currentNode.children do
	(
		GetAllSceneCoverPopouts child CoverPopoutList;
	)
)

function BuildCoverPopoutList CoverPopoutList=
(
	GetAllSceneCoverPopouts ( rootNode ) ( CoverPopoutList );
)

function RecurseAndHideCoverlines theNode =
(
	if classOf( theNode ) == Cover_line then
	(
		hide theNode;
	)

	for child in theNode.children do
	(
		RecurseAndHideCoverlines ( child );
	)
)

function UnParentCoverLinesAndStore parentList=
(
	for obj in rootNode.children do
	(
		for child in obj.children do
		(
			if classOf(child) == Cover_Line then
			(
				local temp = #();
				append temp ( child );
				append temp ( child.parent );
				append parentList temp;
				child.parent = undefined;
			)
		)
	)
)

function RestoreCoverLineParenting parentList=
(
	for item in parentList do
	(
		item[1].parent = item[2];
	)
)

--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==
-- Flag String Helper Functions
--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==--==

global g_SpatialDataFlags = #();

function GetSpatialDataFlags=
(
	return g_SpatialDataFlags;
)

function LoadSpatialDataFlags=
(
	g_SpatialDataFlags = #();
	gc();

	local theFile = openfile (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\config\SpatialDataFlags.dat");
	
	if( theFile != undefined ) then
	(
		--print "Opened FILE!"
		local endOfFile = false;
		while ( not endOfFile ) do
		(
			if ( eof theFile ) then
			(
				endOfFile = true;
			)
			else
			(
				local currentLine = ReadLine theFile;
				currentLine = trimLeft currentLine;
				currentLine = trimRight currentLine;
				-- If this is comment ignore it.
	
				if( currentLine[1] != "#" ) and ( currentLine[1] != undefined ) then
				(
					append g_SpatialDataFlags currentLine;
				)
			)
		)

		--mlb_FlagArray.items = g_SpatialDataFlags;

		return true;
	)

	return false;
)

function HasSDFlag sourceFlagString flagToFind=
(
	local returnVal = false;

	if (	( sourceFlagString == undefined ) or 
		( flagToFind == undefined ) ) then
	(
		return returnVal;
	)

	local flagArray = filterString ( sourceFlagString ) ( "," );
	if( flagArray != undefined ) then
	(
		local bFoundFlag = false;
		local bReachedEnd = false;

		local i = 1;
		while ( ( not bFoundFlag ) and ( not bReachedEnd ) ) do
		(
			if ( flagArray[i] == flagToFind ) then
			(
				bFoundFlag = true;
				returnVal = bFoundFlag;
			)
			else
			(
				i = i + 1;
				if ( i > flagArray.count) then
				(
					bReachedEnd = true;
				)
			)
		)
	)

	returnVal;
)

function GetSDFlagCount sourceFlagString flagToFind=
(
	local returnVal = -1;

	if (	( sourceFlagString == undefined ) or 
		( flagToFind == undefined ) ) then
	(
		return returnVal;
	)

	local flagArray = filterString ( sourceFlagString ) ( "," );
	if( flagArray != undefined ) then
	(
		returnVal = flagArray.count;
	)

	returnVal;
)

function AddSDFlag &sourceFlagString flagToAdd=
(
	local returnVal = false;

	local finalString = copy sourceFlagString;

	if (	( sourceFlagString == undefined ) or 
		( flagToAdd == undefined ) ) then
	(
		return returnVal;
	)

	if ( not ( HasSDFlag (finalString) (flagToAdd) ) ) then
	(
		local flagCount = GetSDFlagCount  (finalString) (flagToAdd);
		if ( flagCount != 0 ) then
		(
			finalString = finalString + ",";
		)
		finalString = finalString + flagToAdd ;
		sourceFlagString = finalString;
		returnVal = true;
	)

	returnVal;
)

function RemoveSDFlag &sourceFlagString flagToRemove=
(
	local returnVal = false;

	if (	( sourceFlagString == undefined ) or 
		( flagToRemove == undefined ) ) then
	(
		return returnVal;
	)

	local finalString = "";
	--copy sourceFlagString;

	local flagArray = filterString ( sourceFlagString ) ( "," );
	if( flagArray != undefined ) then
	(
		local bReachedEnd = false;
		local bFoundFlag = false;

		local i = 1;
		while  ( not bReachedEnd )  do
		(
			if ( flagArray[i] != flagToRemove ) then
			(
				if ( i != 1 ) then
				(
					finalString = finalString + ","
				)
				finalString = finalString + flagArray[i];
			)
			else
			(
				bFoundFlag = true;
			)

			i = i + 1;
			if ( i > flagArray.count) then
			(
				bReachedEnd = true;
			)
		)
		if ( bReachedEnd ) then
		(
			sourceFlagString = finalString;
			returnVal = bFoundFlag;
		)
	)

	returnVal;

)

/************************************************************************************************/
-- SD Flag Object Manpulators
/************************************************************************************************/
function AddSDFlagToObject obj flag=
(
	local returnVal = false;
	local classOfObj = classOf( obj );

	if( classOfObj == Cover_line ) then
	(
		returnVal = Cover_line.AddFlag ( obj ) ( flag );
	)
	else if( classOfObj == GrabSpline ) then
	(
		returnVal = GrabSpline.AddFlag ( obj ) ( flag );
	)
	else if( classOfObj == Payne_CornerPopout ) then
	(
		returnVal = AddSDFlag ( &obj.flagString ) ( flag );
	)
	else if( classOfObj == PayneGravityWell ) then
	(
		returnVal = AddSDFlag ( &obj.flagString ) ( flag );
	)

	returnVal;

)

function RemoveSDFlagFromObject obj flag=
(
	local returnVal = false;
	local classOfObj = classOf( obj );

	if( classOfObj == Cover_line ) then
	(
		returnVal = Cover_line.RemoveFlag ( obj ) ( flag );
	)
	else if( classOfObj == GrabSpline ) then
	(
		returnVal = GrabSpline.RemoveFlag ( obj ) ( flag );
	)
	else if( classOfObj == Payne_CornerPopout ) then
	(
		returnVal = RemoveSDFlag ( &obj.flagString ) ( flag );
	)
	else if( classOfObj == PayneGravityWell ) then
	(
		returnVal = RemoveSDFlag ( &obj.flagString ) ( flag );
	)

	returnVal;
)

function ObjectHasSDFlag obj flag=
(
	local returnVal = false;
	local classOfObj = classOf( obj );

	if( classOfObj == Cover_line ) then
	(
		returnVal = Cover_line.HasFlag ( obj ) ( flag );
	)
	else if( classOfObj == GrabSpline ) then
	(
		returnVal = GrabSpline.HasFlag ( obj ) ( flag );
	)
	else if( classOfObj == Payne_CornerPopout ) then
	(
		returnVal = HasSDFlag ( obj.flagString ) ( flag );
	)
	else if( classOfObj == PayneGravityWell ) then
	(
		returnVal = HasSDFlag ( obj.flagString ) ( flag );
	)

	returnVal;
)

function ResetSDFlags obj=
(
	local returnVal = false;
	local classOfObj = classOf( obj );

	if( classOfObj == Cover_line ) then
	(
		returnVal = Cover_line.ResetFlags( obj );
	)
	else if( classOfObj == GrabSpline ) then
	(
		returnVal = GrabSpline.ResetFlags ( obj );
	)
	else if( classOfObj == Payne_CornerPopout ) then
	(
		obj.flagString = "";
		returnVal = true;
	)
	else if( classOfObj == PayneGravityWell ) then
	(
		obj.flagString = "";
		returnVal = true;
	)

	returnVal;
)

function ObjectCanHaveSDFlags obj=
(
	local bReturnVal = false;
	local classOfObj = classOf( obj );

	if( classOfObj == Cover_line ) then
	(
		bReturnVal = Cover_line.CoverDataIsInitialized ( obj );
	)
	else if( classOfObj == GrabSpline ) then
	(
		bReturnVal = GrabSpline.LineIsInitialized ( obj );
	)
	else if( classOfObj == Payne_CornerPopout ) then
	(
		bReturnVal = true;
	)
	else if( classOfObj == PayneGravityWell ) then
	(
		bReturnVal = true;
	)

	bReturnVal;
)

/************************************************************************************************/

function AddSDObjectToLayer obj=
(
	if( classOf( obj ) == GrabSpline ) then
	(
		layer = layermanager.getLayerFromName "GrabSpline"
		if layer == undefined then
		(
			layer = LayerManager.newLayerFromName "GrabSpline"
		)
		layer.addnode obj;
	)
)


function ScanForDupLines coverLineList errorObjects=
(
	local i = 1;
	local j = 1;

	for i = 1 to coverLineList.count do
	(
		for j = i to coverLineList.count do
		(
			if j != i then
			(
				local position1 = coverLineList[i].pos;
				local position2 = coverLineList[j].pos;
				
				local vDisplacement = abs (length ( position1 - position2 ) );
	
				if vDisplacement < 0.001 then
				(
					append errorObjects coverLineList[i];
				)
			)
		)
	)
)

function ScanForDupCornerPopouts cornerPopoutList errorObjects=
(
	local i = 1;
	local j = 1;

	for i = 1 to cornerPopoutList.count do
	(
		for j = i to cornerPopoutList.count do
		(
			if j != i then
			(
				local itemIsBad = false;

				-- Check the position on the cover Corner
				local position1 = cornerPopoutList[i].pos;
				local position2 = cornerPopoutList[j].pos;
				local vDisplacement = abs (length ( position1 - position2 ) );
	
				if vDisplacement < 0.001 then
				(
					if ( cornerPopoutList[i].isrightside == cornerPopoutList[j].isrightside ) then
					(
						itemIsBad = true;
					)
				)


				if itemIsBad then
				(
					append errorObjects cornerPopoutList[i];
				)
			)
		)
	)
)

fn IsSDObject obj =
(
	local returnVal = false;
	if( classOf( obj ) == Cover_line ) then
	(
		returnVal = true;	
	)
	else if( classOf( obj ) == Payne_CornerPopout ) then
	(
		returnVal = true;
	)
	else if( classOf( obj ) == GrabSpline ) then
	(
		returnVal = true;
	)
	else if( classOf( obj ) == PayneGravityWell ) then
	(
		returnVal = true;
	)
	--else if ( IsTempCoverObject ( obj ) ) then
	--(
	--	returnVal = true;
	--)

	returnVal;
)

fn RecurseAndBuildSDObjectList startNode objectArray&=
(
	for object in startNode.Children do
	(
		RecurseAndBuildSDObjectList object objectArray;

		if IsSDObject( object ) then
		(
			append objectArray object;
		)
	)
)
function ScanForIdenticalNames errorObjects=
(
	-- Build a spatial data object list.
	local SDObjectList = #();
	RecurseAndBuildSDObjectList ( rootNode ) ( SDObjectList );

	for i = 1 to SDObjectList.count do
	(
		if( ( classOf( SDObjectList[i] ) == Payne_CornerPopout ) and ( SDObjectList[i].parent != undefined ) ) then
		( 
		)
		else
		(
			for k = i+1 to SDObjectList.count do
			(
				
				if ( SDObjectList[i].name == SDObjectList[k].name ) then
				(
					append errorObjects SDObjectList[i];
					append errorObjects SDObjectList[k];
				)
			
			)
		)
		
	)
)

function ValidateCoverScene = 
(
	local hadError = false;
	-- Go through every node in the scene
	local UninitedCoverLines = #();

	RecurseAndFindUnInitedCoverLines ( rootNode ) ( UninitedCoverLines );
	--deleteItem selectionSets "RSERROR-UninitializedCoverlines"
	if UninitedCoverLines.count > 0  then
	(
		messageBox "Found an Uninitialized Cover_Line! Put into selectionset RSERROR-UninitializedCoverlines";
		selectionSets["RSERROR-UninitializedCoverlines"] = UninitedCoverLines;
		hadError = true;
	)

	local DanglingCorners = #();

	RecurseAndFindDanglingCorners ( rootNode ) ( DanglingCorners );

	--deleteItem selectionSets "RSERROR-DanglingCornerCover"
	if DanglingCorners.count > 0  then
	(
		MessageBox "Found a Dangling Corner Popout! Put in selectionset RSERROR-DanglingCornerCover"
		selectionSets["RSERROR-DanglingCornerCover"] = DanglingCorners;
		hadError = true;
	)

	local CoverLineList = #();
	BuildCoverLineList ( CoverLineList );

	local ErrorObjects = #();
	ScanForDupLines ( CoverLineList ) ( ErrorObjects );
	
	--deleteItem selectionSets "RSERROR-DuplicateCoverLines"
	if ErrorObjects.count > 0 then
	(
		messageBox "Duplicate Items Found! Put into SelectionSet RSERROR-DuplicateCoverLines"
		selectionSets["RSERROR-DuplicateCoverLines"] = ErrorObjects;
		hadError = true
	)

	local CoverCornerPopoutList = #();
	BuildCoverPopoutList ( CoverCornerPopoutList );

	local CornerPopoutErrorObjects  = #();
	ScanForDupCornerPopouts ( CoverCornerPopoutList ) ( CornerPopoutErrorObjects );

	--deleteItem selectionSets "RSERROR-DuplicateCoverPopouts"
	if CornerPopoutErrorObjects.count > 0 then
	(
		messageBox "Duplicate Items Found! Put into SelectionSet RSERROR-DuplicateCoverPopouts"
		selectionSets["RSERROR-DuplicateCoverPopouts"] = CornerPopoutErrorObjects;
		hadError = true
	)

	local DuplicateNameList = #();
	ScanForIdenticalNames ( DuplicateNameList );
	if DuplicateNameList.count > 0 then
	(
		messageBox "Duplicate SD Objects Found! Put into SelectionSet RSERROR-DuplicateNameSDObjects"
		selectionSets["RSERROR-DuplicateNameSDObjects"] = DuplicateNameList;
		hadError = true
	)

	if not hadError then
	(
		messageBox "Scene Checks Out!"
	)
	else
	(
		messageBox "Errors Found In Scene! Check Selection Sets for RSERROR sets."
	)

	gc();
	( not hadError );
)