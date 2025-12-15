//--------------------------------------------------------------------------------------
// File: EyefinitySample.cpp
//
// Copyright © AMD Corporation. All rights reserved.
//--------------------------------------------------------------------------------------

#include "dxut.h"
#include "DXUTCamera.h"
#include "DXUTGui.h"
#include "DXUTSettingsDlg.h"
#include "SDKmisc.h"
#include "SDKMesh.h"
#include "resource.h"
#include "amd_ags.h"

//#define TEST_ON_SINGLE_MONITOR

#if defined(_DEBUG) && defined(TEST_ON_SINGLE_MONITOR)
	#define EYEFINITY_PRESETTING					g_eyefinityInfo.iSLSWidth = 640*3;\
													g_eyefinityInfo.iSLSHeight = 480*1;\
													g_eyefinityInfo.iSLSGridWidth = 3;\
													g_eyefinityInfo.iSLSGridHeight = 1;\
													g_eyefinityInfo.iBezelCompensatedDisplay = TRUE;
#else
	#define EYEFINITY_PRESETTING					
#endif

//--------------------------------------------------------------------------------------
// Modified D3DSettingsDlg which will move the dialog to the main display instead of  
// showing the whole screen dialog.
//--------------------------------------------------------------------------------------
class CEF_D3DSettingsDlg: public CD3DSettingsDlg
{
public:
	HRESULT             OnD3D11ResizedSwapChain( ID3D11Device* pd3dDevice, const DXGI_SURFACE_DESC* pBackBufferSurfaceDesc );
};
//--------------------------------------------------------------------------------------
// Global variables
//--------------------------------------------------------------------------------------
CFirstPersonCamera                  g_Camera;					// A model viewing camera
CDXUTDialogResourceManager          g_DialogResourceManager;	// manager for shared resources of dialogs
CEF_D3DSettingsDlg                  g_D3DSettingsDlg;			// modified device settings dialog which will always shows on the main display
CDXUTDialog                         g_HUD;						// manages the 3D UI
CDXUTDialog                         g_SampleUI;					// dialog for sample specific controls
CDXUTTextHelper*					g_pTxtHelper = NULL;
UINT                                g_iWidth;
UINT                                g_iHeight;

#define NUM_MICROSCOPE_INSTANCES 6

CDXUTSDKMesh                        g_CityMesh;
CDXUTSDKMesh                        g_HeavyMesh;
CDXUTSDKMesh                        g_ColumnMesh;

ID3D11Buffer*						g_pConstantBuffer = NULL;
ID3D11InputLayout*                  g_pVertexLayout = NULL;
ID3D11SamplerState*					g_pSampleLinear = NULL;
// Scene Shaders
ID3D11VertexShader*					g_pSceneVS = NULL;
ID3D11PixelShader*					g_pScenePS = NULL;

bool								g_bMultiCameraMode = false;
AGSEyefinityInfoStruct				g_eyefinityInfo = {0};
int									g_iNumDisplaysInfo;
AGSDisplayInfoStruct*				g_pDisplaysInfo = NULL;
RECT								g_MainDisplayRect;	
D3DXMATRIX							g_SingleCameraProjM, g_MultiCameraProjM;
float								g_FovX = 0.0f;

#define USE_DEFAULT_DISPLAY_ID 0xFFFFFFFF


//--------------------------------------------------------------------------------------
// Retrieve the main display info and place the dialog on main display 
// whenever the resolution is changed.
//--------------------------------------------------------------------------------------
HRESULT CEF_D3DSettingsDlg::OnD3D11ResizedSwapChain( ID3D11Device* pd3dDevice, const DXGI_SURFACE_DESC* pBackBufferSurfaceDesc )
{
    m_Dialog.SetLocation( g_MainDisplayRect.left, g_MainDisplayRect.top );
    m_Dialog.SetSize( g_MainDisplayRect.right-g_MainDisplayRect.left, g_MainDisplayRect.bottom-g_MainDisplayRect.top );	
    m_Dialog.SetBackgroundColors( D3DCOLOR_ARGB( 255, 98, 138, 206 ),
                                  D3DCOLOR_ARGB( 255, 54, 105, 192 ),
                                  D3DCOLOR_ARGB( 255, 54, 105, 192 ),
                                  D3DCOLOR_ARGB( 255, 10,  73, 179 ) );

    m_RevertModeDialog.SetLocation( g_MainDisplayRect.left, g_MainDisplayRect.top );
    m_RevertModeDialog.SetSize( g_MainDisplayRect.right-g_MainDisplayRect.left, g_MainDisplayRect.bottom-g_MainDisplayRect.top );
    m_RevertModeDialog.SetBackgroundColors( D3DCOLOR_ARGB( 255, 98, 138, 206 ),
                                            D3DCOLOR_ARGB( 255, 54, 105, 192 ),
                                            D3DCOLOR_ARGB( 255, 54, 105, 192 ),
                                            D3DCOLOR_ARGB( 255, 10,  73, 179 ) );

    return S_OK;
}
//--------------------------------------------------------------------------------------
// UI control IDs
//--------------------------------------------------------------------------------------
#define IDC_TOGGLEFULLSCREEN    1
#define IDC_TOGGLEREF           2
#define IDC_CHANGEDEVICE        3
#define IDC_USEMULTICAMERA      5
//--------------------------------------------------------------------------------------
// Forward declarations 
//--------------------------------------------------------------------------------------
bool CALLBACK ModifyDeviceSettings( DXUTDeviceSettings* pDeviceSettings, void* pUserContext );
void CALLBACK OnFrameMove( double fTime, float fElapsedTime, void* pUserContext );
LRESULT CALLBACK MsgProc( HWND hWnd, UINT uMsg, WPARAM wParam, LPARAM lParam, bool* pbNoFurtherProcessing,
                          void* pUserContext );
