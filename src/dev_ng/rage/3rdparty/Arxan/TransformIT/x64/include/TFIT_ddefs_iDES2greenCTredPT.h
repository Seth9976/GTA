/*
* Copyright (C) Arxan Technologies Inc. 2013.
* All rights Reserved.
*
*
* Portions of the information disclosed herein are protected by
* U.S. Patent No. 6,941,463, U.S. Patent No. 6,957,341, U.S. Patent 7,287,166,
* U.S. Patent 7,707,433, U.S. Patent 7,757,097, U.S. Patent 7,853,018,
* U.S. Patent 8,510,571 and Patents Pending.
*
*/

#ifndef _TFIT_DDEFS_IDES2GREENCTREDPT_H_
#define _TFIT_DDEFS_IDES2GREENCTREDPT_H_

#include <stdio.h>
#include "arxstdint.h"
#include "wbdes_api.h"
#ifdef __cplusplus
extern "C" {
#endif
  struct _TFIT_dkey_iDES2greenCTredPT {
   uint64_t data[19]; 
  };
#ifndef __TFIT_DKEY_IDES2GREENCTREDPT_T__
#define __TFIT_DKEY_IDES2GREENCTREDPT_T__
  typedef struct _TFIT_dkey_iDES2greenCTredPT TFIT_dkey_iDES2greenCTredPT_t;
#endif
  struct _TFIT_ddyninit_iDES2greenCTredPT {
   uint64_t data[3094]; 
  };
#ifndef __TFIT_DDYNINIT_IDES2GREENCTREDPT_T__
#define __TFIT_DDYNINIT_IDES2GREENCTREDPT_T__
  typedef struct _TFIT_ddyninit_iDES2greenCTredPT TFIT_ddyninit_iDES2greenCTredPT_t;
#endif
  void TFIT_dop_iDES2greenCTredPT(const void* void_ks, const unsigned char in[8], unsigned char out[8]);

  int TFIT_validate_dkey_id_iDES2greenCTredPT(const void * void_ks, size_t len);

  const uint8_t* TFIT_get_doxd_id_in_iDES2greenCTredPT();
  const uint8_t* TFIT_get_doxd_id_out_iDES2greenCTredPT();

  extern const wbdes_ecb_cipher_t TFIT_des_ecb_iDES2greenCTredPT;
#ifdef __cplusplus
}
#endif
#endif 

