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
 * TransformIT: AES/NK108 Instance=iNKDF128redOK
 */

#ifndef __TFIT_AES_NK108_iNKDF128redOK_H__
#define __TFIT_AES_NK108_iNKDF128redOK_H__

#include "TFIT.h"

#include "TFIT_defs_iNKDF128redOK.h"
#include "TFIT_apicmac_iNKDF128redOK.h"
#include "wrapper_modes.h"
#include "kdf_800_108.h"

#define TFIT_wbaes_nist_kdf108_iNKDF128redOK(fixed_input_data, input_len, length, wbaes_key, output, output_len, bytes_written) \
    wbnist_kdf108(fixed_input_data, input_len, length, &TFIT_aes_ecb_iNKDF128redOK, wbaes_key, &TFIT_apicmac_iNKDF128redOK, &TFIT_wrap_iNKDF128redOK, output, output_len, bytes_written)

#define TFIT_validate_wb_key_iNKDF128redOK TFIT_validate_key_id_iNKDF128redOK

#include "wbaes_dyninit.h"
/* Deprecated API: Please use TFIT_prepare_dynamic_key_iNKDF128redOK_<colour> */
#define TFIT_prepare_dynamic_key_iNKDF128redOK(key, key_len, dyninit_data, wbkey, wbkey_len, out_len) \
    wbaes_dyninit_prepare_key(key, key_len, dyninit_data, wbkey, wbkey_len, &TFIT_op_iNKDF128redOK, out_len)


#endif /* __TFIT_AES_NK108_iNKDF128redOK_H__ */
