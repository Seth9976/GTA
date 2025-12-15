#include "app.h"
#include "exporter.h"

#include "animation/AnimManager.h"
#include "audio/audiogeometry.h"
#include "audio/northaudioengine.h"
#include "camera/system/CameraManager.h"
#include "camera/viewports/ViewportManager.h"
#include "control/gamelogic.h"
#include "Core/game.h"								// CGame::Shutdown()
#include "debug/blockview.h"
#include "diag/restservice.h"
#include "fwscene/stores/blendshapestore.h"
#include "fwscene/stores/expressionsdictionarystore.h"
#include "fwscene/stores/framefilterdictionarystore.h"
#include "fwscene/stores/mapdatastore.h"
#include "fwscene/stores/maptypesstore.h"
#include "fwscene/stores/networkdefstore.h"
//#include "fwscene/stores/physicsstore.h"
#include "fwscene/stores/posematcherstore.h"
#include "fwscene/stores/staticboundsstore.h"
#include "fwsys/metadatastore.h"
#include "fwsys/game.h"
#include "game/clock.h"
#include "game/ModelIndices.h"
#include "game/Performance.h"
#include "grprofile/timebars.h"
#include "modelinfo/PedModelInfo.h"
#include "modelinfo/VehicleModelInfoVariation.h"
#include "network/Live/livemanager.h"
#include "objects/object.h"
#include "objects/objectpopulationNY.h"
#include "objects/ProcObjects.h"
#include "pathserver/PathServer.h"
//#include "Peds/Horse/horseTune.h"
#include "peds/ped.h"
#include "peds/pedpopulation.h"
#include "peds/popcycle.h"
#include "peds/popzones.h"
#include "physics/physics.h"
#include "renderer/MeshBlendManager.h"
#include "renderer/occlusion.h"
#include "renderer/PostScan.h"
#include "renderer/water.h"
#include "renderer/ZoneCull.h"
#include "scene/entities/compEntity.h"
#include "scene/ExtraContent.h"
#include "scene/ExtraMetadataMgr.h"
#include "scene/FocusEntity.h"
#include "scene/portals/portal.h"
#include "scene/scene.h"
#include "scene/world/GameWorld.h"
#include "scene/worldpoints.h"
#include "script/script_hud.h"
#include "scene/loader/mapFileMgr.h"
#include "streaming/CacheLoader.h"
#include "streaming/populationstreaming.h"
#include "streaming/streaming.h"
#include "streaming/streamingdebuggraph.h"
#include "streaming/streamingrequestlist.h"
#include "Task/Default/Patrol/PatrolRoutes.h"
#include "Task/Scenario/ScenarioManager.h"
#include "timecycle/TimeCycle.h"
#include "timecycle/TimeCycleConfig.h"
#include "vehicleAi/Junctions.h"
#include "vehicleAi/pathfind.h"
#include "vehicles/Metadata/VehicleMetadataManager.h"
#include "vehicles/train.h"
#include "vehicles/VehicleFactory.h"
#include "vehicles/vehiclepopulation.h"
#include "vfx/Misc/LODLightManager.h"
#include "vfx/ptfx/ptfxmanager.h"
#include "vfx/visualeffects.h"
#include "ai/ambient/AmbientModelSetManager.h"
#include "frontend/Scaleform/ScaleFormStore.h"
#include "script\streamedscripts.h"

#include "ToolScene.h"

//-----------------------------------------------------------------------------

class CTimeCycleWrapper
{
public:
	static void Init(unsigned initMode)
	{
		g_timeCycle.Init(initMode);
	}
};

//-----------------------------------------------------------------

class CGtaInterface : public fwGameInterface
{
public:
	virtual void RegisterStreamingModules();
};

void CGtaInterface::RegisterStreamingModules()
{
	// TODO: Continue to find out exactly which ones of these we need:
	g_PoseMatcherStore.RegisterStreamingModule(); 
	g_ClipDictionaryStore.RegisterStreamingModule();
	g_ExpressionDictionaryStore.RegisterStreamingModule();
	//g_PhysicsStore.RegisterStreamingModule();
	g_ScaleformStore.RegisterStreamingModule();
	g_StaticBoundsStore.RegisterStreamingModule();
	g_NetworkDefStore.RegisterStreamingModule();
	ptfxManager::GetAssetStore().RegisterStreamingModule();
	g_FrameFilterDictionaryStore.RegisterStreamingModule();

	CModelInfo::RegisterStreamingModule();
	CPathFind::RegisterStreamingModule();
	CPathServer::RegisterStreamingModule();
	//audGeometry::RegisterStreamingModule();

	g_StreamedScripts.RegisterStreamingModule();
}

