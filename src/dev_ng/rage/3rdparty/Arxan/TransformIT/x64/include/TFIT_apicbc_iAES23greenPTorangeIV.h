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

      

      

      


#ifndef __TFIT_APICBC_IAES23GREENPTORANGEIV_H__
#define __TFIT_APICBC_IAES23GREENPTORANGEIV_H__

#include "wbaes_api.h"

#ifdef __cplusplus
extern "C" {
#endif

int TFIT_opcbc_iAES23greenPTorangeIV( wbaes_inner_func *wbop, const unsigned char *keys[2], const unsigned char *src, size_t octet_len, unsigned char iv[16], unsigned char input_opt, unsigned char *dest);
extern const unsigned char TFIT_wrap_iAES23greenPTorangeIV[];
extern const wbaes_wrapper_t TFIT_apicbc_iAES23greenPTorangeIV;

#ifdef __cplusplus
}
#endif

#endif 


