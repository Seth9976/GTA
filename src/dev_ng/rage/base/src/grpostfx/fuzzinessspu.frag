#include "system/codefrag_spu.h"
#include "grpostfx/fuzziness.cpp"

SPUFRAG_DECL(void, fuzzinessspu, EdgePostTileInfo*);
SPUFRAG_IMPL(void, fuzzinessspu, EdgePostTileInfo* tileInfo)
{
	edgePostMain(tileInfo);
}
