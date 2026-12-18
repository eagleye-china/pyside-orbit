// examples/layout_shell/mobile_drawer/main.qml
// NovaMobile 内置可选左侧抽屉 · 0.5.0 路径 B 官方演示
// 运行：python examples/layout_shell/mobile_drawer/run.py
//
// 与路径 A（消费侧装配范式）的区别：抽屉由组件自带，只开一个总开关 showDrawer，
//   业务菜单经 drawerSlot 注入，开合走 openDrawer/closeDrawer/toggleDrawer。
//   · 默认关闭：showDrawer 由应用显式开启 —— 「针对具体应用可以不用左侧抽屉」；
//   · D1 保守：backRequested() 语义不变，返回键优先关抽屉由宿主在本文件接线；
//   · drawerCloseRequested() 供宿主做焦点归还等收尾；
//   · 抽屉的 scrim / RTL 镜像 / 关闭请求 / 恒定锚链由 NovaDrawerPanel 组件内部兑现。
//
// 契约：drawerSlot 注入顶层须 anchors.fill: parent（CC-6）。
import QtQuick
import QtQuick.Controls
import Nova.Services
import Nova.Controls
import Nova.Orbit

ApplicationWindow {
    id: win
    width: 390
    height: 780
    visible: true
    title: "NovaMobile · 0.5.0 内置可选抽屉"
    color: NovaTheme.page

    Component.onCompleted: { NovaScreen.source = win; NovaTheme.setDark(false) }

    NovaMobile {
        id: shell
        anchors.fill: parent
        safeTop: 24
        safeBottom: 12
        showDrawer: true

        // 返回键语义：抽屉开则先关抽屉，否则照常返回（宿主自行接线，组件不改 backRequested）
        onBackRequested: {
            if (shell.drawerOpen) shell.closeDrawer()
            else Qt.quit()
        }
        onDrawerCloseRequested: console.log("[demo] drawer close requested")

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
                MouseArea { anchors.fill: parent; onClicked: shell.toggleDrawer() }
            }
            Text {
                anchors.centerIn: parent
                text: "Nova 工作台"
                color: NovaTheme.textColor
                font { pixelSize: NovaTheme.fontS; bold: true }
            }
        }

        // ── 内容：内置抽屉说明 ──
        contentSlot: Item {
            anchors.fill: parent
            Column {
                anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 24 }
                spacing: 10
                Text {
                    width: parent.width
                    text: "内置可选左侧抽屉"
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
                        "showDrawer 总开关，默认 false",
                        "drawerSlot 注入业务菜单",
                        "openDrawer / closeDrawer / toggleDrawer",
                        "drawerOpened / drawerClosed / drawerCloseRequested",
                        "backRequested 语义不变，返回键由宿主接线"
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

        // ── 抽屉内容：唯一注入点，全部走内置槽位 ──
        drawerSlot: Item {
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
                        MouseArea { anchors.fill: parent; onClicked: shell.closeDrawer() }
                    }
                }
            }
        }
    }
}
