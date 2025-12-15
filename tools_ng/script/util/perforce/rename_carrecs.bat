@ECHO OFF
CALL setenv.bat

%RS_TOOLSRUBY% %RS_TOOLSLIB%/util/perforce/p4_renamebulk.rb --source_regexp=carrec(.*\.ivr) --dest_regexp=$1 //depot/gta5/assets/recordings/car/....ivr
PAUSE