//-----------------------------------------------------------------

// TODO: Move this to a location shared with the nav mesh generator.
//       Also, potentially make data driven.
void RequestDefaultIplGroups()
{
	char * pIplNames[] =
	{
		"jetsteal1",
		"cargoship",
		"pcargoship",
		"bnkheist_apt_norm",
		"prologue01",
		"prologue02",
		"prologue03",
		"prologue04",
		"prologue05",
		"prologue06",
		"prologuerd",
		"CJ_IOABoat",
		"trailerpark_ipl_group1",
		0
	};

	int c=0;
	char * pName = pIplNames[c];
	while(pName)
	{
		strLocalIndex index = INSTANCE_STORE.FindSlot(pName);
		if(index != -1)
		{
			INSTANCE_STORE.RequestGroup(index, atStringHash(pName));
		}

		c++;
		pName = pIplNames[c];
	}
}


bool CLevelProcessToolGameInterfaceGta::InitGame()
{
	if(!CSystem::Init("RoadPathsGenerator"))
	{
		return false;
	}

	// The following part was adapted from CGame::PreLoadingScreensInit():

	fwGame::InitClass(rage_new CGtaInterface);
	INIT_DATAFILEMGR;
	fwGame::Init();

	CStreaming::Init(INIT_CORE);
	CMapFileMgr::Init(INIT_CORE);
	// Load the startup files - the RPFs we need right away.
	DATAFILEMGR.Load("platformcrc:/data/startup");
	// Make their contents available to the streaming system.
	CFileLoader::AddAllRpfFiles(true);

	// Start up our REST services (and web server)
#if __BANK
	REST.Init();
#endif

	CFileLoader::InitClass();

	if(ASSET.Exists("commoncrc:/data/contentpatch.xml", NULL))
	{
		DATAFILEMGR.Load("commoncrc:/data/contentpatch");
	}

	if(ASSET.Exists("update:/content.xml", NULL))
	{
		DATAFILEMGR.Load("update:/content");
	}

	DATAFILEMGR.Load("platformcrc:/data/default");

	AssertVerify(CLiveManager::Init(INIT_CORE));

	//	CGenericGameStorage::Init(INIT_CORE);

	CStreaming::LoadStreamingMetaFile();
	CStreaming::RegisterStreamingFiles();
	DATAFILEMGR.SnapshotFiles();

	CMessages::Init();

	CExtraContentWrapper::Init(INIT_CORE);
	CExtraMetadataMgr::ClassInit(INIT_CORE);

	//CGame::Init();
	CLODLightManager::Init(INIT_CORE);
	//---

	CScaleformMgr::Init(INIT_CORE);

	printf("Entering LEVEL LOAD!\n");

	InitForExport();
	InitLevelForExport(CGameLogic::GetRequestedLevelIndex());

	printf("Exiting LEVEL LOAD!\n");

	//---

	//CGame::InitSession(CGameLogic::GetRequestedLevelIndex(), false);

	CFileMgr::SetupDevicesAfterInit();

	return true;
}


void CLevelProcessToolGameInterfaceGta::ShutdownGame()
{
	// TODO: Fix this, if it matters - most likely doesn't shut down cleanly now,
	// as this doesn't match what we do during initialization.

	CExtraContentWrapper::Shutdown(SHUTDOWN_CORE);

	CGame::Shutdown();
	CSystem::Shutdown();
}


void CLevelProcessToolGameInterfaceGta::Update1()
{
	PF_FRAMEINIT_TIMEBARS(0);

	CSystem::BeginUpdate();

	gVpMan.PushViewport(gVpMan.GetGameViewport());

#if __BANK
	CGameWorld::AllowDelete(true);
#endif

	// Not sure - do we need the gPopStreaming update?
	//	gPopStreaming.Update();

	CVehicleVariationInstance::ProcessStreamRequests();

	CStreaming::Update();
	CToolScene::Update();

	CObjectPopulationNY::Process();
}


