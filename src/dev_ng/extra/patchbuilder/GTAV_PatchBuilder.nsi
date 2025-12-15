;Grand Theft Auto V Data Update Installer 1.0.0.0 
;Rockstar Games Leeds
;Developer: Nick Robey
;--------------------------------

SetCompressor /SOLID lzma


!define MUI_ICON "Global\Images\GTAV.ico"

# Includes
!include "Global\Includes\MUI2.nsh"
!include "Global\Includes\Lang.nsh"
!include "Global\Includes\FileFunc.nsh"
!include "Global\Includes\LogicLib.nsh"
!include "Global\Includes\VersionInfo.nsh"



; Defines 
!define COMPANY 		"Rockstar Games"
!define REGKEY 			"Software\Rockstar Games\Grand Theft Auto V\"
!define SUBREGKEY 		"InstallFolder"
!define PATCHKEY		"PatchVersion"
!define URL				"http://www.rockstargames.com/V"
!define PATCHFILENAME	"GTA_V_Patch_"
!define PATCHFILENUMBER "1_0_0_0"
!define PROJECTTILE		"Grand Theft Auto V"
!define PROJECTEXE		".exe"
!define GAMEEXE 		"GTA5.exe"
!define SPLITTER		"\\"
!define IGNOREEXECHECK	"false"

; Folders
!define EXEDATA "Exe\"
!define UPDATERPF "Update\"
!define DLCRPFS "DLC\"
!define OUTPUTFOLDER "Output\"


; Update RPF stuff
!define UPDATEINSTALLLOC "update\\"

; DLC RPF Stuff
!define DLCNAME "Temp"
!define DLCINSTALLOC 	"\\update\\x64\\dlcpacks\\"

; The name of the installer.exe file
OutFile "${OUTPUTFOLDER}${PATCHFILENAME}${PATCHFILENUMBER}${PROJECTEXE}"
name "${PROJECTTILE}"


; Set global variables.
Var /GLOBAL ProgramInstallLocation
Var /GLOBAL ExeVersionNumber
Var dWelcome
Var HControl


# Setup EULA Screen
!define MUI_PAGE_HEADER_TEXT "${PROJECTTILE}"


#Pages
!define CUST_PAGE_WELCOME_TITLE "HELP"
Page custom CUST_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE $(MUILicense)
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES


; on intialisation, setup the language select box. 
Function .onInit

Call GetVersionNumber ; Get the version number from the exe. 



!define MUI_LANGDLL_WINDOWTITLE "${PROJECTTILE} - Setup"
!define MUI_LANGDLL_ALLLANGUAGES

!insertmacro MUI_LANGDLL_DISPLAY_MOD
Call SetLanguageStrings 
call CheckGameIsInstalled
FunctionEnd



; Get the version number from the games EXE
Function GetVersionNumber
${GetFileVersion} "$ProgramInstallLocation${GAMEEXE}" $ExeVersionNumber
FunctionEnd

# check the game is installed, we check the reg key that the main installer creates. 
Function CheckGameIsInstalled

ReadRegStr $ProgramInstallLocation HKLM "${REGKEY}" "${SUBREGKEY}"
${If} ${IGNOREEXECHECK} == "false"
	${If} $ProgramInstallLocation == "" 
		MessageBox MB_OK $GameNotInstalled
		Abort
	${EndIf}
${EndIf}
FunctionEnd


# Create the custom welcome page.
Function CUST_PAGE_WELCOME  

                                                                                ; Welcome Page
    !insertmacro MUI_HEADER_TEXT $WelcomeHead1 $WelcomeHead2
    
    nsDialogs::Create /NOUNLOAD 1018
    pop $dWelcome
    
    ${If} $dWelcome == error
        MessageBox MB_ICONSTOP|MB_OK $WelcomeError
        Abort
    ${EndIf}
     
    GetDlgItem $0 $HWNDPARENT 1                                                                             ; Gets current window
    nsDialogs::CreateControl /NOUNLOAD STATIC ${WS_VISIBLE}|${WS_CHILD} 0 0 0 85% 60 $WelcomeMsg2         ;|${WS_CLIPSIBLINGS|${SS_CENTER} 145
    pop $HControl
    SetCtlColors $HControl 0x000000  ;transparent
   
    nsDialogs::Show
    
    Pop $3  
    StrCmp $3 "Cancel" 0 +2                                                             ; Catched the User Cancel.
    Quit

    FindWindow $0 "${WNDCLASS}" "${WNDTITLE}"                                           ; Runniing check
    ${If} $0 > 0
        ;MessageBox MB_ICONSTOP|MB_OK $RunError
        Quit
    ${EndIf}
    
FunctionEnd

# Load in the language file for the welcome screen. 
# strings stored in Lang.nsh
Function SetLanguageStrings

${SWITCH} $LANGUAGE
	${Case} 1033
		Call AddEnglish        
		${Break}
	${Case} 1036
		Call AddFrench        
		${Break}
	${Case} 1040
		Call AddItalian        
		${Break}
	${Case} 3082
	   Call AddSpanish        
		${Break}
	${Case} 1031
		Call AddGerman        
		${Break}
	${Case} 1041
		Call AddJapanese        
		${Break}
	${Case} 1049
		Call AddRussian        
		${Break}
	${Case} 1045
		Call AddPolish        
		${Break}
	${Case} 1046
		Call AddPortuguese        
		${Break}
	${Case} 1042
		Call AddKorean        
		${Break}
	${Default}
		Call AddEnglish        
		${Break}
${EndSwitch}

FunctionEnd


Section 


SetOutPath $ProgramInstallLocation
File "${EXEDATA}"



SetOutPath "$ProgramInstallLocation${SPLITTER}${UPDATEINSTALLLOC}"
File "${UPDATERPF}"


; Change INCLUDEDLCFILES to true to install DLC with Patch

SetOutPath "$ProgramInstallLocation${SPLITTER}${DLCINSTALLOC}${SPLITTER}${DLCNAME}"
File "${DLCRPFS}"


; Write Patch version to Reg Key.
${GetFileVersion} "$ProgramInstallLocation${SPLITTER}${GAMEEXE}" $ExeVersionNumber
WriteRegStr HKLM "${REGKEY}" "${PATCHKEY}" "$ExeVersionNumber"

SectionEnd




