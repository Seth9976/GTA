// 
// /pluginMain.cpp 
// 
// Copyright (C) 1999-2007 Rockstar Games.  All Rights Reserved. 
// 

#define REQUIRE_IOSTREAM
#pragma warning(push)
#pragma warning(disable : 4668)
#pragma warning(disable : 4100)

#include <maya/MStatus.h>
#include <maya/MFnPlugin.h>
#include <maya/MGlobal.h>

#pragma warning(pop)

#include "meshFindZeroNormals.h"
#include "meshPointNormalsAway.h"

using namespace rage;

//-----------------------------------------------------------------------------

MStatus initializePlugin( MObject obj )
{
	MFnPlugin plugin( obj, "Alias|Wavefront", "6.5", "Any");
	plugin.registerCommand("meshFindZeroNormals", meshFindZeroNormalsCmd::creator, meshFindZeroNormalsCmd::newSyntax);
	plugin.registerCommand("meshPointNormalsAway", meshPointNormalsAwayCmd::creator, meshPointNormalsAwayCmd::newSyntax);

	return( MS::kSuccess );
}

//-----------------------------------------------------------------------------

MStatus uninitializePlugin( MObject obj )
{
	MFnPlugin plugin( obj );
	plugin.deregisterCommand("meshFindZeroNormals");
	plugin.deregisterCommand("meshPointNormalsAway");
	return( MS::kSuccess );
}

//-----------------------------------------------------------------------------

