// set true for disabled filter
var headerAndFilters  = {
	headerType: "header-sc-tableau", 	// social club filtering header
	disabledFields:				// disables header fields 
		[
		 false, // platforms
	     false, // gamers
	     true, // game-types
	     false, // dates+builds
	     ],
};

var reportOptions = {
	tableauEndpoint: config.tableauEndpoint,
	tableauReportDev: "CashEarnedHourly/CashEarnedHourly",
	tableauReportProd: "CashEarnedHourly_0/CashEarnedHourly",
	//tableauReportDev: "CashEarnedHourly/CashEarnedperPlayedHour",
	//tableauReportProd: "CashEarnedHourly_0/CashEarnedperPlayedHour",
	oldTelemetryReport: config.webHost + "/stats/cash_cash_hourly.html",
};