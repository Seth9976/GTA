/**********************************************************************

Filename    :   GFxExport.cpp
Content     :   SWF to GFX resource extraction and conversion tool
Created     :   August, 2006
Authors     :   Artyom Bolgar, Dmitry Polenur, Maxim Didenko
Copyright   :   (c) 2006-2009 Scaleform Corp. All Rights Reserved.

This file is provided AS IS with NO WARRANTY OF ANY KIND, INCLUDING
THE WARRANTY OF DESIGN, MERCHANTABILITY AND FITNESS FOR ANY PURPOSE.

**********************************************************************/

#define GFX_EXPORT_MAJOR_VERSION    3
#define GFX_EXPORT_MINOR_VERSION    111
#define GFX_EXPORT_VERSION (((GFX_EXPORT_MAJOR_VERSION)<<8)|(GFX_EXPORT_MINOR_VERSION))

#include "GFxExport.h"
#include "GFxPlayerImpl.h"
#include "GSysFile.h"
#include "GSound.h"
#include "GFxSound.h"
#include "GFxAudio.h"
#include "GFxImagePacker.h"

// Standard includes
#ifdef GFC_OS_WIN32
#include <windows.h>
#include <winbase.h>
#include <direct.h>
#include "FxWin32DebugPopups.h"

#else
#include <unistd.h>
#include <sys/stat.h>
#include <dirent.h>
#endif

#include <stdlib.h>
#include <stdio.h>
#include <locale.h>
#include <zlib.h>



#define GFX_MAX_TEXTURE_DIMENSION 4096

// ***** Default Font Lib texture generation constants

// The default rendered glyph size can be overridden to trade off
// memory vs. tessellation of large glyphs.
// To set these values use GFxFontPackParams::GetTextureGlyphConfig.


#if defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
#define G_getcwd  _getcwd
#define G_chdir   _chdir
#define G_mkdir   _mkdir
#elif defined(GFC_OS_WIN32)
#define G_getcwd  getcwd
#define G_chdir   chdir
#define G_mkdir   mkdir
#else
#define G_getcwd  getcwd
#define G_chdir   chdir
#define G_mkdir(x)   mkdir(x,0777)
#endif

inline char* G_strlwr(char* str, UPInt numberOfElements)
{
#if defined(GFC_MSVC_SAFESTRING)
    _strlwr_s(str, numberOfElements);
    return str;
#elif defined(GFC_OS_WIN32)
    GUNUSED(numberOfElements);
    return strlwr(str);
#else
    for (UPInt i = 0; i < numberOfElements && str[i]; i++)
        str[i] = G_tolower(str[i]);
    return str;
#endif
}

inline char* G_strupr(char* str, UPInt numberOfElements)
{
#if defined(GFC_MSVC_SAFESTRING)
    _strupr_s(str, numberOfElements);
    return str;
#elif defined(GFC_OS_WIN32)
    GUNUSED(numberOfElements);
    return strupr(str);
#else
    for (UPInt i = 0; i < numberOfElements && str[i]; i++)
        str[i] = G_toupper(str[i]);
    return str;
#endif
}

// Print comma-delimited integer number
static void commaprint(unsigned long n)
{
    char retbuf[30];
    char *p = &retbuf[sizeof(retbuf)-1];
    int i = 0;
    *p = '\0';
    do {
        if(i%3 == 0 && i != 0)
            *(--p) = ',';
        *(--p) = (char)('0' + n % 10);
        n /= 10;
        i++;
    } while(n != 0);
    printf("%9s",p);
}


class GFxImagePackerInfo : public GFxImagePacker
{
public:
    GHashSet<GImageInfoBase*>            InputImages;
    GFxImagePackerInfo()
    {
    }
    virtual void SetBindData(GFxMovieDefImpl::BindTaskData* pbinddata) {GUNUSED(pbinddata);}
    virtual void AddImageFromResource(GFxImageResource* presource, const char* pexportname)
    {
        GUNUSED(pexportname);
        InputImages.Add(presource->GetImageInfo());
    }
    virtual void AddResource(GFxResourceDataNode* presNode, GFxImageResource* presource)
    {
        GUNUSED2(presNode, presource);
    }
    virtual void Finish() {}
};

class GFxImagePackInfoParams : public GFxImagePackParams
{
public:
    GPtr<GFxImagePackerInfo> pPacker;
    GFxImagePackInfoParams ()
    {
        pPacker = *GNEW GFxImagePackerInfo; 
    }

    virtual GFxImagePacker*  Begin(GFxResourceId* pIdGen, GFxImageCreator* pic, GFxImageCreateInfo* pici) const
    {
        GUNUSED3(pici,pic, pIdGen);
        pPacker->AddRef();
        return pPacker;
    }
};

void GFxImageExporterParams::Set
    (UInt32 charId, const GFxDataExporter* pexp, 
     GFxExportImageDescr* pimgDescr, GImage* pimage, GFile* pfile, 
     ImageExportType expType)
{
    CharacterId = charId;
    pExporter   = pexp;
    pImage      = pimage;
    pImageDescr = pimgDescr;
    pFile       = pfile;
    Rescale     = (pExporter) ? pExporter->Rescale : GDXTHelper::RescaleNone;
    ExpType     = expType;
}

GFxDataExporter::GFxDataExporter(UByte verboseFlags)
{
    FxArgDesc options []=
    {
        {"\nUsage: gfxexport [file.swf] [file(s)...] [options]\n", "", FxArgs::Spacer, ""},
        {"",    "FileNames",        FxArgs::StringList | FxArgs::Positional, NULL, "[file.swf] [file(s)...]"},
        {"help",  "Help",           FxArgs::Flag,      "",   "Print command line options."},
        {"i",  "ImagesFormat",      FxArgs::StringOption, "tga", "<format>   Specifies output format for exporting image data\n"
        "              where <format> is one of the following:\n"
        "              TGA - Truevision (Targa or TGA)\n"
        "              DDS - DirectDraw Surface (DDS)\n"
        "              ORIG - Original format: JPEG data will be saved as JPG files\n"
        "              and lossless images will be saved as TGAs.\n"
#ifdef GFC_TIFF_SUPPORT
        "              TIFF - 32-bit Tagged Image File Format\n"
#endif // GFC_TIFF_SUPPORT
        },
        {"s",  "SoundsFormat",       FxArgs::StringOption, "", "<extension>   Specifies extension for exporting sound file\n"},
        {"strip_images",  "JustStripImages", FxArgs::Flag,      "",   "Just strip images, do not write them in files."},
        {"d",  "OutputRootDir",     FxArgs::StringOption, "", "Destination directory for exported data. If not specified,\n"
        "                files are stored in the directory containing the SWF."},
        {"dll",  "LoadPlugin",      FxArgs::StringList, NULL, "<path> [options] Load the specified DLL plugin.\n"
        "              Options should not be preceded by '-' .\n"},
        {"sd",  "DoCreateSubDirs",  FxArgs::Flag,      "",   "Create subdirectories for each SWF file using the SWF filename."},
        {"c",   "DoCompress",       FxArgs::Flag,      "",   "Write compressed stripped .gfx file(s)."},
        {"modstamp", "ModStamp",    FxArgs::Flag, "",   "Do not run if swf file is older then existing gfx"},
        {"o",   "OutputGfxDir",     FxArgs::StringOption, "",   "Specify the directory to write resulting .gfx files.  The\n"
        "              default is to use the same directory as the generated images.\n"
        "              Note that the .gfx file cannot be used from that directory\n"
        "              without help from a custom GFxFileOpener class."},
        {"p",   "Prefix",           FxArgs::StringOption, "",   "Specifies prefix to add to the name of each exported resource.\n"
        "              By default, the original SWF filename is used as prefix.\n"},
        {"lwr", "ToLowercase",      FxArgs::Flag,      "",   "Force all exported files to have lowercase names."},
        {"upr", "ToUppercase",      FxArgs::Flag,      "",   "Force all exported files to have uppercase names."},
        {"ne",  "NoExportNames",    FxArgs::Flag,      "",   "Do not use export names as file names for images."},
        {"q",   "Quiet",            FxArgs::Flag,      "",   "Quiet mode (suppress all output)."},
        {"x",   "QuietProgress",    FxArgs::Flag,      "",   "Quiet progress mode (suppress progress output)."},
        {"list", "GenFileList",     FxArgs::Flag,      "",   "Write list of generated files into file."},
        {"info", "Info",            FxArgs::Flag,      "",   "Get information about exported images, but do not export them.\n"
        "              Information is provided for the current set of options.\n"},
        {"share_images", "ShareImages",    FxArgs::Flag,      "",   "Try to reuse images in the destination directory.\n"},
        {"replace_images", "ReplaceImages",    FxArgs::Flag,  "",  "Try to substitute embedded images with external ones.\n"},
        {"id",  "ImgSubstDir",     FxArgs::StringOption, "", "Directory with images for substitution."},
        {"rescale",  "Rescale",     FxArgs::StringList, NULL, "<nearest | hi | low | nextlow | mult4> \n"
        "              Rescale image to nearest, next highest or next lowest power\n"
        "              of two or multiple of 4. 'hi' is default for compressed DDS.\n"
        "              Optional filtering for rescaling\n" 
        "              (after mandatory rescale mode option):\n"
        "               Box\n"
        "               Triangle\n"
        "               Quadratic\n"
        "               Cubic   (default)\n"
        "               Catrom\n"
        "               Mitchell\n"
        "               Gaussian\n"
        "               Sinc\n"
        "               Bessel\n"
        "               Hanning\n"
        "               Hamming\n"
        "               Blackman\n"
        "               Kaiser\n"},

        {"pack",     "PackImages",   FxArgs::Flag,      "",   "Pack images into large textures.\n"},
        {"packsize", "PackImageSize",FxArgs::IntOption, "1024","Max size of packed textures (-pack).\n"},
        {"ptresize", "PackTextureResize",FxArgs::StringOption, "","Resize packed textures (-pack) <no | p2 | mult4>.\n"
        "              no     - No rescale\n"
        "              p2     - Resize to higher power of 2 (default)\n"
        "              mult4  - Resize to higher multiple of 4\n"},

		{"pad", "PadTextures",FxArgs::Flag, "","Pad textures to power of 2 or multiple of 4 (set by ptresize)\n"
		"              this is alias for -pack -packsize 2"},


        {"DDS options ('-i DDS' is specified):","",FxArgs::Spacer,""},
        {"d0",   "UncompressedDDS",  FxArgs::Flag,      "",   "Write uncompressed DDS"},
        {"d1",   "DXT1",             FxArgs::Flag,      "",   NULL},
        {"d1c",  "DXT1Allowed",      FxArgs::Flag,      "",   "Use DXT1 for RGB data without alpha channel"},
        {"d1a",  "DXT1a",            FxArgs::Flag,      "",   "Use DXT1 for RGB data with alpha channel"},      
        {"d3",   "DXT3",             FxArgs::Flag,      "",   "Use DXT3 (default) for RGB data with alpha channel"},
        {"d5",   "DXT5",             FxArgs::Flag,      "",   "Use DXT5 for RGB data with alpha channel"},   
        {"qf",   "quick",            FxArgs::Flag,      "",   "Fast compression method."},
        {"qn",   "quality_normal",   FxArgs::Flag,      "",   "Normal quality compression (default)."},
        {"qp",   "quality_production", FxArgs::Flag,    "",   "Production quality compression."},
        {"qh",   "quality_highest",  FxArgs::Flag,      "",   "Highest quality compression (this can be very slow)."},
        {"mipmap", "MipMap",         FxArgs::Flag,      "",   "Generate mipmaps in DDS files (by default mipmaps are generated only for fonts)."},
        {"mipfilter", "MipFilter",   FxArgs::StringOption, "Box",   "Mipmap filtering options: \n"
        "               Box (default) \n"
        "               Triangle\n"
        "               Kaiser\n"},

        {"Font options:","",FxArgs::Spacer,"", ""},
        {"fc",   "CompactFonts",       FxArgs::Flag,         "",  "Compact fonts."},
        {"fcl",  "FontNormalizedSize", FxArgs::IntOption,    "256",  "<size> Set compact fonts normalized size (default size is 256)."},
        {"fcm",  "FontMergeEdges",     FxArgs::Flag,         "",  "Merge edges for compact fonts."},
        {"fonts", "ExportFonts",       FxArgs::Flag,         "",  "Export font textures."},
        {"fnomipmap","NoFontMipMaps",  FxArgs::Flag,         "",  "Do not generate mipmaps for fonts"},
        {"fntlst", "ExportFontList",   FxArgs::Flag,         "",  "Export font list and textfield/font map (.fnt-file)."},
        {"fns",  "TextureGlyphNominalSize", FxArgs::IntOption, "48", "<size> Nominal size of texture glyph (in pixels)."},
        {"fpp",  "TextureGlyphPadPixels",   FxArgs::IntOption,  "3", "<n> Space, in pixels, to leave around the individual glyph image."},
        {"fts",  "FontTextureSize",      FxArgs::StringOption, "1024x1024", "<WXH>  The dimensions of the textures that the glyphs get packed\n"
        "              into. Default size is %dx%d. To specify square texture only\n"
        "              one dimension can be specified, e.g.: '-fts 128' is 128x128.\n"
        "              '-fts 512x128' specifies rectangle texture."},
        {"fs",   "UseSeparateFontTextures", FxArgs::Flag,        "",   "Force separate textures for each font.\n" 
        "              By default, fonts share textures."},
        {"strip_font_shapes",   "GlyphsStripped",  FxArgs::Flag, "",   "Do not write font shapes in resulting GFX file."},
        {"fi",  "FontImagesFormat",    FxArgs::StringOption, NULL , "<format>  Specifies output format for font textures\n"
        "              where <format> is one of the following:\n"
        "                TGA8  - 8-bit Targa TrueVision (grayscaled)\n"
        "                TGA24 - 24-bit Targa TrueVision (grayscaled)\n"
        "                TGA32 - 32-bit Targa TrueVision\n"
        "                DDS8  - 8-bit DDS A8\n"
#ifdef GFC_TIFF_SUPPORT
        "                TIFF  - 32-bit Tagged Image File (white color,\n"
        "                        alpha channel contains font data)\n"
#endif // GFC_TIFF_SUPPORT
        "              By default, if image format (-i option) is TGA then TGA8\n"
        "              is used for font textures; otherwise DDS A8."},

        {"\nGradient options:","", FxArgs::Spacer, "", ""},
        {"gradients",   "ExportGradients",  FxArgs::Flag,         "",   "Export gradient images."},
        {"grs", "GradientSize",             FxArgs::IntOption,  NULL,   "<size> Sets size of radial gradient image as <size>x<size> pixels."},
        {"gi",  "GradientImagesFormat",     FxArgs::StringOption, NULL, "<format>  Specifies output format for gradient textures\n"
        "              where <format> is one of the following:\n"
        "                TGA   - 32-bit Targa TrueVision\n"
        "                DDS32 - 32-bit uncompressed DDS\n"
        "                DDS   - Use same DDS settings as for images (see \n"
        "                        \"DDS Options\")\n"
#ifdef GFC_TIFF_SUPPORT
        "                TIFF  - 32-bit Tagged Image File\n"
#endif // GFC_TIFF_SUPPORT
        "              By default, if image format (-i option) is TGA then TGA\n"
        "              is used for gradient textures; if image format is \n"
        "              DDS then UNCOMPRESSED DDS is used (use -gi DDS option, if \n"
        "              compressed DDS is necessary).\n"},
        {"gsid",  "SharedGradDirs",     FxArgs::StringList,   NULL,   "<dir1 dir2...> Additional directories to compare against\n"
        "              when using -share_images."},
        {"gd",    "GradientsOutputDir", FxArgs::StringOption, "",   "<path>    Specifies where gradient images should be written (and \n"
        "              compared against, if -share_images is specified)."},
        
        {"\nDefault edit-textfield (dynamic/input) text report options:","",FxArgs::Spacer,"",""},
        {"det",   "ExportDefaultEditText",      FxArgs::Flag,      "",   "Export list of unique default dynamic/input textfields\n" 
        "              (.det-file; UTF-8)."},
        {"ddt",   "DefaultDynamicTextOnly",     FxArgs::Flag,      "",   "Export list of unique default dynamic textfields\n"
        "              (.ddt-file; UTF-8)."}, 
        
        {"\nFSCommand use report options:","",FxArgs::Spacer,"",""},
        {"fstree",   "FsCommandsAsTree",     FxArgs::Flag,      "",   "Export list of FSCommands as a tree (.fst-file)."},
        {"fslist",   "FsCommandsAsList",     FxArgs::Flag,      "",   "Export list of FSCommands as a sorted list (.fsl-file)."},    
        {"fsparams", "FsCommandsParams",     FxArgs::Flag,      "",   "Try to find parameters for FSCommands."},
        {"ndp",      "NoDebugPopups",        FxArgs::Flag,      "",   "Disable Windows debug popups"},


        {"as3", "ExportAS3code",     FxArgs::Flag,      "",   NULL},   
        {"", "", FxArgs::ArgEnd, "", ""} 
    };

    Arguments.AddDesriptions(options);
    
    // Values will be overwritten by the options even if option was not set in command line 
    Info            = false;
    Quiet           = false;
    QuietProgress   = false;
    DoCompress      = false;
    DoCreateSubDirs = false;
    UncompressedDDS = false;
    DXT1Allowed     = false;
    DXTn            = 3;
    GenMipMapLevels = true;
    NoFontMipMaps   = false;
    Quality         = GDXTHelper::QualityNormal;
    Rescale         = GDXTHelper::RescaleNone;
    RescaleFilter   = GDXTHelper::FilterBicubic;
    MipFilter       = GDXTHelper::nvFilterBox;
    ToUppercase     = false;
    ToLowercase     = false;
    NoExportNames   = false;
    ImagesFormat    = "tga";
    SoundsFormat    = "";
    ExportSounds    = false;
    JustStripImages = false;
    ShareImages     = false;

    ExportDefaultEditText = false;
    DefaultDynamicTextOnly = false;

    ExportFsCommands = false;
    FsCommandsAsTree = false;
    FsCommandsAsList = false;
    FsCommandsParams = false;

    ExportFonts             = false;
    ExportFontList          = false;
    GlyphsStripped          = false;
    TextureGlyphNominalSize = 48;
    TextureGlyphPadPixels   = 3;
    FontTextureWidth        = 1024;
    FontTextureHeight       = 1024;
    FontImagesFormat        = GFxFileConstants::File_TGA;
    FontImagesBits          = 8;
    UseSeparateFontTextures = false;
    CompactFonts            = false;
    FontNormalizedSize      = 256;
    FontMergeEdges          = false;    

    ExportAS3code           = false;

    ExportGradients         = false;
    GradientSize            = 0;
    GradientImagesFormat    = GFxFileConstants::File_TGA;
    GradientImagesBits      = 32;

    GPtr<GFxImageCreator> pimageCreator = *new GFxImageCreator(1);
    Loader.SetImageCreator(pimageCreator);
    Loader.SetFontPackParams(GPtr<GFxFontPackParams>(*new GFxFontPackParams));

    if (verboseFlags)
    {
        GPtr<GFxParseControl> pparseControl = *new GFxParseControl(verboseFlags);
        Loader.SetParseControl(pparseControl);
    }

    class FileOpener : public GFxFileOpener
    {
    public:
        virtual GFile* OpenFile(const char *purl)
        {
            // Buffered file wrapper is faster to use because it optimizes seeks.
            return new GSysFile(purl);
        }
    };
    GPtr<GFxFileOpener> pfileOpener = *new FileOpener;
    Loader.SetFileOpener(pfileOpener);
    //?Loader.SetLog(GPtr<GFxLog>(*new Log()));

    class ProgressHandler : public GFxProgressHandler
    {
        GFxDataExporter* pExporter;
    public:

        ProgressHandler(GFxDataExporter* pexporter) : pExporter(pexporter) { }

        virtual void    LoadTagUpdate(const GFxProgressHandler::TagInfo& info, bool calledFromDefSprite)
        {
            pExporter->LoadTagProgressCallback(info, calledFromDefSprite);
        }

        virtual void    ProgressUpdate(const GFxProgressHandler::Info& info)
        {
            pExporter->ProgressCallback(info);
        }
    };
    GPtr<GFxProgressHandler> pprogressHandler = *new ProgressHandler(this);
    Loader.SetProgressHandler(pprogressHandler);
}