void CLevelProcessToolGameInterfaceGta::Update2()
{
	// Not sure /FF
	//CScriptHud::bDisplayLoadingThisFrame = false;

	// This should be AFTER scripts and AFTER objects are moved
	gVpMan.Process();

	// Not sure if needed:
	//	camManager::Update();

	gVpMan.PopViewport();
	CRenderer::ClearRenderLists();
	gPostScan.Reset();

	CSystem::EndUpdate();
}

void CLevelProcessToolGameInterfaceGta::InitForExport()
{	
	AutoIdInit();

	RegisterGameSkeletonFunctions();

	strCacheLoader::Disable();

	CGame::CreateFactories();

	// Create the class which decides which attributes to bake into exported navmeshes
//	fwExportCollisionBaseTool::SetProjectSpecificDataFilter(rage_new CNavMeshMaterialInterfaceGta());

	// Not sure if we should do this here directly, or let it happen through
	// CVisualEffects::Init() - the latter does a lot of other initialization
	// of graphics systems we probably don't need for navigation data, though.
	g_visualSettings.LoadAll();

	// Horse simulation tuning
	//hrsSimTuneMgrSingleton::Instantiate();

	m_GameSkeleton.Init(INIT_CORE);
}


void CLevelProcessToolGameInterfaceGta::InitLevelForExport(int level)
{
	// Initialise DLC system
	CExtraContentWrapper::Init(INIT_CORE);

	EXTRACONTENT.ExecuteTitleUpdateDataPatch(CCS_TITLE_UPDATE_STARTUP, true); 

	m_GameSkeleton.Init(INIT_BEFORE_MAP_LOADED);

	// These are necessary now for the new configuration system to work, otherwise
	// there appears to be some problem when exporting vehicle data.
#if ENABLE_BLENDSHAPES
	g_BlendShapeStore.FinalizeSize();
#endif //ENABLE_BLENDSHAPES
	g_ExpressionDictionaryStore.FinalizeSize();

	{
		CScene::LoadMap(level);
		CModelIndex::MatchAllModelStrings();
	}

	m_GameSkeleton.Init(INIT_AFTER_MAP_LOADED);

	// This part was adapted from InitSession() and InitLevelAfterLoadingFromMemoryCard():

	m_GameSkeleton.Init(INIT_SESSION);

	CGameLogic::SetCurrentLevelIndex(level);

	// In the regular game code, the player would have been created
	// at around this time. In this tool, we just set this "fake" position that will
	// be used when the player doesn't exist.
	Vector3 playerPos;
	playerPos.Zero();

	// Actually, the player position generally gets set according to the
	// GET_PLAYER_START_POS() function in script, which we don't currently
	// run in this tool. If this position really matters (perhaps mostly
	// for comparisons with the old way), we may need a better solution. /FF
	playerPos.Set(-1.47f, 75.30f, 6.35f);	// testbed

	CGameWorld::SetPlayerFallbackPos(playerPos);

	CFocusEntityMgr::GetMgr().SetPosAndVel(playerPos, VEC3_ZERO);

#if __BANK
	CVehicleFactory::UpdateCarList();
#endif
}

//-----------------------------------------------------------------------------

#define REGISTER_INIT_CALL(func, name)                             m_GameSkeleton.RegisterInitSystem(func, name)
#define REGISTER_SHUTDOWN_CALL(func, name)                         m_GameSkeleton.RegisterShutdownSystem(func, name)
#define REGISTER_UPDATE_CALL(func, name)                           m_GameSkeleton.RegisterUpdateSystem(func, name)
#define REGISTER_UPDATE_CALL_TIMED(func, name)                     m_GameSkeleton.RegisterUpdateSystem(func, name, true)
#define REGISTER_UPDATE_CALL_TIMED_BUDGETTED(func, name, budget)   m_GameSkeleton.RegisterUpdateSystem(func, name, true, budget)
#define PUSH_UPDATE_GROUP(name)                                    m_GameSkeleton.PushUpdateGroup(name, true)
#define PUSH_UPDATE_GROUP_BUDGETTED(name, budget)                  m_GameSkeleton.PushUpdateGroup(name, true, budget)
#define POP_UPDATE_GROUP()                                         m_GameSkeleton.PopUpdateGroup()
#define SET_INIT_TYPE(type)                                        m_GameSkeleton.SetCurrentInitType(type)
#define SET_SHUTDOWN_TYPE(type)                                    m_GameSkeleton.SetCurrentShutdownType(type)
#define SET_UPDATE_TYPE(type)                                      m_GameSkeleton.SetCurrentUpdateType(type)
#define SET_CURRENT_DEPENDENCY_LEVEL(level)                        m_GameSkeleton.SetCurrentDependencyLevel(level)

