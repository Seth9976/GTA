p4 edit X:\gta5\script\dev\multiplayer\MPSaveData.XML
p4 edit X:\gta5\script\dev\multiplayer\globals\MP_Globals_ScriptSaves.sch
p4 edit X:\gta5\script\dev\multiplayer\include\public\ScriptSavesEnumList.sch
p4 edit X:\gta5\script\dev\multiplayer\include\public\ScriptSaves_Procs.sch

PUSHD "X:\gta5\tools\script\gamescript\"
python XmlToScriptSavesEnum.py "X:\gta5\script\dev\multiplayer\MPSaveData.xml" "X:\gta5\script\dev\multiplayer\globals\MP_Globals_ScriptSaves.sch" "X:\gta5\script\dev\multiplayer\include\public\ScriptSavesEnumList.sch" "X:\gta5\script\dev\multiplayer\include\public\ScriptSaves_Procs.sch" 