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



#ifndef __WBECC_VERSION_H
#define __WBECC_VERSION_H

#ifdef __cplusplus
extern "C" {
#endif



unsigned int version_major();



unsigned int version_minor();



unsigned int version_patch();



const char* product_formal_name();



const char* version_string();



const char* full_product_info();

#ifdef __cplusplus
}
#endif

#endif