GFxDataExporter::~GFxDataExporter()
{
    ClearOriginalImageData();

    GHash<int, GFxImageExporter*>::ConstIterator iter = ImageExporters.Begin();
    for(; iter != ImageExporters.End(); ++iter)
    {
        delete iter->Second;
    }
}

GFile*  GFxDataExporter::FileOpener(const char* url)
{
    return new GSysFile(url);
}

GString GFxDataExporter::CutPath(const GString& filename)
{
    for (int n = (int)filename.GetSize() - 1; n >= 0; --n)
    {
        char c = filename[n];
        if (c == '\\' || c == '/')
        {
            GString nopath(filename.ToCStr() + n + 1);
            return nopath;
        }
    }
    return filename;
}

GString GFxDataExporter::CutExtension(const GString& filename)
{
    GString noext(filename);
    for (int n = (int)filename.GetSize() - 1; n >= 0; --n)
    {
        if (filename[n] == '.')
            return noext.Substring(0, n);
    }
    return noext;   
}

void GFxDataExporter::ImageExtractorVisitor::Visit(GFxMovieDef* pmovieDef, GFxResource* presource,
                                                   GFxResourceId rid, const char* pexportName)

{
    GUNUSED(pmovieDef);

    GPtr<GImageInfoBase> pimageInfoBase;
    if (presource->GetResourceUse() == GFxResource::Use_Bitmap)
    {
        pimageInfoBase = static_cast<GFxImageResource*>(presource)->GetImageInfo();
        GASSERT(pimageInfoBase);

        Exporter.ExtractImage(pimageInfoBase, rid, Name, DestPath, pexportName, static_cast<GFxImageResource*>(presource));
    }
}

void GFxDataExporter::ExtractImage(GImageInfoBase* pimageInfoBase,
                                   GFxResourceId rid, const char* pswfName, const char* pdestPath, 
                                   const char* pexportName, GFxImageResource* presource)

{
    GASSERT(pimageInfoBase);

    GFxExportImageDescr   imgDescr;
    GDXTHelper::RescaleTypes rescale = Rescale;

    if (!Quiet && !Info)
    {
        ++ImagesProcessedCount;
        if (!QuietProgress)
            printf("%3d%%\b\b\b\b", int(ImagesProcessedCount*100/TotalImageCount));
    }

    UInt32 characterId = rid.GetIdValue();

    if (presource && presource->GetBaseImageId().GetIdValue())
    {
        GASSERT(pimageInfoBase->GetImageInfoType() == GImageInfoBase::IIT_SubImageInfo);
        GFxResourceId baseimage = presource->GetBaseImageId();
        GSubImageInfo* psubimage = (GSubImageInfo*)pimageInfoBase;

        imgDescr.CharacterId  = characterId;
        imgDescr.pImageInfo   = NULL;
        if (pexportName)
            imgDescr.ExportName = pexportName;
        imgDescr.SwfName      = pswfName;
        imgDescr.Rect = psubimage->GetRect();
        imgDescr.BaseImageId = baseimage.GetIdValue();
        imgDescr.IsPackedImage = 0;
        ImageDescriptors.Set(characterId, imgDescr);

        if (ImageDescriptors.Get(baseimage.GetIdValue()))
            return;

        // Fall through to export full image once (it is not visited since it wasn't in the resources list at load)
        // It will be named after the first subimage, but the subimage does not write a file so there is no conflict.
        characterId = baseimage.GetIdValue();
        imgDescr.IsPackedImage = 1;
    }
    else
        imgDescr.IsPackedImage = 0;

    if (pimageInfoBase->GetImageInfoType() == GImageInfoBase::IIT_SubImageInfo)
    {
        pimageInfoBase = ((GSubImageInfo*)pimageInfoBase)->GetBaseImage();
    }
    else
        GASSERT(pimageInfoBase->GetImageInfoType() == GImageInfoBase::IIT_ImageInfo);

    GImageInfo* pimageInfo = static_cast<GImageInfo*>(pimageInfoBase);

    GPtr<GImage> pimage = 0;
    GImage *peimage = pimageInfo->GetImage();
    GASSERT(peimage);
    if (!PackImages && ReplaceImages && pexportName && pImgSubstProvider)
    {
        pimage =  *pImgSubstProvider->CreateImage(pexportName);
        if (!pimage)
        {
            fprintf(stderr, "\nWarning: Can't find substitution image for '%s'.\n ", pexportName);
        }
        else if ((pimage->Width != peimage->Width) || (pimage->Height != peimage->Height) )
        {
            fprintf(stderr, "\nWarning: Substitution image for '%s' has different resolution.\n " 
                "Embedded image will be used.\n", pexportName);
            pimage = peimage;
        }
    }
    if(!pimage)
        pimage = peimage;
    GASSERT(pimage);

    imgDescr.CharacterId  = characterId;
    imgDescr.pImageInfo   = pimageInfo;
    if (pexportName)
        imgDescr.ExportName = pexportName;
    imgDescr.SwfName      = pswfName;
    imgDescr.TargetWidth  = pimage->Width;
    imgDescr.TargetHeight = pimage->Height;
    imgDescr.BaseImageId  = 0;

    int imgFormatId;
		GFxImageExporterParams::ImageExportType expType;
    GImage::ImageFormat destImageFormat = pimage->Format;
    if (rid.GetIdType() == GFxResourceId::IdType_FontImage) // DynFontImage (??)
    {
        // font textures
        imgFormatId     = FontImagesFormat;
        switch(FontImagesBits)
        {
        case 24:    destImageFormat = GImage::Image_RGB_888; break;
        case 32:    destImageFormat = GImage::Image_ARGB_8888; break;
        }
        rescale = GDXTHelper::RescaleNone; // turn of rescale for font textures.
        expType = GFxImageExporterParams::IET_Font;
    }
    else if (rid.GetIdType() == GFxResourceId::IdType_GradientImage)
    {
        // gradient textures
        imgFormatId     = GradientImagesFormat;
        destImageFormat = GImage::Image_ARGB_8888;
        rescale = GDXTHelper::RescaleNone; // turn of rescale for gradient textures.
        expType = GFxImageExporterParams::IET_Gradient;
    }
    else
    {
        imgFormatId     = GetImageFormatId();
        expType = GFxImageExporterParams::IET_Image;
    }

    imgDescr.Format = UInt16(imgFormatId);

    GFxImageExporter* pimageExporter = GetImageExporter(imgFormatId);
    GASSERT(pimageExporter);

    char buf[1024];
    if (pexportName != 0 && !NoExportNames)
    {
        G_sprintf(buf, 1024, "%s", pexportName);
    }
    else
    {
        char idstr[20];
        rid.GenerateIdString(idstr);
        G_sprintf(buf, 1024, "%s_%s", ((Prefix.GetLength() == 0) ? pswfName : Prefix.ToCStr()), idstr);
    }

    GFxImageExporterParams& ieParams = pimageExporter->InitParams(characterId, this, &imgDescr, pimage, 0, expType);
    imgDescr.ImageName = pimageExporter->MakeFileName(buf);
    if (ToLowercase)
        imgDescr.ImageName = imgDescr.ImageName.ToLower();
    else if (ToUppercase)
        imgDescr.ImageName = imgDescr.ImageName.ToUpper();

    GString destPath = pimageExporter->MakePath(pdestPath, imgDescr.ImageName);
    if (Info)
    {
        printf("  %-20s ",imgDescr.ImageName.ToCStr());
    }
    ieParams.Rescale = rescale;

    ImageDescriptors.Set(characterId, imgDescr);
    GString tempPath = destPath;
    if (ShareImages)
        tempPath += ".$$$";
    else
        FileList.PushBack(tempPath);

    if(JustStripImages && (rid.GetIdType() == 0)) //?
    {
        // only strip images, do not write them on disk
        return;
    }

    if(!Info)
    {
        GPtr<GFile> pfile = *new GSysFile(tempPath.ToCStr(),
            GFile::Open_Write | GFile::Open_Truncate | GFile::Open_Create);
        if (!pfile->IsValid() || !pfile->IsWritable())
        {
            fprintf(stderr, "Error: Can't open file '%s' for writing\n", tempPath.ToCStr());
            return;
        }
        ieParams.pFile = pfile;

        if (ieParams.Rescale != GDXTHelper::RescaleNone && pimageExporter->MightBeRescaled())
        {
            GPtr<GImage> pnewimage = *DXTHelper.Rescale
                (ieParams.pImage, ieParams.Rescale, RescaleFilter,  destImageFormat);
            if (pnewimage)
                ieParams.pImage = pnewimage;
            else
            {
                fprintf(stderr, "Can't rescale image: '%s', error: '%s'\n", tempPath.ToCStr(), DXTHelper.GetLastErrorString());
            }
        }

        if (pimageExporter->NeedToBeConverted(ieParams.pImage, destImageFormat))
        {
            GPtr<GImage> pnewimage = *ieParams.pImage->ConvertImage(destImageFormat);
            if (pnewimage)
                ieParams.pImage = pnewimage;
            else
            {
                fprintf(stderr, "Can't rescale image: '%s', error: '%s'\n", tempPath.ToCStr(), DXTHelper.GetLastErrorString());
            }
        }

        pimageExporter->Write(&DXTHelper);
        pfile->Close();
    }
    else
    {
        if(!G_strcmp(pimageExporter->GetName(),"TGA"))
        {

            UInt32 w,h;
            GDXTHelper::CalculateWH(ieParams.pImage->Width,ieParams.pImage->Height,w,h,ieParams.Rescale);
            printf("%4d x%4d  ",(int)w,(int)h);
            UInt32 pitch = GImage::GetPitch(destImageFormat,w);
            UInt32 size = pitch*h; 
            printf("estimated size (bytes) : ");
            commaprint(size);printf("\n");
            TotalMemoryCount+=size;
        }
        else if (!G_strcmp(pimageExporter->GetName(),"DDS"))
        {
            UInt32 w,h;
            GDXTHelper::CalculateWH(ieParams.pImage->Width,ieParams.pImage->Height,w,h,
                (ieParams.Rescale==GDXTHelper::RescaleNone) ? (GDXTHelper::RescaleBiggestPower2) : (ieParams.Rescale));
            printf("%4dx%4d  ",(int)w,(int)h);
            //with current implementation of nvtt DDS is always 8888
            UInt32 size = GDXTHelper::CalculateDDSSize(w,h, /*GImage::Image_ARGB_8888*/ destImageFormat,DXTn, UncompressedDDS,GenMipMapLevels, DXT1Allowed);
            printf("estimated size (bytes) : ");
            commaprint(size);printf("\n");
            TotalMemoryCount+=size;
        }
        else if (!G_strcmp(pimageExporter->GetName(),"ORIG"))
        {
            UInt32 w=ieParams.pImage->Width, h=ieParams.pImage->Height;
            printf("%4dx%4d  ",(int)w,(int)h);
            UInt32 pitch = GImage::GetPitch(destImageFormat,w);
            UInt32 size = pitch*h; 
            printf("estimated size (bytes) : ");
            commaprint(size);printf("\n");
            TotalMemoryCount+=size; 
        }
    }

    if (!Info)
    {
        // Image sharing computations are only possible if we're writing out
        // every image to compare against.
        bool writtenNew = true;
        if (ShareImages)
        {
            GFxExportImageDescr* pdescr = ImageDescriptors.Get(characterId);
            GString sharedFilePath; //We want to put also shared files in the FileList

            if (FindIdenticalImage(destPath, tempPath, &sharedFilePath, pdescr, pimageExporter))
            {
                remove(tempPath);
                writtenNew = false;
                imgDescr = *pdescr;
                FileList.PushBack(sharedFilePath);
            }
            else
            {
                remove(destPath.ToCStr());
                rename(tempPath.ToCStr(), destPath.ToCStr());
                FileList.PushBack(destPath);
            }
        }

        if (writtenNew)
        {
            // ModifyFileReference requires that the file exist on disk, which
            // isn't guaranteed if -info is used.
            GString rename;
            if (PluginHandler.ModifyFileReference(GFxExportPlugin::File_Image, destPath, imgDescr.ExportName, rename))
            {
                imgDescr.ImageName = rename;
                ImageDescriptors.Set(characterId, imgDescr);
            }

            ++ImagesWrittenCount;
        }
        else
        {
            ++SharedImagesCount;
        }
        
    }
}

bool GFxDataExporter::FindIdenticalImage( const GString& imagePath, const GString& filePath, GString* presultImagePath, GFxExportImageDescr* pdescr,  GFxImageExporter* pimageExporter )
{
    if ( FindIdenticalImageInDir(imagePath, filePath, presultImagePath, pdescr, pimageExporter) )
        return true;

    if ( FindIdenticalImageInDir(GradientsOutputDir, filePath, presultImagePath, pdescr,  pimageExporter) )
        return true;

    for (UPInt i=SharedGradDirs.GetSize(); i > 0; )
    {
        --i;
        if ( FindIdenticalImageInDir(SharedGradDirs[i], filePath, presultImagePath, pdescr, pimageExporter) )
            return true;
    }

    return false;
}

bool GFxDataExporter::FindIdenticalImageInDir( const GString& imagePath, const GString& filePath, GString* presultImagePath, GFxExportImageDescr* pdescr, GFxImageExporter* pimageExporter )
{
    GASSERT(pimageExporter);

    GPtr<GImage> pimage = *pimageExporter->Read(filePath.ToCStr());
    if (pimage)
    {
        UPInt hashCode = pimage->ComputeHash();
        GArray<GString>* pfileNamesArr = SharedImagesHash.Get(hashCode);

        if (pfileNamesArr)
        {
            for (UPInt i = 0, n = pfileNamesArr->GetSize(); i < n; ++i)
            {
                GString& fname = (*pfileNamesArr)[i];
                GPtr<GImage> pcmpimage = *pimageExporter->Read(fname);
                if (pcmpimage)
                {
                    if (*pimage == *pcmpimage)
                    {
                        *presultImagePath = fname;
                        pdescr->ImageName = CutPath(fname);
                        GString newname = fname;
                        if (PluginHandler.ModifyFileReference(GFxExportPlugin::File_Image, fname, pdescr->ExportName, newname) )
                        {
                            pdescr->ImageName = newname;
                        }
                        return true;
                    }
                }
            }
        }
        const char* pext = strrchr(imagePath.ToCStr(), '.');
        if (pext != NULL)
        {
            ++pext;
        }
        else
            pext = pimageExporter->GetDefaultExtension();
        GASSERT(pext);

        GString wildCard = imagePath;
        const char* pslash1 = strrchr(imagePath, '\\');
        const char* pslash2 = strrchr(imagePath, '/');
        if (pslash1 > pslash2)
            wildCard = wildCard.Substring(0, pslash1 - imagePath + 1);
        else if (pslash2)
            wildCard = wildCard.Substring(0, pslash2 - imagePath + 1);
        else
            wildCard = "./"; // current path
        GString path = wildCard;
        wildCard += "*.";
        wildCard += pext;

#ifdef GFC_OS_WIN32
        // search the path
        WIN32_FIND_DATAA ffd;
        HANDLE fh = ::FindFirstFile(wildCard.ToCStr(), &ffd);
        if (fh!=INVALID_HANDLE_VALUE)
        {
            do
            {
                // skip subdirectories
                if (!(ffd.dwFileAttributes&FILE_ATTRIBUTE_DIRECTORY))
                {
                    const char *pFileName = ffd.cFileName;
#else
        DIR *fh = opendir(path.ToCStr());
        if (fh)
        {
            struct dirent *ffd;
            while ((ffd = readdir(fh)) != NULL)
            {
#ifndef __CYGWIN__
                if (ffd->d_type == DT_REG)
#else       
                if (0) //? how to detect directory in cygwin?
#endif // __CYGWIN__
                {
                    const char *pFileName = ffd->d_name;
#endif
                    // add the file to the list
                    GString fname = path;
                    fname += pFileName;
                    if (fname == filePath || SharedImageNamesSet.Get(fname) != NULL)
                        continue;

                    GPtr<GImage> pcmpimage = *pimageExporter->Read(fname);
                    if (pcmpimage)
                    {
                        UPInt hashCode = pcmpimage->ComputeHash();
                        GArray<GString>* pfileNamesArr = SharedImagesHash.Get(hashCode);

                        // cache hash-filename assoc.
                        if (pfileNamesArr)
                        {
                            pfileNamesArr->PushBack(fname);
                        }
                        else
                        {
                            GArray<GString> fileNamesArr;
                            fileNamesArr.PushBack(fname);
                            SharedImagesHash.Add(hashCode, fileNamesArr);
                        }
                        SharedImageNamesSet.Set(fname, 0);

                        if (*pimage == *pcmpimage)
                        {
                            *presultImagePath = fname;
                            pdescr->ImageName = CutPath(fname);
                            GString newname = fname;
                            if ( PluginHandler.ModifyFileReference(GFxExportPlugin::File_Image, fname, pdescr->ExportName, newname) )
                            {
                                pdescr->ImageName = newname;
                            }
                            return true;
                        }
                    }
#ifdef GFC_OS_WIN32
                }
            } while (::FindNextFile(fh,&ffd));
            ::FindClose(fh);
        }
#else
                }
            }
        }
#endif
    }
    return false;
}

#ifndef  GFC_NO_SOUND

void GFxDataExporter::SoundExtractorVisitor::Visit(GFxMovieDef* pmovieDef, GFxResource* presource,
                                                   GFxResourceId rid, const char* pexportName)

{
    GUNUSED(pmovieDef);
    GPtr<GSoundInfoBase> psoundInfo = static_cast<GFxSoundResource*>(presource)->GetSoundInfo();
    Exporter.ExtractSound(psoundInfo, rid, Name, DestPath, pexportName);
}

