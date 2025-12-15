#include "system/codefrag_spu.h"
#include "grpostfx/rop.cpp"

SPUFRAG_DECL(void, ropspu, EdgePostTileInfo*);
SPUFRAG_IMPL(void, ropspu, EdgePostTileInfo* tileInfo)
{
	edgePostMain(tileInfo);
}
