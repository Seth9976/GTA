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

/*
 * TransformIT: AES-GCM/Decrypt Instance=iAES17
 */

#ifndef __TFIT_AES_GCM_DECRYPT_iAES17_H__
#define __TFIT_AES_GCM_DECRYPT_iAES17_H__

#include "TFIT.h"

#include "TFIT_defs_iAES17.h"
#include "wrapper_modes.h"
#define TFIT_update_wbaes_iAES17 wbaes_update

#define TFIT_update_slice_wbaes_iAES17 wbaes_update_slice

#define TFIT_final_wbaes_iAES17 wbaes_final

#define TFIT_validate_wb_key_iAES17 TFIT_validate_key_id_iAES17

#include "wbaes_dyninit.h"
/* Deprecated API: Please use TFIT_prepare_dynamic_key_iAES17_<colour> */
#define TFIT_prepare_dynamic_key_iAES17(key, key_len, dyninit_data, wbkey, wbkey_len, out_len) \
    wbaes_dyninit_prepare_key(key, key_len, dyninit_data, wbkey, wbkey_len, NULL, out_len)


#define TFIT_init_wbaes_gcm_iAES17(ctx, wbaes_key, ctr)                 \
    wbaes_init_gcm(ctx, WBAES_DECRYPT, WBAES_CLASSICAL, WBAES_CLASSICAL, &TFIT_aes_ecb_iAES17, wbaes_key, &wbw_apigcm_classical_dec, NULL, ctr)
#define TFIT_wbaes_gcm_decrypt_verify_iAES17(wbaes_key, input, input_len, aad, aad_len, ctr, tag_in, tag_len, output) \
        aes_gcm_decrypt_verify((fn_wbaes_op_t *)&TFIT_op_iAES17, wbaes_key, input, input_len, aad, aad_len, ctr, tag_in, tag_len, output)


#define TFIT_wbaes_gcm_get_tag_iAES17 wbaes_gcm_get_tag
#define TFIT_wbaes_gcm_verify_tag_iAES17 wbaes_gcm_verify_tag

#endif /* __TFIT_AES_GCM_DECRYPT_iAES17_H__ */
