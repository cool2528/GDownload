import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import gdl.sdk

// Aurora 下载生命周期列表。旧模型和 BrowserManager 行为保持不变，视觉按生命周期重组。
Control {
    id: downloadView

    property alias model: downloadListView.model
    property int pageType: -1 // 0 active, 1 waiting, 2 stopped

    readonly property int taskCount: downloadListView.count
    // TaskState 枚举(见 download_task_model.h):0 complete / 1 active / 2 pause /
    // 3 waiting / 4 error / 5 removed。"停止"页里同时住着完成、失败和被取消三种任务,
    // 必须按 role 精确区分:把 removed 当成 completed 会给一个残缺文件挂上绿色
    // "Completed" 徽标和一个"Open"按钮。
    readonly property int completedTaskState: 0
    readonly property int failedTaskState: 4
    readonly property int removedTaskState: 5
    readonly property bool compactLayout: width < 680
    readonly property int pagePadding: compactLayout ? GTheme.spaceSM : GTheme.space2XL
    readonly property int taskIconSize: compactLayout ? GTheme.sizeDefault : GTheme.sizeLarge

    function refreshLayout() {
        downloadListView.forceLayout()
    }

    component MetaChip: Rectangle {
        id: metaChip

        property string label: ""
        property string value: ""
        property color accentColor: GTheme.textSecondary
        property color fillColor: GTheme.fillLighter
        property color borderColor: GTheme.borderLighter

        implicitWidth: Math.min(downloadView.width - downloadView.pagePadding * 2,
                                metaRow.implicitWidth + GTheme.spaceSM * 2)
        implicitHeight: GTheme.sizeSmall
        radius: GTheme.radiusRound
        color: fillColor
        border.width: 1
        border.color: borderColor

        Row {
            id: metaRow
            anchors.centerIn: parent
            spacing: GTheme.spaceXS

            Text {
                visible: metaChip.label.length > 0
                text: metaChip.label
                font.pixelSize: GTheme.fontCaption
                color: GTheme.textSecondary
            }

            Text {
                text: metaChip.value
                font.pixelSize: GTheme.fontCaption
                font.weight: GTheme.weightMedium
                color: metaChip.accentColor
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }

    component StatusBadge: Rectangle {
        id: statusBadge

        property string label: ""
        property string iconName: "info"
        property color accentColor: GTheme.infoColor
        property color fillColor: GTheme.bgInfo
        property color borderColor: GTheme.borderInfo

        implicitWidth: statusRow.implicitWidth + GTheme.spaceSM * 2
        implicitHeight: GTheme.sizeSmall
        radius: GTheme.radiusRound
        color: fillColor
        border.width: 1
        border.color: borderColor

        Row {
            id: statusRow
            anchors.centerIn: parent
            spacing: GTheme.spaceXS

            AuroraIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: statusBadge.iconName
                iconSize: GTheme.fontCaption
                color: statusBadge.accentColor
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: statusBadge.label
                font.pixelSize: GTheme.fontCaption
                font.weight: GTheme.weightMedium
                color: statusBadge.accentColor
            }
        }
    }

    background: Rectangle {
        color: GTheme.bgPage

        EmptyState {
            objectName: "downloadEmptyState"
            anchors.centerIn: parent
            width: Math.max(0, Math.min(parent.width - GTheme.space2XL * 2, maximumContentWidth))
            opacity: downloadListView.count > 0 ? 0 : 1
            visible: opacity > 0
            iconName: downloadView.pageType === 1 ? "queue"
                                                    : (downloadView.pageType === 2 ? "completed" : "download")
            accentColor: downloadView.pageType === 1 ? GTheme.warningColor
                                                       : (downloadView.pageType === 2 ? GTheme.successColor
                                                                                     : GTheme.primaryColor)
            title: {
                switch (downloadView.pageType) {
                case 0: return qsTr("No active downloads")
                case 1: return qsTr("No waiting downloads")
                case 2: return qsTr("No stopped downloads")
                default: return qsTr("No downloads")
                }
            }
            description: downloadView.pageType === 2
                         ? qsTr("Completed and failed downloads will appear here.")
                         : qsTr("Add a download to begin building your queue.")

            Behavior on opacity {
                NumberAnimation {
                    duration: GTheme.durationBase
                    easing.type: GTheme.easingStandard
                }
            }

        }
    }

    ScrollView {
        id: scrollView
        anchors.fill: parent
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
        clip: true

        ListView {
            id: downloadListView
            objectName: "downloadLifecycleList"
            spacing: GTheme.spaceSM
            topMargin: GTheme.spaceSM
            bottomMargin: GTheme.spaceLG
            leftMargin: downloadView.pagePadding
            rightMargin: downloadView.pagePadding
            clip: true
            interactive: true
            orientation: ListView.Vertical
            model: downloadView.model

            section.property: downloadView.pageType === 2 ? "taskState" : ""
            section.criteria: ViewSection.FullString
            section.delegate: Item {
                required property string section

                objectName: Number(section) === downloadView.failedTaskState
                            ? "failedSectionHeader"
                            : (Number(section) === downloadView.removedTaskState
                               ? "cancelledSectionHeader" : "completedSectionHeader")
                width: downloadListView.width - downloadListView.leftMargin - downloadListView.rightMargin
                height: downloadView.pageType === 2 ? GTheme.sizeDefault + GTheme.spaceSM : 0
                visible: downloadView.pageType === 2
                clip: true

                RowLayout {
                    anchors.fill: parent
                    visible: downloadView.pageType === 2
                    spacing: GTheme.spaceSM

                    AuroraIcon {
                        name: Number(parent.parent.section) === downloadView.failedTaskState
                              ? "error"
                              : (Number(parent.parent.section) === downloadView.removedTaskState
                                 ? "delete" : "completed")
                        iconSize: GTheme.fontBody
                        color: Number(parent.parent.section) === downloadView.failedTaskState
                               ? GTheme.dangerColor
                               : (Number(parent.parent.section) === downloadView.removedTaskState
                                  ? GTheme.infoColor : GTheme.successColor)
                    }

                    Text {
                        text: Number(parent.parent.section) === downloadView.failedTaskState
                              ? qsTr("Failed")
                              : (Number(parent.parent.section) === downloadView.removedTaskState
                                 ? qsTr("Cancelled") : qsTr("Completed"))
                        font.pixelSize: GTheme.fontSubtitle
                        font.weight: GTheme.weightDemiBold
                        color: Number(parent.parent.section) === downloadView.failedTaskState
                               ? GTheme.textDanger
                               : (Number(parent.parent.section) === downloadView.removedTaskState
                                  ? GTheme.textInfo : GTheme.textSuccess)
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: Number(parent.parent.section) === downloadView.failedTaskState
                               ? GTheme.borderDanger
                               : (Number(parent.parent.section) === downloadView.removedTaskState
                                  ? GTheme.borderInfo : GTheme.borderSuccess)
                    }
                }
            }

            delegate: GCard {
                id: taskCard

                objectName: "downloadTaskCard"
                readonly property bool activeTask: downloadView.pageType === 0 && model.taskState === 1
                readonly property bool pausedTask: downloadView.pageType === 0 && model.taskState !== 1
                readonly property bool waitingTask: downloadView.pageType === 1
                readonly property bool stoppedTask: downloadView.pageType === 2
                readonly property bool failedTask: stoppedTask && model.taskState === downloadView.failedTaskState
                readonly property bool removedTask: stoppedTask && model.taskState === downloadView.removedTaskState
                readonly property bool completedTask: stoppedTask && model.taskState === downloadView.completedTaskState
                // 由 C++ 侧判定(见 DownloadTaskInfo::stall_kind):线上还在收数据,而进度
                // 已经连续 90 秒越不过历史最高水位。旧引擎/其它模型不提供该 role 时为
                // undefined,显式比 true 保证退化成"不告警"。
                readonly property bool transferStalled: model.progressStalled === true
                // 停滞的形状:1 = 一个字节都没落盘;2 = 落了盘又被整段作废重下。
                // 两者的文案必须不同 —— 对 2 说"存不下来"是假话(数据存下来了,只是又被
                // 撤销了),照着这句错误的诊断用户会去查磁盘和权限,查一整晚也查不出东西。
                readonly property int stallKind: model.progressStallKind === undefined
                                                 ? 0 : Number(model.progressStallKind)
                readonly property color stateColor: failedTask ? GTheme.dangerColor
                                                                : (completedTask ? GTheme.successColor
                                                                                 : (removedTask ? GTheme.infoColor
                                                                                                : (waitingTask ? GTheme.warningColor
                                                                                                               : (pausedTask ? GTheme.infoColor
                                                                                                                             : GTheme.primaryColor))))

                function openDeleteDialog() {
                    deleteConfirmDialog.pageType = downloadView.pageType
                    deleteConfirmDialog.taskFileName = model.fileName
                    deleteConfirmDialog.currentTaskId = model.taskId
                    deleteConfirmDialog.open()
                }

                // 单任务限速菜单为页面级单例（见下方 speedLimitMenu），此处只记录目标任务后弹出；
                // 避免每个 delegate 都创建 Popup/Menu 对象（壳层全量创建时开销与递归深度都过高，
                // Windows Debug 视觉测试曾在全壳加载时栈溢出崩溃）。

                width: downloadListView.width - downloadListView.leftMargin - downloadListView.rightMargin
                height: taskContent.implicitHeight + resolvedPadding * 2
                padding: downloadView.compactLayout ? GTheme.spaceSM : GTheme.spaceMD
                outlined: true
                hoverEnabled: true
                interactive: true
                radius: GTheme.radiusLarge
                variant: "elevated"
                selected: hovered

                    ColumnLayout {
                        id: taskContent
                        anchors.fill: parent
                        anchors.margins: taskCard.resolvedPadding
                        spacing: GTheme.spaceSM

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: GTheme.spaceSM

                        Rectangle {
                            Layout.preferredWidth: downloadView.taskIconSize
                            Layout.preferredHeight: downloadView.taskIconSize
                            Layout.minimumWidth: downloadView.taskIconSize
                            Layout.minimumHeight: downloadView.taskIconSize
                            Layout.alignment: Qt.AlignTop
                            radius: GTheme.radiusMedium
                            color: taskCard.failedTask ? GTheme.bgDanger
                                                       : (taskCard.completedTask ? GTheme.bgSuccess
                                                                                 : (taskCard.removedTask ? GTheme.bgInfo
                                                                                                         : (taskCard.waitingTask ? GTheme.bgWarning
                                                                                                                                 : GTheme.primaryLight(9))))
                            border.width: 1
                            border.color: taskCard.failedTask ? GTheme.borderDanger
                                                              : (taskCard.completedTask ? GTheme.borderSuccess
                                                                                        : (taskCard.removedTask ? GTheme.borderInfo
                                                                                                                : (taskCard.waitingTask ? GTheme.borderWarning
                                                                                                                                        : GTheme.primaryLight(7))))

                            Text {
                                anchors.centerIn: parent
                                text: {
                                    const parts = String(model.fileName).split(".")
                                    if (parts.length <= 1) return qsTr("FILE")
                                    return parts[parts.length - 1].slice(0, 3).toUpperCase()
                                }
                                font.pixelSize: GTheme.fontCaption
                                font.weight: GTheme.weightDemiBold
                                color: taskCard.stateColor
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 0
                            Layout.maximumWidth: Math.max(0,
                                taskCard.width - taskCard.leftPadding - taskCard.rightPadding
                                - downloadView.taskIconSize - 188 - (GTheme.spaceSM * 2))
                            spacing: GTheme.spaceXS

                            Text {
                                id: fileNameText
                                objectName: "taskFileName"
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: model.fileName
                                font.pixelSize: GTheme.fontBody
                                font.weight: GTheme.weightDemiBold
                                color: GTheme.textPrimary
                                wrapMode: downloadView.compactLayout ? Text.WrapAnywhere : Text.NoWrap
                                elide: Text.ElideRight
                                maximumLineCount: downloadView.compactLayout ? 2 : 1
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: {
                                    if (taskCard.waitingTask) {
                                        return qsTr("Ready to start when a download slot is available.")
                                    }
                                    if (taskCard.completedTask) {
                                        return qsTr("Saved to %1").arg(model.savePath)
                                    }
                                    if (taskCard.removedTask) {
                                        return qsTr("Cancelled before it finished — the file on disk is incomplete.")
                                    }
                                    if (taskCard.failedTask) {
                                        return qsTr("The transfer stopped before completion.")
                                    }
                                    return taskCard.activeTask
                                            ? qsTr("Downloading now") : qsTr("Paused — resume when ready")
                                }
                                font.pixelSize: GTheme.fontCaption
                                color: GTheme.textSecondary
                                elide: Text.ElideMiddle
                                maximumLineCount: 1
                            }
                        }

                        ColumnLayout {
                            id: taskTrailingColumn
                            Layout.alignment: Qt.AlignTop
                            Layout.preferredWidth: 188
                            Layout.minimumWidth: 0
                            spacing: GTheme.spaceXS

                            StatusBadge {
                                Layout.alignment: Qt.AlignRight
                                label: taskCard.activeTask ? qsTr("Downloading")
                                                           : (taskCard.pausedTask ? qsTr("Paused")
                                                                                  : (taskCard.waitingTask ? qsTr("Queued")
                                                                                                          : (taskCard.failedTask ? qsTr("Failed")
                                                                                                                                 : (taskCard.removedTask ? qsTr("Cancelled")
                                                                                                                                                         : qsTr("Completed")))))
                                iconName: taskCard.activeTask ? "download"
                                                             : (taskCard.pausedTask ? "pause"
                                                                                    : (taskCard.waitingTask ? "queue"
                                                                                                            : (taskCard.failedTask ? "error"
                                                                                                                                   : (taskCard.removedTask ? "delete"
                                                                                                                                                           : "completed"))))
                                accentColor: taskCard.stateColor
                                fillColor: taskCard.failedTask ? GTheme.bgDanger
                                                               : (taskCard.completedTask ? GTheme.bgSuccess
                                                                                         : (taskCard.waitingTask ? GTheme.bgWarning
                                                                                                                 : GTheme.bgInfo))
                                borderColor: taskCard.failedTask ? GTheme.borderDanger
                                                                 : (taskCard.completedTask ? GTheme.borderSuccess
                                                                                           : (taskCard.waitingTask ? GTheme.borderWarning
                                                                                                                   : GTheme.borderInfo))
                            }

                            RowLayout {
                                id: actionFlow
                                objectName: "taskActionFlow"
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignRight
                                spacing: GTheme.spaceXS
                                layoutDirection: Qt.RightToLeft

                                GButton {
                                    objectName: taskCard.waitingTask ? "btnRemoveWaitingTask" : "btnDeleteTask"
                                    text: taskCard.waitingTask ? qsTr("Remove") : ""
                                    iconName: "delete"
                                    buttonType: "danger"
                                    size: "small"
                                    width: implicitWidth
                                    height: implicitHeight
                                    onClicked: taskCard.openDeleteDialog()
                                }

                                GButton {
                                    objectName: "btnCopyTaskLink"
                                    visible: String(model.downloadLink || "").trim().length > 0
                                    iconName: "link"
                                    size: "small"
                                    width: implicitWidth
                                    height: implicitHeight
                                    onClicked: {
                                        UtilsToolsManager.SetClipboardText(model.downloadLink)
                                        ToastManager.ShowSuccess(qsTr("Link copied to clipboard"))
                                    }
                                }

                                GButton {
                                    objectName: "btnOpenTaskLocation"
                                    visible: !taskCard.waitingTask && !taskCard.failedTask
                                    iconName: "folder"
                                    size: "small"
                                    width: implicitWidth
                                    height: implicitHeight
                                    onClicked: BrowserManager.OpenFileLocation(model.savePath)
                                }

                                GButton {
                                    objectName: "btnOpenCompletedTask"
                                    visible: taskCard.completedTask
                                    text: qsTr("Open")
                                    iconName: "open-file"
                                    buttonType: "success"
                                    size: "small"
                                    width: implicitWidth
                                    height: implicitHeight
                                    onClicked: Qt.openUrlExternally(model.savePath)
                                }

                                GButton {
                                    objectName: "btnRetryTask"
                                    visible: taskCard.failedTask && String(model.downloadLink || "").trim().length > 0
                                    text: qsTr("Retry")
                                    iconName: "refresh"
                                    buttonType: "primary"
                                    size: "small"
                                    width: implicitWidth
                                    height: implicitHeight
                                    onClicked: BrowserManager.RetryTask(model.taskId)
                                }

                                GButton {
                                    objectName: "btnStartWaitingTask"
                                    visible: taskCard.waitingTask
                                    text: qsTr("Start")
                                    iconName: "play"
                                    buttonType: "primary"
                                    size: "small"
                                    width: implicitWidth
                                    height: implicitHeight
                                    onClicked: BrowserManager.UnpauseTask(1, model.taskId)
                                }

                                GButton {
                                    objectName: "btnResumeTask"
                                    visible: taskCard.pausedTask
                                    text: qsTr("Resume")
                                    iconName: "play"
                                    buttonType: "primary"
                                    size: "small"
                                    width: implicitWidth
                                    height: implicitHeight
                                    onClicked: BrowserManager.UnpauseTask(0, model.taskId)
                                }

                                GButton {
                                    id: speedLimitButton
                                    objectName: "btnTaskSpeedLimit"
                                    visible: (taskCard.activeTask || taskCard.waitingTask || taskCard.pausedTask)
                                             && !String(model.taskId || "").startsWith("ed2k-")
                                    text: qsTr("Speed")
                                    iconName: "lightning"
                                    size: "small"
                                    width: implicitWidth
                                    height: implicitHeight
                                    Accessible.name: qsTr("Limit download speed for this task")
                                    onClicked: {
                                        downloadView.speedLimitTaskId = model.taskId
                                        speedLimitMenu.popup(speedLimitButton)
                                    }
                                }

                                GButton {
                                    objectName: "btnPauseTask"
                                    visible: taskCard.activeTask
                                    text: qsTr("Pause")
                                    iconName: "pause"
                                    size: "small"
                                    width: implicitWidth
                                    height: implicitHeight
                                    onClicked: BrowserManager.PauseTask(0, model.taskId)
                                }
                            }
                        }
                    }

                    GProgressBar {
                        objectName: "taskTransferProgress"
                        Layout.fillWidth: true
                        Layout.preferredHeight: 8
                        from: 0
                        to: 100
                        value: model.progress
                        fgColor: taskCard.activeTask ? GTheme.primaryColor : GTheme.infoColor
                        status: taskCard.activeTask ? "primary" : "info"
                        visible: downloadView.pageType === 0
                    }

                    Flow {
                        id: metadataFlow
                        objectName: "taskMetadataFlow"
                        visible: !taskCard.failedTask
                        Layout.fillWidth: true
                        spacing: GTheme.spaceXS

                        // 口径:currentSize 是"这个文件已经拿到手的字节数"(含上一轮续传留在盘上的),
                        // 不是"本轮传输了多少"。原来的标签"Transferred"读起来是后者,续传任务上二者
                        // 相差一个续传起点,标签与数值对不上。统一叫"Downloaded",与完成态那条同源。
                        MetaChip {
                            objectName: "activeTransferredMetadata"
                            visible: downloadView.pageType === 0
                            label: qsTr("Downloaded")
                            value: qsTr("%1 of %2").arg(model.currentSize).arg(model.totalSize)
                            accentColor: GTheme.textPrimary
                        }

                        // eD2k 引擎上报的是"线上到达的字节",不等于"落盘的字节"。数据在流而
                        // 一个字节都存不下来时,这个数字依旧是几十 KB/s —— 再配上绿色成功样式
                        // 就成了一条彻头彻尾的假捷报。此时改用警示色,并由下方 taskStallWarning
                        // 说明原委。进度正常推进时维持原来的成功色,不制造无谓的紧张。
                        MetaChip {
                            objectName: "activeSpeedMetadata"
                            visible: taskCard.activeTask
                            label: qsTr("Speed")
                            value: model.downloadSpeed
                            accentColor: taskCard.transferStalled ? GTheme.textWarning : GTheme.textSuccess
                            fillColor: taskCard.transferStalled ? GTheme.bgWarning : GTheme.bgSuccess
                            borderColor: taskCard.transferStalled ? GTheme.borderWarning : GTheme.borderSuccess
                        }

                        MetaChip {
                            objectName: "activeEtaMetadata"
                            visible: taskCard.activeTask
                            label: qsTr("ETA")
                            value: model.remainingTime
                            accentColor: GTheme.textPrimary
                        }

                        MetaChip {
                            objectName: "activeConnectionsMetadata"
                            visible: taskCard.activeTask
                            label: qsTr("Connections")
                            value: String(model.connections)
                            accentColor: GTheme.textPrimary
                        }

                        // eD2k 专有:迄今发现的源总数(含已放弃/冷却中的源,只增不减),与上面"连接数"
                        // (此刻真正握着连接的对端)是两个口径。aria2/BT 任务不上报该字段,恒为 0 时隐藏。
                        MetaChip {
                            objectName: "activeSourcesMetadata"
                            visible: taskCard.activeTask && model.sources > 0
                            label: qsTr("Sources")
                            value: String(model.sources)
                            accentColor: GTheme.textPrimary
                        }

                        // eD2k 专有:此刻停在对端上传队列里等放行的源数。单独显示是因为"源很多但都在
                        // 排队"和"源很多但都连不上"在只有连接数的时候长得一模一样,而处置完全不同:
                        // 前者等着就好,后者才需要换源/查网络。用警示色而非成功色——排队不是进展。
                        // aria2/BT 任务不上报该字段,恒为 0 时隐藏(与 Sources 同一做法)。
                        MetaChip {
                            objectName: "activeQueuedMetadata"
                            visible: taskCard.activeTask && model.queuedSources > 0
                            label: qsTr("Queued")
                            value: String(model.queuedSources)
                            accentColor: GTheme.textWarning
                            fillColor: GTheme.bgWarning
                            borderColor: GTheme.borderWarning
                        }

                        MetaChip {
                            objectName: "waitingQueuePosition"
                            visible: taskCard.waitingTask
                            label: qsTr("Queue")
                            value: qsTr("Position %1").arg(index + 1)
                            accentColor: GTheme.textWarning
                            fillColor: GTheme.bgWarning
                            borderColor: GTheme.borderWarning
                        }

                        MetaChip {
                            objectName: "waitingExpectedSize"
                            visible: taskCard.waitingTask
                            label: qsTr("Expected size")
                            value: model.totalSize
                            accentColor: GTheme.textPrimary
                        }

                        MetaChip {
                            objectName: "completedSizeMetadata"
                            visible: taskCard.completedTask
                            label: qsTr("Completed size")
                            value: model.totalSize
                            accentColor: GTheme.textSuccess
                            fillColor: GTheme.bgSuccess
                            borderColor: GTheme.borderSuccess
                        }

                        // 完成态默认只留上面那一条"Completed size"。并排两个大小数字一旦不一致,
                        // 一次成功的下载就会被读成失败——用户正是这样把一次完成的 ed2k 续传判定为
                        // "没下完"(完成大小 3.23 MB / 已传输 2.70 MB,后者只是本轮传输量)。
                        // 因此这条只在"已下载"确实少于文件总大小时才出现,那种情况是真的只拿到了一
                        // 部分(例如 BT 用 select-file 只下了选中的文件),此时它是必要信息。
                        // 【必须比原始字节数】currentSize/totalSize 两个 role 是 FormatFileSize
                        // 的输出,只保留两位小数:10 GB 的任务差 5 MB 也会被舍成同一个字符串,
                        // 于是唯一能暴露缺口的信息被藏掉。改比 currentSizeBytes/totalSizeBytes。
                        MetaChip {
                            objectName: "completedDownloadedMetadata"
                            visible: taskCard.completedTask && model.currentSizeBytes !== model.totalSizeBytes
                            label: qsTr("Downloaded")
                            value: model.currentSize
                            accentColor: GTheme.textPrimary
                        }

                        // 被取消的任务:盘上留下的是半个文件,"取到了多少"是用户决定重试还是
                        // 删除的唯一依据,不能像完成态那样只报文件总大小。
                        MetaChip {
                            objectName: "cancelledDownloadedMetadata"
                            visible: taskCard.removedTask
                            label: qsTr("Downloaded")
                            value: qsTr("%1 of %2").arg(model.currentSize).arg(model.totalSize)
                            accentColor: GTheme.textInfo
                            fillColor: GTheme.bgInfo
                            borderColor: GTheme.borderInfo
                        }
                    }

                    // "长时间没有取得新进展":线上还在收数据,进度却越不过历史最高水位。
                    // 修复 ETA 之后这类任务的表象是"Speed 几十 KB/s + ETA Unknown + 进度不动
                    // 或涨了又退",若不明说,用户只会以为是软件卡了。
                    //
                    // 两句文案对应两种事实完全不同的局面,共用一句必然说错一半:
                    //   kind 1 未凑齐的块在空闲超时被整段丢弃(或写盘本身在失败)—— 确实一个
                    //          字节都没进文件,"none of it is being written" 是实话;
                    //   kind 2 数据确实写进去了,只是整个 part 的校验没过被作废、正在重下同一段
                    //          —— 这时说"存不下来"是假话,用户会照着去查磁盘和权限。
                    // 两句共用同一个中性主句("No progress for a while"),它在两种局面下都成立;
                    // 后半句才是可区分的补充。
                    Text {
                        objectName: "taskStallWarning"
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        visible: taskCard.activeTask && taskCard.transferStalled
                        text: taskCard.stallKind === 2
                              ? qsTr("No progress for a while: data is being written, but it keeps failing verification and being downloaded again.")
                              : qsTr("No progress for a while: data keeps arriving, but none of it is being written to the file.")
                        font.pixelSize: GTheme.fontCaption
                        color: GTheme.textWarning
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }

                    Text {
                        objectName: "taskErrorDetails"
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        // 失败任务显示错误原因;未失败但带说明的任务(如 ed2k 等待可用源)也要显示——
                        // 否则用户面对的是一个毫无进展也没有任何解释的任务,不知道该继续等还是放弃。
                        visible: taskCard.failedTask || String(model.errorMessage || "").trim().length > 0
                        text: {
                            const code = String(model.errorCode || "").trim()
                            const message = String(model.errorMessage || "").trim()
                            if (!taskCard.failedTask) return message   // 状态说明,不加 "Error" 前缀
                            if (code.length > 0 && message.length > 0) {
                                return qsTr("Error %1: %2").arg(code).arg(message)
                            }
                            if (message.length > 0) return message
                            return qsTr("Download failed")
                        }
                        font.pixelSize: GTheme.fontCaption
                        // 未失败时是中性提示,用次要文本色;失败才用危险色,避免把"正在等待"渲染成故障
                        color: taskCard.failedTask ? GTheme.textDanger : GTheme.textSecondary
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }

                }
            }
        }
    }

    // 单任务限速（aria2 的 max-download-limit 按 GID 生效，0=不限速）：全页共享一个菜单，
    // 打开时记下目标任务 id，菜单项统一对该任务调用 ChangeOption。
    property string speedLimitTaskId: ""

    function applySpeedLimitToCurrent(bytesPerSecond, label) {
        const ok = BrowserManager.ChangeOption(speedLimitTaskId,
                                               {"max-download-limit": String(bytesPerSecond)})
        if (ok)
            ToastManager.ShowSuccess(qsTr("Speed limit set to %1").arg(label))
        else
            ToastManager.ShowError(qsTr("Failed to set speed limit"))
    }

    Menu {
        id: speedLimitMenu

        MenuItem {
            text: qsTr("Unlimited")
            onTriggered: downloadView.applySpeedLimitToCurrent(0, qsTr("Unlimited"))
        }
        MenuItem {
            text: qsTr("256 KB/s")
            onTriggered: downloadView.applySpeedLimitToCurrent(256 * 1024, qsTr("256 KB/s"))
        }
        MenuItem {
            text: qsTr("1 MB/s")
            onTriggered: downloadView.applySpeedLimitToCurrent(1024 * 1024, qsTr("1 MB/s"))
        }
        MenuItem {
            text: qsTr("5 MB/s")
            onTriggered: downloadView.applySpeedLimitToCurrent(5 * 1024 * 1024, qsTr("5 MB/s"))
        }
        MenuItem {
            text: qsTr("10 MB/s")
            onTriggered: downloadView.applySpeedLimitToCurrent(10 * 1024 * 1024, qsTr("10 MB/s"))
        }
    }

    DeleteConfirmDialog {
        id: deleteConfirmDialog
        objectName: "deleteConfirmDialog"
        parent: Overlay.overlay

        property string currentTaskId: ""

        onActionSelected: function(action) {
            if (action === DeleteConfirmDialog.CancelAction) return

            const shouldDeleteFile = action === DeleteConfirmDialog.DeleteBothAction
            let result
            if (downloadView.pageType === 0) {
                result = BrowserManager.RemoveTask(0, currentTaskId, shouldDeleteFile)
            } else if (downloadView.pageType === 1) {
                result = BrowserManager.RemoveTask(1, currentTaskId, shouldDeleteFile)
            } else if (downloadView.pageType === 2) {
                result = BrowserManager.RemoveStopTask(currentTaskId, shouldDeleteFile)
            } else {
                return
            }

            const hasExpectedFields = result !== null
                    && typeof result === "object"
                    && typeof result.completeSuccess === "boolean"
                    && typeof result.partialSuccess === "boolean"
                    && !(result.completeSuccess && result.partialSuccess)
            if (!hasExpectedFields) {
                ToastManager.ShowError(qsTr("The task could not be removed."))
                return
            }

            if (result.completeSuccess === true) {
                ToastManager.ShowSuccess(shouldDeleteFile
                                         ? qsTr("Task and downloaded content were removed.")
                                         : qsTr("Task record was removed."))
            } else if (result.partialSuccess === true) {
                ToastManager.ShowWarning(shouldDeleteFile
                                         ? qsTr("The task was removed, but some downloaded content could not be deleted.")
                                         : qsTr("The task was removed, but cleanup could not be completed."))
            } else {
                ToastManager.ShowError(shouldDeleteFile
                                       ? qsTr("Failed to remove the task and downloaded content.")
                                       : qsTr("Failed to remove the task."))
            }
        }
    }
}
