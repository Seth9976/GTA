//
// File:: PidlMgr.cpp
// Description:: PIDL Manager Class.
//
// Author:: David Muir <david.muir@rockstarnorth.com>
// Date:: 26 February 2014
//

#include "PidlMgr.h"
#include "dllmain.h"

// Windows headers
#include <tchar.h>

LPITEMIDLIST
CPidlMgr::Create( ITEM_TYPE iItemType, LPTSTR pszName )
{	
	USHORT TotalSize = sizeof(ITEMIDLIST) + sizeof(ITEM_TYPE) + (_tcslen(pszName)+1)*sizeof(TCHAR);

	// Also allocate memory for the final null SHITEMID.
	CShellAllocator& shAllocator = _AtlModule.GetAllocator( );
	LPITEMIDLIST pidlNew = NULL;
	pidlNew = (LPITEMIDLIST)shAllocator.Alloc(TotalSize + sizeof(ITEMIDLIST));
	if (pidlNew)
	{
		//::ZeroMemory(pidlNew,TotalSize + sizeof(USHORT));
		::ZeroMemory(pidlNew,TotalSize + sizeof(ITEMIDLIST));

		LPITEMIDLIST pidlTemp = pidlNew;

		// Prepares the PIDL to be filled with actual data
		pidlTemp->mkid.cb = (USHORT)TotalSize;

		LPPIDLDATA pData;
		pData = GetDataPointer(pidlTemp);
		// Fill the PIDL
		pData->cb = sizeof( PIDLDATA );
		pData->type = iItemType;
		::CopyMemory(pData->szName, pszName, (_tcslen(pszName)+1) * sizeof(TCHAR));

		// Set an empty PIDL at the end
		//set the NULL terminator to 0
		pidlTemp = GetNextItem(pidlTemp);
		pidlTemp->mkid.cb = 0;
		pidlTemp->mkid.abID[0] = 0;
	}
	return pidlNew;
}

void
CPidlMgr::Delete( LPITEMIDLIST pidl )
{
	if (pidl)
	{
		CShellAllocator& shAllocator = _AtlModule.GetAllocator( );
		shAllocator.Free(pidl);
	}
}

LPITEMIDLIST
CPidlMgr::GetNextItem( LPCITEMIDLIST pidl )
{
	ATLASSERT(pidl != NULL);
	if (!pidl)
		return NULL;
	return (LPITEMIDLIST)(LPBYTE)(((LPBYTE)pidl) + pidl->mkid.cb);
}

LPITEMIDLIST
CPidlMgr::GetLastItem( LPCITEMIDLIST pidl )
{
	LPITEMIDLIST pidlLast = NULL;

	//get the PIDL of the last item in the list
	if ( pidl )
	{
		while ( pidl->mkid.cb)
		{
			pidlLast = (LPITEMIDLIST)pidl;
			pidl = GetNextItem(pidl);
		}
	}
	return pidlLast;
}

UINT
CPidlMgr::GetByteSize( LPCITEMIDLIST pidl )
{
	UINT size = 0;
	LPITEMIDLIST pidlTemp = (LPITEMIDLIST) pidl;

	ATLASSERT(pidl != NULL);
	if (!pidl)
		return 0;

	while (pidlTemp->mkid.cb != 0)
	{
		size += pidlTemp->mkid.cb;
		pidlTemp = GetNextItem(pidlTemp);
	}  

	// add the size of the NULL terminating ITEMIDLIST
	size += sizeof(ITEMIDLIST);

	return (size);
}

bool
CPidlMgr::IsSingle( LPCITEMIDLIST pidl )
{
	LPITEMIDLIST pidlTemp = GetNextItem(pidl);
	return ( 0 == pidlTemp->mkid.cb );
}

LPITEMIDLIST
CPidlMgr::Concatenate( LPCITEMIDLIST pidl1, LPCITEMIDLIST pidl2 )
{
	LPITEMIDLIST   pidlNew;
	UINT           cb1 = 0, cb2 = 0;

	//are both of these NULL?
	if(!pidl1 && !pidl2)
		return NULL;

	//if pidl1 is NULL, just return a copy of pidl2
	if(!pidl1)
	{
		pidlNew = Copy(pidl2);
		return pidlNew;
	}

	//if pidl2 is NULL, just return a copy of pidl1
	if(!pidl2)
	{
		pidlNew = Copy(pidl1);
		return pidlNew;
	}

	cb1 = GetByteSize(pidl1) - sizeof(ITEMIDLIST);
	cb2 = GetByteSize(pidl2);

	//create the new PIDL
	CShellAllocator& shAllocator = _AtlModule.GetAllocator( );
	pidlNew = (LPITEMIDLIST)shAllocator.Alloc(cb1 + cb2);
	if(pidlNew)
	{
		::ZeroMemory(pidlNew,cb1+cb2);

		//copy the first PIDL
		::CopyMemory(pidlNew, pidl1, cb1);
		//copy the second PIDL
		::CopyMemory(((LPBYTE)pidlNew) + cb1, pidl2, cb2);
	}
	return pidlNew;
}

