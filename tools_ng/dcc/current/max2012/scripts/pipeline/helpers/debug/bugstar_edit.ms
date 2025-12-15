--
-- Bugstar Bug Editor rollout
--
-- Neal D Corbett
-- Rockstar Leeds
-- 05/12/2011
-- 
-- Updated 18/11/2012
-- Mark Harrison-Ball

callbacks.removescripts id:#RsBugstarEditDialog

struct bugstarTimeHelper 
(
	nSpinMinsIndexs = #(5,10,15,30,45),    	 -- Bit of a cheeky way to grab the times under 60 mins			
	-- Return Mins from SpinVal
	-- Input: Spinner Value
	-- Output: Mins
	fn convertSpinnerValToMins spinVal= (
		local mins = 0
		case of
		(
			(spinVal > 0 and spinVal < 6): mins = nSpinMinsIndexs[spinVal]						-- Working in Mins
			(spinVal > 5 and spinVal < 34): mins = ((spinVal-2) * 15) 	-- Working in Housr and Mins  
			(spinVal > 33 ):mins = ((spinVal-26) * 60)							-- Working in Days and Hours				
		)
		mins					
	),
	
	-- Return Spinner Value from input Mins
	-- Input: Mins
	-- Output: indev Spinner Val
	fn convertMinstoSpinnerTime mins = (
		local spinVal = 0;
		case of 
		(
			(mins < 60): spinVal =(finditem nSpinMinsIndexs mins) 		-- Working in Mins
			(mins > 45 and mins < 480): spinVal = ((mins / 15) + 2)	-- Working in Housr and Mins  
			(mins > 365) : spinVal = ((mins / 60) + 26)					-- Working in Days and Hours
			
		)					
		spinVal;
	),
	
	-- Return Bugstar Time Format from Mins
	-- Input: Mins
	-- Output: Array (Days, Hours, Mins)
	fn convertMinsToBugStarTimeFormat mins =
	(
		local nDays = (mins/60/8)					-- work in 8 hours per day
		local nHours = ((mins/60) - nDays*8)	-- hours = 1 to 8				
		local nMinutes = (mins-mins/60*60)						
		#(nDays,nHours, nMinutes )
	),
	
	-- Returns a formated Time
	-- Input: Time Array
	-- Output: A nice foramtted string
	fn formatTimetoString DayTimeMin =
	(
		local strTime = "";
		if (DayTimeMin.count == 3) then
		(
			local tD = DayTimeMin[1];	local tH = DayTimeMin[2];	local tM = DayTimeMin[3];											
			if tD != 0 then (strTime+= tD as string + " day ")
			if tH != 0 then (strTime+= tH as string + " hr ")
			if tM != 0 then (strTime+= tM as string + " min ")
		)
		strTime
	),
	
	-- Returns a formated Time in bugstar format from input mins
	-- Input: Time Array
	-- Output: A nice foramtted string
	fn returnBugStarTimeFormatasString mins = (		
		local timeformat = convertMinsToBugStarTimeFormat(mins as integer);
		formatTimetoString(timeformat);		
	)
	
)
BugstarTime = bugstarTimeHelper();

-- FORWARD DECLARATION Don't remove
rollout RsBugstarEditDialog ""
(
)

rollout RsBugstarPreferences "Preferences"
(
	local bIsActive= false;
	Group "Max Viewport Bugs"
	(		
	checkbox chkDeleteBug "Delete Bug from View on Submission" checked:True
	checkbox chkRememberBug "Remember last bug worked on from session" checked:True
	checkbox chkZoomViewBug "Auto Zoom in on bug" checked:True
	)
	Group "Auto Warp to Position"
	(
	checkbox chkAutoWarp "Auto Warp is defaulted to ON" checked:False
	)
	Group "General Preferences"
	(
		checkbox chkbugPersistant "Keep Bug Info in View when not selected"
	)
	
	-- Inhereirted from the main rollout
	fn RsReadSettings =
	(
		chkDeleteBug.checked =  ::RsBugstarMainRoll.bBugStarDeleteNodeSub --RsSettingRead "rsMaxBugStar" "DeleteOnSubmission" false as BooleanClass
		chkAutoWarp.checked = ::RsBugNodeAutoWarp --RsSettingRead "rsMaxBugStar" "AutoWarpOnSelection" true as BooleanClass bBugRemember
		chkRememberBug.checked = ::RsBugstarMainRoll.bBugRemember --RsSettingRead "rsMaxBugStar" "AutoRememberLastBug" true as BooleanClass
		chkbugPersistant.checked = ::RsBugstarMainRoll.bBugInView --RsSettingRead "rsMaxBugStar" "bugPersistant" true as BooleanClassbBugStarDeleteNodeSub
		chkZoomViewBug.checked = ::RsBugstarMainRoll.bZoomViewBug
	)
	
	fn RsSaveSettings =
	(
		RsSettingWrite "rsMaxBugStar" "LastBugName" ::RsBugstarMainRoll.sLastBugNode;
	)
	
	
	on RsBugstarPreferences open do
	(
		RsReadSettings()
	)
	
	on RsBugstarPreferences rolledUp state do
	(
		RsBugstarMainRoll.SetWindowHeight()
	)
	
	on chkDeleteBug changed val do (
		RsSettingWrite "rsMaxBugStar" "DeleteOnSubmission" val
		RsBugstarMainRoll.bBugStarDeleteNodeSub = val
	)

	on chkAutoWarp changed val do (
		RsSettingWrite "rsMaxBugStar" "AutoWarpOnSelection" val
		RsBugNodeAutoWarp=val
	)
	
	on chkRememberBug changed val do (
		RsSettingWrite "rsMaxBugStar" "AutoRememberLastBug" val
		RsBugstarMainRoll.bBugRemember = val
	)
	
	on chkbugPersistant changed val do (
		RsSettingWrite "rsMaxBugStar" "bugPersistant" val
		RsBugstarMainRoll.bBugInView = val		
	)
	
	on chkZoomViewBug changed val do (
		RsSettingWrite "rsMaxBugStar" "ZoomViewBug" val
		RsBugstarMainRoll.bZoomViewBug = val	
	)
	
	
)

