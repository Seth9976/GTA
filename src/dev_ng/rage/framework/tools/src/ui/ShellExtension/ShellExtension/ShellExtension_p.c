

/* this ALWAYS GENERATED file contains the proxy stub code */


 /* File created by MIDL compiler version 7.00.0555 */
/* at Wed Apr 09 12:06:18 2014
 */
/* Compiler settings for ShellExtension.idl:
    Oicf, W1, Zp8, env=Win64 (32b run), target_arch=AMD64 7.00.0555 
    protocol : dce , ms_ext, c_ext, robust
    error checks: allocation ref bounds_check enum stub_data 
    VC __declspec() decoration level: 
         __declspec(uuid()), __declspec(selectany), __declspec(novtable)
         DECLSPEC_UUID(), MIDL_INTERFACE()
*/
/* @@MIDL_FILE_HEADING(  ) */

#if defined(_M_AMD64)


#pragma warning( disable: 4049 )  /* more than 64k source lines */
#if _MSC_VER >= 1200
#pragma warning(push)
#endif

#pragma warning( disable: 4211 )  /* redefine extern to static */
#pragma warning( disable: 4232 )  /* dllimport identity*/
#pragma warning( disable: 4024 )  /* array to pointer mapping*/
#pragma warning( disable: 4152 )  /* function/data pointer conversion in expression */

#define USE_STUBLESS_PROXY


/* verify that the <rpcproxy.h> version is high enough to compile this file*/
#ifndef __REDQ_RPCPROXY_H_VERSION__
#define __REQUIRED_RPCPROXY_H_VERSION__ 475
#endif


#include "rpcproxy.h"
#ifndef __RPCPROXY_H_VERSION__
#error this stub requires an updated version of <rpcproxy.h>
#endif /* __RPCPROXY_H_VERSION__ */


#include "ShellExtension_i.h"

#define TYPE_FORMAT_STRING_SIZE   3                                 
#define PROC_FORMAT_STRING_SIZE   1                                 
#define EXPR_FORMAT_STRING_SIZE   1                                 
#define TRANSMIT_AS_TABLE_SIZE    0            
#define WIRE_MARSHAL_TABLE_SIZE   0            

typedef struct _ShellExtension_MIDL_TYPE_FORMAT_STRING
    {
    short          Pad;
    unsigned char  Format[ TYPE_FORMAT_STRING_SIZE ];
    } ShellExtension_MIDL_TYPE_FORMAT_STRING;

typedef struct _ShellExtension_MIDL_PROC_FORMAT_STRING
    {
    short          Pad;
    unsigned char  Format[ PROC_FORMAT_STRING_SIZE ];
    } ShellExtension_MIDL_PROC_FORMAT_STRING;

typedef struct _ShellExtension_MIDL_EXPR_FORMAT_STRING
    {
    long          Pad;
    unsigned char  Format[ EXPR_FORMAT_STRING_SIZE ];
    } ShellExtension_MIDL_EXPR_FORMAT_STRING;


static const RPC_SYNTAX_IDENTIFIER  _RpcTransferSyntax = 
{{0x8A885D04,0x1CEB,0x11C9,{0x9F,0xE8,0x08,0x00,0x2B,0x10,0x48,0x60}},{2,0}};


extern const ShellExtension_MIDL_TYPE_FORMAT_STRING ShellExtension__MIDL_TypeFormatString;
extern const ShellExtension_MIDL_PROC_FORMAT_STRING ShellExtension__MIDL_ProcFormatString;
extern const ShellExtension_MIDL_EXPR_FORMAT_STRING ShellExtension__MIDL_ExprFormatString;


extern const MIDL_STUB_DESC Object_StubDesc;


extern const MIDL_SERVER_INFO IRockstarMenu_ServerInfo;
extern const MIDL_STUBLESS_PROXY_INFO IRockstarMenu_ProxyInfo;


extern const MIDL_STUB_DESC Object_StubDesc;


extern const MIDL_SERVER_INFO IRockstarShellFolder_ServerInfo;
extern const MIDL_STUBLESS_PROXY_INFO IRockstarShellFolder_ProxyInfo;



#if !defined(__RPC_WIN64__)
#error  Invalid build platform for this stub.
#endif

static const ShellExtension_MIDL_PROC_FORMAT_STRING ShellExtension__MIDL_ProcFormatString =
    {
        0,
        {

			0x0
        }
    };

static const ShellExtension_MIDL_TYPE_FORMAT_STRING ShellExtension__MIDL_TypeFormatString =
    {
        0,
        {
			NdrFcShort( 0x0 ),	/* 0 */

			0x0
        }
    };


/* Object interface: IUnknown, ver. 0.0,
   GUID={0x00000000,0x0000,0x0000,{0xC0,0x00,0x00,0x00,0x00,0x00,0x00,0x46}} */


/* Object interface: IRockstarMenu, ver. 0.0,
   GUID={0x20603B4A,0xC767,0x49C9,{0xBC,0x4A,0xB8,0x50,0xA9,0xC2,0xED,0xAB}} */

#pragma code_seg(".orpc")
static const unsigned short IRockstarMenu_FormatStringOffsetTable[] =
    {
    0
    };

