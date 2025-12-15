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






#ifndef __PLATFORM_INDEPENDENT_BINARY_KEY_PROCESSOR_H__
#define __PLATFORM_INDEPENDENT_BINARY_KEY_PROCESSOR_H__

#include "wbrsa_config.h"

#ifdef __INLINE_OPS_
INLINE_TYPE
#endif



void platform_independent_binary_key_processor(unsigned int sizeofTargetMword, unsigned int sizeofTargetSize, const int mwordByteMap[], const int sizeByteMap[], const mword *raw, _size rSize, void *out, void *oSize);

#ifdef __INLINE_OPS_
#include "platform_independent_binary_key_processor.c"
#endif

#endif
