/* SCE CONFIDENTIAL
 * PlayStation(R)Edge 1.1.1
 * Copyright (C) 2007 Sony Computer Entertainment Inc.
 * All Rights Reserved.
 */
#ifndef EDGE_STDINT_H
#define EDGE_STDINT_H

/* 
 * Workaround for PC tools. MSVC is still not C99 compliant.
 */

#if defined(_MSC_VER)

	// gcm_tool.h simply doesn't compile under Visual Studio 2003 and earlier,
	// so we include the relevant typedefs directly. 
	typedef signed char			int8_t;
	typedef signed short		int16_t;
	typedef signed int			int32_t;
	typedef signed long long	int64_t;
	typedef unsigned char		uint8_t;
	typedef unsigned short		uint16_t;
	typedef unsigned int		uint32_t;
	typedef unsigned long long	uint64_t;

#if defined(WIN64) || defined(_M_X64)
	typedef int64_t				intptr_t;
	typedef uint64_t			uintptr_t;
#else
	typedef int32_t				intptr_t;
	typedef uint32_t			uintptr_t;
#endif // !defined(WIN64) || !defined(_M_X64)

#else	//PPU, SPU, other?

	#include <stdint.h>

#endif

// Non-standard type representing a 32-bit pointer (see above)
typedef void*				voidptr32_t;
typedef uint16_t*			uint16ptr32_t;
typedef uint32_t*			uint32ptr32_t;

#endif // EDGE_STDINT_H