void CALLBACK KeyboardProc( UINT nChar, bool bKeyDown, bool bAltDown, void* pUserContext );
void CALLBACK OnGUIEvent( UINT nEvent, int nControlID, CDXUTControl* pControl, void* pUserContext );

// Direct3D 9 callbacks
bool CALLBACK IsDeviceAcceptable( D3DCAPS9* pCaps, D3DFORMAT AdapterFormat, D3DFORMAT BackBufferFormat, bool bWindowed, void* pUserContext );
HRESULT CALLBACK OnCreateDevice( IDirect3DDevice9* pd3dDevice, const D3DSURFACE_DESC* pBackBufferSurfaceDesc, void* pUserContext );
HRESULT CALLBACK OnResetDevice( IDirect3DDevice9* pd3dDevice, const D3DSURFACE_DESC* pBackBufferSurfaceDesc, void* pUserContext );
void CALLBACK OnFrameRender( IDirect3DDevice9* pd3dDevice, double fTime, float fElapsedTime, void* pUserContext );
void CALLBACK OnLostDevice( void* pUserContext );
void CALLBACK OnDestroyDevice( void* pUserContext );

// Direct3D 11 callbacks
bool CALLBACK IsD3D11DeviceAcceptable(const CD3D11EnumAdapterInfo *AdapterInfo, UINT Output, const CD3D11EnumDeviceInfo *DeviceInfo, DXGI_FORMAT BackBufferFormat, bool bWindowed, void* pUserContext );
HRESULT CALLBACK OnD3D11CreateDevice( ID3D11Device* pd3dDevice, const DXGI_SURFACE_DESC* pBackBufferSurfaceDesc, void* pUserContext );
HRESULT CALLBACK OnD3D11SwapChainResized( ID3D11Device* pd3dDevice, IDXGISwapChain* pSwapChain, const DXGI_SURFACE_DESC* pBackBufferSurfaceDesc, void* pUserContext );
void CALLBACK OnD3D11FrameRender( ID3D11Device* pd3dDevice, ID3D11DeviceContext* pd3dImmediateContext, double fTime, float fElapsedTime, void* pUserContext );
void CALLBACK OnD3D11ReleasingSwapChain( void* pUserContext );
void CALLBACK OnD3D11DestroyDevice( void* pUserContext );

void InitApp();
void RenderText();

//--------------------------------------------------------------------------------------
// Helper function to compile an hlsl shader from file, 
// its binary compiled code is returned
//--------------------------------------------------------------------------------------
HRESULT CompileShaderFromFile( WCHAR* szFileName, LPCSTR szEntryPoint, 
							   LPCSTR szShaderModel, ID3DBlob** ppBlobOut, D3D10_SHADER_MACRO* pDefines )
{
    HRESULT hr = S_OK;

    // find the file
    WCHAR str[MAX_PATH];
    V_RETURN( DXUTFindDXSDKMediaFileCch( str, MAX_PATH, szFileName ) );

    // open the file
    HANDLE hFile = CreateFile( str, GENERIC_READ, FILE_SHARE_READ, NULL, OPEN_EXISTING,
        FILE_FLAG_SEQUENTIAL_SCAN, NULL );
    if( INVALID_HANDLE_VALUE == hFile )
        return E_FAIL;

    // Get the file size
    LARGE_INTEGER FileSize;
    GetFileSizeEx( hFile, &FileSize );

    // create enough space for the file data
    BYTE* pFileData = new BYTE[ FileSize.LowPart ];
    if( !pFileData )
        return E_OUTOFMEMORY;

    // read the data in
    DWORD BytesRead;
    if( !ReadFile( hFile, pFileData, FileSize.LowPart, &BytesRead, NULL ) )
        return E_FAIL; 

    CloseHandle( hFile );

    // Compile the shader
    char pFilePathName[MAX_PATH];        
    WideCharToMultiByte(CP_ACP, 0, str, -1, pFilePathName, MAX_PATH, NULL, NULL);
    ID3DBlob* pErrorBlob;
    hr = D3DCompile( pFileData, FileSize.LowPart, pFilePathName, pDefines, NULL, szEntryPoint, szShaderModel, D3D10_SHADER_ENABLE_STRICTNESS, 0, ppBlobOut, &pErrorBlob );

    delete []pFileData;

    if( FAILED(hr) )
    {
        OutputDebugStringA( (char*)pErrorBlob->GetBufferPointer() );
        SAFE_RELEASE( pErrorBlob );
        return hr;
    }
    SAFE_RELEASE( pErrorBlob );

    return S_OK;
}

