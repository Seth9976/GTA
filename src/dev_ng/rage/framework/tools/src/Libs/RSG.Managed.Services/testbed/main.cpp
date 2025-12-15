#include "RSG.Managed.Services\RSG.Managed.Services.Unmanaged.h"

void main()
{
	//Remote::AssignProxyAddress("127.0.0.1");
	bool b = Remote::Connect("127.0.0.1");

	Remote::WriteBoolWidgetByPath("Cut Scene Debug/Current Scene/Skeleton overrides/Activate Skeleton Override", true);

	Remote::PressVCRButtonByPath("Cut Scene Debug/Current Scene/Play Back/Playback", Remote::PlayForwards);

	Remote::PressVCRButtonByPath("Cut Scene Debug/Current Scene/Play Back/Playback", Remote::Pause);
	//Remote::WriteBoolWidgetByPath("Cut Scene Debug/Current Scene/Light Editing/Selected Light/Override Intensity", true);

	//unsigned int i = Remote::GetWidgetId("Cut Scene Debug/Toggle Cut Scene Debug bank");
	//Remote::WriteIntWidgetByPath("Cut Scene Debug/Current Scene/Play Back/Current Frame", 500);
	//Remote::PressButton("Cut Scene Debug/Toggle Cut Scene Debug bank");
	//Remote::WriteStringWidgetByPath("Cut Scene Debug/Cut Scenes", "cutscene_test");
	//Remote::Vector2 v(1,3);
	//Remote::WriteVector2WidgetByPath("mike", v);
	/*WidgetExists("mike");
	WriteBoolWidget("mike",true);*/
}