const unsigned MAP_LOADED_DEPENDENCY_LEVEL_1 = 1;
const unsigned MAP_LOADED_DEPENDENCY_LEVEL_2 = 2;
const unsigned MAP_LOADED_DEPENDENCY_LEVEL_3 = 3;
const unsigned MAP_LOADED_DEPENDENCY_LEVEL_4 = 4;
const unsigned MAP_LOADED_DEPENDENCY_LEVEL_5 = 5;
const unsigned MAP_LOADED_DEPENDENCY_LEVEL_6 = 6;
const unsigned MAP_LOADED_DEPENDENCY_LEVEL_7 = 7;
const unsigned MAP_LOADED_DEPENDENCY_LEVEL_8 = 8;

void CLevelProcessToolGameInterfaceGta::RegisterGameSkeletonFunctions()
{
	RegisterCoreInitFunctions();

	RegisterBeforeMapLoadedInitFunctions();
	RegisterAfterMapLoadedInitFunctions();

	RegisterSessionInitFunctions();
}

void CLevelProcessToolGameInterfaceGta::RegisterCoreInitFunctions()
{
	// Register all functions for calling at the start of the game
	SET_INIT_TYPE(INIT_CORE);

	SET_CURRENT_DEPENDENCY_LEVEL(MAP_LOADED_DEPENDENCY_LEVEL_1);
	{
//		REGISTER_INIT_CALL(CStreaming::Init,                     "CStreaming");
		REGISTER_INIT_CALL(CShaderLib::InitTxd,					 "CShaderLib");
		REGISTER_INIT_CALL(CGtaAnimManager::Init,                "CGtaAnimManager");
		REGISTER_INIT_CALL(fwClipSetManager::Init,				 "fwClipSetManager");
		REGISTER_INIT_CALL(audNorthAudioEngine::Init,            "audNorthAudioEngine");
		REGISTER_INIT_CALL(CClock::Init,                         "CClock");
		REGISTER_INIT_CALL(CCullZones::Init,                     "CCullZones");
		REGISTER_INIT_CALL(CExpensiveProcessDistributer::Init,   "CExpensiveProcessDistributer");	// Used through CVehicleFactory::Create() for some vehicle AI stuff, may be possible to avoid.
		REGISTER_INIT_CALL(CGameLogic::Init,                     "CGameLogic");						// This handles parsing of -level, so it's probably needed.

#if __BANK
		REGISTER_INIT_CALL(CStreamGraph::Init,					 "CStreamGraph");
#endif

		REGISTER_INIT_CALL(CObjectPopulationNY::Init,            "CObjectPopulationNY");
		REGISTER_INIT_CALL(COcclusion::Init,                     "COcclusion");
		REGISTER_INIT_CALL(CPopulationStreamingWrapper::Init,    "CPopulationStreamingWrapper");
		//REGISTER_INIT_CALL(CRenderer::Init,                      "CRenderer");	

		REGISTER_INIT_CALL(CTrain::Init,                         "CTrain");

		REGISTER_INIT_CALL(CTaskClassInfoManager::Init,          "CTaskClassInfoManager");
//		REGISTER_INIT_CALL(CExtraContentWrapper::Init,			"CExtraContentWrapper");
//		REGISTER_INIT_CALL(CExtraMetadataMgr::ClassInit,		"CExtraMetadataMgr");
	}

	SET_CURRENT_DEPENDENCY_LEVEL(MAP_LOADED_DEPENDENCY_LEVEL_2);
	{
		REGISTER_INIT_CALL(CToolScene::Init,  "CScene");             // dependent on CreateFactories(), CStreaming::Init(), CRenderer::Init()
		REGISTER_INIT_CALL(CVisualEffects::Init, "CVisualEffects");     // dependent on some rendering setup (not exactly sure what)

		// Added for nav tool, I believe the game does this through CVisualEffects::Init().
		//REGISTER_INIT_CALL(CTimeCycleWrapper::Init, "CTimeCycleWrapper");

		REGISTER_INIT_CALL(CGame::ViewportSystemInit,   "ViewportSystemInit"); // dependent on CScene::Init()

		REGISTER_INIT_CALL(CLODLightManager::Init,			"CLODLightManager");
		//REGISTER_INIT_CALL(CLODLights::Init,				"CLODLights");
		REGISTER_INIT_CALL(MeshBlendManager::Init,	"MeshBlendManager");             // dependent on CreateFactories(), CStreaming::Init(), CRenderer::Init()
	}

	SET_CURRENT_DEPENDENCY_LEVEL(MAP_LOADED_DEPENDENCY_LEVEL_3);
	{
		REGISTER_INIT_CALL(camManager::Init,     "camManager"); // dependent on CScene::Init() and ViewportSystemInit()
		REGISTER_INIT_CALL(CDebug::Init,         "CDebug");		// dependant on Cscene:Init()
		REGISTER_INIT_CALL(fwMetaDataStore::Init, "fwMetaDataStore");
	}
}