rollout RsBugstarImagePreview "Preview"
(
	dotNetControl pictbox "System.Windows.Forms.PictureBox"  --width:(RsBugstarAttachmentList.width-12) height:260 offset:[-10,0] 
	fn updateThisControl this_image =
	(
		pictbox.Image = this_image;
		pictbox.height = this_image.height;
		pictbox.width = this_image.width;
		RsBugstarImagePreview.height = pictbox.height;
		RsBugstarImagePreview.width = pictbox.width;
	)
)

rollout RsBugstarPropertys "Bug Info" width:400 height:120
(
	local bIsActive = false;
	----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Readonly Rollout!!!
	-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	group ""
	(
	button btnOpenClient "Show in Bugstar Client" width:160 offset:[0,-10] across:2 tooltip:"Show Bug in Bugstar Client"
	checkbutton chkbtnAutoWarp "Auto Warp is: " width:160 offset:[0,-10] tooltip:"Press to enable or disable auto warp in game"
	
	label lblClass "Class:" width:30 across:4 align:#left offset:[0,4]
	dotnetControl infoClassBox "System.Windows.Forms.Textbox" text:"" width:120 height:10  offset:[-40,0]
	label lblComponent "Component:" width:60 align:#left offset:[0,4]
	dotnetControl infoCompBox "System.Windows.Forms.Textbox" text:"" width:120 height:10 align:#left offset:[-30,0]
	label lblPriority "Priority:" width:40 across:4 align:#left offset:[0,4]
	dotnetControl infoPriorityBox "System.Windows.Forms.Textbox" text:"" width:120 height:10  offset:[-40,0]
	label lblcategory "Est. Time:" width:50 across:4 align:#left offset:[0,4]
	dotnetControl infoEstTimeBox "System.Windows.Forms.Textbox" text:"" width:120 height:10  offset:[-30,0]	
		
	button btnSelPrevBug "<- Prev Visible Bug" width:158 height:26 across:2
	button btnSelNextBug "Next Visible Bug ->" width:158 height:26		

	checkbutton chkbuttonFixed "Mark as Done" width:100 tooltip:"Quick mark bug as fixed"
	
		
	
	)
	local dnColour = dotNetClass "System.Drawing.Color"
	local backinfoColor = dnColour.FromArgb 211 202 202
	
	fn clearCrtls =(
		for ctrl in RsBugstarPropertys.controls where (classof ctrl == dotnetControl) do (
			ctrl.text = "";
		)
		RsBugstarPropertys.title = "Bug Info";
		chkbuttonFixed.enabled = false;
		
		
		
	)
	------------------------------------------------------------------
	---  Will update Info
	--- Input Bugstarnode
	------------------------------------------------------------------
	fn updateThisControl bugData =
	(		
		RsBugstarPropertys.title = "Bug info: "+bugData.id
		infoClassBox.text = bugData.category;
		
		if (hasproperty bugData #bugComponent) then 
			(infoCompBox.text = bugstar.lookupBugComponent(bugData.componentID);)
		infoPriorityBox.text =  bugData.Priority;		
		infoEstTimeBox.text =   BugstarTime.returnBugStarTimeFormatasString(bugData.estimatedTime)-- as string;  -- need to convert to days / hours
		chkbuttonFixed.enabled = true;
		
		if ($.pendingChanges != undefined) then (
			chkbuttonFixed.checked = true;
			chkbuttonFixed.text = "Is Done";
		)
		else (
			chkbuttonFixed.checked = false;
			chkbuttonFixed.text = "Mark as Done";
		)
	
	)
	
		-- REFACTOR!!!!
	fn selNextPrev prev:true justEdited:false visible:false= 
	(
		local bugNodes = for obj in helpers where (isKindOf obj RsBugNode) and (not obj.ishidden) and ((not justEdited) or (obj.pendingChanges != undefined)) collect obj
		if (bugNodes.count > 0) do
		(
			local thisNodeNum = findItem bugNodes $
			
			local increment = if prev then -1 else 1
			local selNum = thisNodeNum + increment
			
			case of 
			(
				(selNum < 1):(selNum = bugNodes.count)
				(selNum > bugNodes.count):(selNum = 1)
			)

			select bugNodes[selNum]
			
			if RsBugstarMainRoll.bZoomViewBug then 
			(
				--We make sure that helpers are unhidden before doing the zoom extents operation
				DisableSceneRedraw()
				HelpersVisibilityState = HideByCategory.Helpers
				HideByCategory.Helpers = false

				max tool zoomextents
				
				HideByCategory.Helpers = HelpersVisibilityState
				select bugNodes[selNum]
				EnableSceneRedraw()
			)
		)
		
	)
	
	fn UpdateAutoWarpStatus = (
		if RsBugNodeAutoWarp then (
			chkbtnAutoWarp.Text = "Auto Warp is: On"
			chkbtnAutoWarp.checked = true;
		)
		else (
			chkbtnAutoWarp.Text = "Auto Warp is: Off"
			chkbtnAutoWarp.checked = false;
		)
	)
	
	on chkbtnAutoWarp changed val do
	(
		RsBugNodeAutoWarp = val; 
		UpdateAutoWarpStatus()
	)
	
		
	on chkbuttonFixed changed val do
	(
		if val then
		(
			chkbuttonFixed.text = "Is Fixed";				
			RsBugstarEditDialog.addChange #comment "" -- Temp markup of bug to submit			
		)
		else
		(
			chkbuttonFixed.text = "Mark as Fixed";
			$.pendingChanges = undefined
			--RsBugSessionList.UpdateList();
		)
		RsBugstarEditDialog.setCtrlsToBugData();
	)
		
	
	on RsBugstarPropertys open do 
	(	
		infoClassBox.readonly = true;
		infoCompBox.readonly = true;
		infoPriorityBox.readonly = true;
		infoEstTimeBox.readonly = true;
		
		infoClassBox.BackColor = backinfoColor;
		infoCompBox.BackColor = backinfoColor;
		infoPriorityBox.BackColor = backinfoColor;
		infoEstTimeBox.BackColor = backinfoColor;
		chkbuttonFixed.enabled = false;
		
		UpdateAutoWarpStatus()			
	)
	
	on RsBugstarPropertys rolledUp state do
	(
		RsBugstarMainRoll.SetWindowHeight()
	)
	
	on btnSelPrevBug pressed do 
	(
		selNextPrev prev:true
		--if (isKindOf $ RsBugNode) do	
		--	RsBugstarEditDialog.edit $
	)
		
	on btnSelNextBug pressed do 
	(
		selNextPrev prev:false
		--if (isKindOf $ RsBugNode) do	
		--	RsBugstarEditDialog.edit $
	)
	
	on btnOpenClient pressed do 
	(
		if (iskindof $ RsBugNode) then (
			::bugstar.openBugInClient $.bugId
		)
	)
)

-- Summary Bug Info
-- Moved into its own rollout to can be closed by user if required.
rollout RsBugstarSummary "Summary / comments" width:400 height:20
(
	local bIsActive = false;
	----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Readonly Rollout!!!
	-- Lets use the MaxcustomControls dll
	-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	
	--dotNetControl splitter "System.Windows.Forms.SplitContainer" width:(RsBugstarSummary.width - (2 * 4)) height:140 offset:[-10,0];  - Sort out later	
	dotNetControl txtData "MaxCustomControls.MaxTextBox" width:(RsBugstarSummary.width - (2 * 4)) height:60 offset:[-10,0]
	dotNetControl txtComments "MaxCustomControls.MaxTextBox" width:(RsBugstarSummary.width - (2 * 4)) height:140 offset:[-10,0]
	local dnColour = dotNetClass "System.Drawing.Color"
	local textCol = (colorMan.getColor #windowText) * 255
	local textColour = dnColour.FromArgb textCol[1] textCol[2] textCol[3]
		
	local dnColour = dotNetClass "System.Drawing.Color"
	local backinfoColor = dnColour.FromArgb 211 202 202
		

	
	fn clearCrtls =(
		for ctrl in RsBugstarSummary.controls where (classof ctrl == dotnetControl) do (
			ctrl.text = "";
		)	
		RsBugstarSummary.title = "Summary/Comments ";
	)
	
	fn updateThisControl bugData=
	(
		RsBugstarSummary.title = "Summary/Comments: "+bugData.id;		
		
		txtData.text = replace_LF_with_CRLF (RsWordWrap bugData.summary (RsBugstarSummary.width - 2 ))	; 		
		
		-- Prob BG thread this or 			
		-- For now will just add the 1st comment
		if (bugData.comments.count > 0) then
			txtComments.text = bugData.comments[1];
			
		-- This Is SLOOOOOOOOWWWW...  disabled for now
		/*
		txtComments.text = ""
		for c in bugData.comments do (
			txtComments.text += (replace_LF_with_CRLF(c)+"\r\n\r\n");
		)
		*/		
	)
	
	on RsBugstarSummary open do 
	(
		-- Bug Summery Summary 
		--txtData.foreColor = textColour
		txtData.backColor = backinfoColor		
		txtData.readOnly = true
		txtData.multiline = true
		
		txtComments.multiline = true;
		txtComments.readOnly = true;		
		txtComments.scrollbars = txtComments.ScrollBars.vertical
		txtComments.wordWrap = true
		
		--txtData.scrollbars = txtData.ScrollBars.vertical
		txtData.wordWrap = true
		txtData.SelectionStart = 0
		txtData.SelectionLength = 0
		txtData.readonly = true
	)
	
	on RsBugstarSummary rolledUp state do
	(
		RsBugstarMainRoll.SetWindowHeight()
	)
)

-- Attachemnt List (Images)
-- We can grab the images as well :)
rollout RsBugstarAttachmentList "Attachments" width:400 height:320
(
	local bIsActive= false;
	label lblAttch "Attachments:" align:#left width:64 across:2
	dropdownList lstAttachments ""  width:90  offset:[-110,-4]
	dotNetControl pictbox "System.Windows.Forms.PictureBox"  width:(RsBugstarAttachmentList.width-12) height:260 offset:[-10,0] 
		
	local this_bugdata;
	local this_image;	
	
	fn clearCrtls =(
		pictbox.Image = undefined;
		lstAttachments.items = #();
		RsBugstarAttachmentList.Title = "No Attachments";
		
	)
	
	fn fullpreview = (
		try (destroyDialog RsBugstarImagePreview) catch ()
		if (this_image != undefined) then (	
			createDialog RsBugstarImagePreview style:#(#style_toolwindow, #style_titlebar, #style_sysmenu) pos:[RsBugstarAttachmentList.width+20,300 ]
			RsBugstarImagePreview.updateThisControl this_image
		)
		
	)
	
	fn updateImage index= 
	(
		local stream =bugstar.getAttachment this_bugdata.attachmentList[index];	
			if (stream != undefined) then (
				try (
					this_image  =(bugstar.convertStreamtoBitmap stream);
					pictbox.Image = this_image;
					-- Check if preview is open and update it
					try (
						if (RsBugstarImagePreview.open) then (
						RsBugstarImagePreview.updateThisControl this_image
						)	
					)
					catch ()				
					
				)
				
				catch (
					print "Prob a video"
					pictbox.Image = undefined;
					this_image = undefined;
					try (destroyDialog RsBugstarImagePreview) catch ()
				)
				
			)
			else 
			(
				try (destroyDialog RsBugstarImagePreview) catch ()	
			)

	)
	
	-- Can use html direct view in bug which might be quicker
	fn updateThisControl bugData=
	(
		this_bugdata = bugData;
		
		RsBugstarAttachmentList.Title = "Attachments:" +(this_bugdata.attachmentList.count as string) 
		lstAttachments.items = this_bugdata.attachmentList;
		if (bugData.attachmentList.count > 0) then
		(
			updateImage  1
			--RsBugstarAttachmentList.height = 320;
		)
		else (
			RsBugstarAttachmentList.Title = "No Attachments";
			pictbox.Image = undefined;
			try (destroyDialog RsBugstarImagePreview) catch ()
			--RsBugstarAttachmentList.height = 0;
		)				
	)
	
	on pictbox MouseDoubleClick e do (
		fullpreview()
	)
	
	on  lstAttachments selected val do  (
		updateImage val;
	)
	
	-- Initalizer --
	on RsBugstarAttachmentList open do
	(
		--AutoSize
		-- StretchImage
		pictbox.SizeMode = (dotnetclass "System.Windows.Forms.PictureBoxSizeMode").StretchImage;
		
		local toolTipObj = dotnetobject "System.Windows.Forms.ToolTip"
		toolTipObj.SetToolTip pictbox "Double click to display fullsize Image";
		toolTipObj.Active = True

	)
	
	on RsBugstarAttachmentList rolledUp state do
	(
		RsBugstarMainRoll.SetWindowHeight()
	)
)

-- List of bugs that have been edited by user
rollout RsBugSessionList "Edited Bugs Session" width:400 height:480
(
	local bIsActive= false;
	dotnetcontrol listviewbugs "System.Windows.Forms.Listview" width:(RsBugSessionList.width) height:460 offset:[-10,0]
	
	
	local this_bugdata;
	
	
	fn updateThisControl bugData =
	(		
		this_bugdata = bugData;
		local found=false;	
	)
	
	
	-- Collect all bugs that have been marked as done/ Editied
	-- Might need to check this a bit more
	fn UpdateList = (
		listviewbugs.Items.clear();
		local pendingBugsList = #()
		for obj in helpers where (isKindOf obj RsBugNode) and (obj.pendingChanges != undefined) do 
		(
			local newItem = dotNetObject "System.Windows.Forms.ListViewItem" ( obj.bugID)
			newItem.SubItems.add (obj.bugClass)
			newItem.SubItems.add ("")
			newItem.SubItems.add (obj.bugSummary)	
					
			append pendingBugsList newItem
		)
		listviewbugs.Items.AddRange pendingBugsList		
	)
	
	
	-- Update Time sumarries
	fn updateBugSessionTimes mins = (
		for i = 0 to (listviewbugs.Items.Count - 1) do
		(
			local listviewtiem = listviewbugs.items.item[i]
			listviewtiem.subitems.item[2].text = BugstarTime.returnBugStarTimeFormatasString(mins)
		)
	)

	
	-- Select Bug from List --
	fn Selectbug bugID= (
		local obj = getnodebyname ("Bug:"+bugID)
		if obj != undefined then (
			select obj
			if RsBugstarMainRoll.bZoomViewBug then (
				max tool zoomextents
			)
		)
	)
	
	on RsBugSessionList open do (
		
		listviewbugs.view = (dotnetclass "System.Windows.Forms.View").Details;
		listviewbugs.columns.add("Bug ID") 46;
		listviewbugs.columns.add("Class") 50;
		listviewbugs.columns.add("Time") 68;
		listviewbugs.columns.add("Summary") 200;		
		listviewbugs.fullRowSelect = true
		UpdateList()
	)
	
	on RsBugSessionList rolledUp state do
	(
		RsBugstarMainRoll.SetWindowHeight()
	)
	
	on listviewbugs itemSelectionChanged arg do
	(
		if arg.isSelected then (		
			Selectbug (arg.item.text)	
		)			
	)	
)

rollout RsBugstarEditDialog "Edit Bug" width:400 height:220
(
	local bIsActive= false;
	local bugSessionIndividualTime; -- Used to hold a bug session time for split between the number of bugs worked on
	local bugData, bugEditData
	local changeNames = #()
	local BugSessionChanges =#()
	
	
	local btnWidth = 30
	local btnHeight = 30
	local btnPadding = 4
	
	-- Buttons are created off-screen, so they don't show before initialisation:	
	dotNetControl btnCancel "System.Windows.Forms.Button" text:"û" width:btnWidth height:btnHeight pos:[btnPadding, -100]
	dotNetControl btnSave "System.Windows.Forms.Button" text:"<" width:btnWidth height:btnHeight pos:(btnCancel.pos + [btnWidth + btnPadding, 0])
	dotNetControl btnResolve "System.Windows.Forms.Button" text:"C" width:btnWidth height:btnHeight pos:(btnSave.pos + [btnWidth + btnPadding, 0])
	dotNetControl btnInfo "System.Windows.Forms.Button" text:"i" width:btnWidth height:btnHeight pos:(btnResolve.pos + [btnWidth + btnPadding, 0])
	dotNetControl btnWaive "System.Windows.Forms.Button" text:"D" width:btnWidth height:btnHeight pos:(btnInfo.pos + [btnWidth + btnPadding, 0])
	
	local dnButtons = #(btnCancel, btnSave, btnResolve, btnInfo, btnWaive)
	local dnButtonTooltips = #("Discard bug edit", "No special action -\nJust save changes to bug", "Set \"Resolve bug\" on submit", "Set \"Request more info\" on submit", "Set \"Request waive\" on submit")
	local toolTips

	
	----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	
	--dotNetControl RsBannerPanel "Panel" pos:[0,0] height:32 width:RsBugstarEditDialog.width
	--local bannerStruct = makeRsBanner dn_Panel:RsBannerPanel wiki:"Bugstar_Max_Tool" filename:(getThisScriptFilename())
	
			
	
	label lblTimeTaken "Add Time:\n(hours - required\nfor resolve)" width:100 height:40 pos:[btnWaive.pos.x + btnWidth +btnPadding , 8 + btnPadding]
	
	local hasTime = false
	
	DotNetControl txtHours "MaxCustomControls.MaxTextBox" width:72  pos:(lblTimeTaken.pos + [100,-1])	
	spinner spnTimeTaken "" Indeterminate:true type:#integer width:16 pos:(lblTimeTaken.pos + [171,1])
	
	dropdownList lstTimeTypes "" pos:(lblTimeTaken.pos + [106, 22]) width:80
	
	label lblComment "Add Comment:\n(required for resolve/more info/waive)" width:200 pos:[btnPadding,  btnHeight +8+ (2 * btnPadding) + 6] across:2 height:26
	local hasComment = false
	dotNetControl txtComment "System.Windows.Forms.TextBox" pos:(lblComment.pos + [0, 30]) \ 
		width:(RsBugstarEditDialog.width - (2 * btnPadding)) height:(RsBugstarEditDialog.height / 8)-- - lblComment.pos.y - 280)
	
	label lblStatus "xxxxxxx" align:#left offset:[-4,1]
			
	button btnPrevEdit "<- Prev Edit" across:5 tooltip:"Select previous bug-node with unsubmitted edits" width:68 align:#left offset:[-7,0] enabled:false
	button btnDiscardEdit "Discard Edit" offset:[-6,0] tooltip:"Discard edits made to this bug" width:68 pos:(btnPrevEdit.pos + [72,0]) enabled:false
	button btnNextEdit "Next Edit ->"  offset:[-4,0] tooltip:"Select next bug-node with unsubmitted edits" width:68 pos:(btnDiscardEdit.pos + [72,0]) enabled:false
	button btnDiscardAllEdits "Discard All Edits" offset:[10,0] tooltip:"Discard all unsubmitted bug-edits" width:84 enabled:false
	button btnCommitPending "Submit Edits" offset:[12,0] tooltip:"Submit all pending bug-edits" width:70 align:#right enabled:false
	
	local webDingFont = dotNetObject "System.Drawing.Font" "Webdings" 18
	local wingDingFont = dotNetObject "System.Drawing.Font" "Wingdings" 18
	local dnKnownColour = dotNetClass "system.Drawing.KnownColor"
	local dnColour = dotNetClass "System.Drawing.Color"
	local textCol = (colorMan.getColor #windowText) * 255
	local windowCol = (colorMan.getColor #window) * 255
	local textColour = dnColour.FromArgb textCol[1] textCol[2] textCol[3]
	local backColour = dnColour.FromArgb windowCol[1] windowCol[2] windowCol[3]
	local backinfoColor = dnColour.FromArgb 10 10 10
	local TimeBackColor = dnColour.FromArgb 211 202 202
		
	---------------------------------------------------------------------------------------------------------------
	--										BUG SESSION

		--- Read and Write to ini for Bug session info
	fn readBugSessionInfo = (
	
		local BugSessionChanges = #()
		local bugSessionValues = #("comment", "timeSpent", "timeType")
		for val in bugSessionValues do (
			local Sessionvalue = (RsSettingRead "rsMaxBugStarSession" val undefined)
			
			if Sessionvalue != undefined then (
				if val == "timeSpent" then (
					append BugSessionChanges (dataPair name:(val as name) value:(Sessionvalue as integer)	)
				)
				else (					
					append BugSessionChanges (dataPair name:(val as name) value:Sessionvalue	)
				)
			)				
		)
		
		-- Create a Temp bug object to hol dthe bug session
		bugEditData = bugstarBugEdit()
		bugData = bugstarBug()
		bugEditData.changes = BugSessionChanges;
		
		
	)
	
	
	--- Needs to be sorted --
	fn saveBugsessionInfo =
		(
			
			if (bugEditData!= undefined) then (  -- Means we are using our Bug session 
			
				if (bugEditData.changes.count != 0) then 
				(
					for changeIdx = 1 to changeNames.count do
					(
						RsSettingWrite "rsMaxBugStarSession" (bugEditData.changes[changeIdx].name) (bugEditData.changes[changeIdx].value) 
						
					)
				)
			)
		)		
	
	
	
	--------------------------------------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------------------------------------
	
		-- REFACTOR!!!!
	fn selNextPrev prev:true justEdited:false visible:false= 
	(
		print "THIS NEVER GETS CALLED"
		print "WHY DO WE HAVE IT?"
		print "DON'T ASK ME"
		
		local bugNodes = for obj in helpers where (isKindOf obj RsBugNode) and ((not justEdited) or (obj.pendingChanges != undefined)) collect obj
		if (bugNodes.count > 0) do
		(
			local thisNodeNum = findItem bugNodes $
			
			local increment = if prev then -1 else 1
			local selNum = thisNodeNum + increment
			
			case of 
			(
				(selNum < 1):(selNum = bugNodes.count)
				(selNum > bugNodes.count):(selNum = 1)
			)
			
			select bugNodes[selNum]

			if RsBugstarMainRoll.bZoomViewBug then 
			(
				max tool zoomextents
			)
		)
		
	)
	
	-- Add/change queued change, ready for bug-save:
	-- Input: [dataPair Name, Value to change]
	--
	fn addChange changeName changeVal = 
	(

		
		if (bugEditData == undefined) do return false;		
		if (not isValidNode bugEditData.obj) and (not RsBugSessionList.bisactive) do return false;
		
		

		local changeNum = findItem changeNames changeName
		
		if (changeNum == 0) do 
		(
			append changeNames changeName			
			changeNum = changeNames.count
		)
		
		bugEditData.changes[changeNum] = dataPair name:changeName value:changeVal
		
		If not RsBugSessionList.bisactive then (
		-- Update our bug node in view with the latest pending chnages
			if ($.pendingChanges != bugEditData) do 
			(
				$.pendingChanges = bugEditData
			)
		)
		-- Update Our Ini with the lastest pending chnages fo rthe bug session
		else (
			saveBugsessionInfo()
		)

	
	)
	
	
	fn setEnabledColours = 
	(
		for ctrl in dnButtons do 
		(
			ctrl.foreColor = if ctrl.enabled then textColour else dnColour.gray
			--ctrl.invalidate()
		)
		
	)
	
	fn setCommitable = 
	(
		-- Set up "Submit Edits" button:
		local pendingCount = 0
		for obj in helpers where (isKindOf obj RsBugNode) and (obj.pendingChanges != undefined) do 
		(
			pendingCount += 1
		)
		
		local commitPending
		
		if (pendingCount == 0) then 
		(
			lblStatus.text = ""
			commitPending = false
		)
		else 
		(
			lblStatus.text = (pendingCount as string) + " bug" + (if (pendingCount == 1) then " has" else "s have") + " unsubmitted changes"
			commitPending = true
		)
		
		local committableCtrls = #(btnPrevEdit, btnNextEdit, btnCommitPending, btnDiscardAllEdits)
		
		-- If modifier-panel is visible, include its "Submit Edits" button in enablement-changes:
		if (bugEditData != undefined) and (isValidNode bugEditData.obj) do 
		(
			append committableCtrls bugEditData.obj.params.btnCommitPending
		)
		
		btnDiscardEdit.enabled = (bugEditData != undefined) and (isValidNode bugEditData.obj) and (bugEditData.obj.pendingChanges != undefined)
		
		committableCtrls.enabled = commitPending
	)
	
	fn setEnabledCtrls = 
	(
		---
		txtComment.enabled = true;
		--btnSelPrevBug.enabled = true;
		--btnSelNextBug.enabled = true;
		spnTimeTaken.enabled = true;
		lstTimeTypes.enabled = true;
		lblComment.enabled = true;
		lblStatus.enabled = true;
		lblTimeTaken.enabled = true;
				
		---
		
		hasComment = (txtComment.text != "")
		hasTime = (spnTimeTaken.value > 0)
		
		if (bugdata != undefined) do 
		(
			local changeMade = hasComment or (spnTimeTaken.value != bugdata.timeSpent)
			btnSave.enabled = changeMade
		)
		
		if (not hasTime) do 
		(
			spnTimeTaken.Indeterminate = True
		)
		
		#(btnInfo, btnWaive).enabled = hasComment
		btnResolve.enabled = (hasComment and hasTime)
		
		txtHours.enabled = hasTime;
		
		setEnabledColours()
		setCommitable()
	)
	
	fn setDisableCtrls = 
	(	
		
		
		-- Disable every dam control!!!
		for ctrl in RsBugstarEditDialog.controls do (
			ctrl.enabled = false;
		)
		-- Prefernce: If user wants to keep bug ino in view whne bug not selected
		if not RsBugstarMainRoll.bBugInView then 
		(
			-- Disable controls on other rollouts --
			-- Do a cehck in the control is its acvive
			
			if RsBugstarPropertys.bisactive then RsBugstarPropertys.clearCrtls();
			if RsBugstarAttachmentList.bisactive then RsBugstarAttachmentList.clearCrtls()
			if RsBugstarSummary.bisactive then RsBugstarSummary.clearCrtls()
			-- Preview windwo might be open or not
			try(RsBugstarImagePreview.clearCrtls();)catch () 
		)
		
		
		--btnNextEdit.enabled = false;
		setEnabledColours();

	)
	
	
	fn closeTool = 
	(
		print "no bug selected"

	)
	
	----------------------------------------------------------------------------------------------------------------------------------------------
	--			EVENT CALLED FROM MAIN UPDATE FUNCTION	
	----------------------------------------------------------------------------------------------------------------------------
	fn setCtrlsToBugData = 
	(
		-- UPDATE	
		
		RsBugstarEditDialog.title = ""
		txtComment.text = ""
		RsBugstarSummary.txtData.text = ""
		txtHours.text = "";
		
		
		-- Set all buttons to default back-colours:
		dnButtons.backColor = backColour
		
		spnTimeTaken.Indeterminate = true
		-- Set Text/Titles to default
			
		setCommitable()
		
		
		if (bugEditData == undefined)  do return false
		if (not isValidNode bugEditData.obj) and (not RsBugSessionList.bisactive) do return false		

		
		local bugTimeSpent = bugData.timeSpent
		local bugTimeType = bugData.timeType
		

		
		hasComment = false
		txtComment.text = ""		

		-- Bug Summary TextBox--
		if RsBugstarSummary.bisactive then RsBugstarSummary.updateThisControl(bugdata);
		-- Bug Property Table Update --
		if RsBugstarPropertys.bisactive then RsBugstarPropertys.updateThisControl(bugdata);
		-- Bug Attachment List Update --
		if RsBugstarAttachmentList.bisactive then  RsBugstarAttachmentList.updateThisControl(bugdata);
		
		
		local pendingActionNum = case bugEditData.action of 
		(
			"ACTION_RESOLVE":3
			"ACTION_REQUEST_MORE_INFO":4
			"ACTION_WAIVE":5
			Default:2
		)
		dnButtons[pendingActionNum].backColor = dnColour.fromKnownColor dnKnownColour.MenuHighlight

		
		if RsBugSessionList.bisactive then	(
				RsBugstarEditDialog.title = "Edit Bug Session List " 
			)
			else	(
				RsBugstarEditDialog.title = "Edit Bug: " + (bugEditData.obj.bugId as string)
			)
		

		if (bugEditData.changes.count != 0) do 
		(
			-- Set up new-comment field:
			local changeIdx = findItem changeNames #comment
			if (changeIdx != 0) do 
			(
				hasComment = true
				txtComment.text = bugEditData.changes[changeIdx].value
			)
			
			-- Get edited time-spent:
			local changeIdx = findItem changeNames #timeSpent
			if (changeIdx != 0) do 
			(
				bugTimeSpent = bugEditData.changes[changeIdx].value 
			)
			
			-- Get edited time-type:
			local changeIdx = findItem changeNames #timeType
			if (changeIdx != 0) do 
			(
				bugTimeType = bugEditData.changes[changeIdx].value
			)
		)				
			

		-- Refresh selected bug-node's rollout:
		if isKindOf $ RsBugNode do 
		(
			$.params.open = false
			$.params.open = true
		)
	
		
		if (bugTimeSpent > 0) do 
		(
			spnTimeTaken.value = bugstarTime.convertMinstoSpinnerTime(bugTimeSpent);
			local timeformat = bugstarTime.convertMinsToBugStarTimeFormat(bugTimeSpent);			
			txtHours.text =bugstarTime.formatTimetoString(timeformat);

		)
		
		local timeTypeIdx = findItem lstTimeTypes.items bugTimeType
		if (timeTypeIdx == 0) do (timeTypeIdx = 1)
		lstTimeTypes.selection = timeTypeIdx
	
		-- Update the controls
		setEnabledCtrls()
	)
	
	

	
	-- Update the hours in the Time Spinner
	-- XML is save in Minutes!!!
	-- Retun Mins
	fn updateHours = 
	(
		local mins = bugstarTime.convertSpinnerValToMins(spnTimeTaken.value);
		local timeformat = bugstarTime.convertMinsToBugStarTimeFormat(mins);
		txtHours.text= bugstarTime.formatTimetoString(timeformat);
		mins;  -- return Mins		
	)
	
	-- Detete bugs from viewport
	-- Input: Array of Nodes
	--
	fn updateViewBugs commitList= 
	(
		if RsBugstarMainRoll.bBugStarDeleteNodeSub then (   -- Set in preferences if we want the bug node to be delted after we fix it
			local deletelist = #()
			for obj in commitList where  (isKindOf obj RsBugNode) do (
				append deletelist obj
			)
			delete deletelist;
		)
		
	)
	
	--
	-- Input Comment
	-- We need to copy the comment to all the bugs in the bug submission
	-- Only if they have no comment text and are not undefined
	fn UpdateBugsforBugSession = 
	(		
		-- Update with the split out time
	
		for change in bugEditData.changes do (
			if change.name == #timeSpent then (
				change.value = bugSessionIndividualTime;
			)
		)
			--local changeIdx = findItem changeNames changeName 
			for obj in helpers where (isKindOf obj RsBugNode) and (obj.pendingChanges != undefined) do 
			(					
				-- Update all bugs with are bus session info
				obj.pendingchanges = bugEditData;

			)

	)
	
	
	
	fn updateBugSessionTime = (
		if RsBugSessionList.listviewbugs.Items.Count > 0 then (
			local totalmins = updateHours();
			local mins = totalmins / RsBugSessionList.listviewbugs.Items.Count
			bugSessionIndividualTime = mins;  -- used to track our last set time
				-- Divide mins by number of bugs
				-- Update the summary
			RsBugSessionList.updateBugSessionTimes(mins);
		)
	)
	
	---------------------------------------------------------------------------------------------------------
	--					EVENT HANDLERS
	---------------------------------------------------------------------------------------------------------
	
	on txtComment KeyPress val do 
	(
		if ((bit.charAsInt val.keyChar) == 27) do -- Escape pressed
		(
			closeTool()
		)
	)

	on txtComment keyUp s e do
	(
		case of 
		(
			(e.KeyCode == e.KeyCode.Enter):
			(
				s.selectedtext = (dotNetClass "System.Environment").newline
			)
		)
		
		addChange #comment txtComment.text
		
		setEnabledCtrls()
	)
	
	on spnTimeTaken changed val do 
	(
		if RsBugSessionList.bisactive then (
			updateBugSessionTime()
		)
		
		addChange #timeSpent (updateHours())
		
		setEnabledCtrls()
	)
	
	on lstTimeTypes selected num do 
	(
		addChange #timeType lstTimeTypes.selected
		setEnabledCtrls()
	)
	
	on btnCancel click do 
	(
		
		local bugObj = bugEditData.obj
		
		if isValidNode bugObj then 
		(
			bugObj.pendingChanges = undefined
			bugEditData = bugstarBugEdit obj:bugObj
			setCtrlsToBugData()
		)
		else 
		(
			closeTool()
		)
	)
	
	on btnSave click do 
	(
		bugEditData.action = undefined
		setCtrlsToBugData()
	)

	on btnResolve click do 
	(
		bugEditData.action = "ACTION_RESOLVE"
		setCtrlsToBugData()
	)
	
	on btnInfo click do 
	(
		bugEditData.action = "ACTION_REQUEST_MORE_INFO"
		setCtrlsToBugData()
	)
	
	on btnWaive click do 
	(
		bugEditData.action = "ACTION_WAIVE"
		setCtrlsToBugData()
	)
	
	-- Select previous/next edited bug-node:
	on btnPrevEdit pressed do 
	(
		$.selNextPrev prev:True justEdited:True
	)
	on btnNextEdit pressed do 
	(
		$.selNextPrev prev:False justEdited:True
	)
	
	on btnDiscardEdit pressed do 
	(
		bugEditData.obj.pendingChanges = undefined
		--RsBugSessionList.UpdateList()
		select selection
	)
	
	on btnDiscardAllEdits pressed do 
	(
		local bugObjs = for obj in helpers where (isKindOf obj RsBugNode) collect obj
		bugObjs.pendingChanges = undefined
		--RsBugSessionList.UpdateList()
		select selection
	)
	
	on btnCommitPending pressed do 
	(
		-- Lets update all our bugs with our default bugs sesssion info
		if RsBugSessionList.bisactive then (			
			UpdateBugsforBugSession()
			
		)
		
		-- Update our Viw with sucessful submitted bugs
		local commitList = bugstar.commitEdits()	
		updateViewBugs(commitList)
		
		--
		bugEditData = bugstarBugEdit obj:bugObj
		select selection
	)
	
	
	-- CAlled JUst whne we are in a Bug Session --
	fn editBugSession = 
	(
		-- Read in last bug session from Ini
		readBugSessionInfo();
		-- Update our bug session Times
		
		-- Used to track what chnages we have made to this bug session		
		--BugSessionChanges = for change in bugEditData.changes collect change.name
		changeNames  = for change in bugEditData.changes collect change.name
		-- Update our Viewable Controls
		setCtrlsToBugData()
		updateBugSessionTime();
	)
	
	on RsBugstarEditDialog rolledUp state do
	(
		RsBugstarMainRoll.SetWindowHeight()
	)

	------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	-- Main Selection 
	-- Will donwload the bug info from the rest server
	-- NOt called for bug session
	-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	fn edit bugObj = 
	(	
		------ Downlaod Bug info from server ------
		
		local bugId = bugObj.bugId
		bugdata = bugstar.getBug bugId

		------------------------------------------------

		case of 
		(
			(bugdata.state != "DEV"):
			(
				if (queryBox ("Max-edits are only allowed when bug-status is \"DEV\".\n\nDo you want to open bug " + bugId as string + " in the Bugstar client instead?") title:"Warning: Bug status isn't \"DEV\"") do 
				(
					bugstar.openBugInClient (bugdata.Id)
				)				

			)
		)
		
		-- Retrieve previously-stored pending changes from bug-node:
		if (bugObj.pendingChanges == undefined) then 
		(
			bugEditData = bugstarBugEdit obj:bugObj
		)
		else 
		(
			bugEditData = bugObj.pendingChanges
		)

		changeNames = for change in bugEditData.changes collect change.name
		
		
		setCtrlsToBugData()
		
		OK
	)
	
	fn createRoll objs:$selection = 
	(
		--if RsBugSessionList.bisactive then return;
		
		
		local bugObj = objs[1]		

	
		if (objs.count == 1) and (isValidNode bugObj) and (isKindOf bugObj RsBugNode) and (bugObj.bugId != "") then 
		(
			
			------ Remember last bug worked on --------
			RsBugstarMainRoll.sLastBugNode = bugObj.Name
			---------------------------------------------------------
			local rollPos = unsupplied
			
			RsBugstarEditDialog.edit bugObj
		)
		else -- Set to null object
		(
			bugEditData = undefined
			setDisableCtrls();

		)
	)
	
	
	--
	-- Retrieve the Users session Bug session Info
	fn getlocalBugSeesionInfo = (
		txtComment.text = BugSessionComment;
	)
	
	----------------------------------------------------------------------------------------------------------------------------------------------------------
-- 	EVENT HANDLERS
	----------------------------------------------------------------------------------------------------------------------------------------------------------
	
	-- Called on selcetion changed, its alwasy open so we don't want to keep running this whole fucntion
	on RsBugstarEditDialog open do 
	(	
		lstTimeTypes.items = bugstar.getTimeTypes() -- move to global
		setEnabledCtrls()
		
		toolTips = for btnNum = 1 to dnButtons.count collect 
		(
			local toolTipObj = dotnetobject "System.Windows.Forms.ToolTip"
			toolTipObj.SetToolTip dnButtons[btnNum] dnButtonTooltips[btnNum]
			toolTipObj.Active = True
		)
		
		#(btnCancel, btnSave, btnResolve, btnWaive).font = wingDingFont
		#(btnInfo).font = webDingFont
		
		dnButtons.FlatStyle = dnButtons[1].FlatStyle.PopUp
		
		-- Move now-initialised buttons into view:
		dnButtons.pos.y =  btnPadding+8
		
		txtComment.foreColor = textColour
		txtComment.backColor = backColour
		txtComment.multiline = true
		txtComment.acceptsTab = true
		txtComment.acceptsReturn = true
		txtComment.scrollbars = txtComment.ScrollBars.vertical
		txtComment.wordWrap = true
		txtComment.SelectionStart = 0
		txtComment.SelectionLength = 0
		txtHours.backcolor = TimeBackColor

		setDisableCtrls();
		
		if RsBugSessionList.bisactive then (
			callbacks.removescripts id:#RsBugstarEditDialog
			-- If we have bug nodes marked fixed in Max then retrieve our last bug session
			if RsBugSessionList.listviewbugs.Items.Count > 0 then (
				editBugSession()
			)
			else (
				bugEditData = undefined
				setDisableCtrls();
			)
		)
		
		else
		(
			callbacks.addscript #selectionSetChanged "RsBugstarEditDialog.createRoll()" id:#RsBugstarEditDialog
			-- retrieve any last worked on node		
			obj = getnodebyname RsBugstarMainRoll.sLastBugNode
			if obj != undefined then select obj
			--createRoll obj:$
		)
	)
	
	on RsBugstarEditDialog close do 
	(
		--cleanup
		bugData = undefined
		bugEditData = undefined
		
		callbacks.removescripts id:#RsBugstarEditDialog
		destroydialog RsBugstarImagePreview
	)
	
	on RsBugstarEditDialog rolledUp state do
	(
		RsBugstarMainRoll.SetWindowHeight()
	)
)





--RsBugstarEditDialog.createRoll()