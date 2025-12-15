
set src=X:\gta5\tools_ng\script\util\BuildDept\CS_SensitiveKeywordSearch\results\NG_TU_Sub_%archiveName%
set dest=X:\gta5\docs\QA\Keyword_Search\NG_TU_Sub_%archiveName%
TITLE Copying Archive Search data [######--------]
robocopy "%src%" "%dest%" 

:::%/IF% update.rpf