LPITEMIDLIST
CPidlMgr::Copy( LPCITEMIDLIST pidlSrc )
{
	LPITEMIDLIST pidlTarget = NULL;
	UINT Size = 0;

	if (pidlSrc == NULL)
		return NULL;

	// Allocate memory for the new PIDL.
	CShellAllocator& shAllocator = _AtlModule.GetAllocator( );
	Size = GetByteSize(pidlSrc);
	pidlTarget = (LPITEMIDLIST)shAllocator.Alloc(Size);

	if (pidlTarget == NULL)
		return NULL;

	// Copy the source PIDL to the target PIDL.
	//memset((void*)pidlTarget,0,Size);
	::ZeroMemory(pidlTarget,Size);

	::CopyMemory(pidlTarget, pidlSrc, Size);

	return pidlTarget;
}

HRESULT
CPidlMgr::GetName( LPCITEMIDLIST pidl, LPTSTR pszName )
{
	//LPITEMIDLIST  pidlTemp = GetLastItem(pidl);
	LPPIDLDATA pData;
	//pData = GetDataPointer(pidlTemp);
	pData = GetDataPointer(pidl);
	_tcscpy(pszName,pData->szName);
	return S_OK;
}

// Retrieve the item type (see above)
ITEM_TYPE
CPidlMgr::GetItemType( LPCITEMIDLIST pidl )
{
	LPITEMIDLIST  pidlTemp = GetLastItem(pidl);
	LPPIDLDATA pData;
	pData = GetDataPointer(pidlTemp);
	return pData->type;
}

HRESULT
CPidlMgr::GetFullName( LPCITEMIDLIST pidl, LPTSTR szFullName, DWORD *pdwLen )
{
	if(!pdwLen)
		return E_FAIL;

	*pdwLen=0;

	if(!pidl) //NSE's root folder
	{
		return S_OK;
	}

	LPITEMIDLIST pidlTemp = (LPITEMIDLIST) pidl;

	while (pidlTemp->mkid.cb != 0)
	{
		TCHAR szTemp[MAX_PATH]=_TEXT("");
		GetName(pidlTemp,szTemp);

		if( szFullName)
		{
			if(0 == *pdwLen)
			{
				_tcscpy(szFullName,szTemp);
			}
			else
			{
				_tcscat(szFullName,_TEXT("\\"));
				_tcscat(szFullName,szTemp);
			}
			*pdwLen =_tcslen(szFullName);
		}
		else
		{
			*pdwLen+=_tcslen(szTemp);
		}
		pidlTemp = GetNextItem(pidlTemp);
	}  

	*pdwLen += 1;

	return S_OK;
}

BOOL
CPidlMgr::HasSubFolder( LPCITEMIDLIST pidl)
{
#if 0
	TCHAR szPath[MAX_PATH] = _T("");
	DWORD dwLen=MAX_PATH;

	GetFullName( pidl, szPath, &dwLen );
	if ( dwLen > 0 )
	{
		//return HasSubFolder(szPath);
		TCHAR szCfgFile[MAX_PATH]=_TEXT("");
		_tcscpy(szCfgFile, _AtlModule.m_szInstallPath);
		_tcscat(szCfgFile,_T("\\NSExtWithSubFld.cfg"));

		TCHAR tmpStr[MAX_PATH]=_TEXT("");    
		GetPrivateProfileString(szPath,_T("dir"),_T("NotFound"),tmpStr,dwLen, szCfgFile);

		if( (_tcscmp(tmpStr,_T("NotFound"))==0 ) || (_tcslen(tmpStr)==0 ) )
		{
			return FALSE;       
		}
		else 
		{
			return TRUE;
		}
	}
	else
#endif
		return FALSE;
}

HRESULT
CPidlMgr::GetItemAttributes( LPCITEMIDLIST pidl, USHORT iAttrNum, LPTSTR pszAttrOut )
{
	TCHAR szTemp[MAX_PATH] = _T("");
	switch (iAttrNum)
	{
	case 0: //ATTR_TYPE:
		{
			LPITEMIDLIST pidlTemp;
			pidlTemp=GetLastItem(pidl);

			int itemType = GetItemType( pidlTemp );
			switch ( itemType )
			{
			case RSG_ALIAS:
				_tcscpy( pszAttrOut, _T("Alias") );
				break;
			case RSG_WEBPAGE:
				_tcscpy( pszAttrOut, _T("WebPage") );
				break;
			}

#if 0
			if ( RSG_FOLDER == GetItemType(pidlTemp))
			{
				_tcscpy(pszAttrOut,_TEXT("Folder"));
			}
			else
			{
				GetName(pidlTemp,szTemp);

				SHFILEINFO sfi;  
				ZeroMemory(&sfi,sizeof(sfi));

				if (SHGetFileInfo(szTemp, 0, &sfi, sizeof(sfi),  \
					SHGFI_USEFILEATTRIBUTES | SHGFI_TYPENAME ) ) 
					_tcscpy(pszAttrOut,sfi.szTypeName);
				else
				{
					_tcscpy(pszAttrOut,_TEXT("File"));
				}
			}
#endif
		}
		break;
	default:
		return (E_INVALIDARG);
	}
	return (S_OK);
}

LPPIDLDATA
CPidlMgr::GetDataPointer( LPCITEMIDLIST pidl )
{
	if(!pidl)
		return NULL;

	return (LPPIDLDATA)(pidl->mkid.abID);
}
