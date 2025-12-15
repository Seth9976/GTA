-- creates a dummy, links the components

--whats the name of the character?
thename = maxfilename as string

shortname = filterstring thename "."

thedummyname = shortname[1]

Dummy pos:[0,0,0] isSelected:on
-- I've removed the rotation
-- rotate $ (angleaxis -180 [0,0,1])

$.name = thedummyname
