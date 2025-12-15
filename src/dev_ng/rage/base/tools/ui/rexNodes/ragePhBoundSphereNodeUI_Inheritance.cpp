#include "ragePhBoundSphereNodeUI.h"

using namespace rage;

ragePhBoundSphereNodeUI::ragePhBoundSphereNodeUI(void)
{
//	Displayf("ragePhBoundSphereNodeUI::ragePhBoundSphereNodeUI");
}

ragePhBoundSphereNodeUI::~ragePhBoundSphereNodeUI(void)
{
//	Displayf("ragePhBoundSphereNodeUI::~ragePhBoundSphereNodeUI");
}

void* ragePhBoundSphereNodeUI::creator()
{
//	Displayf("ragePhBoundSphereNodeUI::creator()");
	return new ragePhBoundSphereNodeUI();
}

