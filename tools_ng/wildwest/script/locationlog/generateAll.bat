
xmlstarlet val folders.xml
xmlstarlet tr DateSelector.xsl folders.xml  > indexfragment.xsl
xmlstarlet sel -t -m //Date  -o "mkdir " -v .  -n -o "call genSite.bat " -v . -n  folders.xml > buildSite.bat
REM xmlstarlet tr genFolderList.xsl folders.xml  > buildSite.bat
call buildSite.bat
del buildSite.bat
del indexfragment.xsl
pause