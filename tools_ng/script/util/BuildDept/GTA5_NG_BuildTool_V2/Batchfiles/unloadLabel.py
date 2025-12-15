import re
import sys

label = sys.argv[1]

with open("updateOwner.txt", "r") as f:
	content = f.readlines()

edittedcontent = []
for line in content:
	if line.startswith("Label:"):
		edittedcontent.append("Label:	" + label +"\r\n")
	else:
		edittedcontent.append(line)

with open("updateOwner.txt", "w") as f:
	for line in edittedcontent:
		f.write(line)
		