void GFxDataExporter::ExtractSound(GSoundInfoBase* psoundInfoBase, GFxResourceId rid, const char* pswfName, 
                                   const char* pdestPath, const char* pexportName)
{
    GASSERT(psoundInfoBase);

    GFxExportSoundDescr   sndDescr;
    GSoundInfo* psoundInfo = static_cast<GSoundInfo*>(psoundInfoBase);

    if (!Quiet && !Info)
    {
        ++SoundsProcessedCount;
        if (!QuietProgress)
            printf("%3d%%\b\b\b\b", int(SoundsProcessedCount*100/TotalSoundCount));
    }

    UInt32 characterId = rid.GetIdValue();

    GPtr<GSoundData> psound = (GSoundData*)psoundInfo->GetSound();
    GASSERT(psound);

    sndDescr.pSoundInfo   = psoundInfo;
    if (pexportName)
        sndDescr.ExportName = pexportName;
    sndDescr.SwfName      = pswfName;

    GFxSoundExporter* psoundExporter = GetSoundExporter();
    GASSERT(psoundExporter);

    char buf[1024];
    if (pexportName != 0 && !NoExportNames)
    {
        G_sprintf(buf, 1024, "%s", pexportName);
    }
    else
    {
        char idstr[20];
        rid.GenerateIdString(idstr, sizeof(idstr)-1, 'S');
        G_sprintf(buf, 1024, "%s_%s", ((Prefix.GetLength() == 0) ? pswfName : Prefix.ToCStr()), idstr);
    }

    //sndDescr.SoundName = psoundExporter->MakeFileName(buf);
    sndDescr.SoundName = GString(buf) + "." + SoundsFormat;
    if (ToLowercase)
        sndDescr.SoundName = sndDescr.SoundName.ToLower();
    else if (ToUppercase)
        sndDescr.SoundName = sndDescr.SoundName.ToUpper();

    GString destPath = psoundExporter->MakePath(pdestPath, sndDescr.SoundName);
    if (Info)
    {
        printf("  %-20s ",sndDescr.SoundName.ToCStr());
    }

    GString tempPath = destPath;
    /*
    if (ShareImages)
        tempPath += ".$$$";

    if(JustStripImages && (rid.GetIdType() == 0)) //?
    {
        // only strip images, do not write them on disk
        return;
    }
    */
    if(!Info)
    {
        GPtr<GFile> pfile = *new GSysFile(tempPath.ToCStr(),
            GFile::Open_Write | GFile::Open_Truncate | GFile::Open_Create);
        if (!pfile->IsValid() || !pfile->IsWritable())
        {
            fprintf(stderr, "Error: Can't open file '%s' for writing\n", tempPath.ToCStr());
            return;
        }
        FileList.PushBack(tempPath);

        psoundExporter->WriteWaveFile(psound, pfile, &sndDescr.Attrs);
        pfile->Close();
        ++SoundsWrittenCount;
    }
    SoundDescriptors.Set(characterId, sndDescr);
}

void GFxDataExporter::SpriteSoundExtractorVisitor::Visit(GFxMovieDef* pmovieDef, GFxResource* presource,
                                                         GFxResourceId rid, const char* pexportName)
{
    GFxSoundStreamDef* pstreamSound = NULL;
    if (rid == GFxCharacterDef::CharId_EmptyMovieClip)
    {
        GFxMovieDefImpl* pdefImpl = static_cast<GFxMovieDefImpl*>(pmovieDef);
        pstreamSound = pdefImpl->GetDataDef()->GetSoundStream();
    }
    else 
    {
        GFxTimelineDef* ptimelineDef = static_cast<GFxTimelineDef*>(presource);
        pstreamSound = ptimelineDef->GetSoundStream();
    }
    if(pstreamSound )
        Exporter.ExtractSpriteSound(pstreamSound,rid,Name, DestPath, pexportName);
}

void GFxDataExporter::ExtractSpriteSound(GFxSoundStreamDef* pData, GFxResourceId rid, const char* pswfName, 
                                         const char* pdestPath, const char* pexportName)
{
    if (!Quiet && !Info)
    {
        ++StreamSoundsProcessedCount;
        if (!QuietProgress)
            printf("%3d%%\b\b\b\b", StreamSoundsProcessedCount/*int(SoundsProcessedCount*100/TotalSoundCount)*/);
    }

    GFxExportSoundDescr   sndDescr;
    UInt32 characterId = rid.GetIdValue();

    GFxSoundStreamDefImpl* pssData = (GFxSoundStreamDefImpl*)pData;
    if (pssData->pSoundInfo)
    {
        GPtr<GAppendableSoundData> psound = (GAppendableSoundData*)pssData->pSoundInfo->GetSound();
        if (psound && psound->GetDataSize() > 0)
        {
            sndDescr.pSoundInfo   = pssData->pSoundInfo;
            sndDescr.StartFrame = pssData->StartFrame;
            sndDescr.LastFrame = pssData->LastFrame;

            if (pexportName)
                sndDescr.ExportName = pexportName;
            sndDescr.SwfName      = pswfName;

            GFxSoundExporter* psoundExporter = GetSoundExporter();
            GASSERT(psoundExporter);

            char buf[1024];
            if (pexportName != 0 && !NoExportNames)
            {
                G_sprintf(buf, 1024, "%s_streamsound", pexportName);
            }
            else
            {
                char idstr[20];
                rid.GenerateIdString(idstr, sizeof(idstr)-1, 'S');
                G_sprintf(buf, 1024, "%s_%s_streamsound", ((Prefix.GetLength() == 0) ? pswfName : Prefix.ToCStr()), idstr);
            }

            //sndDescr.SoundName = psoundExporter->MakeFileName(buf);
            sndDescr.SoundName = GString(buf) + "." + SoundsFormat;
            if (ToLowercase)
                sndDescr.SoundName = sndDescr.SoundName.ToLower();
            else if (ToUppercase)
                sndDescr.SoundName = sndDescr.SoundName.ToUpper();

            GString destPath = psoundExporter->MakePath(pdestPath, sndDescr.SoundName);
            if (Info)
            {
                printf("  %-20s ",sndDescr.SoundName.ToCStr());
            }

            GString tempPath = destPath;
            /*
            if (ShareImages)
            tempPath += ".$$$";

            if(JustStripImages && (rid.GetIdType() == 0)) //?
            {
            // only strip images, do not write them on disk
            return;
            }
            */
            if(!Info)
            {
                GPtr<GFile> pfile = *new GSysFile(tempPath.ToCStr(),
                    GFile::Open_Write | GFile::Open_Truncate | GFile::Open_Create);
                if (!pfile->IsValid() || !pfile->IsWritable())
                {
                    fprintf(stderr, "Error: Can't open file '%s' for writing\n", tempPath.ToCStr());
                    return;
                }
                FileList.PushBack(tempPath);

                psoundExporter->WriteWaveFile(psound, pfile, &sndDescr.Attrs);
                pfile->Close();
                ++StreamSoundsWrittenCount;
            }
        }
    }

    SoundDescriptors.Set(characterId, sndDescr);

}
#endif

int GFxDataExporter::Load(const GString& fileName)
{
    FirstTagOffset = 0;

    // Get info about the width & height of the movie.
    if (!Loader.GetMovieInfo(fileName, &MovieInfo))
    {
        fprintf(stderr, "\nError: Failed to get info about '%s'\n", fileName.ToCStr());
        return 0;
    }

    // Do not allow stripped files as input, since they would cause a crash.
    if (MovieInfo.IsStripped())
    {
        fprintf(stderr, "\nError: '%s' is already stripped, gfxexport requires SWF files\n",
            fileName.ToCStr());
        return 0;
    }

    GPtr<GFxFontPackParams> pfontPackParams = Loader.GetFontPackParams();
    GASSERT(pfontPackParams);
    GFxFontPackParams::TextureConfig textureGlyphCfg;
    textureGlyphCfg.TextureWidth     = FontTextureWidth;
    textureGlyphCfg.TextureHeight    = FontTextureHeight;
    textureGlyphCfg.NominalSize      = TextureGlyphNominalSize;
    textureGlyphCfg.PadPixels        = TextureGlyphPadPixels;

    pfontPackParams->SetTextureConfig(textureGlyphCfg);
    pfontPackParams->SetUseSeparateTextures(UseSeparateFontTextures);

    GFxTextureGlyphData::TextureConfig actualCfg;
    pfontPackParams->GetTextureConfig(&actualCfg);
    if (actualCfg.NominalSize != TextureGlyphNominalSize)
    {
        TextureGlyphNominalSize = actualCfg.NominalSize;
        fprintf(stderr, "Warning: Glyph size is corrected to %d\n", TextureGlyphNominalSize);
    }

    if (ExportGradients)
    {
        if (GradientSize > 0)
        {
            GPtr<GFxGradientParams> pgrParams = *new GFxGradientParams(GradientSize);
            Loader.SetGradientParams(pgrParams);
        }
    }
    
    class GFxExportImgSubstProvider : public GFxImageSubstProvider
    {
        GString ImageDir;
    public:
        GFxExportImgSubstProvider(const GString imageDir): ImageDir(imageDir)
        {
        }
        virtual GImage* CreateImage(const char* pname) 
        {
            if(!pname)
                return NULL;
            GString filePath = ImageDir + pname;
            const char* pext = strstr(pname, ".");
            if (!pext) //if no "." in the Linkage ID, assume png file
                filePath += ".png";
            //GString filePath = ImageDir + GString(pname, UPInt(pext - pname));
            GPtr<GFile> pin = *new GSysFile(filePath, GFile::Open_Read);
            if (MatchFileExtension(filePath.ToCStr(), "png"))
                return GImage::ReadPng(pin);
            else if (MatchFileExtension(filePath.ToCStr(), "tga"))
                return GImage::ReadTga(pin);
            else
            {
               fprintf(stderr, "\nError: Unexpected image file extension '%s'\n", pname);
               return NULL;
            }
        }
    private:
        bool    MatchFileExtension(const char *pname, const char *pext)
        {
            size_t nameLen = strlen(pname);
            size_t extLen  = strlen(pext);
            if (nameLen <= extLen)
                return 0;
            return (G_stricmp(pname + (nameLen - extLen), pext) == 0);
        }
    };
    if (ReplaceImages)
        pImgSubstProvider = *new GFxExportImgSubstProvider(ImgSubstDir);
       
    if (PackImages)
    {
        pPackerParams = *new GFxImagePackParams();
        GFxImagePackParams::TextureConfig config;
        pPackerParams->GetTextureConfig(&config);
        config.TextureHeight = config.TextureWidth = PackImageSize;
        config.SizeOptions = PackImageResize;
        pPackerParams->SetTextureConfig(config);
        if (ReplaceImages)
            pPackerParams->SetImageSubstProvider(pImgSubstProvider);
    }
    else
    {
        pPackerParams = *new GFxImagePackInfoParams();
    }
    Loader.SetImagePackParams(pPackerParams);
    Loader.SetPNGSupport(GPtr<GFxPNGSupport>(*new GFxPNGSupport()));

    if (!Quiet)
        printf("Loading SWF file: %s - ", fileName.ToCStr());

#if 0
    // Load the actual new movie and create an instance.
    // Don't use library: this will ensure that the memory is released.
    UInt loadFlags = GFxLoader::LoadImageData;
    if (ExportFonts)
        loadFlags |= GFxLoader::LoadFontShapes|GFxLoader::LoadRenderFonts;
    if (ExportGradients)
        loadFlags |= GFxLoader::LoadRenderGradients;
#else
    // Disable import loading; import files are processed individually.
    UInt loadFlags = GFxLoader::LoadDisableImports;
#endif

    pMovieDef = *Loader.CreateMovie(fileName, loadFlags);
    if (!pMovieDef)
    {
        fprintf(stderr, "\nError: Failed to create a movie from '%s'\n", fileName.ToCStr());
        return 0;
    }

    if (!Quiet)
    {
        printf("\n");
    }
    return 1;
}
void GFxDataExporter::ProgressCallback(const GFxProgressHandler::Info& info)
{
    GFxDataExporter* pthis = this;

    if (!pthis->Quiet && !pthis->Info)
    {
        if (!pthis->QuietProgress)
            printf("%3d%%\b\b\b\b", int(info.BytesLoaded*100/info.TotalBytes));
    }

}
void GFxDataExporter::LoadTagProgressCallback(const GFxProgressHandler::TagInfo& info, bool calledFromDefSprite)
{
    GFxTagInfo tagInfo;
    tagInfo.TagDataOffset = info.TagDataOffset;
    tagInfo.TagLength     = info.TagLength;
    tagInfo.TagOffset     = info.TagOffset;
    tagInfo.TagType       = (GFxTagType)info.TagType;

    GFxDataExporter* pthis = this;
    // save offset of the very first tag
    if (pthis->FirstTagOffset == 0)
    {
        pthis->FirstTagOffset = tagInfo.TagOffset;
    }

#ifndef GFC_NO_SOUND
    if (ExportSounds && tagInfo.TagType == 39 )  // DefineSprite
    {
        bool add_tag = true;
        if (pthis->StreamSoundsData.GetSize() > 0)
        {
            StreamSoundData& ssd = *pthis->StreamSoundsData.Last();
            if (!ssd.IsHeadTagSet)
            {
                ssd.DefSpriteTag = tagInfo;
                add_tag = false;
            }
        } 
        if (add_tag)
        {
            StreamSoundData ssd;
            ssd.DefSpriteTag = tagInfo;
            ssd.IsHeadTagSet = false;
            pthis->StreamSoundsData.PushBack(ssd);
        }
        pthis->TagsToBeRemoved.PushBack(tagInfo);
    }
#endif

    if (tagInfo.TagType == 12 ||  // DoAction
        tagInfo.TagType == 59 ||  // DoInitAction
        tagInfo.TagType == 7  ||  // DefineButton
        tagInfo.TagType == 34  || // DefineButton2
        tagInfo.TagType == 39  || // DefineSprite
        tagInfo.TagType == 26  || // PlaceObject2
        tagInfo.TagType == 70)    // PlaceObject3
        pthis->TagsWithActions.PushBack(tagInfo);

    if (tagInfo.TagType == 12 ||  // DoAction
        tagInfo.TagType == 59)  // DoInitAction
        pthis->ActionTags.PushBack(tagInfo);

    if (tagInfo.TagType == 82)  // DoAbc
        pthis->TagsActions3.PushBack(tagInfo);

    if (tagInfo.TagType == 6 ||     // DefineBits
        tagInfo.TagType == 8 ||     // JPEGTables
        tagInfo.TagType == 21 ||    // DefineBitsJPEG2
        tagInfo.TagType == 35 ||    // DefineBitsJPEG3
        tagInfo.TagType == 20 ||    // DefineBitsLossless
        tagInfo.TagType == 36 ||    // DefineBitsLossless2
#ifndef GFC_NO_SOUND
        (ExportSounds && tagInfo.TagType == 14) ||    // DefineSound
#endif
        tagInfo.TagType == 0)       // End
    {
        if (!(tagInfo.TagType == 0 && calledFromDefSprite))
            pthis->TagsToBeRemoved.PushBack(tagInfo);
    }
#ifndef GFC_NO_SOUND
    else if (ExportSounds && 
             (tagInfo.TagType == 18 ||    // SoundStreamHead
              tagInfo.TagType == 45))     // SoundStreamHead2
    {
        if (calledFromDefSprite)
        {
            GASSERT(pthis->StreamSoundsData.GetSize() > 0);
            StreamSoundData& ssd = *pthis->StreamSoundsData.Last();
            GASSERT(!ssd.IsHeadTagSet);
            ssd.IsHeadTagSet = true;
            ssd.HeadTag = tagInfo;
            //pthis->TagsToBeRemoved.PushBack(ssd.DefSpriteTag);           
        }
        else
        {
            pthis->TagsToBeRemoved.PushBack(tagInfo);
        }
    } 
    else if (ExportSounds && tagInfo.TagType == 19)    // SoundStreamBlock
    {
        if (calledFromDefSprite)
        {
            GASSERT(pthis->StreamSoundsData.GetSize() > 0);
            StreamSoundData& ssd = *pthis->StreamSoundsData.Last();
            GASSERT(ssd.IsHeadTagSet);
            ssd.BlockTags.PushBack(tagInfo);
        }
        else 
        {
            pthis->TagsToBeRemoved.PushBack(tagInfo);
        }
    }
#endif
    else if ((ExportFonts || GlyphsStripped || CompactFonts) && (
        tagInfo.TagType == 10 ||    // DefineFont
        tagInfo.TagType == 48 ||    // DefineFont2
        tagInfo.TagType == 75))     // DefineFont3
    {
        pthis->TagsToBeRemoved.PushBack(tagInfo);
    }
    // Do not remove tags if they are inside the sprite and ExportSounds == true,
    // because in this case the sprite's tag might be fully re-written because of
    // sound.
    else if (!(ExportSounds && calledFromDefSprite) && PluginHandler.WantsTag(tagInfo.TagType) )
    {
        pthis->TagsToBeRemoved.PushBack(tagInfo);
    }
    else
    {
        // schedule removal for all tags w/o loaders
        // Do not remove tags if they are inside the sprite and ExportSounds == true,
        // because in this case the sprite's tag might be fully re-written because of
        // sound.
        if (!(ExportSounds && calledFromDefSprite) && !pthis->Loader.DoesNeedTag(tagInfo.TagType))
        {
            //printf("Going to remove tag = %d\n", tagInfo.TagType);
            pthis->TagsToBeRemoved.PushBack(tagInfo);
        }
    }
}


int GFxDataExporter::GetImageFormatId() const
{
    const GString format = ImagesFormat;
    GHash<int, GFxImageExporter*>::ConstIterator iter = ImageExporters.Begin();
    for(; iter != ImageExporters.End(); ++iter)
    {
        if (format.CompareNoCase(iter->Second->GetName()) == 0)
            return iter->First;
    }
    return GFxFileConstants::File_Unknown;
}

void GFxDataExporter::WriteTagHeader(GFile* pout, UInt tag, UInt len)
{
    GASSERT(tag < 1024);
    if (len < 63)
    {
        // short form of tag
        pout->WriteUInt16(UInt16((tag << 6) | (len & 0x3F)));
    }
    else
    {
        // long form of tag
        pout->WriteUInt16(UInt16(tag << 6) | 0x3F);
        pout->WriteUInt32(UInt32(len));
    }
}

