mkdir Output\Networking
MissingPlatform.exe "X:\gta5\src\dev_ng\rage\base\src\rline" "Output\Networking\rline_orbis.txt" -orbis -implicit -nosingles exclude.txt -html
MissingPlatform.exe "X:\gta5\src\dev_ng\rage\base\src\rline" "Output\Networking\rline_orbis_explicit_lastgen.txt" -orbis -explicit -lastgensingles exclude.txt -html
MissingPlatform.exe "X:\gta5\src\dev_ng\rage\base\src\net" "Output\Networking\net_orbis.txt" -orbis -implicit -nosingles exclude.txt -html
MissingPlatform.exe "X:\gta5\src\dev_ng\rage\base\src\net" "Output\Networking\net_orbis_explicit_lastgen.txt" -orbis -explicit -lastgensingles exclude.txt -html
MissingPlatform.exe "X:\gta5\src\dev_ng\game\network" "Output\Networking\game_network_orbis.txt" -orbis -implicit -nosingles exclude.txt -html
MissingPlatform.exe "X:\gta5\src\dev_ng\game\network" "Output\Networking\game_network_orbis_explicit_lastgen.txt" -orbis -explicit -lastgensingles exclude.txt -html