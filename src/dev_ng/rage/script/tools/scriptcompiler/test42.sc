PROC StackOverflow(INT A,INT B)
	StackOverflow(A+1,B+2)
ENDPROC

SCRIPT
#ifdef FINAL
	StackOverflow(1,2)
#endif
ENDSCRIPT
