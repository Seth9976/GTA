clearListener()


bonesList = #(
"UpperLipRoot",
"UpperLip",
"Nose"
)

for i = 1 to bonesList.count do
(
	executeString = ("if $.modifiers[#Attribute_Holder]."+bonesList[i]+" != undefined then (showproperties $.modifiers[#Attribute_Holder]."+bonesList[i]+") else (print $.modifiers[#Attribute_Holder]."+bonesList[i]+" was undefined)")
		execute executeString
)