import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../CommonComponents"
import gdl.sdk

// 插件市场页面：浏览/安装/更新/卸载/启用禁用 网盘解析插件
// 数据来自 PluginMarketManager 单例（C++）；所有颜色/间距/圆角取自 GTheme 令牌
Item {
    id: root

    // 当前筛选：0=全部 1=已安装 2=可更新
    property int filterIndex: 0

    // 配置修订号：保存/清除插件配置后自增，强制重算依赖 hasSchema 的绑定
    property int configRevision: 0

    // 是否展开「插件源代理」配置行
    property bool showSourceConfig: false

    // 状态枚举（与 C++ InstallState / Busy 对齐）
    readonly property int stAvailable: 0
    readonly property int stInstalled: 1
    readonly property int stUpdate: 2
    readonly property int stBusy: 3

    Component.onCompleted: PluginMarketManager.refresh()

    Connections {
        target: PluginMarketManager
        function onRefreshFinished(success, message) {
            if (success)
                ToastManager.ShowSuccess(qsTr("Plugin list refreshed"))
            else if (message.length > 0)
                ToastManager.ShowError(qsTr("Failed to load plugin market: %1").arg(message))
        }
        function onOperationFinished(name, success, message) {
            if (success)
                ToastManager.ShowSuccess(qsTr("%1 succeeded").arg(name))
            else if (message.length > 0)
                ToastManager.ShowError(qsTr("%1 failed: %2").arg(name).arg(message))
        }
    }

    Connections {
        target: PluginConfigManager
        // 保存/清除配置后强制重算 hasSettings/configured 绑定
        function onConfigChanged(name) {
            root.configRevision++
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: GTheme.spaceLG

        // ---- 顶部工具栏：搜索 + 源 + 刷新 ----
        RowLayout {
            Layout.fillWidth: true
            spacing: GTheme.spaceSM

            // 筛选标签
            Row {
                spacing: GTheme.spaceXS
                Repeater {
                    model: [qsTr("All"), qsTr("Installed"), qsTr("Updates")]
                    GButton {
                        variant: "chip"
                        checkable: true
                        checked: root.filterIndex === index
                        text: modelData
                        onClicked: {
                            root.filterIndex = index
                            // 测试 harness 可能未注册该单例：typeof 守卫避免创建期 ReferenceError 级联
                            if (typeof PluginMarketManager !== "undefined")
                                PluginMarketManager.setFilterMode(index)
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }

            GTextField {
                id: searchField
                Layout.preferredWidth: 200
                placeholderText: qsTr("Search plugins…")
                onTextChanged: {
                    if (typeof PluginMarketManager !== "undefined")
                        PluginMarketManager.setSearchText(text)
                }
            }

            // 源设置：展开/收起「插件源代理」配置行（大陆用户可填 GitHub 代理前缀）
            GButton {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                iconName: "settings"
                variant: "default"
                checkable: true
                checked: root.showSourceConfig
                Accessible.name: qsTr("Plugin source settings")
                ToolTip.visible: hovered
                ToolTip.text: qsTr("Plugin source settings")
                onClicked: root.showSourceConfig = !root.showSourceConfig
            }

            // 刷新按钮：刷新时图标显式旋转（不依赖 BusyIndicator 样式，保证动起来）
            GButton {
                id: refreshBtn
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                iconName: "refresh"
                variant: "default"
                Accessible.name: qsTr("Refresh")
                ToolTip.visible: hovered
                ToolTip.text: qsTr("Refresh plugin list")
                onClicked: PluginMarketManager.refresh()

                RotationAnimation on rotation {
                    id: spinAnim
                    running: PluginMarketManager.busy
                    loops: Animation.Infinite
                    from: 0
                    to: 360
                    duration: 900
                    onRunningChanged: if (!running) refreshBtn.rotation = 0
                }
            }
        }

        // ---- 插件源代理配置行（可折叠）----
        RowLayout {
            Layout.fillWidth: true
            visible: root.showSourceConfig
            spacing: GTheme.spaceSM

            Text {
                text: qsTr("Source proxy")
                color: GTheme.textSecondary
                font.pixelSize: GTheme.fontBody
                verticalAlignment: Text.AlignVCenter
            }

            GTextField {
                id: proxyField
                Layout.fillWidth: true
                text: SettingsManager.qPluginSourceProxy
                placeholderText: qsTr("Optional GitHub proxy prefix for China, e.g. https://ghfast.top/")
                onEditingFinished: SettingsManager.SetPluginSourceProxy(text)
            }

            GButton {
                text: qsTr("Apply & Refresh")
                buttonType: "primary"
                onClicked: {
                    SettingsManager.SetPluginSourceProxy(proxyField.text)
                    PluginMarketManager.refresh()
                }
            }
        }

        // ---- 插件卡片网格 ----
        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 380)))
            cellHeight: 240
            model: PluginMarketManager.model
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {}

            delegate: Item {
                width: grid.cellWidth
                height: grid.cellHeight

                // 筛选与搜索已由 C++ 代理模型（PluginMarketFilterProxy）完成，
                // delegate 不再用 visible 过滤（GridView 不重排不可见 delegate 会留白）。
                PluginMarketCard {
                    anchors.fill: parent
                    anchors.margins: GTheme.spaceSM
                    pluginName: model.name
                    displayName: model.displayName
                    description: model.description
                    author: model.author
                    verified: model.verified
                    latestVersion: model.latestVersion
                    installedVersion: model.installedVersion
                    state: model.state
                    enabledState: model.enabled
                    progress: model.progress
                    stage: model.stage
                    tags: model.tags
                    hasSettings: (root.configRevision, PluginConfigManager.hasSchema(model.name))

                    onInstall: PluginMarketManager.install(model.name)
                    onUpdatePlugin: PluginMarketManager.install(model.name)
                    onUninstall: PluginMarketManager.uninstall(model.name)
                    onToggleEnabled: PluginMarketManager.setEnabled(model.name, on)
                    onOpenSettings: marketSettingsDialog.openFor(model.name)
                }
            }
        }
    }

    // 空态
    ColumnLayout {
        anchors.centerIn: parent
        spacing: GTheme.spaceMD
        visible: grid.count === 0 && !PluginMarketManager.busy
        AuroraIcon {
            Layout.alignment: Qt.AlignHCenter
            name: "repository"
            iconSize: GTheme.space3XL
            color: GTheme.textPlaceholder
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: searchField.text.length > 0 ? qsTr("No plugins match your search") : qsTr("No plugins available")
            font.pixelSize: GTheme.fontSubtitle
            color: GTheme.textSecondary
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: searchField.text.length > 0 ? qsTr("Try a different keyword or clear the search") : qsTr("Check your network connection and refresh")
            font.pixelSize: GTheme.fontBody
            color: GTheme.textPlaceholder
        }
    }

    // 加载指示
    BusyIndicator {
        anchors.centerIn: parent
        running: PluginMarketManager.busy && grid.count === 0
        visible: running
    }

    PluginSettingsDialog {
        id: marketSettingsDialog
        parent: Overlay.overlay
    }
}
