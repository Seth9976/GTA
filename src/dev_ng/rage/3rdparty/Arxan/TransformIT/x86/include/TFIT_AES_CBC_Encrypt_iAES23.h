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
 * TransformIT: AES-CBC/Encrypt Instance=iAES23
 */

#ifndef __TFIT_AES_CBC_ENCRYPT_iAES23_H__
#define __TFIT_AES_CBC_ENCRYPT_iAES23_H__

#include "TFIT.h"

#include "TFIT_defs_iAES23.h"
#include "wrapper_modes.h"
#define TFIT_init_wbaes_cbc_iAES23(ctx, wbaes_key, iv)                 \
    wbaes_init_cbc(ctx, WBAES_ENCRYPT, WBAES_CLASSICAL, WBAES_CLASSICAL, &TFIT_aes_ecb_iAES23, wbaes_key, &wbw_apicbc_classical_enc, NULL, iv)

#define TFIT_wbaes_cbc_encrypt_iAES23(wbaes_key, input, input_len, iv, output) \
        aes_cbc_encrypt((fn_wbaes_op_t *)&TFIT_op_iAES23, wbaes_key, input, input_len, iv, output)

#define TFIT_update_wbaes_iAES23 wbaes_update

#define TFIT_update_slice_wbaes_iAES23 wbaes_update_slice

#define TFIT_final_wbaes_iAES23 wbaes_final

#define TFIT_validate_wb_key_iAES23 TFIT_validate_key_id_iAES23

#include "wbaes_dyninit.h"
/* Deprecated API: Please use TFIT_prepare_dynamic_key_iAES23_<colour> */
#define TFIT_prepare_dynamic_key_iAES23(key, key_len, dyninit_data, wbkey, wbkey_len, out_len) \
    wbaes_dyninit_prepare_key(key, key_len, dyninit_data, wbkey, wbkey_len, NULL, out_len)



#endif /* __TFIT_AES_CBC_ENCRYPT_iAES23_H__ */
