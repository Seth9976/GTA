//
// move/move_filter.h
//
// Copyright (C) 1999-2009 Rockstar Games.  All Rights Reserved.
//

#ifndef MOVE_FILTER_H
#define MOVE_FILTER_H

#include "move_node.h"

#include "crmotiontree/nodefilter.h"

namespace rage {

class crFrameFilter;

//////////////////////////////////////////////////////////////////////////

// PURPOSE: In memory definition of how to create a filter node
class mvNodeFilterDef : public mvNodeDef
{
public:
	// PURPOSE: Create an instance of this filter node definition
	// PARAMS: context - information about this nodes position in the motion tree/network hierarchy
	class mvNodeFilter* Create(mvCreateContext* context) const;

	// PURPOSE: Initialize this definition from streamed data
	// PARAMS: resource - memory stream
	void Init(mvMemoryResource* resource);

	// PURPOSE: How big will this definition be once it's read into memory
	u32 QueryMemorySize() const;

	// PURPOSE: Get the parameter set function for the parameter at index 'parameter'
	// NOTES: parameter is exported by makenetwork, but the indices between
	//	 makenetwork and code must match.
	static mvNode::SetParameterFunc* ResolveParameterSet(u16 parameter);

	// PURPOSE: Get the type of the parameter that the set function at index 'parameter' requires
	// NOTES: parameter is exported by makenetwork, but the indices between
	//	makenetwork and code must match.
	static mvParameter::ParamType ResolveParameterSetType(u16 parameter);

	// PURPOSE: Get the parameter get function for parameter at index 'parameter'
	// NOTES: parameter is exported by makenetwork, but the indices between
	//	makenetwork and code must match.
	static mvNode::GetParameterFunc* ResolveParameterGet(u16 parameter);

	// PURPOSE: Get the event id to fire at event index 'type'
	static u32 ResolveEvent(u16 event);

	// PURPOSE: Register this definition with moves type system
	MOVE_DECLARE_NODE_DEF(mvNodeFilterDef);

private:
	enum { kFilterMask = 3 };

	// PURPOSE: flags define how to read the definition data that hangs off this struct
	// SEE ALSO: Flag enum in move_types_internal
	// NOTES: Flag layout is:
	//	Filter - flags & 0x00000003
	u32 m_Flags;

	// PURPOSE: Offset to the input nodes definition data
	Offset m_Input;
};

//////////////////////////////////////////////////////////////////////////

// PURPOSE: Concrete move filter node
// NOTES: We extend the motion tree node but don't add any extra data
//	of our own. That way we can define some extra interface functions
//	but continue to use the crmt node factory.
class mvNodeFilter : public crmtNodeFilter
{
public:
	// PURPOSE: Xmacro defines the signals we can set/get
	// NOTES: These prove static thunks that we can take
	//	a function pointer to and use from observers to
	//	update values in nodes and the parameter buffer.
	#define MOVE_SIGNALS(T) \
		MOVE_FILTER_SET(T, ApplyFilter) \
		MOVE_FILTER_GET(T, GetFilter)

	// PURPOSE: Unroll the above Xmacro
	MOVE_SIGNALS(mvNodeFilter)

	// PURPOSE: Don't pollute everything with the xmacro
	#undef MOVE_SIGNALS

	// PURPOSE: Register this node type with moves type system
	MOVE_DECLARE_NODE_TYPE(mvNodeFilter);
};

///////////////////////////////////////////////////////////////////////////////

inline void mvNodeFilter::ApplyFilter(crFrameFilter* filter)
{
	crmtNodeFilter::SetFilter(filter);
}

///////////////////////////////////////////////////////////////////////////////

inline crFrameFilter* mvNodeFilter::GetFilter() const
{
	return crmtNodeFilter::GetFilter();
}

} // namespace rage

#endif // MOVE_FILTER_H
