clearlistener()

mapped fn updatemesh list hw =
(
	showTextureMap list true
	if hw == true then enablehardwarematerial list on
	else enablehardwarematerial list off
)

list = for i in getClassInstances rage_shader collect (i)

updatemesh list ture