void CLevelProcessToolGameInterfaceGta::RegisterBeforeMapLoadedInitFunctions()
{
	SET_INIT_TYPE(INIT_BEFORE_MAP_LOADED);

	SET_CURRENT_DEPENDENCY_LEVEL(MAP_LOADED_DEPENDENCY_LEVEL_1);
	{
#if !__FINAL
		REGISTER_INIT_CALL(CBlockView::Init,          "CBlockView");
#endif
		// This vehicle data must be set up before we parse vehicles.ide in LoadMap
		REGISTER_INIT_CALL(CGtaAnimManager::Init,     "CGtaAnimManager");
		REGISTER_INIT_CALL(CGameWorld::Init,          "CGameWorld");
		REGISTER_INIT_CALL(CHandlingDataMgr::Init,    "CHandlingDataMgr");
		REGISTER_INIT_CALL(CInstanceStoreWrapper::Init,    "CInstanceStoreWrapper");
		REGISTER_INIT_CALL(CMapTypesStoreWrapper::Init,   "fwMapTypesStore");
		REGISTER_INIT_CALL(CModelInfo::Init,          "CModelInfo");
		REGISTER_INIT_CALL(CPatrolRoutes::Init,       "CPatrolRoutes");
		REGISTER_INIT_CALL(CPopZones::Init,           "CPopZones");
		REGISTER_INIT_CALL(CPhysics::Init,            "CPhysics");
		REGISTER_INIT_CALL(CTrain::Init,              "CTrain");
		REGISTER_INIT_CALL(Water::Init,               "Water");
		REGISTER_INIT_CALL(COcclusion::Init,          "COcclusion");
		REGISTER_INIT_CALL(fwClipSetManager::Init,	  "fwClipSetManager");
		REGISTER_INIT_CALL(CAmbientModelSetManager::InitClass, "CAmbientModelSetManager");
		REGISTER_INIT_CALL(CVehicleMetadataMgr::Init, "CVehicleMetadataMgr");
		REGISTER_INIT_CALL(CScenarioManager::Init,    "CScenarioManager");
	}
}

