#pragma once
// #include "maxapi.h"
#include "rageMaxColladaLocator.h"

class rageMaxColladaLocatorCreateCallBack :
	public CreateMouseCallBack
{
public:
	rageMaxColladaLocator *ob;
public:
	int proc( ViewExp *vpt,int msg, int point, int flags, IPoint2 m, Matrix3& mat );
	void SetObj(rageMaxColladaLocator *obj) { ob = obj; }
};