void GFxDataExporter::WriteExternalImageTag(GFile* pout, UInt32 characterId, const GFxExportImageDescr& imgDescr)
{
    // utilizes the tag 1009 (unused in normal SWF): the format is as follows:
    // Header           RECORDHEADER    1009
    // CharacterID      UI32
    // BitmapFormat     UI16            0 - Default, as in 1001 tag
    //                                  1 - TGA
    //                                  2 - DDS
    // TargetWidth      UI16
    // TargetHeight     UI16
    // ExportNameLen    UI8
    // ExportName       UI8[ExportNameLen]
    // FileNameLen      UI8             with extension
    // FileName         UI8[FileNameLen]
    // Flags            UI8

    if (imgDescr.BaseImageId)
    {
        WriteSubImageTag(pout, characterId, imgDescr.BaseImageId, imgDescr.Rect);
        return;
    }

    UByte len = UByte(4 + 2 + 2 + 2 + 1 + imgDescr.ExportName.GetSize() + 1 + imgDescr.ImageName.GetSize() + 1);
    WriteTagHeader(pout, 1009, len);
    pout->WriteUInt32(characterId);
    pout->WriteUInt16(imgDescr.Format);
    //pout->WriteUInt16((JustStripImages)?0:imgDescr.Format);
    pout->WriteUInt16(UInt16(imgDescr.TargetWidth));
    pout->WriteUInt16(UInt16(imgDescr.TargetHeight));

    pout->WriteUByte(UByte(imgDescr.ExportName.GetSize()));
    pout->Write((const UByte*)imgDescr.ExportName.ToCStr(), (SInt)imgDescr.ExportName.GetSize());

    pout->WriteUByte(UByte(imgDescr.ImageName.GetSize()));
    pout->Write((const UByte*)imgDescr.ImageName.ToCStr(), (SInt)imgDescr.ImageName.GetSize());
    GFxImagePackerInfo* ppacker = static_cast<GFxImagePackInfoParams*>(pPackerParams.GetPtr())->pPacker;
    UInt8 flags = 0;
    if(!PackImages && ppacker && ppacker->InputImages.Get(imgDescr.pImageInfo) == 0)
    {
       flags = GFxImageFileInfo::Wrappable;
    }
    else
    {
       flags = 0;
    }
    pout->WriteUInt8(flags);
}

void GFxDataExporter::WriteSubImageTag(GFile* pout, UInt32 characterId, UInt32 baseCharId, const GRect<SInt>& rect)
{
    // utilizes the tag 1008 (unused in normal SWF): the format is as follows:
    // Header           RECORDHEADER    1008
    // CharacterID      UI16
    // ImageCharacterID UI16
    // Left             UI16            Area of ImageCharacter to use for this resource
    // Top              UI16
    // Right            UI16
    // Bottom           UI16

    UByte len = UByte(2 * 6);
    WriteTagHeader(pout, 1008, len);
    pout->WriteUInt16(UInt16(characterId));
    pout->WriteUInt16(UInt16(baseCharId));
    pout->WriteUInt16(UInt16(rect.Left));
    pout->WriteUInt16(UInt16(rect.Top));
    pout->WriteUInt16(UInt16(rect.Right));
    pout->WriteUInt16(UInt16(rect.Bottom));
}

void GFxDataExporter::WriteExternalGradientImageTag(GFile* pout, UInt32 characterId, const GFxExportImageDescr& imgDescr)
{
    // utilizes the tag 1003 (unused in normal SWF): the format is as follows:
    // Header           RECORDHEADER    1003
    // GradientID       UI16
    // BitmapFormat     UI16            0 - Default, as in 1001 tag
    //                                  1 - TGA
    //                                  2 - DDS
    // GradientSize     UI16
    // FileNameLen      UI8             without extension, only name
    // FileName         UI8[FileNameLen]
    // determine long or short form of tag
    UByte len = UByte(2 + 2 + 2 + 1 + imgDescr.ImageName.GetSize());
    WriteTagHeader(pout, 1003, len);
    pout->WriteUInt16(UInt16(characterId));
    pout->WriteUInt16(imgDescr.Format);
    pout->WriteUInt16(UInt16(imgDescr.TargetWidth));
    pout->WriteUByte(UByte(imgDescr.ImageName.GetSize()));
    pout->Write((const UByte*)imgDescr.ImageName.ToCStr(), (SInt)imgDescr.ImageName.GetSize());
}

void GFxDataExporter::WriteGlyphTextureInfo(GFile* pout, UInt textureId, const GFxFontTextureDescr& textureDescr)
{
    GPtr<GFxFontPackParams> pfontPackParams = Loader.GetFontPackParams();
    GASSERT(pfontPackParams);
    const GFxExportImageDescr* descr = ImageDescriptors.Get(textureId);

    // Glyphs' texture info tags
    // utilizes the tag 1002 (unused in normal SWF): the format is as follows:
    // Header           RECORDHEADER    1002
    // TextureID        UI32            Texture ID
    // TextureFormat    UI16            0 - Default, as in 1001 tag
    //                                  1 - TGA
    //                                  2 - DDS
    // FileNameLen      UI8             name of file with texture's image (without extension)
    // FileName         UI8[FileNameLen]
    // TextureWidth     UI16
    // TextureHeight    UI16
    // PadPixels        UI8             
    // NominalGlyphSz   UI16            Nominal height of glyphs
    // NumTexGlyphs     UI16            Number of texture glyphs
    // TexGlyphs        TEXGLYPH[NumTexGlyphs]
    // NumFonts         UI16            Number of fonts using this texture
    // Fonts            FONTINFO[NumFonts]  Font infos
    //
    // FONTINFO
    // FontId           UI16
    // NumGlyphs        UI16            Number of texture glyphs in the font from the current texture
    // GlyphIndices     GLYPHIDX[NumGlyphs] Mapping of font glyph's indices to textures' ones (TexGlyphs)
    //
    // GLYPHIDX
    // IndexInFont      UI16            Index in font
    // IndexInTexture   UI16            Index in texture
    //
    // TEXGLYPH:
    // UvBoundsLeft     FLOAT
    // UvBoundsTop      FLOAT
    // UvBoundsRight    FLOAT
    // UvBoundsBottom   FLOAT
    // UvOriginX        FLOAT
    // UvOriginY        FLOAT

    // count number of texture glyphs
    const UInt numTextureGlyphs = (UInt)textureDescr.TextureGlyphs.GetSize();
    UInt i, n;

    // short form of tag
    UInt32 len = UInt32(4 + 2 + 1 + descr->ImageName.GetSize() + 2 + 2 + 1 + 2 + 2 + (numTextureGlyphs * 6 * 4) + 2 + textureDescr.Fonts.GetSize()*(2 + 2) + numTextureGlyphs*(2+2));
    WriteTagHeader(pout, 1002, len);

    pout->WriteUInt32(UInt32(textureId));           // UI32 - textureId

    pout->WriteUInt16(UInt16(FontImagesFormat));
    pout->WriteUByte(UByte(descr->ImageName.GetSize()));
    pout->Write((const UByte*)descr->ImageName.ToCStr(), (SInt)descr->ImageName.GetSize());

    pout->WriteUInt16(UInt16(textureDescr.pTexture->GetWidth()));
    pout->WriteUInt16(UInt16(textureDescr.pTexture->GetHeight()));

    GFxFontPackParams::TextureConfig texGlyphCfg;
    pfontPackParams->GetTextureConfig(&texGlyphCfg);

    pout->WriteUInt8 (UInt8 (texGlyphCfg.PadPixels));
    pout->WriteUInt16(UInt16(texGlyphCfg.NominalSize));

    pout->WriteUInt16(UInt16(numTextureGlyphs));
    for (i = 0, n = numTextureGlyphs; i < n; ++i)
    {
        GPtr<GFxTextureGlyph> ptextureGlyph = textureDescr.TextureGlyphs[i];

        // save TEXGLYPH
        pout->WriteFloat(ptextureGlyph->UvBounds.Left);
        pout->WriteFloat(ptextureGlyph->UvBounds.Top);
        pout->WriteFloat(ptextureGlyph->UvBounds.Right);
        pout->WriteFloat(ptextureGlyph->UvBounds.Bottom);

        pout->WriteFloat(ptextureGlyph->UvOrigin.x);
        pout->WriteFloat(ptextureGlyph->UvOrigin.y);
    }

    pout->WriteUInt16(UInt16(textureDescr.Fonts.GetSize()));   // UI16 - NumFonts
    for (i = 0, n = (UInt)textureDescr.Fonts.GetSize(); i < n; ++i)
    {
        // save FONTINFO
        const GFxFontTextureDescr::FontDescr& fntDescr = textureDescr.Fonts[i];
        pout->WriteUInt16(UInt16(fntDescr.FontId));
        pout->WriteUInt16(UInt16(fntDescr.TexGlyphsIndicesMap.GetSize()));

        for(UInt i = 0, n = (UInt)fntDescr.TexGlyphsIndicesMap.GetSize(); i < n; ++i)
        {
            const GFxFontTextureDescr::FontDescr::Pair& assoc = fntDescr.TexGlyphsIndicesMap[i];
            pout->WriteUInt16(UInt16(assoc.IndexInFont));
            pout->WriteUInt16(UInt16(assoc.IndexInTexture));
        }
    }

}
#ifndef GFC_NO_SOUND
void GFxDataExporter::WriteExternalSoundTag(GFile* pout, UInt32 characterId, const GFxExportSoundDescr& sndDescr)
{
    // utilizes the tag 1006 (unused in normal SWF): the format is as follows:
    // Header           RECORDHEADER    1006
    // CharacterID      UI16
    // SoundFormat      UI16            0 - WAV
    // Bits             UI16
    // Channels         UI16
    // SampleRate       UI32
    // SampleCount      UI32
    // SeekSample       UI32
    // ExportNameLen    UI8
    // ExportName       UI8[ExportNameLen]
    // FileNameLen      UI8             with extension
    // FileName         UI8[FileNameLen]

    // determine long or short form of tag
    UByte len = UByte(2 + 2 + 2 + 2 + 4 + 4 + 4 + 1 + sndDescr.ExportName.GetSize() + 1 + sndDescr.SoundName.GetSize());
    WriteTagHeader(pout, GFxTag_DefineExternalSound, len);
    pout->WriteUInt16(UInt16(characterId));
    pout->WriteUInt16(sndDescr.Attrs.Format); // format wav
    pout->WriteUInt16(sndDescr.Attrs.Bits);
    pout->WriteUInt16(sndDescr.Attrs.Channels);
    pout->WriteUInt32(sndDescr.Attrs.SampleRate);
    pout->WriteUInt32(sndDescr.Attrs.SampleCount);
    pout->WriteUInt32(sndDescr.pSoundInfo->GetSound()->GetSeekSample());
    pout->WriteUByte(UByte(sndDescr.ExportName.GetSize()));
    pout->Write((const UByte*)sndDescr.ExportName.ToCStr(), (SInt)sndDescr.ExportName.GetSize());

    pout->WriteUByte(UByte(sndDescr.SoundName.GetSize()));
    pout->Write((const UByte*)sndDescr.SoundName.ToCStr(), (SInt)sndDescr.SoundName.GetSize());
}

UInt GFxDataExporter::GetStreamSoundTagLen(const GFxExportSoundDescr& sndDescr)
{
    // utilizes the tag 1007 (unused in normal SWF): the format is as follows:
    // Header           RECORDHEADER    1007
    // SoundFormat      UI16            0 - WAV
    // Bits             UI16
    // Channels         UI16
    // SampleRate       UI32
    // SampleCount      UI32
    // SeekSample       UI32
    // StartFrame       UI32
    // LastFrame        UI32
    // FileNameLen      UI8             with extension
    // FileName         UI8[FileNameLen]

    return 2 + 2 + 2 + 4 + 4 + 4 + 4 + 4 + 1 + UInt(sndDescr.SoundName.GetSize());
}
void GFxDataExporter::WriteStreamSoundTag(GFile* pout, const GFxExportSoundDescr& sndDescr) 
{
    // utilizes the tag 1007 (unused in normal SWF): the format is as follows:
    // Header           RECORDHEADER    1007
    // SoundFormat      UI16            0 - WAV
    // Bits             UI16
    // Channels         UI16
    // SampleRate       UI32
    // SampleCount      UI32
    // SeekSample       UI32
    // StartFrame       UI32
    // LastFrame        UI32
    // FileNameLen      UI8             with extension
    // FileName         UI8[FileNameLen]

    // determine long or short form of tag
    //UByte len = UByte(2 + 2 + 2 + 4 + 4 + 4 + 4 + 4 + 1 + sndDescr.SoundName.GetSize());
    WriteTagHeader(pout, GFxTag_DefineExternalStreamSound, GetStreamSoundTagLen(sndDescr));
    pout->WriteUInt16(sndDescr.Attrs.Format); // format wav
    pout->WriteUInt16(sndDescr.Attrs.Bits);
    pout->WriteUInt16(sndDescr.Attrs.Channels);
    pout->WriteUInt32(sndDescr.Attrs.SampleRate);
    pout->WriteUInt32(sndDescr.Attrs.SampleCount);
    pout->WriteUInt32(sndDescr.pSoundInfo->GetSound()->GetSeekSample());
    pout->WriteUInt32(sndDescr.StartFrame);
    pout->WriteUInt32(sndDescr.LastFrame);
    pout->WriteUByte(UByte(sndDescr.SoundName.GetSize()));
    pout->Write((const UByte*)sndDescr.SoundName.ToCStr(), (SInt)sndDescr.SoundName.GetSize());
}
#endif // GFC_NO_SOUND

void GFxDataExporter::WriteStrippedSwf(const char* srcFileName, const char* dstFileName, const GString& name)
{
    GPtr<GFile> pin = *new GSysFile(srcFileName, GFile::Open_Read);
    if (!pin || !pin->IsValid())
    {
        fprintf(stderr, "Error: Can't open source file '%s' to read from\n", srcFileName);
        return;
    }

    // load header
    UInt32 header          = pin->ReadUInt32();
    UInt32 fileLength      = pin->ReadUInt32();
    UByte  version         = UByte((header >> 24) & 255);
    bool   compressed      = (header & 255) == 'C';
    if (compressed)
    {
#ifdef GFC_USE_ZLIB
        pin = *new GZLibFile(pin);
#else
#pragma message ("WARNING: GFxExport may not work properly with GFC_USE_ZLIB undefined")                   
#endif        
    }

    GPtr<GFile> pout = *new GSysFile(dstFileName,
        GFile::Open_Write | GFile::Open_Truncate | GFile::Open_Create);
    if (!pout || !pout->IsWritable())
    {
        fprintf(stderr, "Error: Can't open destination file '%s' to write to\n", dstFileName);
        return;
    }
    FileList.PushBack(dstFileName);

    // write new header
    static const UByte gfxHeader[] = {'G', 'F', 'X' };
    static const UByte cfxHeader[] = {'C', 'F', 'X' };
    if (!DoCompress)
        pout->Write(gfxHeader, 3);
    else
        pout->Write(cfxHeader, 3);
    pout->WriteUByte(version);
    pout->WriteUInt32(fileLength); // will need to be modified later

    // copy remaining part of header
    SInt hdrsize = FirstTagOffset - pin->Tell();
    if (pout->CopyFromStream(pin, hdrsize) == -1)
    {
        fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
            hdrsize, pin->GetFilePath(), pout->GetFilePath());
        return;
    }

    // write extra-tag with helper info
    // Utilizes the tag 1000 (unused in normal SWF): the format is as follows:
    // Header           RECORDHEADER    1000
    // Tool ver         UI16            Version 1.00 will be encoded as 0x100 value
    // Flags            UI32            Version 1.10 (0x10A) and above - flags
    //      Bit0 - Contains glyphs' textures info (tags 1002)
    //      Bit1 - Glyphs are stripped from DefineFont tags
    //      Bit2 - Indicates gradients' images were exported
    // BitmapsFormat    UI16            1 - TGA
    //                                  2 - DDS
    // PrefixLen        UI8
    // Prefix           UI8[PrefixLen]
    // SwfNameLen       UI8
    // SwfName          UI8[SwfNameLen]
    UInt tlen = 2 + 4 + 2 + 1 + 1 + (UInt)Prefix.GetSize() + (UInt)name.GetSize() 
                + 2 + 4 * (UInt)ActionTags.GetSize();
    WriteTagHeader(pout, 1000, tlen);

    pout->WriteUInt16(GFX_EXPORT_VERSION);

    UInt32 flags = 0;
    if (ExportFonts)     flags |= GFxExporterInfo::EXF_GlyphTexturesExported;
    if (ExportGradients) flags |= GFxExporterInfo::EXF_GradientTexturesExported;
    if (GlyphsStripped)  flags |= GFxExporterInfo::EXF_GlyphsStripped;
    pout->WriteUInt32(flags);

    int format = GetImageFormatId();
    pout->WriteUInt16(UInt16(format));
    pout->WriteUByte(UByte(Prefix.GetSize()));
    pout->Write((const UByte*)Prefix.ToCStr(), (SInt)Prefix.GetSize());
    pout->WriteUByte(UByte(name.GetSize()));
    pout->Write((const UByte*)name.ToCStr(), (SInt)name.GetSize());

    // Necessary for AMP to match GFX file with SWD
    pout->WriteUInt16(UInt16(ActionTags.GetSize()));
    for (UPInt i = 0; i < ActionTags.GetSize(); ++i)
    {
        pout->WriteUInt32(ActionTags[i].TagDataOffset);
    }
    /////////////////

    // Write gradients' info first. It should be written BEFORE all tags, which may use
    // gradients.
    if (ExportGradients)
    {
        // iterate through ImageDescriptors, find all gradients (charId & 0x20000 != 0)
        // and write image file tag info (1001).
        GradientTexturesHashType::ConstIterator iter = GradientTextures.Begin();
        for (; iter != GradientTextures.End(); ++iter)
        {
            const GFxGradientTextureDescr& gtDescr = iter->Second;
            const GFxExportImageDescr* pimgDescr = ImageDescriptors.Get(gtDescr.MasterId);
            GASSERT(pimgDescr);
            WriteExternalGradientImageTag(pout, gtDescr.MasterId, *pimgDescr);
            for (UInt i = 0, n = (UInt)gtDescr.SlaveIds.GetSize(); i < n; ++i)
            {
                WriteExternalGradientImageTag(pout, gtDescr.SlaveIds[i], *pimgDescr);
            }
        }
    }

    if (PackImages)
    {
        ExportImagesHashType::Iterator iter = ImageDescriptors.Begin();
        for (; iter != ImageDescriptors.End(); ++iter)
        {
            const GFxExportImageDescr& imgDescr = iter->Second;
            if (imgDescr.IsPackedImage)
                WriteExternalImageTag(pout, imgDescr.CharacterId, imgDescr);
        }
    }

    UInt32 prevOffset = pin->Tell();
    for (UPInt i = 0, n = TagsToBeRemoved.GetSize(); i < n; ++i)
    {
        const GFxTagInfo& tag = TagsToBeRemoved[i];

        SInt size = tag.TagOffset - prevOffset;
        if (pout->CopyFromStream(pin, size) == -1)
        {
            fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
                size, pin->GetFilePath(), pout->GetFilePath());
            return;
        }
        prevOffset = tag.TagOffset;

        // skip tag header
        pin->Seek(tag.TagDataOffset);

        UInt32 characterId = ~0u;
        // read character id, if exists
        if (tag.TagType == 6 ||     // DefineBits
            tag.TagType == 21 ||    // DefineBitsJPEG2
            tag.TagType == 35 ||    // DefineBitsJPEG3
            tag.TagType == 20 ||    // DefineBitsLossless
            tag.TagType == 36)      // DefineBitsLossless2
        {
            characterId = pin->ReadUInt16();
        }
        else if (tag.TagType == GFxTag_DefineFont ||
            tag.TagType == GFxTag_DefineFont2 ||
            tag.TagType == GFxTag_DefineFont3)
        {
            UInt16 fontId = pin->ReadUInt16();
            if (GlyphsStripped)
            {
                if (tag.TagType == GFxTag_DefineFont)    // DefineFont
                {
                    UInt16 offset0 = pin->ReadUInt16();
                    UInt len = 2 + 2 + ((offset0 > 0) ? 2 : 0);
                    WriteTagHeader(pout, tag.TagType, len);

                    pout->WriteUInt16(fontId);
                    pout->WriteUInt16(offset0); // first offset, indicates num of glyphs
                    if (offset0 > 0) pout->WriteUInt16(0); // end indicator
                }
                else
                {
                    UByte  flags   = pin->ReadUByte();
                    UByte  langCode = pin->ReadUByte(); // Language code
                    UByte  nameLen  = pin->ReadUByte();
                    UByte  name[256];
                    if (pin->Read(name, nameLen) != nameLen)
                    {
                        fprintf(stderr, "Error: Can't read from '%s'\n", pin->GetFilePath());
                        pin->Seek(tag.TagOffset); // revert back
                        continue;
                    }
                    UInt16 numGlyphs = pin->ReadUInt16();
                    if (numGlyphs == 0) // do not change font tags with no glyphs
                    {
                        pin->Seek(tag.TagOffset); // revert back
                        continue;
                    }

                    int tableBase    = pin->Tell();

                    // write null as the first entry of offset table - means there are no
                    // offsets in it. Skip offset table in source SWF
                    pin->Skip(((flags & 0x8) ? 4 : 2) * numGlyphs); // take into account wide or not wide offsets

                    UInt32 codeTableOffset;
                    if (flags & 0x8) // wide offsets
                    {
                        codeTableOffset = pin->ReadUInt32();
                    }
                    else
                    {
                        codeTableOffset = pin->ReadUInt16();
                    }
                    // skip shapes
                    pin->Seek(tableBase + codeTableOffset);

                    // now we need to calculate the size of the remaining part of DefineFont2/3 record:
                    // it will be written into the new tag without any modification
                    SInt remainingLen = (tag.TagDataOffset + tag.TagLength) - pin->Tell();
                    GASSERT(remainingLen >= 0);

                    // now we can start writing a new tag. Calculate its length first.
                    UInt len = 2 + 1 + 1 + 1 + nameLen + 2 /* numglyphs */ + 2 /* off */ + 2 /* code off */ + remainingLen;

                    WriteTagHeader(pout, tag.TagType, len);

                    // reset "wide offset" flag
                    flags &= (~0x8);

                    pout->WriteUInt16(fontId);
                    pout->WriteUByte(flags);
                    pout->WriteUByte(langCode);
                    pout->WriteUByte(nameLen);
                    if (pout->Write(name, nameLen) != nameLen)
                    {
                        fprintf(stderr, "Error: Can't write to '%s'\n", pout->GetFilePath());
                        return;
                    }
                    pout->WriteUInt16(numGlyphs);
                    pout->WriteUInt16(0); // offset table
                    pout->WriteUInt16(4); // code table offset is always 4 with stripped shapes
                    if (pout->CopyFromStream(pin, remainingLen) == -1)
                    {
                        fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
                            remainingLen, pin->GetFilePath(), pout->GetFilePath());
                        return;
                    }
                }
            }
            else
            {
                // no stripping
                if (tag.TagType == GFxTag_DefineFont || !CompactFonts )
                {
                    // just copy the tag unchanged
                    pin->Seek(tag.TagOffset);
                    if (pout->CopyFromStream(pin, tag.TagLength + (tag.TagDataOffset - tag.TagOffset)) == -1)
                    {
                        fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
                            size, pin->GetFilePath(), pout->GetFilePath());
                        return;
                    }
                }
                else 
                {
#ifndef GFC_NO_FONTCOMPACTOR_SUPPORT
                    GFxFontDataCompactedSwf*   pfontData = (GFxFontDataCompactedSwf*) ((GFxMovieDefImpl*)pMovieDef.GetPtr())->GetDataDef()->pData->GetFontData(GFxResourceId(fontId));
                    if (pfontData)
                    {
                        const GFxFontDataCompactedSwf::ContainerType& container = pfontData->GetContainer(); 
                        GArray<UInt8> data;
                        data.Resize(container.GetSize());
                        for(UInt i = 0; i < data.GetSize(); ++i)
                            data[i] = container.ValueAt(i);
                        WriteTagHeader(pout, GFxTag_DefineCompactedFont, (UInt)data.GetSize()+2);
                        pout->WriteUInt16(fontId);
                        pout->Write(&data[0], (SInt)data.GetSize());                           
                    }
#else
#pragma message ("Warning: GFxExport may not work properly with GFC_NO_FONTCOMPACTOR_SUPPORT defined")                   
#endif
                }
            }
            // check, can we write glyph texture info or not yet
            if (ExportFonts)
            {
                FontTextureCounterHashType* ptexCounter = FontTextureUse.Get(fontId);
                if (ptexCounter)
                {
                    FontTextureCounterHashType::Iterator it = ptexCounter->Begin();
                    for (; it != ptexCounter->End(); ++it)
                    {
                        GASSERT(it->Second->Counter > 0);
                        --it->Second->Counter;
                        if (it->Second->Counter == 0)
                        {
                            const GFxFontTextureDescr* ptextureDescr = FontTextures.Get(it->First);
                            if (ptextureDescr)
                            {
                                WriteGlyphTextureInfo(pout, it->First, *ptextureDescr);
                            }
                        }
                    }
                }
            }
        }
