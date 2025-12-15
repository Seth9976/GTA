
// G910_SAMPLEDlg.cpp : implementation file
//

#include "stdafx.h"
#include "G910_SAMPLE.h"
#include "G910_SAMPLEDlg.h"
#include "afxdialogex.h"

#pragma comment(lib, "LogitechLEDLib.lib")

#include "LogitechLEDLib.h"

#ifdef _DEBUG
#define new DEBUG_NEW
#endif

ULONG_PTR g_gdiplusToken;

#define RGB_MIN 0
#define RGB_MAX 255
#define RGB_PERCENT_MAX 100
#define ALPHA_MAX 255

// CG910_SAMPLEDlg dialog

CG910_SAMPLEDlg::CG910_SAMPLEDlg(CWnd* pParent /*=NULL*/)
    : CDialogEx(CG910_SAMPLEDlg::IDD, pParent)
{
    m_hIcon = AfxGetApp()->LoadIcon(IDR_MAINFRAME);
}

void CG910_SAMPLEDlg::DoDataExchange(CDataExchange* pDX)
{
    CDialogEx::DoDataExchange(pDX);
    DDX_Control(pDX, IDC_SCROLLBAR_RED, m_scrollBarRed);
    DDX_Control(pDX, IDC_SCROLLBAR_GREEN, m_scrollBarGreen);
    DDX_Control(pDX, IDC_SCROLLBAR_BLUE, m_scrollBarBlue);
    DDX_Control(pDX, IDC_CHECK3, m_perKeyCheckBox);
    DDX_Control(pDX, IDC_CHECK1, m_rgbCheckBox);
    DDX_Control(pDX, IDC_CHECK2, m_monochromeCheckBox);
}

BEGIN_MESSAGE_MAP(CG910_SAMPLEDlg, CDialogEx)
    ON_WM_PAINT()
    ON_WM_QUERYDRAGICON()
    ON_WM_HSCROLL()
    ON_BN_CLICKED(IDC_BUTTON_SETLIGHTING, &CG910_SAMPLEDlg::OnBnClickedButtonSetlighting)
    ON_BN_CLICKED(IDC_BUTTON_W, &CG910_SAMPLEDlg::OnBnClickedButtonW)
    ON_BN_CLICKED(IDC_BUTTON_A, &CG910_SAMPLEDlg::OnBnClickedButtonA)
    ON_BN_CLICKED(IDC_BUTTON_S, &CG910_SAMPLEDlg::OnBnClickedButtonS)
    ON_BN_CLICKED(IDC_BUTTON_D, &CG910_SAMPLEDlg::OnBnClickedButtonD)
    ON_BN_CLICKED(IDC_BUTTON_BITMAP, &CG910_SAMPLEDlg::OnBnClickedButtonBitmap)
    ON_BN_CLICKED(IDC_BUTTON_BITMAP_IMAGE, &CG910_SAMPLEDlg::OnBnClickedButtonBitmapImage)
    ON_BN_CLICKED(IDC_BUTTON_TOGGLE_FLASH, &CG910_SAMPLEDlg::OnBnClickedButtonToggleFlash)
    ON_BN_CLICKED(IDC_BUTTON_TOGGLE_PULSE, &CG910_SAMPLEDlg::OnBnClickedButtonTogglePulse)
    ON_BN_CLICKED(IDC_BUTTON_SAVE_LIGHTING, &CG910_SAMPLEDlg::OnBnClickedButtonSaveLighting)
    ON_BN_CLICKED(IDC_BUTTON_RESTORE_LIGHTING, &CG910_SAMPLEDlg::OnBnClickedButtonRestoreLighting)
    ON_BN_CLICKED(IDC_BUTTON_CLEAR_LIGHTING, &CG910_SAMPLEDlg::OnBnClickedButtonClearLighting)
    ON_BN_CLICKED(IDC_BUTTON_STOP_EFFECTS, &CG910_SAMPLEDlg::OnBnClickedButtonStopEffects)
    ON_WM_SYSCOMMAND()
    ON_BN_CLICKED(IDC_CHECK1, &CG910_SAMPLEDlg::OnBnClickedCheck1)
    ON_BN_CLICKED(IDC_CHECK2, &CG910_SAMPLEDlg::OnBnClickedCheck1)
    ON_BN_CLICKED(IDC_CHECK3, &CG910_SAMPLEDlg::OnBnClickedCheck1)
    ON_BN_CLICKED(IDC_GET_VERSION, &CG910_SAMPLEDlg::OnBnClickedGetVersion)
