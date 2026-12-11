# 单元测试配置
cmake_minimum_required(VERSION 3.18)

# utils.mm（ObjC++）只在子目录才被使用：须在本目录显式启用 OBJCXX，
# 否则生成期报 CMAKE_OBJCXX_COMPILE_OBJECT 未设置。
if(APPLE)
    enable_language(OBJCXX)
endif()

# 添加 GTest（包含 GMock）
find_package(GTest CONFIG REQUIRED)
find_package(boost_asio CONFIG REQUIRED)
find_package(Qt6 REQUIRED COMPONENTS Qml)
find_package(unofficial-sqlite3 CONFIG REQUIRED)

# 创建单元测试主程序
add_executable(gdownload_unit_tests
    main.cpp
    core/test_atomic_file_replace.cpp
    core/test_core_functions.cpp
    engine/test_publish_subscribe_system.cpp
    engine/test_tracker_sync_gate.cpp
    update/test_update_config.cpp
    update/test_update_check_request.cpp
    browser/test_download_url_utils.cpp
    browser/test_download_task_utils.cpp
    browser/test_local_content_removal.cpp
    browser/test_task_deletion_result.cpp
    browser/test_ed2k_link.cpp
    browser/test_ed2k_search_model.cpp
    browser/test_ed2k_server_model.cpp
    browser/test_ed2k_shared_model.cpp
    settings/test_aria2_defaults.cpp
    utils/test_relaunch_function.cpp
    netdisk/test_verification_bridge.cpp
    ${CMAKE_SOURCE_DIR}/src/App/ui/NetDisk/verification_bridge.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/Browser/download_task_model.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/Browser/ed2k_link.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/Ed2k/ed2k_search_result_model.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/Ed2k/ed2k_server_list_model.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/Ed2k/ed2k_shared_file_model.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/utils/utils.cxx
)

# 链接必要的库
# utils.cxx 在 __APPLE__ 分支调用 utils.mm 中的符号（setTaskbarProgress 等），测试目标须一并编译
if(APPLE)
    target_sources(gdownload_unit_tests PRIVATE ${CMAKE_SOURCE_DIR}/src/App/ui/utils/utils.mm)
    target_link_libraries(gdownload_unit_tests PRIVATE "-framework Cocoa")
endif()
target_link_libraries(gdownload_unit_tests
    PRIVATE
    GTest::gtest
    GTest::gtest_main
    GTest::gmock
    GTest::gmock_main
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Widgets
    GDLCore
    Boost::asio
)

if(WIN32)
    target_link_libraries(gdownload_unit_tests PRIVATE Advapi32)
endif()

# 包含目录
target_include_directories(gdownload_unit_tests
    PRIVATE
    ${CMAKE_SOURCE_DIR}
    ${CMAKE_SOURCE_DIR}/src
    ${CMAKE_SOURCE_DIR}/src/App/ui
    ${CMAKE_SOURCE_DIR}/src/App/engine
    ${CMAKE_SOURCE_DIR}/src/App/ui/Definitions
    ${CMAKE_SOURCE_DIR}/src/Module/GDLCore
    ${CMAKE_SOURCE_DIR}/src/Module/plugin
)

target_compile_definitions(gdownload_unit_tests
    PRIVATE
    GDL_UTILS_DISABLE_QML_INTEGRATION
)

set_target_properties(gdownload_unit_tests PROPERTIES
    AUTOMOC ON
)

# 添加测试到 CTest
add_test(NAME UnitTests COMMAND gdownload_unit_tests)

# 设置测试属性
set_tests_properties(UnitTests PROPERTIES
    TIMEOUT 300
    WORKING_DIRECTORY $<TARGET_FILE_DIR:gdownload_unit_tests>
)

# 注册目标以便清理
register_target(gdownload_unit_tests)

# 日志测试会关闭全局 spdlog 注册表，使用独立进程避免污染其它单元测试。
add_executable(gdownload_logger_tests
    core/test_logger_lifecycle.cpp
)
target_link_libraries(gdownload_logger_tests
    PRIVATE
    GTest::gtest
    GTest::gtest_main
    Qt6::Core
    GDLCore
)
target_include_directories(gdownload_logger_tests
    PRIVATE
    ${CMAKE_SOURCE_DIR}
    ${CMAKE_SOURCE_DIR}/src
    ${CMAKE_SOURCE_DIR}/src/Module/GDLCore
)
add_test(NAME CoreLoggerTests COMMAND gdownload_logger_tests)
set_tests_properties(CoreLoggerTests PROPERTIES
    TIMEOUT 60
    WORKING_DIRECTORY $<TARGET_FILE_DIR:gdownload_logger_tests>
)
register_target(gdownload_logger_tests)

add_executable(gdownload_cache_tests
    cache/test_cache_result.cpp
    cache/test_sqlite_connection.cpp
    cache/test_schema_migrator.cpp
    cache/test_cache.cpp
)
target_link_libraries(gdownload_cache_tests PRIVATE
    GTest::gtest
    GTest::gtest_main
    GDLCore
    unofficial::sqlite3::sqlite3
)
target_include_directories(gdownload_cache_tests PRIVATE
    ${CMAKE_SOURCE_DIR}/src/Module/GDLCore
)
add_test(NAME CacheTests COMMAND gdownload_cache_tests)
set_tests_properties(CacheTests PROPERTIES
    TIMEOUT 60
    WORKING_DIRECTORY $<TARGET_FILE_DIR:gdownload_cache_tests>
)
register_target(gdownload_cache_tests)

