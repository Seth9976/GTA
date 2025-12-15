mkdir Output\Orbis
MissingPlatform.exe "X:\gta5\src\dev_ng\game" "Output\Orbis\game_orbis.txt" -orbis -implicit -nosingles exclude.txt -html
MissingPlatform.exe "X:\gta5\src\dev_ng\game" "Output\Orbis\game_orbis_explicit.txt" -orbis -explicit -nosingles exclude.txt -html
MissingPlatform.exe "X:\gta5\src\dev_ng\game" "Output\Orbis\game_orbis_implicit_lastgen.txt" -orbis -implicit -lastgensingles exclude.txt -html
MissingPlatform.exe "X:\gta5\src\dev_ng\game" "Output\Orbis\game_orbis_explicit_lastgen.txt" -orbis -explicit -lastgensingles exclude.txt -html