#include "system/codefrag_spu.h"
#include "grpostfx/horizontalgauss.cpp"

SPUFRAG_DECL(void, horizontalgaussspu, EdgePostTileInfo*);
SPUFRAG_IMPL(void, horizontalgaussspu, EdgePostTileInfo* tileInfo)
{
	edgePostMain(tileInfo);
}