static const MIDL_STUBLESS_PROXY_INFO IRockstarMenu_ProxyInfo =
    {
    &Object_StubDesc,
    ShellExtension__MIDL_ProcFormatString.Format,
    &IRockstarMenu_FormatStringOffsetTable[-3],
    0,
    0,
    0
    };


static const MIDL_SERVER_INFO IRockstarMenu_ServerInfo = 
    {
    &Object_StubDesc,
    0,
    ShellExtension__MIDL_ProcFormatString.Format,
    &IRockstarMenu_FormatStringOffsetTable[-3],
    0,
    0,
    0,
    0};
CINTERFACE_PROXY_VTABLE(3) _IRockstarMenuProxyVtbl = 
{
    0,
    &IID_IRockstarMenu,
    IUnknown_QueryInterface_Proxy,
    IUnknown_AddRef_Proxy,
    IUnknown_Release_Proxy
};

const CInterfaceStubVtbl _IRockstarMenuStubVtbl =
{
    &IID_IRockstarMenu,
    &IRockstarMenu_ServerInfo,
    3,
    0, /* pure interpreted */
    CStdStubBuffer_METHODS
};


/* Object interface: IRockstarShellFolder, ver. 0.0,
   GUID={0x1EAAB775,0x1199,0x4370,{0xAB,0x20,0xD6,0x90,0x98,0x2B,0x59,0xC0}} */

#pragma code_seg(".orpc")
static const unsigned short IRockstarShellFolder_FormatStringOffsetTable[] =
    {
    0
    };

static const MIDL_STUBLESS_PROXY_INFO IRockstarShellFolder_ProxyInfo =
    {
    &Object_StubDesc,
    ShellExtension__MIDL_ProcFormatString.Format,
    &IRockstarShellFolder_FormatStringOffsetTable[-3],
    0,
    0,
    0
    };


static const MIDL_SERVER_INFO IRockstarShellFolder_ServerInfo = 
    {
    &Object_StubDesc,
    0,
    ShellExtension__MIDL_ProcFormatString.Format,
    &IRockstarShellFolder_FormatStringOffsetTable[-3],
    0,
    0,
    0,
    0};
CINTERFACE_PROXY_VTABLE(3) _IRockstarShellFolderProxyVtbl = 
{
    0,
    &IID_IRockstarShellFolder,
    IUnknown_QueryInterface_Proxy,
    IUnknown_AddRef_Proxy,
    IUnknown_Release_Proxy
};

const CInterfaceStubVtbl _IRockstarShellFolderStubVtbl =
{
    &IID_IRockstarShellFolder,
    &IRockstarShellFolder_ServerInfo,
    3,
    0, /* pure interpreted */
    CStdStubBuffer_METHODS
};

static const MIDL_STUB_DESC Object_StubDesc = 
    {
    0,
    NdrOleAllocate,
    NdrOleFree,
    0,
    0,
    0,
    0,
    0,
    ShellExtension__MIDL_TypeFormatString.Format,
    1, /* -error bounds_check flag */
    0x50002, /* Ndr library version */
    0,
    0x700022b, /* MIDL Version 7.0.555 */
    0,
    0,
    0,  /* notify & notify_flag routine table */
    0x1, /* MIDL flag */
    0, /* cs routines */
    0,   /* proxy/server info */
    0
    };

const CInterfaceProxyVtbl * const _ShellExtension_ProxyVtblList[] = 
{
    ( CInterfaceProxyVtbl *) &_IRockstarMenuProxyVtbl,
    ( CInterfaceProxyVtbl *) &_IRockstarShellFolderProxyVtbl,
    0
};

const CInterfaceStubVtbl * const _ShellExtension_StubVtblList[] = 
{
    ( CInterfaceStubVtbl *) &_IRockstarMenuStubVtbl,
    ( CInterfaceStubVtbl *) &_IRockstarShellFolderStubVtbl,
    0
};

PCInterfaceName const _ShellExtension_InterfaceNamesList[] = 
{
    "IRockstarMenu",
    "IRockstarShellFolder",
    0
};


#define _ShellExtension_CHECK_IID(n)	IID_GENERIC_CHECK_IID( _ShellExtension, pIID, n)

int __stdcall _ShellExtension_IID_Lookup( const IID * pIID, int * pIndex )
{
    IID_BS_LOOKUP_SETUP

    IID_BS_LOOKUP_INITIAL_TEST( _ShellExtension, 2, 1 )
    IID_BS_LOOKUP_RETURN_RESULT( _ShellExtension, 2, *pIndex )
    
}

const ExtendedProxyFileInfo ShellExtension_ProxyFileInfo = 
{
    (PCInterfaceProxyVtblList *) & _ShellExtension_ProxyVtblList,
    (PCInterfaceStubVtblList *) & _ShellExtension_StubVtblList,
    (const PCInterfaceName * ) & _ShellExtension_InterfaceNamesList,
    0, /* no delegation */
    & _ShellExtension_IID_Lookup, 
    2,
    2,
    0, /* table of [async_uuid] interfaces */
    0, /* Filler1 */
    0, /* Filler2 */
    0  /* Filler3 */
};
#if _MSC_VER >= 1200
#pragma warning(pop)
#endif


#endif /* defined(_M_AMD64)*/