END_MESSAGE_MAP()


// CG910_SAMPLEDlg message handlers

BOOL CG910_SAMPLEDlg::OnInitDialog()
{
    CDialogEx::OnInitDialog();

    // Set the icon for this dialog.  The framework does this automatically
    //  when the application's main window is not a dialog
    SetIcon(m_hIcon, TRUE);			// Set big icon
    SetIcon(m_hIcon, FALSE);		// Set small icon

    // TODO: Add extra initialization here
    if(!LogiLedInit()){
            MessageBox(L"Couldn't initialize LED SDK",L"ERROR",0);
    }

    m_targetDevice = LOGI_DEVICETYPE_ALL;

    // set the edit boxes to have valid numbers
    SetDlgItemInt(IDC_EDIT_RED, 100,0);
    SetDlgItemInt(IDC_EDIT_GREEN, 0,0);
    SetDlgItemInt(IDC_EDIT_BLUE, 50,0);
    SetDlgItemInt(IDC_EDIT_INTERVAL, 300,0);
    SetDlgItemInt(IDC_EDIT_DURATION, 6000,0);

    //setup scrollbars
    m_scrollBarRed.SetScrollRange(0,100);
    m_scrollBarRed.SetScrollPos(0);
    m_scrollBarGreen.SetScrollRange(0,100);
    m_scrollBarGreen.SetScrollPos(0);
    m_scrollBarBlue.SetScrollRange(0,100);
    m_scrollBarBlue.SetScrollPos(0);
    m_perKeyCheckBox.SetCheck(1);
    m_monochromeCheckBox.SetCheck(1);
    m_rgbCheckBox.SetCheck(1);
    m_targetDevice = LOGI_DEVICETYPE_ALL;
    LogiLedSetTargetDevice(m_targetDevice);
    return TRUE;  // return TRUE  unless you set the focus to a control
}

// If you add a minimize button to your dialog, you will need the code below
//  to draw the icon.  For MFC applications using the document/view model,
//  this is automatically done for you by the framework.

void CG910_SAMPLEDlg::OnPaint()
{
    if (IsIconic())
    {
        CPaintDC dc(this); // device context for painting

        SendMessage(WM_ICONERASEBKGND, reinterpret_cast<WPARAM>(dc.GetSafeHdc()), 0);

        // Center icon in client rectangle
        int cxIcon = GetSystemMetrics(SM_CXICON);
        int cyIcon = GetSystemMetrics(SM_CYICON);
        CRect rect;
        GetClientRect(&rect);
        int x = (rect.Width() - cxIcon + 1) / 2;
        int y = (rect.Height() - cyIcon + 1) / 2;

        // Draw the icon
        dc.DrawIcon(x, y, m_hIcon);
    }
    else
    {
        CDialogEx::OnPaint();
    }
}

// The system calls this function to obtain the cursor to display while the user drags
//  the minimized window.
HCURSOR CG910_SAMPLEDlg::OnQueryDragIcon()
{
    return static_cast<HCURSOR>(m_hIcon);
}

