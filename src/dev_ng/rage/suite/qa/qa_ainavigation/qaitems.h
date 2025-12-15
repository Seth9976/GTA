QA_ITEM_FAMILY(qaNavTestbedSearches, (const char* srcFile, const char* logFile, int batchCount), (srcFile, logFile, batchCount));
QA_ITEM(qaNavTestbedSearches, ("$/sample_ai/sample_navhiersearch/playground_tests.nav", "playground_tests", 5), qaResult::FAIL_OR_TOTAL_TIME);
QA_ITEM(qaNavTestbedSearches, ("$/sample_ai/buildmesh_sw/sw_mission.nav", "mission_tests", 5), qaResult::FAIL_OR_TOTAL_TIME);
