// examples/layout_shell/mobile_drawer/main.qml
// NovaMobile × NovaDrawerPanel · 官方装配范式（路径 A，零公共面变更）
// 运行：python examples/layout_shell/mobile_drawer/run.py
//
// 这份 demo 回答「基础移动应用组件应该具备左侧抽屉能力」：
//   · 不新增任何 Nova.Orbit 公共类型/成员，冻结面 0.4.0 零漂移；
//   · 完全复用现有接缝：NovaMobile.overlaySlot（zFullscreen）+ backRequested()
//     与 pyside-nova 现成的 NovaDrawerPanel（临时侧滑面板壳）；
//   · 默认关闭（drawerOpen: false）——「针对具体应用可以不用左侧抽屉」；
//   · 返回键优先关抽屉，抽屉已关再走返回；RTL 逻辑侧由 NovaDrawerPanel.bySide 镜像。
//
// 契约：注入 overlaySlot 的顶层须铺满（NovaDrawerPanel 内部 anchors.fill: parent）；
//       titleSlot/contentSlot 注入顶层同样须 anchors.fill: parent（CC-6）。
import QtQuick
import QtQuick.Controls
import Nova.Services
import Nova.Controls
import Nova.Composite.LayoutShell
import Nova.Orbit

ApplicationWindow {
    id: win
    width: 390
    height: 780
    visible: true
    title: "NovaMobile · 可选左侧抽屉装配范式"
    color: NovaTheme.page

    property bool drawerOpen: false
    Component.onCompleted: { NovaScreen.source = win; NovaTheme.setDark(false) }

    NovaMobile {
        id: shell
        anchors.fill: parent
        safeTop: 24
        safeBottom: 12
        // 返回键语义：抽屉开则先关抽屉，否则照常返回
        onBackRequested: {
            if (win.drawerOpen) win.drawerOpen = false
            else Qt.quit()
        }

        // ── Header：汉堡按钮开抽屉 + 标题 ──
        headerSlot: Item {
            anchors.fill: parent
            Item {
                id: burger
                width: 40; height: 40
                anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                Column {
                    anchors.centerIn: parent
                    spacing: 4
                    Repeater {
                        model: 3
                        Rectangle { width: 16; height: 2; radius: 1; color: NovaTheme.textColor }
                    }
                }
                MouseArea { anchors.fill: parent; onClicked: win.drawerOpen = !win.drawerOpen }
            }
            Text {
                anchors.centerIn: parent
                text: "Nova 工作台"
                color: NovaTheme.textColor
                font { pixelSize: NovaTheme.fontS; bold: true }
            }
        }

        // ── 内容：装配范式说明 ──
        contentSlot: Item {
            anchors.fill: parent
            Column {
                anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 24 }
                spacing: 10
                Text {
                    width: parent.width
                    text: "可选左侧抽屉 · 装配范式"
                    color: NovaTheme.textColor
                    font { pixelSize: NovaTheme.fontM; bold: true }
                    horizontalAlignment: Text.AlignHCenter
                }
                Text {
                    width: parent.width
                    text: "点左上汉堡，或按返回键关闭"
                    color: NovaTheme.textMuted
                    font.pixelSize: NovaTheme.fontXS
                    horizontalAlignment: Text.AlignHCenter
                }
                Rectangle { width: parent.width; height: 1; color: NovaTheme.outline }
                Repeater {
                    model: [
                        "overlaySlot（zFullscreen）承载临时面板",
                        "NovaDrawerPanel：scrim / RTL / 关闭请求",
                        "backRequested 优先关抽屉",
                        "公共面零变更，默认关闭"
                    ]
                    Row {
                        required property string modelData
                        width: parent.width
                        spacing: 8
                        Rectangle { width: 6; height: 6; radius: 3; color: NovaTheme.primary; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: modelData; color: NovaTheme.textMuted; font.pixelSize: NovaTheme.fontXS; width: parent.width - 20; wrapMode: Text.Wrap }
                    }
                }
            }
        }

        // ── 底导航：4 个占位 tab ──
        bottomNavSlot: Item {
            anchors.fill: parent
            Row {
                anchors.fill: parent
                Repeater {
                    model: ["首页", "组件", "消息", "我的"]
                    Item {
                        required property int index
                        required property string modelData
                        width: parent.width / 4
                        height: parent.height
                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: index === 0 ? NovaTheme.primary : NovaTheme.textMuted
                            font.pixelSize: NovaTheme.fontXS
                        }
                    }
                }
            }
        }

        // ── 抽屉：唯一新增点，全部走既有槽位 ──
        overlaySlot: NovaDrawerPanel {
            id: drawer
            open: win.drawerOpen
            side: "left"
            size: 300
            scrim: true
            showTitle: true
            onCloseRequested: win.drawerOpen = false

            titleSlot: Item {
                anchors.fill: parent
                Text {
                    anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
                    text: "导航菜单"
                    color: NovaTheme.textColor
                    font { pixelSize: NovaTheme.fontS; bold: true }
                }
                Text {
                    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    text: "×"
                    color: NovaTheme.textMuted
                    font.pixelSize: NovaTheme.fontM
                    MouseArea { anchors.fill: parent; onClicked: drawer.requestClose() }
                }
            }

            contentSlot: Item {
                anchors.fill: parent
                Column {
                    anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 8 }
                    spacing: 4
                    Repeater {
                        model: [
                            { label: "工作台", hint: "当前" },
                            { label: "组件库", hint: "" },
                            { label: "消息", hint: "" },
                            { label: "设置与关于", hint: "" }
                        ]
                        Rectangle {
                            required property var modelData
                            width: parent.width
                            height: 44
                            color: "transparent"
                            Row {
                                anchors { left: parent.left; leftMargin: 16; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                                Text { text: modelData.label; color: NovaTheme.textColor; font.pixelSize: NovaTheme.fontS; width: parent.width - 60 }
                                Text { text: modelData.hint; color: NovaTheme.primary; font.pixelSize: NovaTheme.fontXS; horizontalAlignment: Text.AlignRight; width: 60 }
                            }
                            MouseArea { anchors.fill: parent; onClicked: drawer.requestClose() }
                        }
                    }
                }
            }
        }
    }
}
