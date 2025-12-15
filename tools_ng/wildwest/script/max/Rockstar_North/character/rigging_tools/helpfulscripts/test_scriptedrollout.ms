currentJoystick = $

if $.modifiers[#Attribute_Holder] == undefined do
(
	max modify mode
	modPanel.addModToSelection (EmptyModifier ()) ui:on
)

facialMultipliersCA = (currentJoystick.name +"testCA")

boneName = "rickLovesBoys_A"


	uiNameXPos = (boneName+"_XPos") --name as seen inside the code and track view
	uiNameXNeg = (boneName+"_XNeg")
	uiNameYPos = (boneName+"_YPos")
	uiNameYNeg = (boneName+"_YNeg")
	nameXPos = "X Positive" --name as seen in the ui
	nameXNeg = "X Negative"
	nameYPos = "Y Positive"
	nameYNeg = "Y Negative"

	posVal = "1"
	negval = "-1"		
			
rolloutCreation = (facialMultipliersCA +" = attributes "+boneName +"\n" +"(" +"\n" +"\t" +"parameters main rollout:params"+"\n" +"\t"+"(" +"\n" +"\t" +"\t" +uiNameXPos +" type:#float ui:" +uiNameXpos +" default:" +posVal +"\n" +"\t" +"\t" +uiNameXNeg +" type:#float ui:" +uiNameXNeg +" default:" +negVal +"\n" +"\t" +"\t" +uiNameYPos +" type:#float ui:" +uiNameYPos +" default:" +posVal +"\n" +"\t" +"\t"+uiNameYNeg +" type:#float ui:" +uiNameYNeg +" default:" +negVal +"\n" +"\t"+")" +"\n" +"\t"  +"rollout params "+" \"" +boneName+" \"" +"\n" +"\t" +"(" +"\n" +"\t"+"\t"  +"spinner "+uiNameXPos +" \"" +nameXPos+"\"" +" "+"fieldwidth:40 range:[-100,100,1] type:#float" +"\n" +"\t" +"\t" +"spinner "+uiNameXNeg +" \"" +nameXNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,-1] type:#float" +"\n" +"\t" +"\t" +"spinner "+uiNameYPos +" \"" +nameYPos+"\"" +" "+"fieldwidth:40 range:[-100,100,1] type:#float" +"\n" +"\t" +"\t" +"spinner "+uiNameYNeg +" \"" +nameYNeg+"\"" +" "+"fieldwidth:40 range:[-100,100,-1] type:#float" +"\n" +"\t" +")" +"\n"+")"+"\n" +"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)
	execute rolloutCreation		