::dir *.mov /a /b /-p /o:gen > file_list.txt
::start notepad file_list.txt

SET mypath=%~dp0
CALL setenv.bat > NUL
CALL %RS_TOOLSROOT%/ironlib/prompt.bat %RS_TOOLSIR% %RS_TOOLSROOT%\wildwest\script\ruby\Utils\Mocap\validateFaceVids.rb %mypath:~0,-1%

PAUSE
 