#include "system/codefrag_spu.h"
#include "grpostfx/verticalgauss.cpp"

SPUFRAG_DECL(void, verticalgaussspu, EdgePostTileInfo*);
SPUFRAG_IMPL(void, verticalgaussspu, EdgePostTileInfo* tileInfo)
{
	edgePostMain(tileInfo);
}