void CG910_SAMPLEDlg::OnHScroll(UINT nSBCode, UINT nPos, CScrollBar* pScrollBar)
{
    int CurPos = pScrollBar->GetScrollPos();

    // Determine the new position of scroll box.
    switch (nSBCode)
    {
    case SB_LEFT:      // Scroll to far left.
        CurPos = RGB_MIN;
        break;

    case SB_RIGHT:      // Scroll to far right.
        CurPos = RGB_PERCENT_MAX;
        break;

    case SB_ENDSCROLL:   // End scroll.
        break;

    case SB_LINELEFT:      // Scroll left.
        if (CurPos > RGB_MIN)
            CurPos--;
        break;

    case SB_LINERIGHT:   // Scroll right.
        if (CurPos < RGB_PERCENT_MAX)
            CurPos++;
        break;

    case SB_PAGELEFT:    // Scroll one page left.
        {
            // Get the page size. 
            SCROLLINFO   info;
            pScrollBar->GetScrollInfo(&info, SIF_ALL);

            if (CurPos > RGB_MIN)
                CurPos = max(0, CurPos - (int) info.nPage);
        }
        break;

    case SB_PAGERIGHT:      // Scroll one page right
        {
            // Get the page size. 
            SCROLLINFO   info;
            pScrollBar->GetScrollInfo(&info, SIF_ALL);

            if (CurPos < RGB_PERCENT_MAX)
                CurPos = min(122, CurPos + (int) info.nPage);
        }
        break;

    case SB_THUMBPOSITION: // Scroll to absolute position. nPos is the position
        CurPos = nPos;      // of the scroll box at the end of the drag operation.
        break;

    case SB_THUMBTRACK:   // Drag scroll box to specified position. nPos is the
        CurPos = nPos;     // position that the scroll box has been dragged to.
        break;
    }

    pScrollBar->SetScrollPos(CurPos);

    int red = m_scrollBarRed.GetScrollPos();
    int green = m_scrollBarGreen.GetScrollPos();
    int blue = m_scrollBarBlue.GetScrollPos();

    bool ret = LogiLedSetLighting(red, green, blue);

    CDialogEx::OnHScroll(nSBCode, nPos, pScrollBar);
}

// change a range from oldMin - oldMax to newMin - newMax
int CG910_SAMPLEDlg::ChangeRange(int oldVal, int oldMin, int oldMax, int newMin, int newMax)
{
    return (((oldVal - oldMin) * (newMax - newMin)) / (oldMax - oldMin)) + newMin;
}

// check the bounds of whatever is in the box to make sure nothing goes out of range
void CG910_SAMPLEDlg::CheckBounds()
{
    // get the values to be checked
    int checkRed = GetDlgItemInt(IDC_EDIT_RED, 0,0);
    int checkGreen = GetDlgItemInt(IDC_EDIT_GREEN, 0,0);
    int checkBlue = GetDlgItemInt(IDC_EDIT_BLUE, 0,0);
    int checkInterval = GetDlgItemInt(IDC_EDIT_INTERVAL, 0,0);

    // check to see if any are above max/below min, then set the checked val to the valid value
    checkRed > RGB_PERCENT_MAX ? checkRed = RGB_PERCENT_MAX : checkRed = checkRed;
    checkRed < RGB_MIN ? checkRed = RGB_MIN : checkRed = checkRed;

    checkGreen > RGB_PERCENT_MAX ? checkGreen = RGB_PERCENT_MAX : checkGreen = checkGreen;
    checkGreen < RGB_MIN ? checkGreen = RGB_MIN : checkGreen = checkGreen;

    checkBlue > RGB_PERCENT_MAX ? checkBlue = RGB_PERCENT_MAX : checkBlue = checkBlue;
    checkBlue < RGB_MIN ? checkBlue = RGB_MIN : checkBlue = checkBlue;

    // it wouldn't make sense to have an interval of 0, so make it 50 min (super fast for blinking - good for pulsing)
    checkInterval < 50 ? SetDlgItemInt(IDC_EDIT_INTERVAL, 50,0) : SetDlgItemInt(IDC_EDIT_INTERVAL, checkInterval,0);

    // reflect those changes on the sample
    SetDlgItemInt(IDC_EDIT_RED, checkRed,0);
    SetDlgItemInt(IDC_EDIT_GREEN, checkGreen,0);
    SetDlgItemInt(IDC_EDIT_BLUE, checkBlue,0);
    SetDlgItemInt(IDC_EDIT_INTERVAL, checkInterval,0);
}

