FUNC TEXT_LABEL getContactText()
	TEXT_LABEL caller = "UNKNOWN"
	RETURN caller
ENDFUNC

SCRIPT
	TEXT_LABEL text_label_gw
	text_label_gw = getContactText()
ENDSCRIPT
