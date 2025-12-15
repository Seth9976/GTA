// set true for disabled filter
var headerAndFilters  = {
	headerType: "header-sc", 	// social club filtering header
	disabledFields:				// disables header fields 
		[
		 false, // platforms
	     false, // locations
	     false, // age
	     false, // gamers
	     true, // game-types
	     true, // character
	     [true, false, true], // dates+builds
	     ],
};

var currentStat = "Time Spent in 5 Stars";
var profStat = new ProfileStats();

var profileStatList = [
{
	types: [
	   "TOTAL_TIME_MAX_STARS",
     ],
     name: currentStat,
     requestSubString: "_",
     bucketSize: 5 * config.aMinInMillisecs, // 5 minutes in millisecs
     convertToMinutes: true,
     singleOnly: true,
     unit: "mins",
},
];

var reportOptions = {
	restEndpoint: config.profileStatsCombinedDiff,
	restEndpointAsync: config.profileStatsCombinedDiffAsync,	
		
	processFunction: formatData,
	
	availableCharts: profileStatList,	
	multipleRequests: generateEndpoints,
	
	enablePNGExport: "content-description",
	enableCSVExport: "content-description",
	
	/* Line graph related */
	elementId: "line-area-chart",
	backgroundColour: "#ffffff",
	lineColour: config.chartColour1,
	textColour: "#000000",
	gridColour: "#333333",
				
	name: function(d) { return profStat.getName(d, profileStatList[0]); },
	value: function(d) { 
		return ((d.TotalUsers) ? (Number(d.YValue)/d.TotalUsers)*100 : 0); 
	},
	
	fullName: function(d, extra) { return ((extra) ? this.name(d) + "<br />(" + extra + ")" : this.name(d)); },
	label: function(d) {return ((d.label) ? d.label : this.name(d)); },
	xLabel: currentStat,
	yLabel: "Percentage of Players (%)",
	
	orientation: "horizontal",
	margin: {top: 10, right: 10, bottom: 10, left: 10},
	//orientation: "vertical",
	//margin: {top: 10, right: 10, bottom: 10, left: 200},
	
	hideLegend: true,
	legend: {height: 30, width: 180, rectWidth: 18},
	legendDataConst : [],
	legendDataVar: {label : currentStat, colour: config.chartColour1}, // keep this colour in sync with lineColour 
		
	valueTooltipContent: function(d, b) {
		var content = "<div class='title'>" + this.fullName(d, b) + "<br />" + currentStat + "" + "</div><br />"
			+ "<table>"
					+ "<tr><td>Percentage of Players:</td><td class='right'>" + commasFixed2(this.value(d)) + " %</td></tr>"
					+ "<tr><td>Number of Players:</td><td class='right'>" + commasFixed2(Number(d.YValue)) + "</td></tr>"
					+ "<tr><td>Total Players:</td><td class='right'>" + commasFixed2(d.TotalUsers) + "</td></tr>"
				+ "</table>";
			return content;
	},
};

function generateEndpoints(pValues) {
	//$("#date-from").addClass("hidden");
	//$("#date-from").parent().addClass("hidden");
	// store the obj to local for processing the results
	//requestPValues = pValues;

	pValues.Pairs["GameTypeNames"] = config.gameTypes[0];
	
	var copiedPvalues = $.extend(true, {}, pValues);
	copiedPvalues.Pairs["StatNames"] = getStatNames(profileStatList[0]);
	copiedPvalues.Pairs["BucketSize"] = profileStatList[0].bucketSize;
		
	var endpointObjects = [ 
	   	{
			restUrl: config.restHost + config.wantedLevels,
			restAsyncUrl: config.restHost + config.wantedLevelsAsync + pValues.ForceUrlSuffix,
			pValues: [pValues],
	   	},
	   	{
			restUrl: config.restHost + reportOptions.restEndpoint,
			restAsyncUrl: config.restHost + reportOptions.restEndpointAsync + pValues.ForceUrlSuffix,
			pValues: [copiedPvalues],
	   	}
	];
		
	return endpointObjects;
}

function formatData(data) {
	// This is the times gained 5 stars
	
	var fiveStars = ((typeof data[0][0].response !== "String") && data[0][0].response.length) 
		? data[0][0].response.filter(function(d) {return d.Level == 5})[0].TimesAchieved
		: 0;
	$("#content-description")
		.empty()
		.html("Total times gained 5 stars : " + fiveStars);
	
	
	// This is the time in 5 stars
	//var populatedResult = profStat.processBucketResults(data[1][0].response, profileStatList[0]);
	var populatedResult = data[1][0].response;
	// Calc the total users
	var totalUsers = 0;
	populatedResult.map(function(r) {totalUsers += Number(r.YValue); });
	
	// Add the total users
	populatedResult.map(function(r) {r["TotalUsers"] = totalUsers; return r; })
	
	// convert to dict for the line graph
	return profStat.convertResultsToDict(
			[populatedResult],
			[reportOptions.yLabel]); 
}

function getStatNames(profileStat) {
	
	var statNames = [];
	$.each(profileStat.types, function (i, profileStatType) {
		statNames.push(
			profStat.constructStatNames(profileStat, profileStatType, config.gameTypes).join(",")
		);
	});
		
	return statNames.join(",");
}