import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import gdl.sdk

Rectangle {
    id: control
    property alias index: browsesStack.currentIndex
    // 当前下载子页索引(0=Downloading 1=Waiting 2=Completed),供导航栏高亮当前页
    property int downloadIndex: 0
    property int _pendingSettingIndex: -1
    property bool _downloadLoaded: false
    property bool _settingsLoaded: false
    property bool _ed2kLoaded: false

    onIndexChanged: {
        if (index === 0 && !_downloadLoaded)
            _downloadLoaded = true
        else if (index === 1 && !_settingsLoaded)
            _settingsLoaded = true
        else if (index === 3 && !_ed2kLoaded)
            _ed2kLoaded = true
    }

    onDownloadIndexChanged: {
        if (downloadLoader.item && downloadLoader.item.currentIndex !== downloadIndex)
            downloadLoader.item.currentIndex = downloadIndex
    }

    readonly property string currentSectionTitle: {
        if (index === 1)
            return qsTr("Preferences")
        if (index === 2)
            return qsTr("Home")
        if (index === 3)
            return qsTr("eD2k")
        if (downloadIndex === 1)
            return qsTr("Waiting")
        if (downloadIndex === 2)
            return qsTr("Stopped")
        return qsTr("Downloads")
    }

    color: GTheme.bgPage

    StackLayout {
        id: browsesStack
        anchors.fill: parent
        // 默认启动显示主页(index 2:download=0 / settings=1 / home=2 / ed2k=3)
        // 非首屏工作区按首次访问惰性加载并常驻，降低启动与测试壳层的单次对象树规模。
        currentIndex: 2

        Loader {
            id: downloadLoader
            objectName: "downloadWorkspace"
            active: control._downloadLoaded || browsesStack.currentIndex === 0
            sourceComponent: Component {
                DownloadPageView {
                    currentIndex: control.downloadIndex
                }
            }
            onLoaded: {
                if (item)
                    item.currentIndex = control.downloadIndex
            }
        }

        Loader {
            id: settingsLoader
            objectName: "settingsWorkspace"
            active: control._settingsLoaded || browsesStack.currentIndex === 1
            sourceComponent: Component {
                SettingsPageView {}
            }
            onLoaded: {
                if (item && control._pendingSettingIndex >= 0)
                    item.currentIndex = control._pendingSettingIndex
            }
        }

        // 主页/概览仪表盘(导航 home 按钮 → index 2)
        HomePage {
            id: homePage
            objectName: "homeWorkspace"
        }

        // eD2k 中心页(导航 eD2k 按钮 → index 3)
        Loader {
            id: ed2kLoader
            objectName: "ed2kWorkspaceLoader"
            active: control._ed2kLoaded || browsesStack.currentIndex === 3
            sourceComponent: Component {
                Ed2kCenterPage {}
            }
        }
    }

    Connections {
        target: downloadLoader.item
        function onCurrentIndexChanged() {
            if (downloadLoader.item && control.downloadIndex !== downloadLoader.item.currentIndex)
                control.downloadIndex = downloadLoader.item.currentIndex
        }
    }

    function switchDownloadPage(index: int) {
        control.downloadIndex = index
        if (downloadLoader.item)
            downloadLoader.item.currentIndex = index
    }

    function switchSettingPage(index: int) {
        control._pendingSettingIndex = index
        if (settingsLoader.item)
            settingsLoader.item.currentIndex = index
    }
}
