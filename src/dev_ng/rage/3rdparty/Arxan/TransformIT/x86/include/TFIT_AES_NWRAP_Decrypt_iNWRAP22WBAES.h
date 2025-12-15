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
 * TransformIT: AES/NWRAP Decrypt Instance=iNWRAP22WBAES
 */

#ifndef __TFIT_AES_NWRAP_iNWRAP22WBAES_H__
#define __TFIT_AES_NWRAP_iNWRAP22WBAES_H__

#include "TFIT.h"

#include "TFIT_defs_iNWRAP22WBAES.h"
#define TFIT_update_wbaes_iNWRAP22WBAES wbaes_update

#define TFIT_update_slice_wbaes_iNWRAP22WBAES wbaes_update_slice

#define TFIT_final_wbaes_iNWRAP22WBAES wbaes_final

#define TFIT_validate_wb_key_iNWRAP22WBAES TFIT_validate_key_id_iNWRAP22WBAES

#include "wbaes_dyninit.h"
/* Deprecated API: Please use TFIT_prepare_dynamic_key_iNWRAP22WBAES_<colour> */
#define TFIT_prepare_dynamic_key_iNWRAP22WBAES(key, key_len, dyninit_data, wbkey, wbkey_len, out_len) \
    wbaes_dyninit_prepare_key(key, key_len, dyninit_data, wbkey, wbkey_len, NULL, out_len)


#include "wrapper_modes.h"
#include "wrapper_modes.h"

#define TFIT_init_wbaes_nwrap_iNWRAP22WBAES(ctx, wbaes_key, digest_len) \
    wbaes_init_nwrap(ctx, WBAES_DECRYPT, WBAES_CLASSICAL, WBAES_CLASSICAL, &TFIT_aes_ecb_iNWRAP22WBAES, wbaes_key, &wbw_apinwrap_classical_dec, NULL, digest_len)
#define TFIT_wbaes_nwrap_iNWRAP22WBAES(wbaes_key, input, input_len, output) \
    aes_unwrap((fn_wbaes_op_t *)&TFIT_op_iNWRAP22WBAES, wbaes_key, input, input_len, output, 0)


#endif /* __TFIT_AES_NWRAP_Decrypt_iNWRAP22WBAES_H__ */