#ifndef GFC_NO_SOUND

        else if (ExportSounds && tag.TagType == GFxTag_DefineSound)
        {
            UInt16 soundId = pin->ReadUInt16();
            const GFxExportSoundDescr* pdescr = SoundDescriptors.Get(soundId);
            GASSERT(pdescr);
            WriteExternalSoundTag(pout, soundId, *pdescr);
        }
        else if (ExportSounds && (tag.TagType == GFxTag_SoundStreamHead || tag.TagType == GFxTag_SoundStreamHead2))
        {
            const GFxExportSoundDescr* pdescr = SoundDescriptors.Get(GFxCharacterDef::CharId_EmptyMovieClip);
            //GASSERT(pdescr);
            if (pdescr && pdescr->pSoundInfo)
                WriteStreamSoundTag(pout, *pdescr);
        }
        else if (ExportSounds && tag.TagType == GFxTag_Sprite)
        {
            StreamSoundData* ssd = 0;
            for(UPInt i = 0; i < StreamSoundsData.GetSize(); ++i)
            {
                if (StreamSoundsData[i].IsHeadTagSet && StreamSoundsData[i].DefSpriteTag.TagOffset == tag.TagOffset 
                    && StreamSoundsData[i].DefSpriteTag.TagLength == tag.TagLength && StreamSoundsData[i].DefSpriteTag.TagDataOffset == tag.TagDataOffset)
                {
                    ssd = &StreamSoundsData[i];
                    break;
                }
            }
            if (ssd)
            {
                UInt spriteId = pin->ReadUInt16();
                const GFxExportSoundDescr* pdescr = SoundDescriptors.Get(spriteId);
                if (!pdescr || !pdescr->pSoundInfo)
                {
                    // just remove and empty sound data
                    GASSERT(ssd->BlockTags.GetSize() == 0);
                    UInt len = tag.TagLength - (ssd->HeadTag.TagLength + (ssd->HeadTag.TagDataOffset - ssd->HeadTag.TagOffset));
                    WriteTagHeader(pout, GFxTag_Sprite, len);
                    pout->WriteUInt16(UInt16(spriteId));
                    // copy everything before StreamSoundTag
                    // -2 is because spriteid is already written
                    if (pout->CopyFromStream(pin, ssd->HeadTag.TagOffset - tag.TagDataOffset - 2) == -1)
                    {
                        fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
                            size, pin->GetFilePath(), pout->GetFilePath());
                        return;
                    }
                    // copy everything after StreamSoundTag
                    SInt endtag = ssd->HeadTag.TagDataOffset + ssd->HeadTag.TagLength;
                    pin->Seek(endtag);
                    if (pout->CopyFromStream(pin, tag.TagLength + tag.TagDataOffset - endtag) == -1)
                    {
                        fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
                            size, pin->GetFilePath(), pout->GetFilePath());
                        return;
                    }
                }
                else
                {
                    UInt minusLen = 0;
                    for (UPInt i = 0; i < ssd->BlockTags.GetSize(); ++ i)
                        minusLen += ssd->BlockTags[i].TagLength + ssd->BlockTags[i].TagDataOffset - ssd->BlockTags[i].TagOffset;
                    minusLen += ssd->HeadTag.TagLength + ssd->HeadTag.TagDataOffset - ssd->HeadTag.TagOffset;
                    UInt plusLen = GetStreamSoundTagLen(*pdescr);
                    plusLen += plusLen < 63 ? 2 : 6; // added header size
                    UInt taglen = tag.TagLength + plusLen - minusLen;
                    WriteTagHeader(pout, GFxTag_Sprite, taglen);
                    pout->WriteUInt16(UInt16(spriteId));
                    // copy everything before StreamSoundTag
                    // -2 is because spriteid is already written
                    if (pout->CopyFromStream(pin, ssd->HeadTag.TagOffset - tag.TagDataOffset - 2) == -1)
                    {
                        fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
                            size, pin->GetFilePath(), pout->GetFilePath());
                        return;
                    }
                    WriteStreamSoundTag(pout, *pdescr);
                    const GFxTagInfo* ltag = &ssd->HeadTag;
                    SInt endtag = ltag->TagDataOffset + ltag->TagLength;
                    
                    UPInt i = 0;
                    while(i< ssd->BlockTags.GetSize())
                    {
                        pin->Seek(endtag);
                        if (pout->CopyFromStream(pin, ssd->BlockTags[i].TagOffset - endtag) == -1)
                        {
                            fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
                                size, pin->GetFilePath(), pout->GetFilePath());
                            return;
                        }
                        ltag = &ssd->BlockTags[i++];
                        endtag = ltag->TagDataOffset + ltag->TagLength;
                    }
                    pin->Seek(endtag);
                    if (pout->CopyFromStream(pin, tag.TagLength + tag.TagDataOffset - endtag) == -1)
                    {
                        fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
                            size, pin->GetFilePath(), pout->GetFilePath());
                        return;
                    }

                }
            }
            else
            {
                // just copy the tag unchanged
                pin->Seek(tag.TagOffset);
                if (pout->CopyFromStream(pin, tag.TagLength + (tag.TagDataOffset - tag.TagOffset)) == -1)
                {
                    fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
                        size, pin->GetFilePath(), pout->GetFilePath());
                    return;
                }
            }
        }
#endif // GFC_NO_SOUND

        else if ( PluginHandler.WantsTag(tag.TagType) )
        {
            PluginHandler.HandleTag(tag, pin, pout);
        }


        // skip tag content
        pin->Seek(tag.TagDataOffset + tag.TagLength);
        prevOffset = tag.TagDataOffset + tag.TagLength;

        if (characterId != ~0u)
        {
            // write new tag
            const GFxExportImageDescr* pdescr = ImageDescriptors.Get(characterId);
            GASSERT(pdescr);

            WriteExternalImageTag(pout, characterId, *pdescr);
        }
    }
    // we don't need to finish copying since the last tag in TagsToBeRemoved
    // should be an end-tag.

    pin->Close();

    // write end tag
    pout->WriteUInt16(UInt16((0 << 6) | (0 & 0x3F)));

    // correct FileLength field in SWF header
    UInt32 totalLen = pout->Tell();
    pout->Seek(4);
    pout->WriteUInt32(totalLen);

    // force out file to be closed
    pout->Close();

    if (DoCompress)
    {
        // compress just written file starting from offset 8
        GPtr<GFile> pin = *new GSysFile(dstFileName, GFile::Open_Read);
        if (!pin || !pin->IsValid())
        {
            fprintf(stderr, "Error: Can't open source file '%s' to read from\n", dstFileName);
            return;
        }

        GString tmpFileName = dstFileName;
        tmpFileName += "###";
        GPtr<GFile> pout = *new GSysFile(tmpFileName,
            GFile::Open_Write | GFile::Open_Truncate | GFile::Open_Create);
        if (!pout || !pout->IsWritable())
        {
            fprintf(stderr, "Error: Can't open destination temporary file '%s' to write to\n", tmpFileName.ToCStr());
            return;
        }

        // Copy the header bits
        if (pout->CopyFromStream(pin, 8) == -1)
        {
            fprintf(stderr, "Error: Failed to copy %d bytes from %s to %s\n",
                8, pin->GetFilePath(), pout->GetFilePath());
            return;
        }

        // read file into a buffer
        SInt lenToCompress = SInt(totalLen - 8);

        z_stream zstream;
        memset(&zstream, 0, sizeof(zstream));
        deflateInit(&zstream, 9);

        while (lenToCompress > 0)
        {
            UByte buffer[4096];
            UByte outBuff[8192];

            SInt toRead = G_Min(lenToCompress, SInt(sizeof(buffer)));
            if (pin->Read(buffer, toRead) != toRead)
            {
                fprintf(stderr, "Error: Can't read from file '%s'\n", dstFileName);
                break;
            }
            lenToCompress -= toRead;

            // compress the buffer
            zstream.next_in = buffer;
            zstream.avail_in = toRead;
            int ret;
            do {
                zstream.next_out = outBuff;
                zstream.avail_out = sizeof(outBuff);
                ret = deflate(&zstream, ((lenToCompress == 0) ? Z_FINISH : Z_NO_FLUSH));

                SInt toWrite = SInt(sizeof(outBuff) - zstream.avail_out);
                if (pout->Write(outBuff, toWrite) != toWrite)
                {
                    fprintf(stderr, "Error: Can't write in file '%s'\n", tmpFileName.ToCStr());
                    lenToCompress = 0;
                    break;
                }
            } while(zstream.avail_out == 0 && ret != Z_STREAM_END);
        }
        deflateEnd(&zstream);
        pout->Close();
        pin->Close();

        // rename temp file into dstFileName
        remove(dstFileName);
        rename(tmpFileName, dstFileName);
    }
}

bool GFxDataExporter::CreateDestDirectory(const char* path)
{
    // get cur dir
    char buf[1024];
    if (G_getcwd(buf, sizeof(buf)) == 0)
        return false;

    // check path existence
    if (G_chdir(path) == 0)
    {
        // path exists
        if (G_chdir(buf) != 0)
        {
            fprintf(stderr, "Error: Can't change directory to '%s'\n", buf);
            return false;
        }
        return true;
    }

    // create path
    SPInt len = strlen(path);
    char  curDir[1024];
    SPInt curDirStart = 0;
    SPInt pathStart = 0;

    #if defined(GFC_OS_WIN32)
    // Check if absolute path is used
    if (path[1] == ':' && (path[2]=='/' || path[2]=='\\'))
    {
        G_strncpy(curDir, 1024, path, 3);
        if (G_chdir(curDir) == 0)
            curDirStart = pathStart = 3;
        else 
            return false;
    }
    #endif

    for (SPInt i = pathStart; i < len; i++)
    {
        if ((path[i]=='/' || path[i]=='\\') && (curDirStart != i) )
        {
            G_strncpy(curDir, 1024, path + curDirStart, i - curDirStart);
            if (G_chdir(curDir) != 0) // Part of the path may already exist
            {
                if (G_mkdir(curDir) == 0)
                {
                    if (G_chdir(curDir) != 0)
                        fprintf(stderr, "Error: Can't change directory to '%s'\n", curDir);
                }
                else
                    return false;
            }
            curDirStart = i + 1;
        }
    }
   
    return G_chdir(buf) == 0;
}

int GFxDataExporter::CollectOriginalImageData(const char* srcFileName)
{
    GPtr<GFile> pin = *new GSysFile(srcFileName, GFile::Open_Read);
    if (!pin || !pin->IsValid())
    {
        fprintf(stderr, "Error: Can't open source file '%s' to read from\n", srcFileName);
        return 0;
    }

    // load header
    UInt32 header          = pin->ReadUInt32();
    pin->ReadUInt32(); //fileLength
    bool   compressed      = (header & 255) == 'C';
    if (compressed)
    {
#ifdef GFC_USE_ZLIB
        pin = *new GZLibFile(pin);
#else
#pragma message ("WARNING: GFxExport may not work properly with GFC_USE_ZLIB undefined")                   
#endif
    }

    for (UPInt i = 0, n = TagsToBeRemoved.GetSize(); i < n; ++i)
    {
        const GFxTagInfo& tag = TagsToBeRemoved[i];

        // skip tag header
        pin->Seek(tag.TagDataOffset);

        int characterId = -1;
        // read character id, if exists
        if (tag.TagType == 6 ||     // DefineBits
            tag.TagType == 21 ||    // DefineBitsJPEG2
            tag.TagType == 35 ||    // DefineBitsJPEG3
            tag.TagType == 20 ||    // DefineBitsLossless
            tag.TagType == 36)      // DefineBitsLossless2
        {
            characterId = pin->ReadUInt16();
        }

        if (characterId >= 0 && (tag.TagType == 6 || tag.TagType == 21 || tag.TagType == 35))
        {
            // save original JPEG data
            JpegDesc jpegDesc;
            jpegDesc.TagType = tag.TagType;
            if (tag.TagType == 35)
            {
                jpegDesc.DataSize = pin->ReadUInt32();
            }
            else
            {
                jpegDesc.DataSize = tag.TagDataOffset + tag.TagLength - pin->Tell();
            }
            jpegDesc.pData = (UByte*)GALLOC(jpegDesc.DataSize, GStat_Default_Mem);
            if (pin->Read(jpegDesc.pData, SInt(jpegDesc.DataSize)) != SInt(jpegDesc.DataSize))
            {
                fprintf(stderr, "Error: Failed to read %d bytes from %s\n",
                    jpegDesc.DataSize, pin->GetFilePath());
                GFREE(jpegDesc.pData);
                return 0;
            }
            JpegDescriptors.Set(characterId, jpegDesc);
        }
        else if (tag.TagType == 8)
        {
            // special case for JPEGTables
            JpegDesc jpegDesc;
            jpegDesc.TagType = tag.TagType;
            jpegDesc.DataSize = tag.TagDataOffset + tag.TagLength - pin->Tell();
            jpegDesc.pData = (UByte*)GALLOC(jpegDesc.DataSize, GStatGroup_Default);
            if (pin->Read(jpegDesc.pData, SInt(jpegDesc.DataSize)) != SInt(jpegDesc.DataSize))
            {
                fprintf(stderr, "Error: Failed to read %d bytes from %s\n",
                    jpegDesc.DataSize, pin->GetFilePath());
                GFREE(jpegDesc.pData);
                return 0;
            }
            JpegDescriptors.Set(-1, jpegDesc);
        }
        pin->Seek(tag.TagDataOffset + tag.TagLength);
    }
    return 1;
}