void CLevelProcessToolGameInterfaceGta::RegisterAfterMapLoadedInitFunctions()
{
	SET_INIT_TYPE(INIT_AFTER_MAP_LOADED);

	SET_CURRENT_DEPENDENCY_LEVEL(MAP_LOADED_DEPENDENCY_LEVEL_1);
	{
		REGISTER_INIT_CALL(audNorthAudioEngine::Init,         "audNorthAudioEngine");

		REGISTER_INIT_CALL(CClock::Init,                      "CClock");
		REGISTER_INIT_CALL(CHandlingDataMgr::Init,			  "CHandlingDataMgr");
		REGISTER_INIT_CALL(Water::Init,						  "Water");
		REGISTER_INIT_CALL(fwClipSetManager::Init,			  "fwClipSetManager");
		REGISTER_INIT_CALL(fwAnimDirector::InitStatic,    		  "fwAnimDirector");
		REGISTER_INIT_CALL(MeshBlendManager::Init,			  "MeshBlendManager");

//		if(!PARAM_buildpaths.Get())
			REGISTER_INIT_CALL(CPortal::Init, "CPortal");
	}

	SET_CURRENT_DEPENDENCY_LEVEL(MAP_LOADED_DEPENDENCY_LEVEL_2);
	{
		// CTimeCycleWrapper was added to the tool only, the game does it through CVisualEffects::Init().
		REGISTER_INIT_CALL(CTimeCycleWrapper::Init, "CTimeCycleWrapper");

		REGISTER_INIT_CALL(CVehicleModelInfo::InitClass,      "CVehicleModelInfo");
	}
}

void CLevelProcessToolGameInterfaceGta::RegisterSessionInitFunctions()
{
	SET_INIT_TYPE(INIT_SESSION);

	SET_CURRENT_DEPENDENCY_LEVEL(MAP_LOADED_DEPENDENCY_LEVEL_1);
	{
		REGISTER_INIT_CALL(CStreaming::Init,                  "CStreaming"); // streaming has to be done first since lots of systems depend on it
	}

	SET_CURRENT_DEPENDENCY_LEVEL(MAP_LOADED_DEPENDENCY_LEVEL_2);
	{
		REGISTER_INIT_CALL(fwClipSetManager::Init,			  "fwClipSetManager");
		REGISTER_INIT_CALL(fwAnimDirector::InitStatic,        "fwAnimDirector");
		REGISTER_INIT_CALL(camManager::Init,                  "camManager");
		REGISTER_INIT_CALL(CGameLogic::Init,                  "CGameLogic");
		REGISTER_INIT_CALL(CGameWorld::Init,                  "CGameWorld");
		REGISTER_INIT_CALL(CJunctions::Init,                  "CJunctions");
		REGISTER_INIT_CALL(CObjectPopulationNY::Init,         "CObjectPopulationNY");
		REGISTER_INIT_CALL(CPathFindWrapper::Init,            "CPathFind");
		REGISTER_INIT_CALL(CPed::Init,                        "CPed");
		REGISTER_INIT_CALL(CPedModelInfo::InitClass,		  "CPedModelInfo");
		REGISTER_INIT_CALL(CPedPopulation::Init,              "CPedPopulation");
		REGISTER_INIT_CALL(CPerformance::Init,                "CPerformance");
		REGISTER_INIT_CALL(CPhysics::Init,                    "CPhysics");
		//REGISTER_INIT_CALL(fwPhysicsStoreWrapper::Init,       "CPhysicsStore");
		REGISTER_INIT_CALL(CPopCycle::Init,                   "CPopCycle");
		REGISTER_INIT_CALL(CProcObjectManWrapper::Init,       "CProcObjectMan");

		REGISTER_INIT_CALL(CStreamingRequestList::Init,		  "CStreamingRequestList");
		REGISTER_INIT_CALL(CTextFileWrapper::Load,            "CTextFile");

		REGISTER_INIT_CALL(CTrain::Init,                      "CTrain");
		REGISTER_INIT_CALL(CVehiclePopulation::Init,          "CVehiclePopulation");
		// Added for nav tool, the game does it through CVisualEffects::Init():
		REGISTER_INIT_CALL(CTimeCycleWrapper::Init,           "CTimeCycleWrapper");
		REGISTER_INIT_CALL(CWorldPoints::Init,                "CWorldPoints");
		REGISTER_INIT_CALL(CGame::TimerInit,                  "fwTimer");
		REGISTER_INIT_CALL(CRenderer::Init,                   "CRenderer");
		REGISTER_INIT_CALL(CGame::ViewportSystemInit,                "ViewportSystemInitLevel");
	}

	SET_CURRENT_DEPENDENCY_LEVEL(MAP_LOADED_DEPENDENCY_LEVEL_3);
	{
		REGISTER_INIT_CALL(CPopulationStreamingWrapper::Init, "CPopulationStreaming"); // dependent on popcycle being initialised
	}
}

//-----------------------------------------------------------------
