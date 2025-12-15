/*
 * TransformIT 6.5 Production-Kit for Rockstar
 *
 * Copyright (C) Arxan Technologies Inc. 2015.
 * All rights Reserved.
 *
 *
 * Portions of the information disclosed herein are protected by
 * U.S. Patent No. 6,941,463, U.S. Patent No. 6,957,341, U.S. Patent 7,287,166,
 * U.S. Patent 7,707,433, U.S. Patent 7,757,097, U.S. Patent 7,853,018,
 * U.S. Patent 8,510,571 and Patents Pending.
 *
 */






#ifndef __GENERATE_LINEAR_CONGRUENTIAL_PSEUDORANDOM_MWORD_H__
#define __GENERATE_LINEAR_CONGRUENTIAL_PSEUDORANDOM_MWORD_H__

#include "wbrsa_config.h"

#ifdef __INLINE_OPS_
INLINE_TYPE
#endif

void seed_linear_congruential_pseudorandom_generator(mword s);

mword generate_linear_congruential_pseudorandom_mword();

#ifdef __INLINE_OPS_
#include "generate_linear_congruential_pseudorandom_mword.c"
#endif

#endif

