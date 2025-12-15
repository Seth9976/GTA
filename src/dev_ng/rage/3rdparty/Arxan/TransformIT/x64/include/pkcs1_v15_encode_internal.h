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






#ifndef __PKCS1_V15_ENCODE_INTERNAL_H__
#define __PKCS1_V15_ENCODE_INTERNAL_H__

#include "wbrsa_config.h"
#include "pkcs1_v15_internal_encode_generic.h"

#ifdef __INLINE_OPS_
INLINE_TYPE
#endif

_size pkcs1_v15_encode_internal(int padding, uint8 *data, _size dataOctets, _size modOctets, mword *result);

#ifdef __INLINE_OPS_
#include "pkcs1_v15_encode_internal.c"
#endif


#endif

