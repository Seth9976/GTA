#include "system/codefrag_spu.h"
#include "grpostfx/bloomcapture.cpp"

SPUFRAG_DECL(void, bloomcapturespu, EdgePostTileInfo*);
SPUFRAG_IMPL(void, bloomcapturespu, EdgePostTileInfo* tileInfo)
{
	edgePostMain(tileInfo);
}
