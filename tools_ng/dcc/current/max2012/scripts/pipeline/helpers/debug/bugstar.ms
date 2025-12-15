--
-- Functions to load data from Bugstar server
--
-- Neal D Corbett
-- Rockstar Leeds
-- 21/06/2011
-- Updated Mark Harrison-Ball
-- 19/11/2012

global bugstar = undefined

-- Parameters with defined defaults are loaded as values instead of strings:
struct bugstarBug 
(
	id, 
	uri,
	summary = "", 
	description = "", 
	developer, 
	tester, 
	category, 
	state, 
	priority, 
	componentID ="", 					-- [intergar] Componet ID
	attachmentList = #(),  	-- [Intergars array] List of Indexs of any attachments tied to the bug
	tagList = #(),
	pos = [0,0,0], 
	collectedOn, 
	attempts = 0, 
	verifications = 0, 
	
	timeSpent = 0,
	timeType,
	
	estimatedTime = 0,
	isWorking = false,
	isOnHold = false,
	progress = 0,
	comments,
	showText
)

-- Stores data used to edit bugs on server, before edits are committed:
struct bugstarBugEdit 
(
	obj, -- Bug node
	action, -- Bug-submit action (undefined for just change-saving)
	changes = #() -- Attribute names/values to change
)



-- Rollout used by Bugstar.Login()
try (destroyDialog RsBugstarLoginDialog) catch ()
rollout RsBugstarLoginDialog "Bugstar Login" width:300
(
	local bugstar
	local standAlone = true
	local ctrlPositions
	
	local textWidth = 280
	label messageLabel "" align:#left width:textWidth height:300
	
	editText txtServerUri "Server:" offset:[5,-300] align:#right width:280 height:20
	
	label lblUserPass "User:                                             Password:" align:#left offset:[-1,-3]
	editText txtUsername "" width:160 height:20 across:2 align:#left offset:[-5,-3]
	dotNetControl txtPassword "System.Windows.Forms.TextBox" width:120 align:#right offset:[5,-3]

	button btnLogin "Login" width:100 align:#left offset:[0,4] across:2
	button btnCancel "Cancel" width:100 align:#right offset:[0,4]
	
	fn setupLoginCtrls = 
	(
		messageLabel.text = RsWordWrap (trimRight bugstar.lastError) textWidth
		
		-- Keep a copy of the original control-positions, to revert to if function is re-run:
		if (ctrlPositions == undefined) then 
		(
			ctrlPositions = for ctrl in RsBugstarLoginDialog.controls collect ctrl.pos
		)
		else 
		(
			-- Restore control positions if re-running:
			for n = 1 to ctrlPositions.count do 
			(
				RsBugstarLoginDialog.controls[n].pos = ctrlPositions[n]
			)
			
			if bugstar.lastError == "" then 
			(
				messageLabel.text = "Login successful!"
			)
			else 
			(
				-- Clear password text for retry:
				txtPassword.text = ""
			)
		)
		
		-- Clear error-message:
		bugstar.lastError = ""

		local textHeight = (RsGetTextExtent messageLabel.text).y

		-- Shift other controls down to fit text:
		for ctrl in RsBugstarLoginDialog.controls where (ctrl != messageLabel) do 
		(
			ctrl.pos.y += textHeight
		)
		
		-- Resize rollout:
		RsBugstarLoginDialog.height = btnCancel.pos.y + 30
	)
	
	fn cancelPressed = 
	(
		bugstar.loginCancelled = true
		bugstar.lastError = "Login cancelled"
		destroyDialog RsBugstarLoginDialog
	)
	
	fn loginPressed = 
	(
		if (txtPassword.text == "") do (return cancelPressed())
		
		bugstar.setServerName txtServerUri.text
		
		bugstar.username = txtUsername.text
		bugstar.SetPassword txtPassword.text
		
		bugstar.login()
		
		destroyDialog RsBugstarLoginDialog
	)
	
	on txtPassword KeyPress val do 
	(
		case of 
		(
			(val.keyChar == "\r"):(loginPressed()) -- Enter pressed
			((bit.charAsInt val.keyChar) == 27):(cancelPressed()) -- Escape pressed
		)
	)
	
	on btnLogin pressed do 
	(
		loginPressed()
	)
	
	on btnCancel pressed do 
	(
		cancelPressed()
	)
	
	on RsBugstarLoginDialog open do 
	(
		bugstar = ::bugstar
		bugstar.loginCancelled = false
		setupLoginCtrls()
		
		-- Set up dotNet password-box:
		txtPassword.Height = 20
		txtPassword.multiLine = true
		txtPassword.acceptsTab = true
		txtPassword.PasswordChar = "*"
		setFocus txtPassword
		
		-- Set password-box colors to match UI:
		local textCol = (colorMan.getColor #windowText) * 255
		local windowCol = (colorMan.getColor #window) * 255
		local DNcolour = dotNetClass "System.Drawing.Color"
		txtPassword.foreColor = DNcolour.FromArgb textCol[1] textCol[2] textCol[3]
		txtPassword.backColor = DNcolour.FromArgb windowCol[1] windowCol[2] windowCol[3]
		
		-- Get values from Bugstar struct:		
		txtServerUri.text = bugstar.serverUri
		txtUsername.text = bugstar.username
		txtPassword.text = if (bugstar.GetPassword() == Undefined) then "" else bugstar.GetPassword()
	)
)

-- THIS WILL BE PUT INTO a DLL later on
struct bugstarStruct 
(
	private 
	
	_password = "",
	
	public
	
	-- Maximum number of bugs that will appear on a REST page (200 is max allowed, at time of writing)
	MAX_BUG_COUNT = 200, 
	
	-- Full bugstar webacces info here:
	--Https://devstar.rockstargames.com/wiki/index.php/bugstar_Rest_interface
	
	-- Image Views
	--https;//rsgedibgs8.rockstar.t2.corp:8443/AttachmentService-1.0/DownloadAttachment?id=####
	--https://rest.bugstar.rockstargames.com:8443/AttachmentService-1.0/DownloadAttachment?id=1276687
	
	/*
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/
		- list of projects
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/1546/Users
		- list of users by project
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/1546/Missions
		- list of missions by project
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/1546/Maps/
		- list of maps by project
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/1546/Maps/35447/Grids
		- list of grids by project then map
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/1546/CurrentUser
		- extended information about the current user by project
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/1546/Users/1467/Bugs/Searches/OpenByLocation?radius=500&x=100&y=300&z=100
		– list of bugs at a specific location and radius on the map, by project then user
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/1546/Bugs/752742
		- extended bug information by project then bug id	
		
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/1546/Components
	    - List all the componetns
	
	
	
	ADDING BUG TIME:
	To get a list of time records on a bug:
	Projects/PROJECT_ID/Bugs/BUG_ID/BugTimeRecords
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/1546/Bugs/561247/BugTimeRecords

	GET a blank time record:
	Projects/PROJECT_ID/Bugs/BUG_ID/BugTimeRecord
	https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/1546/Bugs/561247/BugTimeRecord
	POST the filled out time record back to this address. 
	(time in minutes)

	You will need to fill out the timeType, valid values are at:
	Projects/PROJECT_ID/BugTimeTypes
	https://rsgedibgs2.rockstar.t2.corp:8443/BugstarRestService-1.0/rest/Projects/1546/BugTimeTypes

	Also put in the ID of the user to attribute the time to, the amount of time (minutes), and a comment.
	*/
	
	-- Functions will print verbose info if this is true:
	debug = False,

	serverUri = "https://rest.bugstar.rockstargames.com:8443", -- (Live server)
	serverAttachUri = "https://attachments.bugstar.rockstargames.com:8443", -- (Attachment server)

	rootUri = "/BugstarRestService-1.0/rest/Projects/",
	projUri,
	attchUri = "/AttachmentService-1.0/", --(Attachment access)
	projattchUri,
	
	username = sysInfo.username,
	users,
	usersById,
	userId,
	
	password = "",
	lastError = "",
	loginCancelled = false,
	
	maps,
	searches,
	
	bugTimeTypes,
	
	ComponentTypes,	-- compoentID's (name,id)
	TagList,
	
	-- These bug-fields are requested by searches:
	getBugFieldsString = "fields=Id,Component,Category,X,Y,Z,State,TagList",
	
	dnAscii = DotNetObject "System.Text.ASCIIEncoding",
	dnConvert = DotNetClass "System.Convert",
	
	-- Accessor-functions for private Password value
	fn GetPassword = 
		return _password,
	fn SetPassword newVal = 
		_password = newVal,
	
	fn HasValidPassword = 
	(
		local validPass = (_password != Undefined) and (_password != "")
		
		if debug do 
			Format "bugstar.hasValidPassword: %\n" validPass
		
		return validPass
	),
	
	fn setServerName newName = 
	(
		serverUri = newName
		projUri = serverUri + rootUri + (RsProjectGetBugstarId() as string) + "/"
	),
	
	fn setAttachmentServerName newName =
	(
		attachserverUri = newName
		projattchUri = attachserverUri +attchUri
	),
	
	fn login password: = 
	(
		if (this.projUri == Undefined) do 
			this.Init()
		
		if debug do 
		(
			format "bugstar.login()\n"
		)
		
		if (password == Unsupplied) do 
		(
			password = ""
			
			-- Get password from Perforce struct, if it's been set there already
			local p4Password = gRsPerforce.p4password
			if (IsKindOf p4Password String) do 
				password = p4Password
		)
		
		if (password != "") then 
		(
			-- Don't show login-dialog if a non-empty password was supplied
			bugstar.SetPassword password
		) 
		else 
		(
			-- Show login-dialog
			CreateDialog RsBugstarLoginDialog width:300 modal:true --style:#(#style_titlebar, #style_border)
			
			-- Do nothing extra if cancelled:
			if loginCancelled do 
				return HasValidPassword()
		)
		
		try 
		(
			-- Make sure we're using modern security standards
			if debug do 
				Format "\tSetting up HTTP Security Protocols...\n"
			local dnProtocolClass = DotnetClass "System.Net.SecurityProtocolType"
			local securityProtocols = Dotnet.CombineEnums dnProtocolClass.SSL3 dnProtocolClass.TLS11 dnProtocolClass.TLS12
			(DotnetClass "System.Net.ServicePointManager").SecurityProtocol = securityProtocols
			
			-- Run test-get, which will trigger login again if it fails:
			if debug do 
				Format "\tTesting login credentials...\n"			
			local testStream = bugstar.GetStreamFromUri (serverUri + rootUri)
			
			if (testStream == undefined) then 
			(
				return false
			) else 
			(
				testStream.dispose()
				return true
			)
		)
		catch 
		(
			bugstar.SetPassword ""
			print "!!!"
			format "LOGIN FAILURE"
			print (getCurrentException())
			print "!!!"
			return false
		)
	),
	
	fn GetHttp uri = 
	(
		if debug do 
			format "bugstar.getHttp %\n" uri
		
		local loggedIn = True
		if (not hasValidPassword()) do 
			loggedIn = this.Login()
		if (not loggedIn) do 
			return Undefined
		
		local http = (dotNetClass "System.Net.HttpWebRequest").Create(dotNetObject "System.Uri" uri)

		local authString = bugstar.username + "@rockstar.t2.corp:" + bugstar.GetPassword()
		
		local authBytes = dnAscii.GetBytes authString
		local auth = dnConvert.ToBase64String authBytes
		http.Headers.Add "Authorization" ("Basic " + auth)
		
		return http
	),
	
	fn errorAction uri = 
	(
		local dotNetError = "-- Runtime error: dotNet runtime exception: *"
		
		-- Strip dotNet-error bit from exception:
		if (matchPattern lastError pattern:dotNetError) do (lastError = substring lastError dotNetError.count -1)
		
		format "Bugstar connection error: '%'\n  URI: %\n" lastError uri
		
		-- React to different error-messages:
		case of 
		(
			(matchPattern lastError pattern:"*401*"):
			(
				format "Invalid username/password!\n"
				bugstar.SetPassword ""
			)
			(matchPattern lastError pattern:"*500*"):()
			(matchPattern lastError pattern:"No connection could be made because the target machine actively refused it*"):
			(
				messageBox "Bugstar server is currently down, please try again later" title:"Bugstar connection failure"
			)
			default:(bugstar.SetPassword "")
		)
		
		return undefined
	),
	
	fn GetStreamFromUri uri = 
	(
		if debug do 
			format "bugstar.GetStreamFromUri %\n" uri
		
		local stream = Undefined
		
		lastError = ""
		try 
		(
			local http = this.GetHttp uri
			
			if (http == Undefined) do 
				return Undefined
			
			local response = http.GetResponse()
			
			if debug do 
				Format "Response ContentType: %\n" (response.ContentType)
			
			stream = response.GetResponseStream()
		)
		catch 
		(
			lastError = getCurrentException()
			return (errorAction uri)
		)
		
		return stream
	),
	
	fn saveStringToUri uri saveString = 
	(
		local retVal = true
		
		if debug do 
		(
			format "bugstar.saveStringToUri %\n" uri
		)
		
		lastError = ""
		
		local stringBytes = dnAscii.GetBytes saveString
		local memStream = dotnetobject "System.IO.MemoryStream" stringBytes
		local dataStream
		
		try 
		(
			local http = getHttp uri
			if (http == undefined) do return undefined

			pushPrompt ("Saving edited bug: " + uri)
			
			http.Method = "POST"
            http.ContentLength = memStream.Length;
            http.ContentType = "application/xml";
            
			dataStream = http.GetRequestStream();
            memStream.CopyTo dataStream
			
            dataStream.Close()
            memStream.Close()

            local response = http.GetResponse()
            --local stream = response.GetResponseStream()
		)
		catch 
		(
			lastError = getCurrentException()
			errorAction uri
			retVal = undefined
		)
		
		memStream.dispose()
		if (dataStream != undefined) do (dataStream.dispose())
		
		popPrompt()
		
		return retVal
	),	
	
	fn getXmlFromUri uri = 
	(
		if debug do 
			Format "bugstar.getXmlFromUri %\n" uri
		
		DisplayTempPrompt ("Getting file: " + uri) 100
		
		local stream = this.GetStreamFromUri uri
		if (stream == undefined) do 
		(
			RemoveTempPrompt()
			return Undefined
		)
		
		-- Get xml-string from http stream
		local reader = DotNetObject "System.IO.StreamReader" stream
		local xmlString = reader.ReadToEnd()
		
		reader.Dispose()
		stream.Dispose()
		
		if (xmlString.count == 0) do 
		(
			Format "Error: XML STRING EMPTY!!! \t%\n" uri
			
			RemoveTempPrompt()
			return Undefined
		)
		
		local xmlDoc = XmlDocument()
		
		try 
		(
			xmlDoc.init()
			xmlDoc.document.LoadXml xmlString
			--Format "XML LOAD SUCCESS:\t%\n" uri
		)
		catch 
		(
			Format "XML LOAD FAIL:\t\t%\n" uri
			xmlDoc = undefined
		)
		
		RemoveTempPrompt()
		
		return xmlDoc
	),
	
	fn getItemsFromUri uri itemName useStruct = 
	(
		if debug do 
		(
			format "bugstar.getItemsFromUri %\n" uri
			local timeStart = timeStamp()
		)
		
		local readXml = getXmlFromUri uri
		if (readXml == undefined) do return undefined
		
		local outArray = #()
		
		local xmlNodes = readXml.document.DocumentElement.childNodes
		
		if (xmlNodes.count != 0) do 
		(
			for n = 0 to (xmlNodes.count - 1) do 
			(
				local xmlElem = xmlNodes.item[n]
				
				if (xmlElem.name == itemName) do 
				(
					local itemData = useStruct()
					
					for attrId = 0 to (xmlElem.childNodes.count - 1) do 
					(
						local attrElem = xmlElem.childNodes.item[attrId]
						
						if (hasProperty itemData attrElem.name) do 
						(
							setProperty itemData attrElem.name attrElem.innerText
						)
					)

					append outArray itemData
				)
			)
		)
		
		if debug do
			format "-- took %s\n" ((timeStamp() - timeStart) / 1000.0)
		
		return outArray
	),
	
	fn readLinkNode xmlNode = 
	(
		if debug do 
		(
			format "bugstar.readLinkNode\n"
		)
		
		local nextLink = false
		local linkUri
		
		for n = 0 to (xmlNode.attributes.count - 1) do 
		(
			local linkAttrib = xmlNode.attributes.itemOf[n]
			
			case linkAttrib.name of 
			(
				"rel":(nextLink = true)
				"href":(linkUri = linkAttrib.value)
			)
		)
		
		if not nextLink do 
		(
			linkUri = undefined
		)
		
		return linkUri
	),
	
	fn getItemCount uri = 
	(
		if debug do 
		(
			format "bugstar.getItemCount %\n" uri
		)
		
		-- Set to 1 bug per page, to minimise download:
		local argSeparator = if (findString uri "?") == undefined then "?" else "&"
		local shortListUri = uri + argSeparator + "pageSize=1"
		
		local bugsXml = getXmlFromUri shortListUri
		
		if (bugsXml == undefined) do 
		(
			format "Failed to get XML: %\n" listUri
			return undefined
		)
		
		local rootNode = bugsXml.document.DocumentElement
		
		-- Returns undefined if "totalBugs" attribute isn't found:
		local bugNumAttr = rootNode.attributes.getNamedItem "totalBugs"
		
		if (bugNumAttr == undefined) then 
		(
			return rootNode.childNodes.count
		)
		else 
		(
			return (bugNumAttr.value as number)
		)
	),
	
	fn getUsers = 
	(
		if debug do 
		(
			format "bugstar.getUsers()\n"
		)
		
		struct bugstarUser 
		(
			id, 
			username, 
			friendlyName,
			email
		)
		
		pushPrompt "Getting user list..."
		
		userId = undefined
		usersById = undefined
		users = getItemsFromUri (projUri + "Users") "user" bugstarUser
		popPrompt()
		
		if (users == undefined) do (return undefined)
		
		-- Find the current user's id:
		for user in users while (userId == undefined) do 
		(
			if (matchPattern user.username pattern:username) do 
			(
				userId = user.id as integer
			)
		)
		
		-- Sort user-list alphabetically:
		fn userSort v1 v2 = 
		(
			striCmp v1.friendlyName v2.friendlyName
		)
		qsort users userSort
		
		usersById = #()
		for item in users do 
		(
			usersById[item.id as integer] = item
		)
		
		userList
		
		return userList
	),
	
	fn getSearches sorted:true = 
	(
		if debug do 
		(
			format "bugstar.getSearches()\n"
			
		)
		
		struct bugstarSearch 
		(
			id,
			name,
			description = ""
			--PublicSearch
			--shareType
		)
		
		pushPrompt "Getting searches list..."
		searches = getItemsFromUri (projUri + "CurrentUser/Bugs/Searches/") "search" bugstarSearch
		popPrompt()
		
		if (searches != undefined) do 
		(		
			-- Sort searches by name:
			if sorted do 
			(
				fn sortSearches v1 v2 = 
				(
					striCmp v1.name v2.name
				)
				
				qsort searches sortSearches
			)
		)
		
		return searches
	),
	
	fn getGrids mapId = 
	(
		local grids = #()
		
		if debug do 
		(
			format "bugstar.getGrids %\n" mapId
		)
		
		pushPrompt "Getting map-grid data..."

		local gridsUri = projUri + "Maps/" + mapId + "/Grids"
		local gridsStream = getStreamFromUri gridsUri
		popprompt()
		
		if (gridsStream == undefined) do return #()
		
		pushPrompt ("Reading vector-map: " + gridsUri)
		
		local xmlReader = dotNetObject "System.Xml.XmlTextReader" gridsStream
		local keepReadingGrids = xmlReader.ReadToFollowing "grid"
		
		local nameList = #()
		
		struct bugstarGrid 
		(
			id, 
			name,
			splineVerts = #(),
			mesh,
			circle,
			active = true
		)
		
		while keepReadingGrids do 
		(
			local gridData = bugstarGrid()
			
			while xmlReader.IsStartElement() do 
			(
				case xmlReader.name of 
				(
					"id":(gridData.id = xmlReader.ReadInnerXml())
					"name":(gridData.name = xmlReader.ReadInnerXml())
					"points":
					(
						local pos = [0,0,0]
						local posStringArray = filterString (xmlReader.ReadInnerXml()) "</xy>"
						for n = 1 to 2 do 
						(
							pos[n] = posStringArray[n] as float
						)
						
						append gridData.splineVerts pos
					)
					"active":(gridData.active = (xmlReader.ReadInnerXml() == "true"))
					default:(xmlReader.Read())
				)
			)
			
			if gridData.active do 
			(
				append grids gridData
			)

			keepReadingGrids = xmlReader.ReadToFollowing "grid"
		)
		
		xmlReader.close()
		popPrompt()
		
		-- Garbage-collect:
		gc light:true
		(dotnetclass "system.gc").collect()

		pushPrompt "Processing map outlines"
		suspendEditing()
		
		undo off
		(
			local meshObj = Editable_Mesh()
			
			-- Add push to expand borders by 20m:
			addModifier meshObj (VolumeSelect autofit:false)
			addModifier meshObj (Face_Extrude amount:10)
			addModifier meshObj (Push Push_Value:20)
			local xformer = xform()
			xformer.gizmo.position.z = 0
			xformer.gizmo.scale.z = 0
			addModifier meshObj xformer
			
			local meshObjMesh = meshObj.baseObject.mesh
			
			for gridData in grids do 
			(
				local meshVerts = gridData.splineVerts
				
				meshObjMesh.numFaces = 0
				setMesh meshObjMesh vertices:meshVerts
				
				meshOp.createPolygon meshObjMesh (#{1..gridData.splineVerts.count} as array)
				
				-- Flip any down-faces:
				for faceNum = 1 to meshObjMesh.numfaces where ((meshop.getFaceRNormals meshObjMesh faceNum)[1].z < 0) do 
				(
					meshop.flipNormals meshObjMesh faceNum
				)
				
				-- Update modifiers:
				update meshObj
				
				-- Remove extrude-wall faces:
				local getMesh = copy meshObj.mesh
				meshop.deleteFaces getMesh #{(meshObjMesh.numfaces + 1)..getMesh.numFaces}
				
				gridData.mesh = getMesh
				gridData.circle = RsFindMinSphere gridData.splineVerts inaccuracy:0.1 showProgress:false
			)
			
			delete meshObj
		)

		resumeEditing()		
		popPrompt()

		return grids
	),
	
	----------------------------------------------
	--  Return a list of components
	--  Out: List of ID's
	fn getComponents =
	(
		if debug do 
			format "bugstar.getComponetns()\n"	
		
		struct bugstarComponentID
		(
			id,
			name,
			parentId ="";
		)
		
		struct bugstarComponent(id,name,parentId)
		pushPrompt "Getting component data..."
		
		local components = #()
		local componentUri = projUri + "Components"
	
		local componenXml = getXmlFromUri componentUri
		popprompt()
		
		if (componenXml == undefined) do return undefined
		local componentNodes = componenXml.document.DocumentElement.childNodes
		
		components = for componentIdx = 0 to (componentNodes.count - 1) collect 
		(
			local componentElem = componentNodes.item[componentIdx]		
			local bugComponent = bugstarComponentID();
			
			for n = 0 to (componentElem.childNodes.count - 1) do 
			(
				local attrNode = componentElem.childNodes.item[n]
				local attrName = attrNode.name as name			
				
				if (hasProperty bugComponent attrName) do 
				(										
					setProperty bugComponent attrName attrNode.innerText;					
				)
			)
			bugComponent
		)
		
		ComponentTypes = components;
		
		
	),
	
	fn getMaps = 
	(
		if debug do 
		(
			format "bugstar.getMaps()\n"
		)
		
		struct bugstarMap (id, name, description, lowerLeft = [0,0], upperRight = [0,0], grids = #(), gridNames = #())
		
		pushPrompt "Getting map data..."
		maps = #()

		local mapsUri = projUri + "Maps"
		local mapsXml = getXmlFromUri mapsUri
		popprompt()
		
		if (mapsXml == undefined) do return undefined
		
		local mapNodes = mapsXml.document.DocumentElement.childNodes

		maps = for mapIdx = 0 to (mapNodes.count - 1) collect 
		(
			local mapElem = mapNodes.item[mapIdx]
			local mapData = bugstarMap()
			
			for n = 0 to (mapElem.childNodes.count - 1) do 
			(
				local attrNode = mapElem.childNodes.item[n]
				local attrName = attrNode.name as name

				if (hasProperty mapData attrName) do 
				(
					local setVal = if (attrNode.childNodes.count == 2) then 
					(
						local posVal = [0,0]
						posVal.x = attrNode.childNodes.item[0].innerText as float
						posVal.y = attrNode.childNodes.item[1].innerText as float
						posVal
					)
					else attrNode.innerText
				
					setProperty mapData attrName setVal
				)
			)
			
			mapData
		)
		
		for map in maps do 
		(
			map.grids = getGrids map.id
			map.gridNames = for item in map.grids collect (toLower item.name)
		)

		return maps
	),
	
	fn setBugText bugData = 
	(
		local nodeText = stringStream ""
		--format "Bug:%\nClass:%\nPriority:%\nState:%\n\nSummary:\n%\n\nDescription:\n%\n" bugData.id bugData.category bugData.priority bugData.state bugData.summary bugData.description to:nodeText
		format "Summary:\n%\n\nDescription:\n%\n" bugData.summary bugData.description to:nodeText
		if (bugData.comments != undefined) do 
		(
			format "\nComments:" to:nodeText
			for comment in bugData.comments do 
			(
				format "\n%\n" comment to:nodeText
			)
		)
		
		bugData.showText = nodeText
	),
	
	-------------------------------------------------------
	-- Input: Bug Component ID
	-- Returns: Bug Name or ""
	-- Refactor: Poss use Binary Seacrh for quicker lookup
	-- Note: I should be shot writng somethign this awful!!
	---------------------------------------------------------
	fn lookupBugComponent inputID= 
	(
		returnStr = "";
		for c in 	ComponentTypes do (
				if (c.id == inputID) then (
					-- check if it has a parent
					if (c.parentID != "") then (
						for p in ComponentTypes do (
							if (c.parentID == p.id) then 	(
								returnStr = (p.name + " " + c.name)
							)
						)
					)
				)
			)
		returnStr;	
	),
	
	-------------------------------------------------------
	--- Parse our Bugstar Bug
	--- input: xml node
	--- output bugstarBug instance struct
	-------------------------------------------------------
	fn parseBug bugNode attrNames:(getPropNames bugstarBug) = 
	(
		
		if debug do 
		(
			print bugNode
			print (getPropNames bugstarBug)
			print "---------------------------"
		)
		
		local bugData = bugstarBug()

		-- Get bug data:
		for n = 0 to (bugNode.childNodes.count - 1) do 
		(
			local attrNode = bugNode.childNodes.item[n]
			local attrName = attrNode.name as name

			case attrName of 
			(
				#id:
				(
					bugData.id = attrNode.innerText
					bugData.uri = projUri + "Bugs/" + bugData.id
				)
				#x:(bugData.pos.x = attrNode.innerText as float)
				#y:(bugData.pos.y = attrNode.innerText as float)
				#z:(bugData.pos.z = attrNode.innerText as float)
				#summary:
				(
					bugData.summary = attrNode.innerText;
				)
				#description:
				(
					bugData.description = attrNode.innerText;
				)
				#component:
				(
					bugData.componentID = attrNode.innerText;
				)
				#tagList:
				(
					for tagNum = (attrNode.childNodes.count - 1) to 0 by -1 do 
					(											
						local tagNode = attrNode.childNodes.itemOf[tagNum]
						append (bugData.TagList) (tagNode.innerText)
						
						
					)
				)
				#attachmentList:
				(
					for attachmentNum = (attrNode.childNodes.count - 1) to 0 by -1 do 
					(						
						local attachmentNode = attrNode.childNodes.itemOf[attachmentNum]
						
						append bugData.attachmentList attachmentNode.innerText;
					)
				)
				#comments:
				(
					local commentsList = #()
					
					for commentNum = (attrNode.childNodes.count - 1) to 0 by -1 do 
					(
						local commentCreatedAt = ""
						local commentCreator = ""
						local commentText = ""

						local commentNode = attrNode.childNodes.itemOf[commentNum]
						
						-- Strip out text-formatting data
						for childNum = 0 to (commentNode.childNodes.count - 1) do 
						(
							local commentChild = commentNode.childNodes.itemOf[childNum]
							
							case (commentChild.name as name) of 
							(
								#creator:
								(
									local creatorId = (commentChild.innerText as integer)
									
									if (users == undefined) do (getUsers())
									
									local UserData = UsersById[CreatorId]
									commentCreator = if (UserData == undefined) then ("[UNKNOWN USER-ID:" + commentChild.innerText + "]") else UserData.FriendlyName
								)
								#createdAt:
								(
									commentCreatedAt = commentChild.innerText
								)
								#text:
								(
									commentText = commentChild.innerText
								)
							)
						)
						
						local outComment = commentCreator + "\n(" + commentCreatedAt + ")\n" + commentText
						append commentsList outComment
					)
					
					bugData.comments = commentsList
				)
				default:
				(
					if (hasProperty bugData attrName) do 
					(
						local defVal = getProperty bugData attrName
						local isVar = (defVal != undefined) and (not isKindOf defVal string)
						
						local setVal = attrNode.innerText
						if isVar do (setVal = execute setVal)
						
						setProperty bugData attrName setVal
					)
				)
			)
		)
		
		setBugText bugData
		
		return bugData
	),
	
	fn getBugUri bug = 
	(
		-- Bug can be integer, integer-string, or web-link:
		if ((bug as integer) == undefined) then 
		(
			bugUri = bug
		)
		else 
		(		
			bugUri = projUri + "Bugs/" + (bug as string)
		)
	),
	
	fn getBug bug = 
	(
		if debug do 
		(
			format "bugstar.getBug %\n" bug
		)
		
		local bugUri = getBugUri bug
		local bugXml = getXmlFromUri bugUri
		
		
		
		if (bugXml == undefined) do return undefined
		
		local bugNode = bugXml.document.DocumentElement
		
		parseBug bugNode
	),
	
	
	-- Convert Stream into bitmap
	-- Input Stream
	-- Output Bitmap
	fn convertStreamtoBitmap stream = (
		outImg = (dotnetclass "system.drawing.image").fromstream stream
		outImg;
	),

	-- Get a attachment
	-- Input AttachmentID
	-- Void
	fn getAttachment bugAttachID = 
	(
		if debug do 
			format "Bug Attachment ID %\n" bugAttachID;
		
		bugUri = projattchUri +"DownloadAttachment?id="+bugAttachID
		pushPrompt ("Downloading Media for Attachment file: " + bugUri)
		local stream = getStreamFromUri bugUri
		popPrompt();
		stream;
	),
	
	
	
	-- Edit a bug's non-comment values, on the server:
	fn editBugVals bug attrNames attrVals action: returnNode:false = 
	(
		if debug do 
		(
			format "bugstar.editBug %\n" bug
		)
		
		local bugUri = getBugUri bug
		local bugXml = getXmlFromUri bugUri
		
		if (bugXml == undefined) do return undefined
		
		local bugNode = bugXml.document.DocumentElement
		
		local oldCommentsNode, newCommentsNode
		
		-- Set bug data:
		for n = 0 to (bugNode.childNodes.count - 1) do 
		(
			local attrNode = bugNode.childNodes.item[n]
			local attrName = attrNode.name as name
			
			if (attrName == #comments) then 
			(
				-- Clear comments before upload, as they're ignored by the server anyway:
				newCommentsNode = bugXml.createNode "element" "comments" ""
				oldCommentsNode = attrNode
				
				bugNode.replaceChild newCommentsNode oldCommentsNode
			)
			else 
			(
				local editAttrNum = findItem attrNames attrName
				
				if (editAttrNum != 0) do 
				(
					attrNode.innerText = attrVals[editAttrNum] as string
				)
			)
		)
		
		-- Add submit-action argument to uri, if supplied:
		if (isKindOf action string) do 
		(
			bugUri += ("?action=" + action)
		)

		-- Upload updated bug to server:
		saveStringToUri bugUri bugNode.OuterXml
		
		-- Revert bugnode's comments-list, if it's going to be used afterwards:
		if returnNode and (oldCommentsNode != undefined) do 
		(
			bugNode.replaceChild oldCommentsNode newCommentsNode
		)
		
		return bugNode
	),
	
	-- Add time-taken (in Mins, output as minutes) to a bug
	--fn addBugTime bug timeHrs:0.0 comment:undefined timeType:undefined = 
	fn addBugTime bug timeMins:0 comment:undefined timeType:undefined = 
	(
		if debug do 
			(format "bugstar.addBugTime % (% Mins)\n" bug timeMins)
		
		local bugUri = getBugUri bug
		local timeUri = bugUri + "/BugTimeRecord"
		
		local timeRecordXml = getXmlFromUri timeUri
		local xmlNode
		if (timeRecordXml != undefined) do 
		(
			xmlNode = timeRecordXml.document.DocumentElement
			
			-- Make sure userId is set...
			if (userId == undefined) do 
			(
				getUsers()
			)
			
			-- Set bug data:
			for n = 0 to (xmlNode.childNodes.count - 1) do 
			(
				local attrNode = xmlNode.childNodes.item[n]

				local setVal = case (attrNode.name as name) of 
				(
					#attributeTimeToId:(userId)
					#timeType:(timeType)
					#time:(timeMins as float )
					#commentText:(comment)
					default:undefined
				)
		
				if (setVal != undefined) do 
				(
					attrNode.innerText = (setVal as string)
				)
			)
			
			--print xmlNode.OuterXml
			
			-- Upload updated record to server:
			saveStringToUri timeUri xmlNode.OuterXml
		)
		
		return xmlNode
	),
	
	-- Create and add comment-node to a bug on the server:
	fn addBugComment bug comment = 
	(
		if debug do 
			(format "bugstar.addBugComment %\n" bug)
		
		local bugUri = getBugUri bug
		local commentUri = bugUri + "/Comments"
		
		local doc = dotNetObject "System.Xml.XmlDocument"		
		local commentNode = doc.createNode "element" "comment" ""
		
		local commentAttrNode = doc.createNode "element" "text" ""
		commentAttrNode.innerText = comment
		commentNode.AppendChild commentAttrNode

		doc.AppendChild commentNode
		
		-- Upload bug-comment to server:
		saveStringToUri commentUri commentNode.OuterXml
	),
	
	-- Make changes to a bug on the server:
	fn editBug bugId attrNames attrVals action: returnNode:false = 
	(
		format "Submitting changes to bug %\n" (bugId as string)
		
		local comment
		local timeSpent, timeType
		local otherAttrNames = #()
		local otherAttrVals = #()
		
		for n = 1 to attrNames.count do 
		(
			local attrName = attrNames[n]
			
			case attrName of 
			(
				#comment:(comment = attrVals[n])
				#timeSpent:(timeSpent = attrVals[n])
				#timeType:(timeType = attrVals[n])
				Default:
				(
					append otherAttrNames attrName
					append otherAttrVals attrVals[n]
				)
			)
		)

		-- Add comments/time-adds as separate step:
		local success = True
		case of 
		(
			-- Add time+comment:
			((isKindOf timeSpent number) and (timeSpent > 0)):
			(
				success = addBugTime bugId timeMins:timeSpent comment:comment timeType:timeType
			)
			-- Add comment:
			(comment != undefined):
			(
				success = addBugComment bugId comment
			)
		)
		success = (success != undefined)
		
		-- Edit bug:
		local retVal = undefined
		if success do 
		(
			if ((otherAttrNames.count != 0) or (action != unsupplied)) then 
			(
				retVal = editBugVals bugId otherAttrNames otherAttrVals action:action returnNode:returnNode
			)
			else 
			(
				local bugUri = getBugUri bugId
				local bugXml = getXmlFromUri bugUri
		
				if (bugXml == undefined) or (not returnNode) then 
				(
					retVal = undefined
				)
				else 
				(
					retVal = bugXml.document.DocumentElement
				)
			)
		)
		
		-- Garbage-collect:
		gc light:true
		(dotnetclass "system.gc").collect()
		
		return retVal
	),
	
	fn updateBugNode bugNode bugData = 
	(
		if debug do 
		(
			--format "bugstar.updateBugNode %\n" (bugNode as string)
		)
		
		if (bugData == undefined) then 
		(
			bugNode.nodeText = "ERROR"
		)
		else 
		(
			bugNode.name = "Bug:" + bugData.Id
			bugNode.nodeText = bugData.showText
			bugNode.bugClass = bugData.category
			bugNode.bugId = bugData.id as string
			bugNode.pos = bugData.pos
			bugNode.bugComponent = bugData.ComponentID;
			bugNode.bugSummary = bugData.summary
			bugNode.tagList = bugData.TagList;
			
			bugNode.setNodeLabel()
		)
	),
	
	fn commitEdits = 
	(
		local selObj = $
		local commitList = #();
		
		for obj in helpers where (isKindOf obj RsBugNode) and (obj.pendingChanges != undefined) do 
		(
			local changeData = obj.pendingChanges
			local changeItems = changeData.changes
			local changeAction = changeData.action
			
			local changeNames = for item in changeItems collect item.name
			local changeVals = for item in changeItems collect item.value
			
			local editedBug = bugstar.editBug obj.bugId changeNames changeVals action:changeAction returnNode:true			
			obj.pendingChanges = undefined
			
			if (editedBug != undefined) then (
				-- Only add bugs marked as fixed

			append commitList obj

			)
		
			-- Update 
			if (editedBug != undefined) and (obj == selObj) do 
			(
				local bugData = parseBug editedBug
				
				updateBugNode obj bugdata
			)
		)
		
		-- Refresh selected bug-node's rollout:
		if isKindOf selObj RsBugNode do 
		(
			selObj.params.open = false
			selObj.params.open = true
		)
		

		commitList;
	
		
	),
	
	-- Get bugs listed at a particular URI:
	fn getBugs uri showProgress:true = 
	(
		if debug do 
		(
			format "bugstar.getBugs %\n" uri
			local timeStart = timeStamp()
		)
		
		local uris = #(uri)

		local attrNames = getPropNames bugstarBug
		local bugList = #()
		
		local pageCount
		local pageNum = 0

		-- Server will allow max list-length of 200:
		local argSeparator = if (findString uri "?") == undefined then "?" else "&"
		uri = uri + argSeparator + "pageSize=" + (MAX_BUG_COUNT as string)
		argSeparator = "&"
		
		local notShowingProgress = true
		local notCancelled = true
		
		while ((pageCount == undefined) or pageNum < pageCount) and 
			(notShowingProgress or (notCancelled = progressUpdate (100.0 * pageNum / pageCount))) do 
		(
			local pageUri = uri + argSeparator + "page=" + (pageNum as string)
			local bugsXml = getXmlFromUri pageUri
			
			if (bugsXml == undefined) do 
			(
				format "Failed to get XML: %\n" listUri
				notCancelled = false
			)
			
			if notCancelled do 
			(
				local rootNode = bugsXml.document.DocumentElement
				
				-- Get the the number of pages, if available:
				if (pageCount == undefined) do 
				(
					pageCount = 0
					
					local pageCountAttr = rootNode.attributes.getNamedItem "totalPages"
					
					if (pageCountAttr != undefined) do 
					(
						pageCount = (pageCountAttr.value as number)
					)
					
					if showProgress and (pageCount > 1) do 
					(
						local bugCountAttr = rootNode.attributes.getNamedItem "totalBugs"
						local bugCount = bugCountAttr.value as number
						
						progressStart ("Downloading bugs (" + (bugCount as string) + ")")
						progressUpdate (100.0 / pageCount)
						notShowingProgress = false
					)
				)
			
				for n = 0 to (rootNode.childNodes.count - 1) do 
				(
					local bugNode = rootNode.childNodes.item[n]
					
					case bugNode.name of 
					(
						"bug":(append bugList (parseBug bugNode attrNames:attrNames))
						/*
						"link":
						(
							local linkUri = readLinkNode bugNode
							
							if (linkUri != undefined) do 
							(
								append uris linkUri
							)
						)
						*/					
					)
				)
			)
			
			pageNum += 1
		)
		
		if not notShowingProgress do 
		(
			progressEnd()
			
			if not notCancelled do 
			(
				format "Bug download cancelled"
				return undefined
			)
		)
		
		if debug do
			format "-- took %s\n" ((timeStamp() - timeStart) / 1000.0)

		
		return bugList
	),
	
	-- Provide URI for a location-search:
	fn getPosBugsUri position range details:true user: = 
	(
		if debug do 
		(
			format "bugstar.getPosBugsUri %, %\n" position range
		)
		
		local getPosUri = stringstream ""

		format projUri to:getPosUri
		
		if (user != unsupplied) do 
		(
			format "Users/%/" user to:getPosUri
		)
		
		local fieldsString = if details then ("&" + getBugFieldsString) else ""
		
		format "Bugs/Searches/OpenByLocation?radius=%&x=%&y=%&z=%%" (range as integer) (position.x as integer) (position.y as integer) (position.z as integer) fieldsString to:getPosUri

		return (getPosUri as string)
	),
	
	-- Get bugs returned by a location-search:
	fn getPosBugs position range user: = 
	(
		if debug do 
		(
			format "bugstar.getPosBugs %, %\n" position range
		)
		
		local uriString = bugstar.getPosBugsUri position range user:user
		bugstar.getBugs uriString
	),
	
	-- Get bugs returned by a particular search:
	fn GetSearchBugs searchId = 
	(
		if debug do 
		(
			format "bugstar.getSearchBugs %\n" searchId
		)
		
		local uriString = projUri + "CurrentUser/Bugs/Searches/" + (searchId as string) + "?" + getBugFieldsString
		
		local bugs = this.GetBugs uriString
		
		return bugs
	),
	
	-- Get number of bugs returned by a particular search:
	fn getSearchBugCount searchId = 
	(
		if debug do 
		(
			format "bugstar.getSearchBugCount %\n" searchId
		)
		
		local uriString = projUri + "CurrentUser/Bugs/Searches/" + (searchId as string)
		getItemCount uriString
		
	),
	
	-- Get number of bugs returned by a location-search:
	fn getPosBugsCount position range = 
	(
		if debug do 
		(
			format "bugstar.getPosBugsCount %, %\n" position range
		)
		
		local uriString = bugstar.getPosBugsUri position range details:false
		getItemCount uriString
	),
	
	fn placeBugs bugs openBugsOnly:false= 
	(
		
		if debug do 
		(
			format "bugstar.placeBugs (%)\n" bugs.count
		)
		
		--create bugstar layer
		local bugStarLayer = LayerManager.getLayerFromname "BugstarNodes"
		if bugStarLayer == undefined then
		(
			bugStarLayer = LayerManager.newLayerFromName "BugstarNodes"
		)
		
		-- Move bugs up if more than one is in the same position:
		local bugPositions = #()
		local positionCounts = #()
		
		bugs = for bug in bugs where not (openBugsOnly and (bug.state != "DEV") and (bug.state != "DEV_FAIL")) collect bug
		
		for bug in bugs do 
		(
			local findNum = FindItem bugPositions bug.pos
			if (findNum == 0) then 
			(
				append bugPositions bug.pos
				append positionCounts 0
			)
			else 
			(
				positionCounts[findNum] += 1
				bug.pos += (positionCounts[findNum] * [0,0,9])
			)
		)
		
		for bug in bugs collect  
		(
			local bugNode = RsBugNode()
			updateBugNode bugNode bug
			
			--add to bugstar layer
			bugStarLayer.addnode bugNode
			
			bugNode
		)
	), 
		
	fn getBugsForMapNames mapNames user: = 
	(
		if debug do 
		(
			format "bugstar.getBugsForMapNames\n"
		)
		
		local bugs = #()
		
		if (maps == undefined) do getMaps()
		
		local matchingGrids = #()
		for map in maps do 
		(
			for mapName in mapNames do 
			(
				local findNum = findItem map.gridNames (toLower mapName)
				
				if (findNum != 0) do (append matchingGrids map.grids[findNum])
			)
		)
		
		local findBugs = #()
		local findBugNums = #()
		
		for gridData in matchingGrids do 
		(
			local mapCircle = gridData.circle
			local mapBugs = getPosBugs mapCircle.pos mapCircle.radius user:user
			
			if (isKindOf mapBugs array) do 
			(
				for bug in mapBugs do 
				(
					-- Avoid adding bugs multiple times, if they're in overlap-areas:
					if (appendIfUnique findBugNums bug.id) do 
					(
						append findBugs bug
					)
				)
			)
		)
		
		if (findBugs.count != 0) do 
		(
			undo off 
			(
				local tempObj = editable_mesh name:"temp_mapfinder"
				for gridData in matchingGrids do 
				(
					meshOp.attach tempObj gridData.mesh
				)
				
				bugs = for bug in findBugs collect 
				(
					local bugRay = ray bug.pos [0,0,-1]
					bugRay.pos.z = 1

					if ((intersectRay tempObj bugRay) == undefined) then dontCollect else bug
				)
				
				delete tempObj
			)
			
--format "(% -> %)\n" findBugs.count bugs.count
		)
		
		return bugs
	),
	
	fn getMapBugs byuser:false = 
	(
		
		if debug do 
		(
			format "bugstar.getMapBugs()\n"
		)
		
		local mapNames = #()
		
		for map in RsMapGetMapContainers() do 
		(
			local mapName = map.name
			
			-- Trim _prop map-names:
			if matchPattern mapName pattern:"*_props" do 
			(
				mapName = substring mapName 1 (mapName.count - 6)
			)
			
			appendIfUnique mapNames mapName
		)
		
		local forUser = unsupplied
		
		if byuser do
		(
			getUsers()
			forUser = bugstar.userId
		)
		
		bugstar.getBugsForMapNames mapNames user:forUser
	),
	
	fn openBugInClient bugId = 
	(
		ShellLaunch ("bugstar:" + bugId) ""
	),
	
	-- Set TimeTypes list, if required:
	fn getTimeTypes = 
	(
		if (bugTimeTypes == undefined) do 
		(		
			-- Setup bugTimeTypes array:
			local bugTimeTypesUri = projUri + "BugTimeTypes"
			local bugTimeTypesXml = getXmlFromUri bugTimeTypesUri
			if (bugTimeTypesXml != undefined) do 
			(
				local xmlNode = bugTimeTypesXml.document.DocumentElement
				
				bugTimeTypes = for n = 0 to (xmlNode.childNodes.count - 1) collect
				(
					local childNode = xmlNode.childNodes.item[n]
					childNode.innerText
				)
			)
		)
		
		if (bugTimeTypes == undefined) then (return #("Work")) else (return bugTimeTypes)
	),
	
	fn init = 
	(
		if debug do 
			Format "bugstar.init()\n"
		
		setServerName serverUri
		setAttachmentServerName serverAttachUri
		
		OK
	)
)

bugstar = bugstarStruct()

-- TEST COMMANDS --
if FALSE do 
(
	ClearListener()
	--bugstar.debug = True
	
	--bugstar.serverUri = "https://rsgedibgs2.rockstar.t2.corp:8443" -- (Test server)
	bugstar.Login password:"XXXXXXX"
	
	--bugstar.getBug 224979
	--bugstar.login()
	--bugstar.getSearchBugCount "217028"
	--bugstar.getMaps()
	--format "bugcount: %\n" (bugstar.getSearchBugCount 217027)
	--format "bugs parsed %\n" (bugstar.getSearchBugs 217027).count
	--bugstar.GetSearchBugs 3857858
	--print (bugstar.GetSearches())
	--bugstar.GetStreamFromUri "https://rest.bugstar.rockstargames.com:8443/BugstarRestService-1.0/rest/Projects/"
	--bugstar.GetSearchBugCount 1753
	
	bugstar.GetSearchBugs 1753
)
-- /TEST --

if (bugstar.projUri == Undefined) do 
	bugstar.Init()