void CG910_SAMPLEDlg::OnBnClickedButtonSetlighting()
{
    CheckBounds();

    int redVal = GetDlgItemInt(IDC_EDIT_RED, 0,0);
    int greenVal = GetDlgItemInt(IDC_EDIT_GREEN, 0,0);
    int blueVal = GetDlgItemInt(IDC_EDIT_BLUE, 0,0);


    // TODO: Add your control notification handler code here
    LogiLedSetLighting(redVal, greenVal, blueVal);
}


void CG910_SAMPLEDlg::OnBnClickedButtonW()
{
    // TODO: Add your control notification handler code here
    CheckBounds();

    int redVal = GetDlgItemInt(IDC_EDIT_RED, 0,0);
    int greenVal = GetDlgItemInt(IDC_EDIT_GREEN, 0,0);
    int blueVal = GetDlgItemInt(IDC_EDIT_BLUE, 0,0);

    LogiLedSetLightingForKeyWithKeyName(LogiLed::KeyName::W, redVal, greenVal, blueVal);
}


void CG910_SAMPLEDlg::OnBnClickedButtonA()
{
    // This is an example of how to use the function LogiLedSetLightingForKeyWithHidCode
    CheckBounds();

    int redVal = GetDlgItemInt(IDC_EDIT_RED, 0,0);
    int greenVal = GetDlgItemInt(IDC_EDIT_GREEN, 0,0);
    int blueVal = GetDlgItemInt(IDC_EDIT_BLUE, 0,0);

    LogiLedSetLightingForKeyWithHidCode(04, redVal, greenVal, blueVal);
}


void CG910_SAMPLEDlg::OnBnClickedButtonS()
{
    // This is an example of how to use the function LogiLedSetLightingForKeyWithScanCode
    CheckBounds();

    int redVal = GetDlgItemInt(IDC_EDIT_RED, 0,0);
    int greenVal = GetDlgItemInt(IDC_EDIT_GREEN, 0,0);
    int blueVal = GetDlgItemInt(IDC_EDIT_BLUE, 0,0);

    //List of scan codes here :http://msdn.microsoft.com/en-us/library/aa299374(v=vs.60).aspx
    LogiLedSetLightingForKeyWithScanCode(31, redVal, greenVal, blueVal);
}


void CG910_SAMPLEDlg::OnBnClickedButtonD()
{
    // This is an example of how to use the function LogiLedSetLightingForKeyWithKeyName
    CheckBounds();

    int redVal = GetDlgItemInt(IDC_EDIT_RED, 0,0);
    int greenVal = GetDlgItemInt(IDC_EDIT_GREEN, 0,0);
    int blueVal = GetDlgItemInt(IDC_EDIT_BLUE, 0,0);

    LogiLedSetLightingForKeyWithKeyName(LogiLed::KeyName::D, redVal, greenVal, blueVal);
}


void CG910_SAMPLEDlg::OnBnClickedButtonBitmap()
{
    // TODO: Add your control notification handler code here
    // setup the bitmap
    BYTE bitmap[LOGI_LED_BITMAP_SIZE];

    // loop through the bitmap, every four bits is a key so act on i/+1/+2/+3
    for(int i=0; i<LOGI_LED_BITMAP_SIZE; i+=4)
    {
        bitmap[i] = rand() % 256;		// blue
        bitmap[i+1] = rand() % 256;		// green
        bitmap[i+2] = rand() % 256;		// red
        bitmap[i+3] = ALPHA_MAX;	// brightness
    }

    // set the lighting from the bitmap
    LogiLedSetLightingFromBitmap(bitmap);
}


void CG910_SAMPLEDlg::OnBnClickedButtonBitmapImage()
{
    // TODO: Add your control notification handler code here
    Gdiplus::GdiplusStartupInput gdiplusStartupInput; 
    Gdiplus::GdiplusStartup(&g_gdiplusToken, &gdiplusStartupInput, NULL); 

    HDC hdc = ::GetDC(NULL);

    // Load the image. Any of the following formats are supported: BMP, GIF, JPEG, PNG, TIFF, Exif, WMF, and EMF
    Gdiplus::Bitmap* image = Gdiplus::Bitmap::FromFile( L"image.png" );

    if (NULL == image)
        return;

    Gdiplus::BitmapData bitmapData;
    image->LockBits(&Gdiplus::Rect(0,0,image->GetWidth(), image->GetHeight()), Gdiplus::ImageLockModeRead, PixelFormat32bppARGB, &bitmapData);

    LogiLedSetLightingFromBitmap((BYTE *)bitmapData.Scan0);

    // delete the image when done 
    if (image)
    {
        image->UnlockBits(&bitmapData);
        delete image;
        image = NULL;
    }

    // Shutdown Gdiplus 
    Gdiplus::GdiplusShutdown(g_gdiplusToken); 
}


