

HiddenDOSCommand "p4 info > C:\p4info.ini" startpath:"c:\\"
try(
fstream = openFile "C:\p4info.ini" mode:"r"
skipToString fstream "Client root: "
x =  (readLine fstream)
close fstream
)catch(print"Unable to get Client Path")
print x