void GFxDataExporter::ClearOriginalImageData()
{
    GHash<int,JpegDesc>::ConstIterator i = JpegDescriptors.Begin();

    for(; i != JpegDescriptors.End(); ++i)
    {
        const JpegDesc& desc = i->Second;
        GFREE(desc.pData);
    }
    JpegDescriptors.Clear();
}

// Computes a hash of a string-like object (something that has ::GetLength() and ::[int]).
template<class T>
class GImageHashFunctor
{
public:
    UPInt  operator()(const T& data) const
    {
        GASSERT(data.pImage);
        return data.pImage->ComputeHash();
    }
};

struct GImageKey
{
    GPtr<GImage> pImage;

    GImageKey(GImage* p) : pImage(p) {}

    bool operator==(const GImageKey& s) const
    {
        return *pImage == *s.pImage;
    }
};

typedef GHash<GImageKey,int,GImageHashFunctor<GImageKey> > GImageHashSet;

int GFxDataExporter::Process()
{
    if (CompactFonts)
    {
        GASSERT(FontNormalizedSize > 0);
        Loader.SetFontCompactorParams(GPtr<GFxFontCompactorParams>(*new GFxFontCompactorParams(FontNormalizedSize, FontMergeEdges)) );
    }

    if (!Quiet) ShowVersion();
    DXTHelper.CalculateResizeFilter(RescaleFilter);
    GString destPath;
    if (OutputRootDir.GetSize() != 0)
    {
        destPath = OutputRootDir;
        if (OutputRootDir[OutputRootDir.GetSize() - 1] != '\\' &&
            OutputRootDir[OutputRootDir.GetSize() - 1] != '/')
            destPath += "/";
    }
    
    if (OutputGfxDir.GetSize() != 0)
    {
        if (OutputGfxDir[OutputGfxDir.GetSize() - 1] != '\\' &&
            OutputGfxDir[OutputGfxDir.GetSize() - 1] != '/')
            OutputGfxDir += "/";

        if (!CreateDestDirectory(OutputGfxDir.ToCStr()))
        {
            fprintf(stderr, "Failed to create or open destination path '%s'\n", OutputGfxDir.ToCStr());
            return 0;
        }
    }
    
    if ( !PluginHandler.Initialize() )
    {
        return 0;
    }
    

    for (UPInt i = 0, n = SrcFileNames.GetSize(); i < n; ++i)
    {
        // Filename with extension
        GString fname = GFxDataExporter::CutPath(SrcFileNames[i]);
        // Filename without extension
        GString name  = GFxDataExporter::CutExtension(fname);

        GString path;

        // If the destination path was not set and the SWF is in a
        // subdirectory, use the SWFs subdirectory as the destination path
        if (destPath.GetSize() != 0)
        {
            path = destPath;
        }
        else if (fname.GetLength() != SrcFileNames[i].GetLength())
        {
            path = SrcFileNames[i];
            path.Remove(path.GetLength()-fname.GetLength(), fname.GetLength());
        }

        // Put the extracted files into a sub
        // directory with the same name as the SWF
        if (DoCreateSubDirs)
        {
            path += name;
            path += "/";
        }

        if (path.GetLength() && !CreateDestDirectory(path))
        {
            fprintf(stderr, "Failed to create or open destination path '%s'\n", path.ToCStr());
            continue;
        }

        GString fullPath = OutputGfxDir;
        if ( fullPath.GetSize() == 0 )
        {
            fullPath = path;
        }

        // save .gfx file
        char buf[1024];
        G_sprintf(buf, 1024, "%s.gfx", name.ToCStr());

        // Change the exported filename case if specified
        if (ToLowercase)
            G_strlwr(buf, sizeof(buf));
        else if (ToUppercase)
            G_strupr(buf, sizeof(buf));

        fullPath += buf;
        if (Arguments.GetBool("ModStamp"))
        {
            GFxFileOpenerBase* pfileopener = Loader.GetFileOpener();
            GASSERT(pfileopener);
            SInt64  gfxModifyTime  = pfileopener->GetFileModifyTime(fullPath.ToCStr());
            
            if (gfxModifyTime != -1 && gfxModifyTime > pfileopener->GetFileModifyTime(SrcFileNames[i].ToCStr()))
            {
                printf("Existing %s is newer then swf file, skipping... \n", fullPath.ToCStr());
                continue;
            }
        }

        if (!Load(SrcFileNames[i]))
            continue;

        int format = GetImageFormatId();
        if (format == GFxFileConstants::File_Original)
        {
            // original format is requested. Need to traverse through original source SWF,
            // scratch out image data. JPEG data will be saved as JPG. JPEG with alpha
            // will be saved as JPEG + TGA, lossless images - TGA
            CollectOriginalImageData(SrcFileNames[i]);
        }
        PluginHandler.BeginFile(SrcFileNames[i].ToCStr());

        TotalImageCount     = 0;
        ImagesWrittenCount  = 0;
        ImagesProcessedCount= 0;
        SharedImagesCount   = 0;
        TotalMemoryCount    = 0;

#ifndef GFC_NO_SOUND
        TotalSoundCount     = 0;
        SoundsWrittenCount  = 0;
        SoundsProcessedCount= 0;

        StreamSoundsWrittenCount  = 0;
        StreamSoundsProcessedCount= 0;
#endif // GFC_NO_SOUND


        // calculate total number of images
        struct ImageSoundCounterVisitor : public GFxMovieDef::ResourceVisitor
        {
            int ImageCount;
            int SoundCount;
            ImageSoundCounterVisitor() : ImageCount(0), SoundCount(0) {}

            //virtual void    Visit(GFxMovieDef*, GImageInfoBase*, int, const char*) { ++Count; }
            virtual void    Visit(GFxMovieDef*, GFxResource* presource, GFxResourceId, const char*)
            {
                if (presource->GetResourceType() == GFxResource::RT_Image && 
                    presource->GetResourceUse()  == GFxResource::Use_Bitmap)
                    ++ImageCount;
                if (presource->GetResourceType() == GFxResource::RT_SoundSample)
                    ++SoundCount;
            }
        } cntVisitor;

        UInt visitMask = GFxMovieDef::ResVisit_AllLocalImages;
#ifndef GFC_NO_SOUND
        visitMask |= GFxMovieDef::ResVisit_Sounds;
#endif // GFC_NO_SOUND

        pMovieDef->VisitResources(&cntVisitor, visitMask);
        TotalImageCount = cntVisitor.ImageCount;

#ifndef GFC_NO_SOUND
        TotalSoundCount = cntVisitor.SoundCount;
#endif // GFC_NO_SOUND

        if (Info)
        {
            printf("Images                    : %d \n", TotalImageCount);
#ifndef GFC_NO_SOUND
            if (ExportSounds)
                printf("Sounds                    : %d \n", TotalSoundCount);
#endif
        }

        if (ExportFonts)
        {
            // collect font textures.
            GFxMovieDefImpl* pmovieDefImpl = static_cast<GFxMovieDefImpl*>(pMovieDef.GetPtr());

            struct FontsVisitor : public GFxMovieDef::ResourceVisitor
            {
                GFxDataExporter* pExporter;
                GFxResourceBinding* pResBinding;

                FontsVisitor(GFxDataExporter* pexporter, GFxResourceBinding* presbinding) : 
                pExporter(pexporter), pResBinding(presbinding) {}

                virtual void    Visit(GFxMovieDef*, GFxResource* presource,
                    GFxResourceId rid, const char*)
                {
                    if (presource->GetResourceType() == GFxResource::RT_Font)
                    {
                        GFxFontResource* pfontResource = static_cast<GFxFontResource*>(presource);
                        int fontId = rid.GetIdValue();

                        struct FontTexturesVisitor : public GFxTextureGlyphData::TexturesVisitor
                        {
                            FontTexturesHashType*               pTextures;
                            int                                 FontId;
                            GPtr<GFxFontResource>               pFont;

                            inline FontTexturesVisitor(FontTexturesHashType& textures, 
                                int fontId, GFxFontResource* pfont) : 
                            pTextures(&textures), FontId(fontId), pFont(pfont) {}

                            void Visit(GFxResourceId textureResId, GFxImageResource* pimageRes)
                            {
                                UInt32 textureId = (textureResId.GetIdValue() & (~GFxResourceId::IdType_Bit_TypeMask)) | GFxResourceId::IdType_FontImage;
                                FontTexturesHashType::Iterator iter = pTextures->Find(textureId);
                                GFxFontTextureDescr::FontDescr fontDescr;
                                fontDescr.FontId = FontId;
                                fontDescr.pFont  = pFont;
                                if (iter != pTextures->End())
                                {
                                    // just add font to already existing GFxFontTextureDescr
                                    iter->Second.Fonts.PushBack(fontDescr);
                                }
                                else
                                {
                                    GFxFontTextureDescr ftDescr;
                                    ftDescr.Fonts.PushBack(fontDescr);
                                    ftDescr.pTexture = pimageRes->GetImageInfo();
                                    pTextures->Add(textureId, ftDescr);
                                }
                            }
                        } texturesVisitor(pExporter->FontTextures, fontId, pfontResource);
                        GFxTextureGlyphData* ptextGlyphData = pfontResource->GetTextureGlyphData();
                        if (ptextGlyphData == NULL)
                            ptextGlyphData = pfontResource->GetFont()->GetTextureGlyphData();
                        if (ptextGlyphData)
                            ptextGlyphData->VisitTextures(&texturesVisitor, pResBinding);

                    }
                }
            } fontVisitor(this, &pmovieDefImpl->GetResourceBinding());
            pMovieDef->VisitResources(&fontVisitor, GFxMovieDef::ResVisit_Fonts);

            if (Info)
            {
                printf("Font textures             : %d \n", (int)FontTextures.GetSize());
            }


            TotalImageCount += (int)FontTextures.GetSize();

            GHashIdentity<UInt, GPtr<GFxFontTextureCounter> > TexId2Counter; // TexId -> Cnt
            { // collect number of fonts per each texture
                FontTexturesHashType::Iterator iter = FontTextures.Begin();
                for(; iter != FontTextures.End(); ++iter)
                {
                    GFxFontTextureDescr& textureDescr = iter->Second;
                    GPtr<GFxFontTextureCounter> pcnt = *new GFxFontTextureCounter((UInt)textureDescr.Fonts.GetSize());
                    TexId2Counter.Set(iter->First, pcnt);
                }
            }

            FontTexturesHashType::Iterator iter = FontTextures.Begin();
            for(; iter != FontTextures.End(); ++iter)
            {
                GFxFontTextureDescr& textureDescr = iter->Second;

                UPInt i, n;
                for (i = 0, n = textureDescr.Fonts.GetSize(); i < n; ++i)
                {
                    GFxFontTextureDescr::FontDescr& fntDescr = textureDescr.Fonts[i];
                    GPtr<GFxFontResource> pfont = fntDescr.pFont;

                    // so, build the table of used textures, by fonts
                    FontTextureCounterHashType* ptexCounter = FontTextureUse.Get((UInt16)fntDescr.FontId);
                    if (!ptexCounter)
                    {
                        FontTextureUse.Set((UInt16)fntDescr.FontId, FontTextureCounterHashType());
                        ptexCounter = FontTextureUse.Get((UInt16)fntDescr.FontId);
                    }
                    GASSERT(ptexCounter);
                    GPtr<GFxFontTextureCounter>* ppcnt = TexId2Counter.Get(iter->First);
                    GASSERT(ppcnt);
                    ptexCounter->Set(iter->First, *ppcnt);

                    // visit each texture glyph to gather all texture glyphs
                    // also creates map for each font to translate font's texture glyph
                    // indices into the texture's ones.
                    struct TextureGlyphVisitor : public GFxTextureGlyphData::TextureGlyphVisitor
                    {
                        GFxResourceBinding*             pResBinding;
                        GFxFontTextureDescr&            TextureDescr;
                        GFxFontTextureDescr::FontDescr& FntDescr;
                        UInt                            NumGlyphsInFont;

                        TextureGlyphVisitor(GFxFontTextureDescr& textureDescr, 
                            GFxFontTextureDescr::FontDescr& fntDescr, 
                            GFxResourceBinding* presbinding) : 
                        pResBinding(presbinding), TextureDescr(textureDescr), FntDescr(fntDescr), NumGlyphsInFont(0) {}

                        void Visit(UInt index, GFxTextureGlyph* ptextureGlyph)
                        {
                            if (ptextureGlyph->GetImageInfo(pResBinding) == TextureDescr.pTexture)
                            {
                                UInt indexInTexture = (UInt)TextureDescr.TextureGlyphs.GetSize();
                                TextureDescr.TextureGlyphs.PushBack(ptextureGlyph);

                                FntDescr.TexGlyphsIndicesMap.PushBack(GFxFontTextureDescr::FontDescr::Pair(index, indexInTexture));
                                ++NumGlyphsInFont;
                            }
                        }
                        TextureGlyphVisitor& operator=(const TextureGlyphVisitor&) { return *this; } // warning suppression
                    } texGlyphVisitor(textureDescr, fntDescr, &pmovieDefImpl->GetResourceBinding());
                    GFxTextureGlyphData* ptextGlyphData = pfont->GetTextureGlyphData();
                    if (ptextGlyphData == NULL)
                        ptextGlyphData = pfont->GetFont()->GetTextureGlyphData();
                    if (ptextGlyphData)
                        ptextGlyphData->VisitTextureGlyphs(&texGlyphVisitor);
                }
            }
        }
        if (ExportGradients)
        {
            // collect gradients' textures
            struct GradientsVisitor : public GFxMovieDef::ResourceVisitor
            {
                GFxDataExporter* pExporter;

                GradientsVisitor(GFxDataExporter* pexporter) : pExporter(pexporter) {}

                virtual void    Visit(GFxMovieDef*, GFxResource* presource,
                    GFxResourceId rid, const char*)
                {
                    if (presource->GetResourceType() == GFxResource::RT_Image &&
                        presource->GetResourceUse()  == GFxResource::Use_Gradient)
                    {
                        GFxImageResource* pgradientRes = static_cast<GFxImageResource*>(presource);

                        UInt32 textureId = (rid.GetIdValue() & (~GFxResourceId::IdType_Bit_TypeMask)) | GFxResourceId::IdType_GradientImage;
                        GImageInfoBase* pimageInfo = pgradientRes->GetImageInfo();
                        GradientTexturesHashType::Iterator iter = pExporter->GradientTextures.Find(pimageInfo);
                        if (iter != pExporter->GradientTextures.End())
                        {
                            // just add font to already existing GFxFontTextureDescr
                            iter->Second.SlaveIds.PushBack(textureId);
                        }
                        else
                        {
                            GFxGradientTextureDescr gtDescr;
                            gtDescr.MasterId = textureId;
                            pExporter->GradientTextures.Add(pimageInfo, gtDescr);
                        }
                    }
                }
            } gradientsVisitor(this);
            pMovieDef->VisitResources(&gradientsVisitor, GFxMovieDef::ResVisit_GradientImages);

            TotalImageCount += (int)GradientTextures.GetSize();
        }
        if (Info)
        {
            printf("Gradient textures         : %d \n", (int)GradientTextures.GetSize());
        }

        if (!Quiet && !Info) printf("Processing %d images - ", TotalImageCount);

        // Extract all images to the path
        if (TotalImageCount > 0)
        {
            if (Info)
            {
                printf("Images: \n");
            }

            ImageExtractorVisitor visitor(*this, name, path);
            pMovieDef->VisitResources(&visitor, visitMask);

            if (FontTextures.GetSize() > 0)
            {
                if (Info)
                {
                    printf("Font Textures: \n");
                }

                // write font images
                FontTexturesHashType::ConstIterator it = FontTextures.Begin();
                for(; it != FontTextures.End(); ++it)
                {
                    UInt32 id = it->First;
                    const GFxFontTextureDescr& ftDescr = it->Second;
                    ExtractImage(ftDescr.pTexture, GFxResourceId(id), name, path, NULL);
                    if (Info)
                    {
                        int nfonts=(int)ftDescr.Fonts.GetSize();
                        for (int i=0;i<nfonts;i++)
                        {
                            printf("    Font: %-15s  %9d Glyph Shapes\n", ftDescr.Fonts[i].pFont->GetName(), ftDescr.Fonts[i].pFont->GetGlyphShapeCount());
                        }
                        //printf("Number of fonts : %d",nfonts);
                    }

                }
            }

            if (GradientTextures.GetSize() > 0)
            {
                if (Info)
                {
                    printf("Gradient Textures: \n");
                }
                // write gradient images
                if ( GradientsOutputDir.GetSize() == 0 )
                {
                    GradientsOutputDir = path;
                }

                GradientTexturesHashType::ConstIterator it = GradientTextures.Begin();
                for(; it != GradientTextures.End(); ++it)
                {
                    const GFxGradientTextureDescr& gtDescr = it->Second;
                    ExtractImage(it->First, GFxResourceId(gtDescr.MasterId), name, GradientsOutputDir.ToCStr(), NULL);
                }
            }
        }
        else
        {
            if (!Quiet && !Info) printf("100%%");
        }

        if (!Quiet && !Info) 
        {
            printf("\n");
            printf("Total images written: %d\n", ImagesWrittenCount);
            if (SharedImagesCount)
                printf("Total images shared: %d\n", SharedImagesCount);
        }

#ifndef GFC_NO_SOUND
        if (ExportSounds)
        {
            if (!Quiet && !Info) printf("Processing %d sounds - ", TotalSoundCount);
            if (TotalSoundCount > 0)
            {
                SoundExtractorVisitor visitor(*this, name, path);
                pMovieDef->VisitResources(&visitor, GFxMovieDef::ResVisit_Sounds | GFxMovieDef::ResVisit_NestedMovies);
            }
            else
            {
                if (!Quiet && !Info) printf("100%%");
            }
            if (!Quiet && !Info) 
            {
                printf("\n");
                printf("Total sounds written: %d\n", SoundsWrittenCount);
            }

            if (!Quiet && !Info) printf("Processing stream sounds - ");

            {
                SpriteSoundExtractorVisitor visitor(*this, name, path);
                pMovieDef->VisitResources(&visitor, GFxMovieDef::ResVisit_Sprite | GFxMovieDef::ResVisit_NestedMovies);
            }

            if (!Quiet && !Info) printf("100%%");
            if (!Quiet && !Info) 
            {
                printf("\n");
                printf("Total stream sounds written: %d\n", StreamSoundsWrittenCount);
            }
        }
#endif // GFC_NO_SOUND

        // Create the stripped SWF file and save it as a GFX file
        {
            if (!Info)
            {
                if (!Quiet) printf("Saving stripped SWF file as '%s'", fullPath.ToCStr());
                WriteStrippedSwf(SrcFileNames[i], fullPath, name);
            }
            else 
            {
                printf("Total images : %d \n", ImagesWrittenCount);
                printf("Estimated total size (bytes)%29s : "," ");
                commaprint(TotalMemoryCount);printf("\n");
                fullPath+="$$$";
                WriteStrippedSwf(SrcFileNames[i], fullPath, name);
                GPtr<GFile> ptmp = *new GSysFile(fullPath,GFile::Open_Read);
                SInt size = ptmp->SeekToEnd();
                printf ("\nEstimated gfx file size (bytes)%26s : "," ");
                commaprint(size);printf("\n");
                ptmp->Close();
                remove(fullPath);
            }
            if (!Quiet) printf("\n");
        }

        if (ExportFsCommands)
        {
            UInt mask = ((FsCommandsAsTree) ? FSTree : 0) | ((FsCommandsAsList) ? FSList : 0);
            WriteFsCommands(pMovieDef, SrcFileNames[i], path, name, mask);
        }

        if (ExportDefaultEditText)
        {
            WriteDefaultEditTextFieldText(pMovieDef, SrcFileNames[i], path, name);
        }

        if (ExportFontList)
        {
            WriteFontList(pMovieDef, SrcFileNames[i], path, name);
        }

        WriteListOfFiles(path, name);

        if (ExportAS3code)
        {
            WriteActions3(pMovieDef, SrcFileNames[i], path);
        }

        PluginHandler.EndFile();

        // clear all the stuff here, since heap will be released anyway.
        FontTextures.Clear();
        FontTextureUse.Clear();
        GradientTextures.Clear();
        TagsToBeCopied.Resize(0);
        TagsToBeRemoved.Resize(0); 
        TagsWithActions.Resize(0); 
        TagsActions3.Resize(0);
        ActionTags.Resize(0);
        FileList.Resize(0);

        ImageDescriptors.Clear();
        SharedImagesHash.Clear();
        SharedImageNamesSet.Clear();
        ClearOriginalImageData();

        GHash<int, GFxImageExporter*>::ConstIterator iter = ImageExporters.Begin();
        for(; iter != ImageExporters.End(); ++iter)
        {
            iter->Second->Clear();
        }
#ifndef GFC_NO_SOUND
        SoundDescriptors.Clear();
        StreamSoundsData.Resize(0);
#endif   
        pMovieDef = NULL;
    }
    //if (!Quiet) printf("\n");
    PluginHandler.Shutdown();

    return 1;
}

