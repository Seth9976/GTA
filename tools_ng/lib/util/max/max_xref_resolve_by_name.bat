@ECHO OFF

CALL setenv.bat >NUL
%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/max/max_xref_resolve_by_name.rb

ECHO Done.
PAUSE