//--------------------------------------------------------------------------------------
// Entry point to the program. Initializes everything and goes into a message processing 
// loop. Idle time is used to render the scene.
//--------------------------------------------------------------------------------------
int WINAPI wWinMain( HINSTANCE hInstance, HINSTANCE hPrevInstance, LPWSTR lpCmdLine, int nCmdShow )
{
    // Enable run-time memory check for debug builds.
#if defined(DEBUG) | defined(_DEBUG)
    _CrtSetDbgFlag( _CRTDBG_ALLOC_MEM_DF | _CRTDBG_LEAK_CHECK_DF );
#endif

	// Initialise AGS lib
	AGSInit();

    // DXUT will create and use the best device (either D3D9 or D3D11) 
    // that is available on the system depending on which D3D callbacks are set below
	DXUTSetIsInGammaCorrectMode( false );

    // Set DXUT callbacks
    DXUTSetCallbackDeviceChanging( ModifyDeviceSettings );
    DXUTSetCallbackMsgProc( MsgProc );
    DXUTSetCallbackKeyboard( KeyboardProc );
    DXUTSetCallbackFrameMove( OnFrameMove );

    DXUTSetCallbackD3D11DeviceAcceptable( IsD3D11DeviceAcceptable );
    DXUTSetCallbackD3D11DeviceCreated( OnD3D11CreateDevice );
    DXUTSetCallbackD3D11SwapChainResized( OnD3D11SwapChainResized );
    DXUTSetCallbackD3D11SwapChainReleasing( OnD3D11ReleasingSwapChain );
    DXUTSetCallbackD3D11DeviceDestroyed( OnD3D11DestroyDevice );
    DXUTSetCallbackD3D11FrameRender( OnD3D11FrameRender );

    InitApp();
    DXUTInit( true, true ); // Parse the command line, show msgboxes on error, no extra command line params
    DXUTSetCursorSettings( true, true ); // Show the cursor and clip it when in full screen
    DXUTCreateWindow( L"Eyefinity Sample" );

	int iOSDisplayIndex = USE_DEFAULT_DISPLAY_ID;
	
	// Get the default active display
	int iDevNum = 0;
	DISPLAY_DEVICE displayDevice;	

	displayDevice.cb = sizeof(displayDevice);

	while ( EnumDisplayDevices(0, iDevNum, &displayDevice, 0) )
	{
		if (0 != (displayDevice.StateFlags & DISPLAY_DEVICE_PRIMARY_DEVICE) )
		{
			iOSDisplayIndex = iDevNum;
			break;
		}
		iDevNum++;
	}

	EYEFINITY_PRESETTING
	// Find out if this display has an Eyefinity config enabled.
	if ( TRUE == AGSEyefinityGetConfigInfo( iOSDisplayIndex, &g_eyefinityInfo, &g_iNumDisplaysInfo, &g_pDisplaysInfo ) )
	{		
		if ( TRUE == g_eyefinityInfo.iSLSActive )
		{			
			#if defined(_DEBUG) && defined(TEST_ON_SINGLE_MONITOR)
				// Use window mode if TEST_ON_SINGLE_MONITOR is defined
				DXUTCreateDevice(D3D_FEATURE_LEVEL_11_0, true, g_eyefinityInfo.iSLSWidth, g_eyefinityInfo.iSLSHeight);
			#else
				// Use full screen mode if Eyefinity is enabled.
				DXUTCreateDevice( D3D_FEATURE_LEVEL_11_0, false, g_eyefinityInfo.iSLSWidth, g_eyefinityInfo.iSLSHeight);
			#endif
		}
		else
		{
			DXUTCreateDevice(D3D_FEATURE_LEVEL_11_0, true, 768, 480 );						
		}				
	}
	else
		DXUTCreateDevice(D3D_FEATURE_LEVEL_11_0, true, 768, 480 );						
	DXUTMainLoop(); // Enter into the DXUT render loop	
	// Release the config info which is allocated from last call of Eyefinity API.
	AGSEyefinityReleaseConfigInfo ( &g_pDisplaysInfo );

	// Clean up AGS lib
	AGSDeInit();

    return DXUTGetExitCode();
}
//--------------------------------------------------------------------------------------
// Initialize the app 
//--------------------------------------------------------------------------------------
void InitApp()
{
    g_D3DSettingsDlg.Init( &g_DialogResourceManager );
    g_HUD.Init( &g_DialogResourceManager );
    g_SampleUI.Init( &g_DialogResourceManager );
	g_SampleUI.GetFont( 0 );

    g_HUD.SetCallback( OnGUIEvent ); int iY = 10;
    g_HUD.AddButton( IDC_TOGGLEFULLSCREEN, L"Toggle full screen", 5, iY, 150, 22 );
    g_HUD.AddButton( IDC_CHANGEDEVICE, L"Change device (F2)", 5, iY += 24, 150, 22, VK_F2 );
    g_HUD.AddButton( IDC_TOGGLEREF, L"Toggle REF (F3)", 5, iY += 24, 150, 22, VK_F3 );

    iY += 40;
    g_HUD.AddCheckBox( IDC_USEMULTICAMERA, L"Multi-Camera Mode", 5, iY += 24, 150, 22, g_bMultiCameraMode );	
	
    g_SampleUI.SetCallback( OnGUIEvent ); iY = 10;
}
//--------------------------------------------------------------------------------------
// Called right before creating a D3D9 or D3D11 device, allowing the app to modify the device settings as needed
//--------------------------------------------------------------------------------------
bool CALLBACK ModifyDeviceSettings( DXUTDeviceSettings* pDeviceSettings, void* pUserContext )
{
    // For the first device created if its a REF device, optionally display a warning dialog box
    static bool s_bFirstTime = true;
    if( s_bFirstTime )
    {
        s_bFirstTime = false;
        if( ( DXUT_D3D9_DEVICE == pDeviceSettings->ver && pDeviceSettings->d3d9.DeviceType == D3DDEVTYPE_REF ) ||
			( DXUT_D3D11_DEVICE == pDeviceSettings->ver && pDeviceSettings->d3d11.DriverType == D3D_DRIVER_TYPE_REFERENCE ))
            DXUTDisplaySwitchingToREFWarning( pDeviceSettings->ver );
    }

    pDeviceSettings->d3d11.SyncInterval = 0;
    g_D3DSettingsDlg.GetDialogControl()->GetComboBox( DXUTSETTINGSDLG_PRESENT_INTERVAL )->SetEnabled( false );

    return true;
}
//--------------------------------------------------------------------------------------
// Handle updates to the scene.  This is called regardless of which D3D API is used
//--------------------------------------------------------------------------------------
void CALLBACK OnFrameMove( double fTime, float fElapsedTime, void* pUserContext )
{
    // Update the camera's position based on user input 
    g_Camera.FrameMove( fElapsedTime );
}
//--------------------------------------------------------------------------------------
// Handle messages to the application
//--------------------------------------------------------------------------------------
LRESULT CALLBACK MsgProc( HWND hWnd, UINT uMsg, WPARAM wParam, LPARAM lParam, bool* pbNoFurtherProcessing,
                          void* pUserContext )
{
    // Pass messages to dialog resource manager calls so GUI state is updated correctly
    *pbNoFurtherProcessing = g_DialogResourceManager.MsgProc( hWnd, uMsg, wParam, lParam );
    if( *pbNoFurtherProcessing )
        return 0;

    // Pass messages to settings dialog if its active
    if( g_D3DSettingsDlg.IsActive() )
    {
        g_D3DSettingsDlg.MsgProc( hWnd, uMsg, wParam, lParam );
        return 0;
    }

    // Give the dialogs a chance to handle the message first
    *pbNoFurtherProcessing = g_HUD.MsgProc( hWnd, uMsg, wParam, lParam );
    if( *pbNoFurtherProcessing )
        return 0;
    *pbNoFurtherProcessing = g_SampleUI.MsgProc( hWnd, uMsg, wParam, lParam );
    if( *pbNoFurtherProcessing )
        return 0;

    // Pass all remaining windows messages to camera so it can respond to user input
    g_Camera.HandleMessages( hWnd, uMsg, wParam, lParam );

    return 0;
}
//--------------------------------------------------------------------------------------
// Handle key presses
//--------------------------------------------------------------------------------------
void CALLBACK KeyboardProc( UINT nChar, bool bKeyDown, bool bAltDown, void* pUserContext )
{
}
//--------------------------------------------------------------------------------------
// Handles the GUI events
//--------------------------------------------------------------------------------------
void CALLBACK OnGUIEvent( UINT nEvent, int nControlID, CDXUTControl* pControl, void* pUserContext )
{
    switch( nControlID )
    {
        case IDC_TOGGLEFULLSCREEN:
            DXUTToggleFullScreen(); 
			break;
        case IDC_TOGGLEREF:
            DXUTToggleREF(); 
			break;
        case IDC_CHANGEDEVICE:
            g_D3DSettingsDlg.SetActive( !g_D3DSettingsDlg.IsActive() ); 
			break;
   		case IDC_USEMULTICAMERA:
            g_bMultiCameraMode = !g_bMultiCameraMode; 
			break;
    }
}
//--------------------------------------------------------------------------------------
// Reject any D3D11 devices that aren't acceptable by returning false
//--------------------------------------------------------------------------------------
bool CALLBACK IsD3D11DeviceAcceptable( const CD3D11EnumAdapterInfo *AdapterInfo, UINT Output, const CD3D11EnumDeviceInfo *DeviceInfo, DXGI_FORMAT BackBufferFormat, bool bWindowed, void* pUserContext )
{
    return true;
}
//--------------------------------------------------------------------------------------
// Create any D3D11 resources that aren't dependant on the back buffer
//--------------------------------------------------------------------------------------
HRESULT CALLBACK OnD3D11CreateDevice( ID3D11Device* pd3dDevice, const DXGI_SURFACE_DESC* pBackBufferSurfaceDesc,
                                      void* pUserContext )
{
    HRESULT hr;

	 // Get device context
    ID3D11DeviceContext* pd3dImmediateContext = DXUTGetD3D11DeviceContext();

    V_RETURN( g_DialogResourceManager.OnD3D11CreateDevice( pd3dDevice, pd3dImmediateContext ) );
    V_RETURN( g_D3DSettingsDlg.OnD3D11CreateDevice( pd3dDevice ) );

	 g_pTxtHelper = new CDXUTTextHelper( pd3dDevice, pd3dImmediateContext, &g_DialogResourceManager, 15 );

	ID3DBlob* pBlob = NULL;

	// Main scene VS
	V_RETURN( CompileShaderFromFile( L"EyefinitySample.fx", "VSScenemain", "vs_5_0", &pBlob, NULL ) ); 
	V_RETURN( pd3dDevice->CreateVertexShader( pBlob->GetBufferPointer(), pBlob->GetBufferSize(), NULL, &g_pSceneVS ) );
	// Define our scene vertex data layout
	const D3D11_INPUT_ELEMENT_DESC SceneLayout[] =
    {
        { "POSITION", 0, DXGI_FORMAT_R32G32B32_FLOAT, 0, 0, D3D11_INPUT_PER_VERTEX_DATA, 0 },
        { "NORMAL", 0, DXGI_FORMAT_R32G32B32_FLOAT, 0, 12, D3D11_INPUT_PER_VERTEX_DATA, 0 },
        { "TEXTURE", 0, DXGI_FORMAT_R32G32_FLOAT, 0, 24, D3D11_INPUT_PER_VERTEX_DATA, 0 },
    };
	V_RETURN( pd3dDevice->CreateInputLayout( SceneLayout, ARRAYSIZE( SceneLayout ), pBlob->GetBufferPointer(),
												pBlob->GetBufferSize(), &g_pVertexLayout ) );
	SAFE_RELEASE( pBlob );

	// Main scene PS
	V_RETURN( CompileShaderFromFile( L"EyefinitySample.fx", "PSScenemain", "ps_5_0", &pBlob, NULL ) ); 
    V_RETURN( pd3dDevice->CreatePixelShader( pBlob->GetBufferPointer(), pBlob->GetBufferSize(), NULL, &g_pScenePS ) );
	SAFE_RELEASE( pBlob );

	// Setup constant buffers
    D3D11_BUFFER_DESC Desc;
	Desc.Usage = D3D11_USAGE_DYNAMIC;
    Desc.BindFlags = D3D11_BIND_CONSTANT_BUFFER;
    Desc.CPUAccessFlags = D3D11_CPU_ACCESS_WRITE;
    Desc.MiscFlags = 0;    
    Desc.ByteWidth = sizeof( D3DXMATRIX );
    V_RETURN( pd3dDevice->CreateBuffer( &Desc, NULL, &g_pConstantBuffer ) );

	// Create sampler states 
	D3D11_SAMPLER_DESC SamDesc;
    SamDesc.Filter = D3D11_FILTER_MIN_MAG_MIP_LINEAR;
    SamDesc.AddressU = D3D11_TEXTURE_ADDRESS_WRAP;
    SamDesc.AddressV = D3D11_TEXTURE_ADDRESS_WRAP;
    SamDesc.AddressW = D3D11_TEXTURE_ADDRESS_WRAP;
    SamDesc.MipLODBias = 0.0f;
    SamDesc.MaxAnisotropy = 1;
    SamDesc.ComparisonFunc = D3D11_COMPARISON_ALWAYS;
    SamDesc.BorderColor[0] = SamDesc.BorderColor[1] = SamDesc.BorderColor[2] = SamDesc.BorderColor[3] = 0;
    SamDesc.MinLOD = 0;
    SamDesc.MaxLOD = D3D11_FLOAT32_MAX;
    V_RETURN( pd3dDevice->CreateSamplerState( &SamDesc, &g_pSampleLinear ) )

    // Load the Meshes
    g_CityMesh.Create( pd3dDevice, L"media\\MicroscopeCity\\occcity.sdkmesh", false );
    g_HeavyMesh.Create( pd3dDevice, L"media\\MicroscopeCity\\scanner.sdkmesh", false );
    g_ColumnMesh.Create( pd3dDevice, L"media\\MicroscopeCity\\column.sdkmesh", false );
    
    // Setup the camera's view parameters
	D3DXVECTOR3 vecEye( 0.0f, 0.5f, -1.3f );
    D3DXVECTOR3 vecAt( 0.0f, 0.5f,  0.0f );
    g_Camera.SetViewParams( &vecEye, &vecAt );	
	g_Camera.SetRotateButtons(true, false, false);
	g_Camera.SetEnableYAxisMovement( false );

    return S_OK;
}
//--------------------------------------------------------------------------------------
// Create any D3D11 resources that depend on the back buffer
//--------------------------------------------------------------------------------------
HRESULT CALLBACK OnD3D11SwapChainResized( ID3D11Device* pd3dDevice, IDXGISwapChain* pSwapChain,
                                          const DXGI_SURFACE_DESC* pBackBufferSurfaceDesc, void* pUserContext )
{
    HRESULT hr = S_OK;   

    g_iWidth = pBackBufferSurfaceDesc->Width;
    g_iHeight = pBackBufferSurfaceDesc->Height;		
	// Get the default active display
	int iOSDisplayIndex = USE_DEFAULT_DISPLAY_ID;
	
	int iDevNum = 0;
	DISPLAY_DEVICE displayDevice;	

	displayDevice.cb = sizeof(displayDevice);
	while ( EnumDisplayDevices(0, iDevNum, &displayDevice, 0) )
	{
		if (0 != (displayDevice.StateFlags & DISPLAY_DEVICE_PRIMARY_DEVICE) )
		{
			iOSDisplayIndex = iDevNum;
			break;
		}
		iDevNum++;
	}

	memset(&g_eyefinityInfo, 0, sizeof(g_eyefinityInfo));		
	// Release the config info which is allocated from last call of Eyefinity API
	AGSEyefinityReleaseConfigInfo ( &g_pDisplaysInfo );

	EYEFINITY_PRESETTING
	g_pDisplaysInfo = NULL;
	// Find out if this display has an Eyefinity config enabled	
	if ( TRUE == AGSEyefinityGetConfigInfo( iOSDisplayIndex, &g_eyefinityInfo, &g_iNumDisplaysInfo, &g_pDisplaysInfo ) )
	{
		BOOL bFullScreen;
		pSwapChain->GetFullscreenState(&bFullScreen, NULL);

	#if defined(_DEBUG) && defined(TEST_ON_SINGLE_MONITOR)
		// if test Eyefinity on single display
		if ( TRUE == g_eyefinityInfo.iSLSActive)	
	#else
		// if Eyefinity is enabled and the sample app is full-screen	
		if ( bFullScreen && TRUE == g_eyefinityInfo.iSLSActive)
	#endif				
		{
			for (int i=0; i<g_iNumDisplaysInfo; i++)
			{
				if (g_pDisplaysInfo[i].iPreferredDisplay)
				{
					// Get the view rect of displayRectVisible instead of displayRect so the UI wouldn't be occluded by the bezels.
					g_MainDisplayRect.left	 = g_pDisplaysInfo[i].displayRectVisible.iXOffset;
					g_MainDisplayRect.right  = g_pDisplaysInfo[i].displayRectVisible.iXOffset + g_pDisplaysInfo[i].displayRectVisible.iWidth;
					g_MainDisplayRect.top	 = g_pDisplaysInfo[i].displayRectVisible.iYOffset;
					g_MainDisplayRect.bottom = g_pDisplaysInfo[i].displayRectVisible.iYOffset + g_pDisplaysInfo[i].displayRectVisible.iHeight;
				}
			}
		}
		else
		{
			g_eyefinityInfo.iSLSActive = false;
			g_MainDisplayRect.left	 = 0;
			g_MainDisplayRect.right  = g_iWidth;
			g_MainDisplayRect.top	 = 0;
			g_MainDisplayRect.bottom = g_iHeight;
		}			
	}
	else 
	{
		g_eyefinityInfo.iSLSActive = false;
		g_MainDisplayRect.left	 = 0;
		g_MainDisplayRect.right  = g_iWidth;
		g_MainDisplayRect.top	 = 0;
		g_MainDisplayRect.bottom = g_iHeight;
	}
	V_RETURN( g_DialogResourceManager.OnD3D11ResizedSwapChain( pd3dDevice, pBackBufferSurfaceDesc ) );
    V_RETURN( g_D3DSettingsDlg.OnD3D11ResizedSwapChain( pd3dDevice, pBackBufferSurfaceDesc ) );

	// Using fixed vertical fov and adjust the horizontal fov according to the screen aspect ratio.
	const float YFOV = D3DX_PI/4.0f;	
	
	float fAspectRatio;
	if ( TRUE == g_eyefinityInfo.iSLSActive )
	{
		fAspectRatio = (float)g_pDisplaysInfo[0].displayRect.iWidth/(float)(g_pDisplaysInfo[0].displayRect.iHeight*g_eyefinityInfo.iSLSGridHeight);
		
		D3DXMatrixPerspectiveFovLH(&g_MultiCameraProjM, YFOV, fAspectRatio, 0.01f, 500.0f );		
		
		float xScale = (cos(YFOV*0.5f)/sin(YFOV*0.5f)) / fAspectRatio;
		g_FovX = 2.0f * atan( 1.0f / xScale ); 
		
		g_HUD.GetCheckBox(IDC_USEMULTICAMERA)->SetEnabled(true);
	}
	else
	{
		g_HUD.GetCheckBox(IDC_USEMULTICAMERA)->SetEnabled(false);
	}
	fAspectRatio = pBackBufferSurfaceDesc->Width / ( FLOAT )pBackBufferSurfaceDesc->Height;	
	// The projection matrix for the camera of single camera mode.
	D3DXMatrixPerspectiveFovLH(&g_SingleCameraProjM, YFOV, fAspectRatio, 0.01f, 500.0f );	
    
	// Locate the HUD and UI based on the area of main display.
	g_HUD.SetLocation( g_MainDisplayRect.right - 170, g_MainDisplayRect.top );
	g_HUD.SetSize( 170, 170 );
    g_SampleUI.SetLocation( g_MainDisplayRect.right - 170, g_MainDisplayRect.top + 300 );
    g_SampleUI.SetSize( 170, 170 );	

    return hr;
}
//--------------------------------------------------------------------------------------
// Render the scene using the D3D11 device
//--------------------------------------------------------------------------------------
void CALLBACK RenderScene( ID3D11Device* pd3dDevice, ID3D11DeviceContext* pd3dImmediateContext, D3DXMATRIX& vpm )
{
    D3DXMATRIX mWorld;
    D3DXMATRIX mView;
    D3DXMATRIX mProj;
    D3DXMATRIX mWorldViewProj;

    mWorldViewProj = vpm;

	D3D11_MAPPED_SUBRESOURCE MappedResource;
	pd3dImmediateContext->Map( g_pConstantBuffer, 0, D3D11_MAP_WRITE_DISCARD, 0, &MappedResource );
    D3DXMATRIX* pWVPM = ( D3DXMATRIX* )MappedResource.pData;
	//memcpy(pWVPM, &mWorldViewProj, sizeof(D3DXMATRIX));
	D3DXMatrixTranspose( pWVPM, &mWorldViewProj );
    pd3dImmediateContext->Unmap( g_pConstantBuffer, 0 );
   
    pd3dImmediateContext->IASetInputLayout( g_pVertexLayout );
	pd3dImmediateContext->VSSetConstantBuffers( 0, 1, &g_pConstantBuffer );
	pd3dImmediateContext->PSSetSamplers( 0, 1, &g_pSampleLinear );
    pd3dImmediateContext->VSSetShader( g_pSceneVS, NULL, 0 );
	pd3dImmediateContext->PSSetShader( g_pScenePS, NULL, 0 );
  
    // Render the city
    g_CityMesh.Render( pd3dImmediateContext, 0 );
    g_ColumnMesh.Render( pd3dImmediateContext, 0 );
	for( int i = 0; i < NUM_MICROSCOPE_INSTANCES; i++ )
    {
        D3DXMATRIX mMatRot;
        D3DXMATRIX mWVP;
        D3DXMatrixRotationY( &mMatRot, i * ( D3DX_PI / 3.0f ) );
        mWVP = mMatRot * mWorldViewProj;
		pd3dImmediateContext->Map( g_pConstantBuffer, 0, D3D11_MAP_WRITE_DISCARD, 0, &MappedResource );
		D3DXMATRIX* pWVPM = ( D3DXMATRIX* )MappedResource.pData;
		//memcpy(pWVPM, &mWVP, sizeof(D3DXMATRIX));
		D3DXMatrixTranspose( pWVPM, &mWVP );
		pd3dImmediateContext->Unmap( g_pConstantBuffer, 0 );
        g_HeavyMesh.Render( pd3dImmediateContext, 0 );
    }  
}
//--------------------------------------------------------------------------------------
// Render the scene using the D3D11 device
//--------------------------------------------------------------------------------------
void CALLBACK OnD3D11FrameRender( ID3D11Device* pd3dDevice, ID3D11DeviceContext* pd3dImmediateContext, double fTime, float fElapsedTime, void* pUserContext )
{
    // Clear the render target
    ID3D11RenderTargetView* pRTV = DXUTGetD3D11RenderTargetView();
    float ClearColor[4] = { 0.369f, 0.369f, 0.369f, 0.0f };
    pd3dImmediateContext->ClearRenderTargetView( pRTV, ClearColor );
    ID3D11DepthStencilView* pDSV = DXUTGetD3D11DepthStencilView();
    pd3dImmediateContext->ClearDepthStencilView( pDSV, D3D11_CLEAR_DEPTH, 1.0, 0 );

    // If the settings dialog is being shown, then render it instead of rendering the app's scene
    if( g_D3DSettingsDlg.IsActive() )
    {
        g_D3DSettingsDlg.OnRender( fElapsedTime );
        return;
    }

	D3D11_VIEWPORT Viewport;
	D3DXMATRIX ProjM, ViewM, VPM;

	if ( TRUE == g_eyefinityInfo.iSLSActive )
	{
		if (g_bMultiCameraMode)
		{
			CModelViewerCamera Camera;

			D3DXVECTOR3 oldEye = *(g_Camera.GetEyePt());
			D3DXVECTOR3 oldAt = *(g_Camera.GetLookAtPt());	    
			D3DXVECTOR3 RightDir = *(g_Camera.GetWorldRight());
			D3DXVECTOR3 ViewDir = *(g_Camera.GetWorldAhead());

			D3DXMATRIX  RM, WM;			
			D3DXVECTOR4 View, Up, Right;

			switch (g_iNumDisplaysInfo)
			{
				case 3:
					for (int i=0; i<g_iNumDisplaysInfo; i++)
					{
						Viewport.TopLeftX	= (FLOAT)g_pDisplaysInfo[i].displayRect.iXOffset;
						Viewport.TopLeftY	= (FLOAT)g_pDisplaysInfo[i].displayRect.iYOffset;
						Viewport.Width		= (FLOAT)g_pDisplaysInfo[i].displayRect.iWidth;
						Viewport.Height		= (FLOAT)g_pDisplaysInfo[i].displayRect.iHeight;
						Viewport.MinDepth	= 0.0f;
						Viewport.MaxDepth	= 1.0f;
						pd3dImmediateContext->RSSetViewports(1, &Viewport);	

						D3DXVECTOR3 TViewDir, TRightDir;
						D3DXVECTOR3 AT;
						switch (g_pDisplaysInfo[i].iGridXCoord)
						{
						case 0:
							D3DXMatrixRotationAxis(&RM, g_Camera.GetWorldUp(), -g_FovX );												
							D3DXVec3TransformNormal(&TViewDir, &ViewDir, &RM);
							AT = oldEye + TViewDir;
							D3DXMatrixLookAtLH( &ViewM, &oldEye, &AT, g_Camera.GetWorldUp());					
							VPM = ViewM * g_MultiCameraProjM;					
							break;

						case 1:
							D3DXMatrixLookAtLH( &ViewM, &oldEye, &oldAt, g_Camera.GetWorldUp());
							VPM = ViewM * g_MultiCameraProjM;					
							break;

						case 2:
							D3DXMatrixRotationAxis(&RM, g_Camera.GetWorldUp(), g_FovX );												
							D3DXVec3TransformNormal(&TViewDir, &ViewDir, &RM);
							AT = oldEye + TViewDir;
							D3DXMatrixLookAtLH( &ViewM, &oldEye, &AT, g_Camera.GetWorldUp());					
							VPM = ViewM * g_MultiCameraProjM;					
							break;
						}
						RenderScene(pd3dDevice, pd3dImmediateContext, VPM);						
					}
					Viewport.TopLeftX	= 0.0f;
					Viewport.TopLeftY	= 0.0f;
					Viewport.Width		= (FLOAT)g_eyefinityInfo.iSLSWidth;
					Viewport.Height		= (FLOAT)g_eyefinityInfo.iSLSHeight;
					Viewport.MinDepth	= 0.0f;
					Viewport.MaxDepth	= 1.0f;
					pd3dImmediateContext->RSSetViewports(1, &Viewport);	
					break;

					// GarethT: don't have a 6 monitor setup to test this (yet...)
				/*case 6:
					for (int i=0; i<3; i++)
					{
						// Using both of top and bottom displays at the same column as the viewport.
						Viewport.TopLeftX	= (FLOAT)g_pDisplaysInfo[i].displayRect.iXOffset;
						Viewport.TopLeftY	= (FLOAT)g_pDisplaysInfo[i].displayRect.iYOffset;
						Viewport.Width		= (FLOAT)g_pDisplaysInfo[i].displayRect.iWidth;
						Viewport.Height		= (FLOAT)g_pDisplaysInfo[i].displayRect.iHeight*2;
						Viewport.MinDepth	= 0.0f;
						Viewport.MaxDepth	= 1.0f;
						pd3dImmediateContext->RSSetViewports(1, &Viewport);	
						
						D3DXVECTOR3 TViewDir, TRightDir;
						D3DXVECTOR3 AT;
						switch (g_pDisplaysInfo[i].iGridXCoord)
						{
						case 0:
							// The left camera, rotate -g_XFOV/3.0f degree from center
							D3DXMatrixRotationAxis(&RM, g_Camera.GetWorldUp(), -g_XFOV/3.0f);												
							D3DXVec3TransformNormal(&TViewDir, &ViewDir, &RM);
							AT = oldEye + TViewDir;
							D3DXMatrixLookAtLH( &ViewM, &oldEye, &AT, g_Camera.GetWorldUp());					
							VPM = ViewM * g_MultiCameraProjM;
							break;

						case 1:
							D3DXMatrixLookAtLH( &ViewM, &oldEye, &oldAt, g_Camera.GetWorldUp());
							VPM = ViewM * g_MultiCameraProjM;
							break;

						case 2:
							// The right camera, rotate g_XFOV/3.0f degree from center
							D3DXMatrixRotationAxis(&RM, g_Camera.GetWorldUp(), g_XFOV/3.0f);							
							D3DXVec3TransformNormal(&TViewDir, &ViewDir, &RM);
							AT = oldEye + TViewDir;
							D3DXMatrixLookAtLH( &ViewM, &oldEye, &AT, g_Camera.GetWorldUp());					
							VPM = ViewM * g_MultiCameraProjM;
							break;
						}
						RenderScene(pd3dDevice, pd3dImmediateContext, VPM);						
					}
					Viewport.TopLeftX	= 0.0f;
					Viewport.TopLeftY	= 0.0f;
					Viewport.Width		= (FLOAT)g_eyefinityInfo.iSLSWidth;
					Viewport.Height		= (FLOAT)g_eyefinityInfo.iSLSHeight;
					Viewport.MinDepth	= 0.0f;
					Viewport.MaxDepth	= 1.0f;
					pd3dImmediateContext->RSSetViewports(1, &Viewport);	
					break;*/
			}
		}
		else  //Single camera mode
		{
			Viewport.TopLeftX	= 0.0f;
			Viewport.TopLeftY	= 0.0f;
			Viewport.Width		= (FLOAT)g_eyefinityInfo.iSLSWidth;
			Viewport.Height		= (FLOAT)g_eyefinityInfo.iSLSHeight;
			Viewport.MinDepth	= 0.0f;
			Viewport.MaxDepth	= 1.0f;
			pd3dImmediateContext->RSSetViewports(1, &Viewport);				
			VPM = (*g_Camera.GetViewMatrix()) * g_SingleCameraProjM;
			RenderScene(pd3dDevice, pd3dImmediateContext, VPM);    	
		}
	}
	else
	{
		VPM = (*g_Camera.GetViewMatrix()) * g_SingleCameraProjM;
		RenderScene(pd3dDevice, pd3dImmediateContext, VPM);    	
	}	

    DXUT_BeginPerfEvent( DXUT_PERFEVENTCOLOR, L"HUD / Stats" );
    RenderText();
    g_SampleUI.OnRender( fElapsedTime );
    g_HUD.OnRender( fElapsedTime );
    DXUT_EndPerfEvent();
}
//--------------------------------------------------------------------------------------
// Render the help and statistics text
//--------------------------------------------------------------------------------------
void RenderText()
{
	g_pTxtHelper->Begin();
	g_pTxtHelper->SetInsertionPos( g_MainDisplayRect.left, g_MainDisplayRect.top );
    g_pTxtHelper->SetForegroundColor( D3DXCOLOR( 1.0f, 1.0f, 0.0f, 1.0f ) );
    g_pTxtHelper->DrawTextLine( DXUTGetFrameStats( DXUTIsVsyncEnabled() ) );
    g_pTxtHelper->DrawTextLine( DXUTGetDeviceStats() );	
	g_pTxtHelper->DrawTextLine( g_eyefinityInfo.iSLSActive ? L"Eyefinity : ON" : L"Eyefinity : OFF" );
	g_pTxtHelper->DrawTextLine( g_eyefinityInfo.iBezelCompensatedDisplay ? L"Bezel Compensation : ON" : L"Bezel Compensation : OFF" );
    g_pTxtHelper->End();
}
//--------------------------------------------------------------------------------------
// Release D3D11 resources created in OnD3D11ResizedSwapChain 
//--------------------------------------------------------------------------------------
void CALLBACK OnD3D11ReleasingSwapChain( void* pUserContext )
{
    g_DialogResourceManager.OnD3D11ReleasingSwapChain();
}
//--------------------------------------------------------------------------------------
// Release D3D11 resources created in OnD3D11CreateDevice 
//--------------------------------------------------------------------------------------
void CALLBACK OnD3D11DestroyDevice( void* pUserContext )
{
    g_DialogResourceManager.OnD3D11DestroyDevice();
    g_D3DSettingsDlg.OnD3D11DestroyDevice();
    CDXUTDirectionWidget::StaticOnD3D11DestroyDevice();
    DXUTGetGlobalResourceCache().OnDestroyDevice();
	
	SAFE_DELETE( g_pTxtHelper );

    SAFE_RELEASE( g_pVertexLayout );
	SAFE_RELEASE( g_pConstantBuffer );
	SAFE_RELEASE( g_pSceneVS );
	SAFE_RELEASE( g_pScenePS );
	SAFE_RELEASE( g_pSampleLinear );
    
    g_CityMesh.Destroy();
    g_HeavyMesh.Destroy();
    g_ColumnMesh.Destroy();
}