// Helper function which strips tags from HTML.
void StripHtmlTags(GString *presult, const char *ptext)
{
    UInt32 code;
    presult->Clear();

    while ( (code = GUTF8Util::DecodeNextChar(&ptext))!=0 )
    {
        // Skip HTML markup

        // Ampersand
        if (code == '&')
        {
            // &lt;
            // &gt;
            // &amp;
            // &quot;
            code = GUTF8Util::DecodeNextChar(&ptext);
            UInt32 decoded = 0;
            switch(code)
            {
            case 'l': decoded = '<'; break;
            case 'g': decoded = '>'; break;
            case 'a': decoded = '&'; break;
            case 'q': decoded = '\"'; break;
            }
            // Skip past ';'
            while (code && ((code = GUTF8Util::DecodeNextChar(&ptext)) != ';'))
                ;
            // convert code and proceeded
            code = decoded;                 
        }

        else if (code == '<')
        {
            while ((code = GUTF8Util::DecodeNextChar(&ptext))!=0)
            {
                if (code == '>')
                    break;
            }
            continue;
        }

        // Append to string.
        presult->AppendString((const wchar_t*)&code, 1);
    }           
}


void    GFxDataExporter::WriteFontList(GFxMovieDef* pmovieDef, const char* swfFileName, const GString& path, const GString& name)
{
    if (!Quiet) printf("Looking for fonts in '%s'\n", swfFileName);

    GArray<GString> fonts;
    GArray<GString> text;

    // resource visitor
    struct FontVisitor : public GFxMovieDef::ResourceVisitor
    {        
        GArray<GString>& Fonts;

        FontVisitor(GArray<GString>& farr) : Fonts(farr) {}

        virtual void Visit(GFxMovieDef*, GFxResource* presource, GFxResourceId rid, const char*)
        {
            GFxFontResource* pfontResource = static_cast<GFxFontResource*>(presource);

            char buf[100];
            GString font;
            font = pfontResource->GetName();
            if (pfontResource->IsBold())
            {
                font += " - Bold";
            }
            else if (pfontResource->IsItalic())
            {
                font += " - Italic";
            }
            G_sprintf(buf, sizeof(buf), ", %d glyphs", pfontResource->GetGlyphShapeCount()); 
            font += buf;
            if (!pfontResource->HasLayout())
            {
                font += ", static only";
            }
            font += " (";
            rid.GenerateIdString(buf);
            font += buf;
            font += ")";

            Fonts.PushBack(font);
        }

        FontVisitor& operator=(const FontVisitor&) { return *this; } // warning suppression
    } fontVisitor(fonts);

    // resource visitor
    struct TextFieldVisitor : public GFxMovieDef::ResourceVisitor
    {        
        GArray<GString>& Text;

        TextFieldVisitor(GArray<GString>& tarr) : Text(tarr) {}

        virtual void Visit(GFxMovieDef*, GFxResource* presource, GFxResourceId rid, const char*)
        {
            if (rid == GFxResourceId(GFxCharacterDef::CharId_EmptyTextField))
                return;
            GFxEditTextCharacterDef* dyntxtresource = (GFxEditTextCharacterDef*)presource;

            GString tmp;
            if (dyntxtresource->IsHtml())
            {
                GString tmp1;
                StripHtmlTags(&tmp1, dyntxtresource->DefaultText.ToCStr());
                tmp += tmp1;
            }
            else
            {
                tmp += dyntxtresource->DefaultText.ToCStr();
            }
            GString tmp2;
            tmp2 = "\"";
            tmp2 += tmp;
            tmp2 += "\" - ";

            char buf[100];
            dyntxtresource->FontId.GenerateIdString(buf);
            tmp2 += buf;
            AddUniqueTextToArray(tmp2);
        }

        void AddUniqueTextToArray(const GString& txt)
        {
            // find the string in the array
            for (UInt i=0; i < Text.GetSize(); i++)
            {
                if (txt.CompareNoCase(Text[i]) == 0)
                    return;
            }
            Text.PushBack(txt);
        }

        TextFieldVisitor& operator=(const TextFieldVisitor&) { return *this; } // warning suppression
    } tfVisitor(text);

    // visit the resources
    pmovieDef->VisitResources(&fontVisitor, GFxMovieDef::ResVisit_Fonts);
    pmovieDef->VisitResources(&tfVisitor, GFxMovieDef::ResVisit_EditTextFields);

    // setup output file
    char buf[1024];
    G_sprintf(buf, 1024, "%s.fnt", name.ToCStr());
    if (ToLowercase)
        G_strlwr(buf, sizeof(buf));
    else if (ToUppercase)
        G_strupr(buf, sizeof(buf));
    GString fullPath = path;
    fullPath += buf;    
    if (!Quiet) printf("Saving list of fonts as '%s'\n", fullPath.ToCStr());

    // write out data in UTF8
    FILE* fout;
#if defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
    fout = NULL;
    fopen_s(&fout, fullPath, "w");
#else
    fout = fopen(fullPath, "w");
#endif // defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
    if (!fout)
    {
        fprintf(stderr, "\nError: Can't open destination file '%s' to write to\n", fullPath.ToCStr());
        return;
    }

    // write-out UTF8 BOM
    fprintf(fout, "%c%c%c", 0xEF, 0xBB, 0xBF);
    for (UInt i=0; i < fonts.GetSize(); i++)
    {
        GString& t = fonts[i];

        if (t.GetLength() > 0)
            fprintf(fout, "%s\n", fonts[i].ToCStr());
    }
    fprintf(fout, "\n\nTextfield default text (font id)\n\n");
    for (UInt i=0; i < text.GetSize(); i++)
    {
        GString& t = text[i];

        if (t.GetLength() > 0)
            fprintf(fout, "%s\n", text[i].ToCStr());
    }

    fclose(fout);
    if (!Quiet) printf("\n");

}


void    GFxDataExporter::WriteDefaultEditTextFieldText(GFxMovieDef* pmovieDef, const char* swfFileName, const GString& path, const GString& name)
{
    if (!Quiet) printf("Looking for dynamic textfields in '%s'\n", swfFileName);

    GArray<GString> text;

    // resource visitor
    struct EditTextFieldVisitor : public GFxMovieDef::ResourceVisitor
    {        
        GArray<GString>& Text;
        bool DynOnly;

        EditTextFieldVisitor(GArray<GString>& tarr, bool dynOnly = false) : Text(tarr), DynOnly(dynOnly) {}

        virtual void Visit(GFxMovieDef*, GFxResource* presource, GFxResourceId, const char*)
        {
            GFxEditTextCharacterDef* dyntxtresource = (GFxEditTextCharacterDef*)presource;

            if (!DynOnly || dyntxtresource->IsReadOnly())
            {

                // TODO: Only add unique text

                if (dyntxtresource->IsHtml())
                {
                    GString tmp;
                    StripHtmlTags(&tmp, dyntxtresource->DefaultText.ToCStr());
                    AddUniqueTextToArray(tmp);
                }
                else
                {
                    AddUniqueTextToArray(dyntxtresource->DefaultText);
                }
            }
        }

        void AddUniqueTextToArray(const GString& txt)
        {
            // find the string in the array
            for (UInt i=0; i < Text.GetSize(); i++)
            {
                if (txt.CompareNoCase(Text[i]) == 0)
                    return;
            }
            Text.PushBack(txt);
        }

        EditTextFieldVisitor& operator=(const EditTextFieldVisitor&) { return *this; } // warning suppression
    } dtfVisitor(text, DefaultDynamicTextOnly);

    // visit the resources
    pmovieDef->VisitResources(&dtfVisitor, GFxMovieDef::ResVisit_EditTextFields);

    // setup output file
    char buf[1024];
    if (DefaultDynamicTextOnly)
        G_sprintf(buf, 1024, "%s.ddt", name.ToCStr());
    else
        G_sprintf(buf, 1024, "%s.det", name.ToCStr());
    if (ToLowercase)
        G_strlwr(buf, sizeof(buf));
    else if (ToUppercase)
        G_strupr(buf, sizeof(buf));
    GString fullPath = path;
    fullPath += buf;    
    if (!Quiet) printf("Saving list of unique default dynamic textfield text as '%s'\n", fullPath.ToCStr());

    // write out data in UTF8
    FILE* fout;
#if defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
    fout = NULL;
    fopen_s(&fout, fullPath, "w");
#else
    fout = fopen(fullPath, "w");
#endif // defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
    if (!fout)
    {
        fprintf(stderr, "\nError: Can't open destination file '%s' to write to\n", fullPath.ToCStr());
        return;
    }

    // write-out UTF8 BOM
    fprintf(fout, "%c%c%c", 0xEF, 0xBB, 0xBF);
    for (UInt i=0; i < text.GetSize(); i++)
    {
        const GString& t = text[i];

        if (t.GetLength() > 0)
            fprintf(fout, "\"%s\"\n", t.ToCStr());
    }

    fclose(fout);

    if (!Quiet) printf("\n");
}

void    GFxDataExporter::WriteListOfFiles(const GString& path, const GString& name)
{
    if (GenFileList)
    {
        GString fullPath;
        if (FileListName.IsEmpty())
        {
            // assemble
            char buf[1024];
            G_sprintf(buf, 1024, "%s.lst", name.ToCStr());
            fullPath = path;
            fullPath += buf;    
        }
        else
            fullPath = FileListName;
        if (!Quiet) printf("Saving list of generated files as '%s'\n", fullPath.ToCStr());

        // write out data in UTF8
        FILE* fout;
#if defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
        fout = NULL;
        fopen_s(&fout, fullPath, "w");
#else
        fout = fopen(fullPath, "w");
#endif // defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
        if (!fout)
        {
            fprintf(stderr, "\nError: Can't open destination file '%s' to write to\n", fullPath.ToCStr());
            return;
        }

        // write-out UTF8 BOM
        //fprintf(fout, "%c%c%c", 0xEF, 0xBB, 0xBF);
        for (UPInt i=0; i < FileList.GetSize(); i++)
        {
            const GString& t = FileList[i];

            if (t.GetLength() > 0)
                fprintf(fout, "%s\n", t.ToCStr());
        }

        fclose(fout);
    }
}

void GFxDataExporter::WriteActions3(GFxMovieDef* pmovieDef, const char* swfFileName, const GString& path)
{
    GUNUSED(pmovieDef);
    if (!Quiet) printf("Exporting AS3 byte-code from '%s'", swfFileName);

    GPtr<GFile> pinFile = *new GSysFile(swfFileName, GFile::Open_Read);
    if (!pinFile || !pinFile->IsValid())
    {
        fprintf(stderr, "\nError: Can't open source file '%s' to read from\n", swfFileName);
        return;
    }

    // load header
    UInt32 header          = pinFile->ReadUInt32();
    pinFile->ReadUInt32(); // fileLength
    bool   compressed      = (header & 255) == 'C';
    if (compressed)
    {
#ifdef GFC_USE_ZLIB
        pinFile = *new GZLibFile(pinFile);
#else
#pragma message ("WARNING: GFxExport may not work properly with GFC_USE_ZLIB undefined")                   
#endif
    }

    if (!pinFile || !pinFile->IsValid())
    {
        fprintf(stderr, "\nError: Can't read from source file '%s'\n", pinFile->GetFilePath());
        return;
    }

    GFxStream in(pinFile, GMemory::GetGlobalHeap(), 0, 0); 
    GFxStream* pin = &in;
    UByte* pbuf = 0;
    UPInt bufSize = 0;

    for (UPInt i = 0, n = TagsActions3.GetSize(); i < n; ++i)
    {
        const GFxTagInfo& tag = TagsActions3[i];
        pin->SetPosition(tag.TagDataOffset);
        
        pin->ReadU32(); // flags
        char* pstr = pin->ReadString(GMemory::GetGlobalHeap());

        char name[256];
        if (!pstr || *pstr == 0)
            G_sprintf(name, sizeof(name), "%s_%d.abc", swfFileName, i);
        else
            G_sprintf(name, sizeof(name), "%s_%s.abc", swfFileName, pstr);
        
        SPInt remainingLen = (tag.TagDataOffset + tag.TagLength) - pin->Tell();
        GASSERT(remainingLen >= 0);
        if (!pbuf)
        {
            pbuf = (UByte*)GALLOC(remainingLen, GStat_Default_Mem);
            bufSize = (UPInt)remainingLen;
        }
        else if (remainingLen > (SPInt)bufSize)
        {
            pbuf = (UByte*)GREALLOC(pbuf, remainingLen, GStat_Default_Mem);
            bufSize = (UPInt)remainingLen;
        }
        pin->ReadToBuffer(pbuf, (UInt)remainingLen);

        GString fname = path;
        fname += name;
        FILE* fout;
#if defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
        fout = NULL;
        fopen_s(&fout, fname, "wb");
#else
        fout = fopen(fname, "w");
#endif // defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
        if (!fout)
        {
            fprintf(stderr, "\nError: Can't open destination file '%s' to write to\n", fname.ToCStr());
            return;
        }

        if (fwrite(pbuf, 1, bufSize, fout) != bufSize)
        {
            fprintf(stderr, "\nError: Can't write to destination file '%s' to write to\n", fname.ToCStr());
        }

        fclose(fout);
        GFREE(pstr);
    }
    GFREE(pbuf);
    if (!Quiet) printf("\n");
/*
    for (UInt curMask = 1; curMask <= mask; curMask <<= 1)
    {
        if (curMask & mask)
        {
            GString fname = path;
            fname += name;
            if (curMask == FSList)
            {
                fname += ".fsl";
                if (!Quiet) printf("Saving list of fscommands to '%s'", fname.ToCStr());
            }
            else
            {
                fname += ".fst";
                if (!Quiet) printf("Saving tree of fscommands to '%s'", fname.ToCStr());
            }

            FILE* fout;
#if defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
            fout = NULL;
            fopen_s(&fout, fname, "w");
#else
            fout = fopen(fname, "w");
#endif // defined(GFC_CC_MSVC) && (GFC_CC_MSVC >= 1400)
            if (!fout)
            {
                fprintf(stderr, "\nError: Can't open destination file '%s' to write to\n", fname.ToCStr());
                return;
            }

            if (curMask == FSTree)
            {
                DumpFsCommandsAsTree(fout, fscommands, stringHolderArray, 0);
            }
            if (curMask == FSList)
            {
                GArray<GString>  cmdList;
                GArray<int>        cmdSortedIdx;
                MakeFsCommandsAsList(fscommands, stringHolderArray, cmdList, cmdSortedIdx);
                for (UPInt i = 0, n = cmdSortedIdx.GetSize(); i < n; ++i)
                {
                    fprintf(fout, "%s\n", cmdList[cmdSortedIdx[i]].ToCStr());
                }
            }

            fclose(fout);
            if (!Quiet) printf("\n");
        }
    }*/
}


static int ParseRescaleFilterType(const char* pfilterName)
{
    if (G_stricmp(pfilterName, "box") == 0)
        return GDXTHelper::FilterBox;
    else if (G_stricmp(pfilterName, "triangle") == 0)
        return GDXTHelper::FilterTriangle;
    else if (G_stricmp(pfilterName, "quadratic") == 0)
        return GDXTHelper::FilterQuadratic;
    else if (G_stricmp(pfilterName, "cubic") == 0)
        return GDXTHelper::FilterBicubic;
    else if (G_stricmp(pfilterName, "catrom") == 0)
        return GDXTHelper::FilterCatrom;
    else if (G_stricmp(pfilterName, "mitchell") == 0)
        return GDXTHelper::FilterMitchell;
    else if (G_stricmp(pfilterName, "gaussian") == 0)
        return GDXTHelper::FilterGaussian;
    else if (G_stricmp(pfilterName, "sinc") == 0)
        return GDXTHelper::FilterSinc;
    else if (G_stricmp(pfilterName, "bessel") == 0)
        return GDXTHelper::FilterBessel;
    else if (G_stricmp(pfilterName, "hanning") == 0)
        return GDXTHelper::FilterHanning;
    else if (G_stricmp(pfilterName, "hamming") == 0)
        return GDXTHelper::FilterHamming;
    else if (G_stricmp(pfilterName, "blackman") == 0)
        return GDXTHelper::FilterBlackman;
    else if (G_stricmp(pfilterName, "kaiser") == 0)
        return GDXTHelper::FilterKaiser;
    return -1;
}

static int ParseMipFilterType(const char* pfilterName)
{
    if (G_stricmp(pfilterName, "box") == 0)
        return GDXTHelper::nvFilterBox;
    else if (G_stricmp(pfilterName, "triangle") == 0)
        return GDXTHelper::nvFilterTriangle;
    else if (G_stricmp(pfilterName, "kaiser") == 0)
        return GDXTHelper::nvFilterKaiser;
    return -1;
}

