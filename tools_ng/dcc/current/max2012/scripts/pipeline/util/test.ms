for i=1 to getnumsubmtls $.mat do (
	submat = getsubmtl $.mat i
	submat.showinviewport = true
	--showtexturemap submat on
	showhwtexturemap submat false
)