void CG910_SAMPLEDlg::OnBnClickedButtonToggleFlash()
{

    CheckBounds();

    // get the values from the sample
    int duration = GetDlgItemInt(IDC_EDIT_DURATION, 0,0);
    int interval = GetDlgItemInt(IDC_EDIT_INTERVAL, 0,0);
    int redVal = GetDlgItemInt(IDC_EDIT_RED, 0,0);
    int greenVal = GetDlgItemInt(IDC_EDIT_GREEN, 0,0);
    int blueVal = GetDlgItemInt(IDC_EDIT_BLUE, 0,0);

    LogiLedFlashLighting(redVal, greenVal, blueVal, duration, interval);

}


void CG910_SAMPLEDlg::OnBnClickedButtonTogglePulse()
{
    // TODO: Add your control notification handler code here
    CheckBounds();
    
    int duration = GetDlgItemInt(IDC_EDIT_DURATION, 0,0);
    int interval = GetDlgItemInt(IDC_EDIT_INTERVAL, 0,0);
    int redVal = GetDlgItemInt(IDC_EDIT_RED, 0,0);
    int greenVal = GetDlgItemInt(IDC_EDIT_GREEN, 0,0);
    int blueVal = GetDlgItemInt(IDC_EDIT_BLUE, 0,0);

    LogiLedPulseLighting(redVal, greenVal, blueVal, duration, interval);
}


void CG910_SAMPLEDlg::OnBnClickedButtonSaveLighting()
{
    // TODO: Add your control notification handler code here
    LogiLedSaveCurrentLighting();
}


void CG910_SAMPLEDlg::OnBnClickedButtonRestoreLighting()
{
    // TODO: Add your control notification handler code here
    LogiLedRestoreLighting();
}


void CG910_SAMPLEDlg::OnBnClickedButtonClearLighting()
{
    // TODO: Add your control notification handler code here
    LogiLedSetLighting(0,0,0);
}

void CG910_SAMPLEDlg::OnBnClickedButtonStopEffects()
{
    LogiLedStopEffects();
}


void CG910_SAMPLEDlg::OnSysCommand(UINT nID, LPARAM lParam)
{
    if(nID == SC_CLOSE)
    {
        LogiLedShutdown();
    }

        CDialog::OnSysCommand(nID, lParam);

}




void CG910_SAMPLEDlg::OnBnClickedCheck1()
{
    m_targetDevice = 0;
    UpdateData();
    if(m_rgbCheckBox.GetCheck())
    {
        m_targetDevice |= LOGI_DEVICETYPE_RGB;
    }
    if(m_monochromeCheckBox.GetCheck())
    {
        m_targetDevice |= LOGI_DEVICETYPE_MONOCHROME;
    }
    if(m_perKeyCheckBox.GetCheck())
    {
        m_targetDevice |= LOGI_DEVICETYPE_PERKEY_RGB;
    }
    LogiLedSetTargetDevice(m_targetDevice);
}

void CG910_SAMPLEDlg::OnBnClickedGetVersion()
{
    int major, minor, build = 0;
    if(!LogiLedGetSdkVersion(&major, &minor, & build))
    {
        ::MessageBox(NULL,L"Could not retrieve SDK version",L"error",0);
    }
    else
    {
        wchar_t versionStr[128];
        swprintf_s(versionStr, L"SDK VERSION : %d.%d.%d", major, minor, build);
        ::MessageBox(NULL, versionStr, L"LED SDK VERSION",0);
    }
    
}