static UInt GetIntLog2(UInt32 value)
{ 
    // Binary search - decision tree (5 tests, rarely 6)
    return
        ((value <= 1U<<15) ?
        ((value <= 1U<<7) ?
        ((value <= 1U<<3) ?
        ((value <= 1U<<1) ? ((value <= 1U<<0) ? 0 : 1) : ((value <= 1U<<2) ? 2 : 3)) :
        ((value <= 1U<<5) ? ((value <= 1U<<4) ? 4 : 5) : ((value <= 1U<<6) ? 6 : 7))) :
        ((value <= 1U<<11) ?
        ((value <= 1U<<9) ? ((value <= 1U<<8) ? 8 : 9) : ((value <= 1U<<10) ? 10 : 11)) :
        ((value <= 1U<<13) ? ((value <= 1U<<12) ? 12 : 13) : ((value <= 1U<<14) ? 14 : 15)))) :
        ((value <= 1U<<23) ?
        ((value <= 1U<<19) ?
        ((value <= 1U<<17) ? ((value <= 1U<<16) ? 16 : 17) : ((value <= 1U<<18) ? 18 : 19)) :
        ((value <= 1U<<21) ? ((value <= 1U<<20) ? 20 : 21) : ((value <= 1U<<22) ? 22 : 23))) :
        ((value <= 1U<<27) ?
        ((value <= 1U<<25) ? ((value <= 1U<<24) ? 24 : 25) : ((value <= 1U<<26) ? 26 : 27)) :
        ((value <= 1U<<29) ? ((value <= 1U<<28) ? 28 : 29) : ((value <= 1U<<30) ? 30 : 
        ((value <= 1U<<31) ? 31 : 32))))));
}

static UInt32 GetNextPow2(UInt32 value)
{ 
    return (1U<<GetIntLog2(value));
}

void GFxDataExporter::ParseFilename( const char* pfilename )
{
#ifdef GFC_OS_WIN32
    const char* pch = pfilename;
    bool    hasWildcards = 0;
    SPInt   lastDirPos = -1;
    while (*pch && !hasWildcards)
    {
        switch (*pch)
        {
        case '{':
        case '[':
        case '?':
        case '*':
            hasWildcards=1;
            break;
        case '/':
        case '\\':
            lastDirPos=pch-pfilename;
            break;
        }
        pch++;
    }

    if (!hasWildcards)
    {
        // add the single filename
        SrcFileNames.PushBack(pfilename);
    }
    else
    {
        // search the path
        WIN32_FIND_DATAA ffd;
        HANDLE fh = ::FindFirstFile(pfilename, &ffd);
        if (fh!=INVALID_HANDLE_VALUE)
        {
            do
            {
                // skip subdirectories
                if (!(ffd.dwFileAttributes&FILE_ATTRIBUTE_DIRECTORY))
                {
                    // add the file to the list
                    GString fname(pfilename,lastDirPos+1);
                    fname += ffd.cFileName;
                    SrcFileNames.PushBack(fname);
                }
            } while (::FindNextFile(fh,&ffd));
            ::FindClose(fh);
        }
    }
#else
    SrcFileNames.PushBack(pfilename);
#endif
}

int GFxDataExporter::ParseCommandLine(int argc, char* argv[])
{
    bool fontImagesFmtSpecified = false;
    bool gradImagesFmtSpecified = false;

    if (Arguments.ParseCommandLine(argc, argv))
    {
        ShowVersion();
        Arguments.PrintOptionsHelp();
        return 1;
    }

    if (Arguments.GetString("NoDebugPopups"))
    {
#ifdef GFC_OS_WIN32
    SuppressDiagPopupMessages();
#endif
    }
    

    int nfilenames = (int) Arguments.GetListSize("FileNames");
    for (int i = 0; i < nfilenames; i++)
    {
        const char* pfilename = Arguments.GetString("FileNames", i);
        ParseFilename(pfilename);
    }
    ReplaceImages       = Arguments.GetBool("ReplaceImages");
    ImgSubstDir         = Arguments.GetString("ImgSubstDir");
    
    if (!ImgSubstDir.IsEmpty() && ImgSubstDir[ImgSubstDir.GetSize() - 1] != '\\' &&
        ImgSubstDir[ImgSubstDir.GetSize() - 1] != '/')
        ImgSubstDir += "/";

    OutputGfxDir        = Arguments.GetString("OutputGfxDir");
    OutputRootDir       = Arguments.GetString("OutputRootDir");
    Prefix              = Arguments.GetString("Prefix");
    Info                = Arguments.GetBool("Info");
    Quiet               = Arguments.GetBool("Quiet");
    QuietProgress       = Arguments.GetBool("QuietProgress");
    DoCompress          = Arguments.GetBool("DoCompress");
    DoCreateSubDirs     = Arguments.GetBool("DoCreateSubDirs");
    UncompressedDDS     = Arguments.GetBool("UncompressedDDS");
    DXT1Allowed         = Arguments.GetBool("DXT1Allowed");

    if (Arguments.GetBool("DXT1"))
    {
        DXT1Allowed = true;
        printf("-d1 option is deprecated, please use -d1c instead\n");

    }
    if (Arguments.GetBool("DXT1a"))
    {
        DXTn = 1;
        DXT1Allowed = true;
    }
    else if (Arguments.GetBool("DXT5"))
        DXTn = 5;
    else if (Arguments.GetBool("DXT3"))
        DXTn = 3;
    GenMipMapLevels     = Arguments.GetBool("MipMap");
    NoFontMipMaps       = Arguments.GetBool("NoFontMipMaps");

    ToUppercase         = Arguments.GetBool("ToUppercase");
    ToLowercase         = Arguments.GetBool("ToLowercase");
    NoExportNames       = Arguments.GetBool("NoExportNames");
    ShareImages         = Arguments.GetBool("ShareImages");
    JustStripImages     = Arguments.GetBool("JustStripImages");
    ImagesFormat        = Arguments.GetString("ImagesFormat").ToLower();
    SoundsFormat        = Arguments.GetString("SoundsFormat").ToLower();
    if (!SoundsFormat.IsEmpty())
        ExportSounds = true;
    GenFileList         = Arguments.GetBool("GenFileList");

    TextureGlyphNominalSize = Arguments.GetInt("TextureGlyphNominalSize");
    TextureGlyphPadPixels   = Arguments.GetInt("TextureGlyphPadPixels");


    {  // Get Font Texture size 
        const char* pfontTextureSize = Arguments.GetString("FontTextureSize").ToCStr();
        char* endp = 0;
        unsigned long n = strtoul(pfontTextureSize, &endp, 10);
        if (n < GFX_FONT_CACHE_TEXTURE_SIZE_MINIMUM) n = GFX_FONT_CACHE_TEXTURE_SIZE_MINIMUM;
        FontTextureWidth = int(GetNextPow2(UInt32(n)));
        if (FontTextureWidth != int(n))
        {
            fprintf(stderr, "Warning: Texture width should be a power of 2. Setting to %d\n", FontTextureWidth);
        }
        if (*endp == 0)
            FontTextureHeight = FontTextureWidth;
        else if (*endp == 'x' || *endp == 'X' || *endp == '*' || *endp == '-' || *endp == ',')
        {
            ++endp;
            n = strtoul(endp, &endp, 10);
            if (n < GFX_FONT_CACHE_TEXTURE_SIZE_MINIMUM) n = GFX_FONT_CACHE_TEXTURE_SIZE_MINIMUM;
            if (*endp == 0)
            {
                FontTextureHeight = int(GetNextPow2(UInt32(n)));
                if (FontTextureHeight != int(n))
                {
                    fprintf(stderr, "Warning: Texture height should be a power of 2. Setting to %d\n", FontTextureHeight);
                }
            }
            else
                FontTextureHeight = FontTextureWidth;
        }
        if (FontTextureWidth > GFX_MAX_TEXTURE_DIMENSION)
        {
            FontTextureWidth = GFX_MAX_TEXTURE_DIMENSION;
            fprintf(stderr, "Warning: Font texture width is too big. Resetting to %d\n", FontTextureWidth);
        }
        if (FontTextureHeight > GFX_MAX_TEXTURE_DIMENSION)
        {
            FontTextureHeight = GFX_MAX_TEXTURE_DIMENSION;
            fprintf(stderr, "Warning: Font texture height is too big. Resetting to %d\n", FontTextureHeight);
        }
    }

    if (Arguments.HasValue("FontImagesFormat"))
    {
        GString fontImagesFormatStr = Arguments.GetString("FontImagesFormat").ToLower();
        if (fontImagesFormatStr == "tga" || fontImagesFormatStr == "tga8")
        {
            FontImagesFormat = GFxFileConstants::File_TGA;
            FontImagesBits = 8;
        }
        else if (fontImagesFormatStr == "tga24")
        {
            FontImagesFormat = GFxFileConstants::File_TGA;
            FontImagesBits = 24;
        }
        else if (fontImagesFormatStr == "tga32")
        {
            FontImagesFormat = GFxFileConstants::File_TGA;
            FontImagesBits = 32;
        }
        else if (fontImagesFormatStr == "dds" || fontImagesFormatStr == "dds8")
        {
            FontImagesFormat = GFxFileConstants::File_DDS;
            FontImagesBits = 8;
        }
#ifdef GFC_TIFF_SUPPORT
        else if (fontImagesFormatStr == "tiff")
        {
            FontImagesFormat = GFxFileConstants::File_TIFF;
            FontImagesBits = 8;
        }
#endif // GFC_TIFF_SUPPORT
        else
        {
            fprintf(stderr, "Unknown font image format: %s. Using default TGA8 format instead...\n",
                fontImagesFormatStr.ToCStr());
        }
        fontImagesFmtSpecified = true;
    }

    if (GetImageFormatId() == GFxFileConstants::File_Unknown)
    {
        fprintf(stderr, "Unknown image format: %s. Using default TGA format instead...\n",
        ImagesFormat.ToCStr());
        ImagesFormat = "TGA";
    }


    ExportDefaultEditText = Arguments.GetBool("ExportDefaultEditText");
    if (Arguments.GetBool("DefaultDynamicTextOnly"))
    {
        ExportDefaultEditText = true;
        DefaultDynamicTextOnly = true;
    }

    if (Arguments.GetBool("FsCommandsAsTree"))
    {
        ExportFsCommands = true;
        FsCommandsAsTree = true;
    }
    else if (Arguments.GetBool("FsCommandsAsList"))
    {
        ExportFsCommands = true;
        FsCommandsAsList = true;
    }

    FsCommandsParams        = Arguments.GetBool("FsCommandsParams");
    ExportFonts             = Arguments.GetBool("ExportFonts");
    ExportFontList          = Arguments.GetBool("ExportFontList");
    GlyphsStripped          = Arguments.GetBool("GlyphsStripped");
    UseSeparateFontTextures = Arguments.GetBool("UseSeparateFontTextures");
    CompactFonts            = Arguments.GetBool("CompactFonts");
    FontNormalizedSize      = Arguments.GetInt("FontNormalizedSize");
    FontMergeEdges          = Arguments.GetBool("FontMergeEdges");

    ExportAS3code           = Arguments.GetBool("ExportAS3code");

    if (ExportFonts && CompactFonts)
    {
        fprintf(stderr, "Error: Compact Fonts can not be exported.\n");
        ExportFonts = false;
    }
    if (GlyphsStripped && CompactFonts)
    {
        fprintf(stderr, "Error:  strip_font_shapes is not compatible with Compact Fonts \n");
        GlyphsStripped = false;
    }

    ExportGradients         = Arguments.GetBool("ExportGradients");
    if (Arguments.HasValue("GradientSize"))
    {
        UInt sz = Arguments.GetInt("GradientSize");
        GradientSize = UInt(GetNextPow2(UInt32(sz)));

        if (GradientSize != sz)
        {
            fprintf(stderr, "Warning: Gradients' size should be a power of 2. Setting to %d\n", GradientSize);
        }
        if (GradientSize > GFX_MAX_TEXTURE_DIMENSION)
        {
            GradientSize = GFX_MAX_TEXTURE_DIMENSION;
            fprintf(stderr, "Warning: Gradient texture dimensions are too big. Resetting to %d\n", GradientSize);
        }
    }

    if (Arguments.HasValue("GradientImagesFormat"))
    {
        GString gradImagesFormatStr = Arguments.GetString("GradientImagesFormat").ToLower();
        if (gradImagesFormatStr == "tga" || gradImagesFormatStr == "tga32")
        {
            GradientImagesFormat = GFxFileConstants::File_TGA;
            GradientImagesBits = 32;
        }
        else if (gradImagesFormatStr == "dds32")
        {
            GradientImagesFormat = GFxFileConstants::File_DDS;
            GradientImagesBits = 32;
        }
        else if (gradImagesFormatStr == "dds")
        {
            GradientImagesFormat = GFxFileConstants::File_DDS;
            GradientImagesBits = 0;
        }
#ifdef GFC_TIFF_SUPPORT
        else if (gradImagesFormatStr == "tiff")
        {
            GradientImagesFormat = GFxFileConstants::File_TIFF;
            GradientImagesBits = 32;
        }
#endif // GFC_TIFF_SUPPORT
        else
        {
            fprintf(stderr, "Unknown gradient image format: %s. Using default TGA format instead...\n",
                gradImagesFormatStr.ToCStr());
        }
        gradImagesFmtSpecified = true;
    }

    if (!fontImagesFmtSpecified)
    {
        if (GetImageFormatId() == GFxFileConstants::File_TGA)
        {
            FontImagesFormat = GFxFileConstants::File_TGA;
            FontImagesBits = 8;
        }
        else if (GetImageFormatId() == GFxFileConstants::File_DDS)
        {
            FontImagesFormat = GFxFileConstants::File_DDS;
            FontImagesBits = 8;
        }
    }
    if (!gradImagesFmtSpecified)
    {
        if (GetImageFormatId() == GFxFileConstants::File_TGA)
        {
            GradientImagesFormat = GFxFileConstants::File_TGA;
            GradientImagesBits = 32;
        }
        else if (GetImageFormatId() == GFxFileConstants::File_DDS)
        {
            GradientImagesFormat = GFxFileConstants::File_DDS;
            GradientImagesBits = 32;
        }
    }

    PackImages = Arguments.GetBool("PackImages");
    PackImageSize = Arguments.GetInt("PackImageSize");    

    const char* resizeName = Arguments.GetString("PackTextureResize", 0).ToCStr();
    if (G_stricmp(resizeName, "no") == 0)
        PackImageResize = GFxImagePackParams::PackSize_1;
    else if (G_stricmp(resizeName, "mult4") == 0)
        PackImageResize = GFxImagePackParams::PackSize_4;
    else 
        PackImageResize = GFxImagePackParams::PackSize_PowerOf2;

	if (Arguments.GetBool("PadTextures"))
	{
		PackImages = true;
		PackImageSize = 2;
	}


    if (Arguments.GetBool("quick"))
        Quality = GDXTHelper::QualityFastest;
    else if (Arguments.GetBool("quality_normal"))
        Quality = GDXTHelper::QualityNormal;
    else if (Arguments.GetBool("quality_production"))
        Quality = GDXTHelper::QualityProduction;
    else if (Arguments.GetBool("quality_highest"))
        Quality = GDXTHelper::QualityHighest;

    int listSize = (int) Arguments.GetListSize("Rescale");
    if (listSize > 0)
    {
        
        const char* prescaleName = Arguments.GetString("Rescale", 0).ToCStr();
        if (G_stricmp(prescaleName, "nearest") == 0)
            Rescale = GDXTHelper::RescaleNearestPower2;
        else if (G_stricmp(prescaleName, "hi") == 0)
            Rescale = GDXTHelper::RescaleBiggestPower2;
        else if (G_stricmp(prescaleName, "low") == 0)
            Rescale = GDXTHelper::RescaleSmallestPower2;
        else if (G_stricmp(prescaleName, "nextlow") == 0)
            Rescale = GDXTHelper::RescaleNextSmallestPower2;
        else if (G_stricmp(prescaleName, "mult4") == 0)
        {
            Rescale = GDXTHelper::RescalePreScale;
        }
        else
        {
            fprintf(stderr, "Error: Invalid rescale mode is specified: '%s'\n", prescaleName);
        }
        
        if ( listSize > 1)
        {
            const char* pfilter = Arguments.GetString("Rescale", 1).ToCStr();
            int f = ParseRescaleFilterType(pfilter);
            if (f >= 0)
                RescaleFilter = (GDXTHelper::RescaleFilterTypes)f;
            else //could be filename
            {
                const char* pstr = strrchr(pfilter, '.');
                if (pstr && GString::CompareNoCase(pstr, ".swf") == 0)
                    ParseFilename(pfilter);
                else
                    fprintf(stderr, "Error: Invalid rescale filtering is specified: '%s'\n", Arguments.GetString("Rescale", 1).ToCStr());   
            }
        }
        for (int i = 2; i < listSize;i++) //consider everything else filename
            ParseFilename(Arguments.GetString("Rescale", i).ToCStr());
    }

    int f = ParseMipFilterType(Arguments.GetString("MipFilter").ToCStr());
    if (f >= 0)
        MipFilter = (GDXTHelper::MipFilterTypes)f;
    else
        fprintf(stderr, "Error: Invalid mipmap filtering is specified: '%s'\n", Arguments.GetString("MipMap").ToCStr());

    if ( Arguments.GetListSize("LoadPlugin") > 0)
    {
        PluginHandler.LoadPluginLibrary(Arguments.GetString("LoadPlugin", 0).ToCStr());
        for(UInt i = 1; i < Arguments.GetListSize("LoadPlugin"); i++ )
            PluginHandler.ParseCommandlineArg(Arguments.GetString("LoadPlugin", i).ToCStr());
    }
    return 1;
}

void              GFxDataExporter::AddImageExporter(int imgFormatId, GFxImageExporter* pimgExp)
{
    ImageExporters.Set(imgFormatId, pimgExp);
}

GFxImageExporter* GFxDataExporter::GetImageExporter(int imgFormatId)
{
    GFxImageExporter* ptr = 0;
    ImageExporters.Get(imgFormatId, &ptr);
    return ptr;
}

#ifndef  GFC_NO_SOUND

void              GFxDataExporter::SetSoundExporter(GFxSoundExporter* exporter)
{
    pSoundExporter.Reset(exporter);
    if (exporter)
        Loader.SetAudio(GPtr<GFxAudio>(*new GFxAudio(NULL)));
    else
        Loader.SetAudio(NULL);
}
GFxSoundExporter* GFxDataExporter::GetSoundExporter()
{
    return pSoundExporter.GetPtr();
}
#endif

void GFxDataExporter::ShowVersion()
{
    printf("GFxExport v%d.%2.2d for SDK v%d.%d.%d, (c) 2006-2011 Scaleform Corporation\n",
        (GFX_EXPORT_VERSION>>8), (GFX_EXPORT_VERSION&0xFF),
        GFC_FX_MAJOR_VERSION, GFC_FX_MINOR_VERSION, GFC_FX_BUILD_VERSION);
    printf("This program uses NVIDIA Texture Tools 2, (c) 2007 NVIDIA Corporation,\n");
#ifdef GFC_TIFF_SUPPORT
    printf("TIFF Image exporter extension, (c) 2008 Crytek\n");
#endif // GFC_TIFF_SUPPORT
}

void GFxDataExporter::ShowHelpScreen()
{
    ShowVersion();
    Arguments.PrintOptionsHelp();
    PluginHandler.PrintUsage();
}



