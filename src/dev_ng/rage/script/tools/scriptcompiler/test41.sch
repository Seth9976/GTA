PROC ReallyBadCall(FLOAT F)
	F = 1
ENDPROC

PROC BadCall(BOOL B)
	B = TRUE
	ReallyBadCall(B)
ENDPROC
