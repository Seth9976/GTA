var headerAndFilters  = {
	headerType: "header-sc", 	// social club filtering header
	disabledFields:				// disables header fields 
		[
		 false, // platforms
	     false, // locations
	     false, // age
	     false, // gamers
	     true, // game-types
	     false, // character
	     false, // dates+builds
	     ],
};

var reportOptions = {
		
	restEndpoint: config.expenditureStats,
	restEndpointAsync: config.expenditureStatsAsync,
	
	multipleRequests: generateEndpoints,
	processFunction: calcTotals,
			
	isClickable: true,
	enableCSVExport: "content-description",
	enablePNGExport: "content-description",
	
	hasFriendlierNames: true,
	
	// This is a piechart
	main: {
		legend: true,
		pieLabelsOutside: true,
		labelSunbeamLayout: false,
		donut: true,
		donutLabelsOutside: true,
		
		sortByValueDesc: true,

		getPieLabel: function(d) { return this.title; },
		getValuesArray: function(d) {return d.values; },
		getMetadata: function(d) {return d.metadata; },
		
		getName: function(d) {
			return ($("#friendlier-names").is(":checked") && d.FriendlyName) 
					? d.FriendlyName 
					: d.Name;
		},
		
		lrMargin: 15,
	},
	// This is the breakdown piechart
	breakdown: {
		legend: false,
		pieLabelsOutside: true,
		labelSunbeamLayout: true,
		donut: true,
		donutLabelsOutside: false,
		
		sortByValueDesc: true,

		getPieLabel: function(d) {return d.label},
		getValuesArray: function(d) {return d.SubStats; }, // this is the values array inside the returned object
		getMetadata: function(d) {return d.metadata; },
		
		// function to get the  name from the rest data
		getName: function(d) {
			return ($("#friendlier-names").is(":checked") && d.FriendlyName) 
						? d.FriendlyName 
						: d.Name;
		},
		
		lrMargin: 15,
		
		// Pass the breakdown object (need to include label/values/metadata)
		getObjects: function(d) {return [d]; },
		
		getAdditionalObjects: function(d) {return [d]; },
		// Further Breakdown
		breakdownFunc: function(event) {
			if (event && event.point.SubStats.length) {
				
				reportOptions.breakdown.getAdditionalObjects = function(d) {					
					event.point["label"] = event.label; // Forward the label
					event.point["metadata"] = reportOptions.breakdown.getMetadata(d); // Forward the metadata
						
					return [d, event.point];
				};
				drawCharts();
			}
		},
		
		altLinks: {
			"Shopping" : "<a href='purchases_per_shop.html' title='Detailed Shopping Report' target='_blank'>Detailed Shopping Report</a>",
			"Betting" : "<a href='bets_amount.html' title='Detailed Betting Report' target='_blank'>Detailed Betting Report</a>",
		}
	},
	
};

var radioButtonsPrefix = "freemode-content-radio";

function setReportOptions() {
	var label = $(":radio[name=" + radioButtonsPrefix + "]:checked + label").text();
	var metric = $(":radio[name=" + radioButtonsPrefix + "]:checked").val().split("|")[0];
	var unit = $(":radio[name=" + radioButtonsPrefix + "]:checked").val().split("|")[1];
	
	reportOptions.main.title = label;
	
	reportOptions.main.unit = " " + unit;
	reportOptions.breakdown.unit = reportOptions.main.title;
	
	reportOptions.main.getValue = function(d) {		
		return d[metric]; 
	};
	reportOptions.breakdown.getValue = reportOptions.main.getValue; 
	
	reportOptions.main.tooltipContent = function(key, y, e, graph) {
		var sum = d3.sum(graph.container.__data__[0].values, function(d) {
			return (!d.disabled) ? reportOptions.main.getValue(d) : 0;
		});
		// Use e.value instead of y, y is a formated string and parsing to number fails
		var percentage = ((e.value/sum)*100).toFixed(2);
		var metadata = graph.container.__data__[0].metadata;
		
		var html = "<h3>" + key + "</h3><br/>";
		
		var commasFunc = (unit == "$") ? cashCommasFixed : commasFixed2;
		var ttUnit = (unit == "$") ? "" : unit;
		
		html += "<table>"
			+ "<tr><td>" + label + ":</td>"
			+ "<td>" 
				+ commasFunc(e.value) + " " + ttUnit 
				+ ((metric != "UniqueGamers") ? (" (" + percentage + "%)") : "")
			+ "</td></tr>"
			
		if (metric != "UniqueGamers")
			html += "<tr><td>Total:</td><td>" +  commasFunc(sum) + " " + ttUnit + "</td></tr>";
		else
			html += "<tr><td>Online Players:</td><td>" 
						+  commasFunc(metadata.onlinePlayers)
						+ ((metadata.onlinePlayers) ? (" (" + commasFixed2((e.value/metadata.onlinePlayers)*100) + "%)") : "")
					+ "</td></tr>";
				
		html += "</table>";
		
		return html;
	};
	reportOptions.breakdown.tooltipContent = reportOptions.main.tooltipContent;
}

function addMetrics() {
	
	$("#content-description")
	.empty()
	.append(
		$("<div>")
			.attr("id", "content-description-radiometrics")
			.css("float", "left")
			.append(
				$("<input>")
					.attr("type", "radio")
					.attr("name", radioButtonsPrefix)
					.attr("id", radioButtonsPrefix + "-1")
					.val("Count|times")
					.attr("checked", true)
			)
			.append(
				$("<label>")
					.attr("for", radioButtonsPrefix + "-1")
					.text("Count  ")
			)
			
			.append(
				$("<input>")
					.attr("type", "radio")
					.attr("name", radioButtonsPrefix)
					.attr("id", radioButtonsPrefix + "-2")
					.val("Amount|$")
					.attr("checked", false)
			)
			.append(
				$("<label>")
					.attr("for", radioButtonsPrefix + "-2")
					.text("Amount Spent   ")
			)
			
			.append(
				$("<input>")
					.attr("type", "radio")
					.attr("name", radioButtonsPrefix)
					.attr("id", radioButtonsPrefix + "-3")
					.val("UniqueGamers|players")
					.attr("checked", false)
			)
			.append(
				$("<label>")
					.attr("for", radioButtonsPrefix + "-3")
					.text("Unique Players   ")
			)
			
	);
	
	$(":radio[name=" + radioButtonsPrefix + "]").change(function() {
		setReportOptions();
		
		drawCharts();
	});
};

function generateEndpoints(pValues) {
	// store the obj to local for processing the results
	//requestPValues = pValues;
	pValues.Pairs["GameTypeNames"] = config.gameTypes[1]; // force multiplayer game types b* #1653573
		
	var endpointObjects = [
		{
			restUrl: config.restHost + reportOptions.restEndpoint,
			restAsyncUrl: config.restHost + reportOptions.restEndpointAsync + pValues.ForceUrlSuffix,
			pValues: [pValues],
	   	},
	   	{
			restUrl: config.restHost + config.onlineGamerCount,
			restAsyncUrl: config.restHost + config.onlineGamerCountAsync + pValues.ForceUrlSuffix,
			pValues: [pValues],
	   	},
	];
			
	return endpointObjects;
}

function calcTotals(data) {	
	// calling these functions here to make sure it's after the page generation
	addMetrics();
	setReportOptions();
	
	return	{
	   	"label": "", // will be updated by setReportOptions()
	   	"values": data[0][0].response,
	   	"metadata": {"onlinePlayers" : data[1][0].response},
	};
}
