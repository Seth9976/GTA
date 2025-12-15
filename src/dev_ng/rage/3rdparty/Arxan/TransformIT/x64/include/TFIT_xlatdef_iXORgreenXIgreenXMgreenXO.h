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

      

      

      


#ifndef __TFIT_XLATDEF_IXORGREENXIGREENXMGREENXO_H__
#define __TFIT_XLATDEF_IXORGREENXIGREENXMGREENXO_H__

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __GNUC__
#ifndef __attribute__
#define __attribute__( A )
#endif 

#endif 


#include "wbxlat_api.h"

;
#ifndef DIRECTION_ENUM_DECLARED
#define DIRECTION_ENUM_DECLARED
typedef enum { DIR_ENC=0, DIR_DEC=1 } direction_t;
#endif 



;
#ifdef _MSC_VER
#pragma pack(push,1)
#endif 

struct _TFIT_xlat_iXORgreenXIgreenXMgreenXO_t
{
  unsigned char data[1138];
} __attribute__((__packed__));
#ifdef _MSC_VER
#pragma pack(pop)
#endif 


typedef struct _TFIT_xlat_iXORgreenXIgreenXMgreenXO_t TFIT_xlat_iXORgreenXIgreenXMgreenXO_t;



int TFIT_validate_xlat_id_iXORgreenXIgreenXMgreenXO(const void * key);



const unsigned char* TFIT_get_xlat_oxdid_iXORgreenXIgreenXMgreenXO(const void *_key, wbxlat_oxdid_t which);

#ifdef __cplusplus
}
#endif

#endif 


