# JS 插件真实冒烟测试宿主（独立可执行，不依赖 Qt）
add_executable(js_plugin_smoke smoke_main.cxx)

target_link_libraries(js_plugin_smoke
    PRIVATE
        PluginManager
        GDLCore
)

target_include_directories(js_plugin_smoke
    PRIVATE
        ${CMAKE_SOURCE_DIR}/src/Module/plugin/PluginManager
        ${CMAKE_SOURCE_DIR}/src/Module/GDLCore
)

set_target_properties(js_plugin_smoke PROPERTIES FOLDER "Tests")
register_target(js_plugin_smoke)

# 插件市场服务冒烟测试
add_executable(market_smoke market_smoke_main.cxx)
target_link_libraries(market_smoke PRIVATE PluginManager GDLCore)
target_include_directories(market_smoke PRIVATE
    ${CMAKE_SOURCE_DIR}/src/Module/plugin/PluginManager
    ${CMAKE_SOURCE_DIR}/src/Module/GDLCore
)
set_target_properties(market_smoke PROPERTIES FOLDER "Tests")
register_target(market_smoke)

# 插件配置系统单元测试（manifest settings / config store / gdl.config）
add_executable(plugin_config_test plugin_config_test.cxx)
target_link_libraries(plugin_config_test PRIVATE PluginManager GDLCore)
target_include_directories(plugin_config_test PRIVATE
    ${CMAKE_SOURCE_DIR}/src/Module/plugin/PluginManager
    ${CMAKE_SOURCE_DIR}/src/Module/GDLCore
)
set_target_properties(plugin_config_test PROPERTIES FOLDER "Tests")
register_target(plugin_config_test)

# plugin_config_test 无网络、自带临时目录、可经 ctest 运行（此前只编译不执行，等于没测）。
# js_plugin_smoke / market_smoke 是需要真实插件目录、URL 及网络的手工联调宿主，
# 不注册为 ctest（传空参会直接返回 2），仅供本地手动运行。
add_test(NAME JsPluginConfigTests COMMAND plugin_config_test)
set_tests_properties(JsPluginConfigTests PROPERTIES TIMEOUT 120)

