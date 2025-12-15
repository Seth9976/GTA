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



#ifndef __TABLE_INCDEC_AND_REDUCE_H__
#define __TABLE_INCDEC_AND_REDUCE_H__ 1 

#define MODE_INCREMENT 0xa7a7
#define MODE_DECREMENT 0x7a7a

#include <arxstdint.h>
void table_incdec_and_reduce(uint32_t* result, uint32_t arg, uint16_t mode, const table_pointers_t* tblptrs );

#endif
