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

/*
 * TransformIT: ECC/DSA Instance=iECDSAfastP256
 */

#ifndef __TFIT_ECC_DSA_iECDSAfastP256_H__
#define __TFIT_ECC_DSA_iECDSAfastP256_H__

#include "TFIT.h"

#include "wbecc_dsa_api.h"
#include "TFIT_generated_ecc_encodings_iECDSAfastP256.h"

#include "TFIT_ecc_generated_iECDSAfastP256.h"

#define TFIT_wbecc_dsa_get_public_key_iECDSAfastP256(key_pair, output, output_len, bytes_written) \
    wbecc_get_public_key_fst(key_pair, &TFIT_ecc_fast_cfg_iECDSAfastP256, output, output_len, bytes_written)


#ifdef __cplusplus
extern "C" {
#endif

int TFIT_init_wbecc_dsa_iECDSAfastP256(wbecc_dsa_ctx_t * const ctx,
                                   const wbecc_key_pair_t * const key_pair,
                                   wbecc_dsa_nonce_func get_nonce,
                                   const wbecc_digest_mode_t digest_mode);

int TFIT_final_wbecc_dsa_iECDSAfastP256(wbecc_dsa_ctx_t * const ctx,
                                    uint8_t * const r,
                                    unsigned int r_size,
                                    unsigned int * const r_bytes_written,
                                    uint8_t * const s,
                                    unsigned int s_size,
                                    unsigned int * const s_bytes_written);

#ifdef __cplusplus
}
#endif

#define TFIT_update_wbecc_dsa_iECDSAfastP256 wbecc_dsa_update

#endif /* __TFIT_ECC_DSA_iECDSAfastP256_H__ */