add_executable(gdownload_aria2_lifecycle_tests
    engine/test_aria2_lifecycle.cpp
    engine/test_aria2_options_json.cpp
    engine/test_process_env_filter.cpp
)
target_link_libraries(gdownload_aria2_lifecycle_tests PRIVATE
    GTest::gtest
    GTest::gtest_main
    Engine
    GDLCore
)
target_include_directories(gdownload_aria2_lifecycle_tests PRIVATE
    ${CMAKE_SOURCE_DIR}/src/App/engine
	${CMAKE_SOURCE_DIR}/src/App/ui
    ${CMAKE_SOURCE_DIR}/src/Module/GDLCore
)
add_test(NAME Aria2LifecycleTests COMMAND gdownload_aria2_lifecycle_tests)
set_tests_properties(Aria2LifecycleTests PROPERTIES
    TIMEOUT 60
    WORKING_DIRECTORY $<TARGET_FILE_DIR:gdownload_aria2_lifecycle_tests>
)
register_target(gdownload_aria2_lifecycle_tests)

add_executable(gdownload_update_trust_tests
    update/test_update_trust.cpp
	${CMAKE_SOURCE_DIR}/src/App/ui/update/file_update_rollback_store.cpp
)
find_package(OpenSSL REQUIRED)
find_package(nlohmann_json CONFIG REQUIRED)
target_link_libraries(gdownload_update_trust_tests PRIVATE
    GTest::gtest
    GTest::gtest_main
    GDLCore
    OpenSSL::Crypto
	Qt6::Core
    nlohmann_json::nlohmann_json
)
target_include_directories(gdownload_update_trust_tests PRIVATE
	${CMAKE_SOURCE_DIR}/src/App/ui
    ${CMAKE_SOURCE_DIR}/src/Module/GDLCore
)
target_compile_definitions(gdownload_update_trust_tests PRIVATE
    GDOWNLOAD_SOURCE_DIR="${CMAKE_SOURCE_DIR}"
)
add_test(NAME UpdateTrustTests COMMAND gdownload_update_trust_tests)
set_tests_properties(UpdateTrustTests PROPERTIES
    TIMEOUT 60
    WORKING_DIRECTORY $<TARGET_FILE_DIR:gdownload_update_trust_tests>
)
register_target(gdownload_update_trust_tests)

# 直接运行真实 Browser/SQLite/ed2k 管道，不启动应用的联网初始化链。
add_executable(gdownload_ed2k_persistence_tests
    browser/test_ed2k_persistence.cpp
    ${CMAKE_SOURCE_DIR}/src/App/ui/Browser/browser_manager.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/Browser/browser_manager.h
    ${CMAKE_SOURCE_DIR}/src/App/ui/Browser/download_task_model.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/Browser/ed2k_link.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/Settings/settings_manager.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/Parser/file_parser.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/Parser/file_preview_model.cxx
    ${CMAKE_SOURCE_DIR}/src/App/ui/toast/toast_manager.cpp
    ${CMAKE_SOURCE_DIR}/src/App/ui/utils/utils.cxx
)
find_package(cpr CONFIG REQUIRED)
# utils.cxx 在 __APPLE__ 分支调用 utils.mm 中的符号（setTaskbarProgress 等），测试目标须一并编译
if(APPLE)
    target_sources(gdownload_ed2k_persistence_tests PRIVATE ${CMAKE_SOURCE_DIR}/src/App/ui/utils/utils.mm)
    target_link_libraries(gdownload_ed2k_persistence_tests PRIVATE "-framework Cocoa")
endif()
find_package(LibtorrentRasterbar CONFIG REQUIRED)
find_package(pugixml CONFIG REQUIRED)
find_package(RapidJSON CONFIG REQUIRED)
find_package(boost_beast CONFIG REQUIRED)
target_link_libraries(gdownload_ed2k_persistence_tests PRIVATE
    GTest::gtest GTest::gtest_main Qt6::Core Qt6::Gui Qt6::Qml Qt6::Widgets
    GDLCore Engine Ed2kEngine PluginManager cpr::cpr LibtorrentRasterbar::torrent-rasterbar pugixml::pugixml
    Boost::asio Boost::beast rapidjson nlohmann_json::nlohmann_json
)
target_include_directories(gdownload_ed2k_persistence_tests PRIVATE
    ${CMAKE_SOURCE_DIR}/src
    ${CMAKE_SOURCE_DIR}/src/App/ui
    ${CMAKE_SOURCE_DIR}/src/App/ui/Definitions
    ${CMAKE_SOURCE_DIR}/src/App/engine
    ${CMAKE_SOURCE_DIR}/src/App/Ed2kEngine
    ${CMAKE_SOURCE_DIR}/src/Module
    ${CMAKE_SOURCE_DIR}/src/Module/GDLCore
    ${CMAKE_SOURCE_DIR}/src/Module/plugin
)
target_compile_definitions(gdownload_ed2k_persistence_tests PRIVATE GDL_UTILS_DISABLE_QML_INTEGRATION)
set_target_properties(gdownload_ed2k_persistence_tests PROPERTIES AUTOMOC ON)
if(WIN32)
    target_link_libraries(gdownload_ed2k_persistence_tests PRIVATE Advapi32)
endif()
add_test(NAME Ed2kPersistenceTests COMMAND gdownload_ed2k_persistence_tests)
set_tests_properties(Ed2kPersistenceTests PROPERTIES TIMEOUT 60
    WORKING_DIRECTORY $<TARGET_FILE_DIR:gdownload_ed2k_persistence_tests>)
register_target(gdownload_ed2k_persistence_tests)
