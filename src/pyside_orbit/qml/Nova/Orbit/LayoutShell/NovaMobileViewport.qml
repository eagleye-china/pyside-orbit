// src/pyside_orbit/qml/Nova/Orbit/LayoutShell/NovaMobileViewport.qml
// NovaMobileViewport · 移动视口适配壳：把「桌面手机模拟外框」与「真机全屏」统一为同一套几何。
// 0.4.0 自 nova-shizi/ui/NovaMobileShell.qml 抽取（12-15 真机实证 TAS-AN00 1080×2340 /
// density 480 = 360×780 dp；旧版写死 440 宽致右侧 60dp 被裁、第五 tab 露一半）。
//
// 与 NovaMobile（成品级移动根壳）的分工：
//   · NovaMobile        = 成品 UI 壳（灵动岛 / Header / NovaPage / 底导航 / home indicator）
//   · NovaMobileViewport = 视口几何壳（桌面取证外框 / 真机全屏 / 安全区 / 内容几何契约）
// 二者可叠加：NovaMobileViewport 打底 + NovaMobile 注入 contentSlot，或不依赖 NovaMobile
// 直接承载任意业务页。本组件只管几何，不碰业务内容与主题装饰。
//
// 几何契约（对外只读，业务坐标一律以此为准，不引用任何设计稿固定宽度）：
//   frameWidth/frameHeight → statusBarHeight → contentWidth/contentHeight
// 安全区：真机默认由系统窗口扣除，刘海/手势条由宿主显式注入 safeTop/safeBottom/Left/Right。
// a11y: decorative —— 布局/装饰容器，故意不挂 Accessible.*（避免屏读器噪声），语义由注入内容承担。
pragma ComponentBehavior: Bound
import QtQuick
import Nova.Services

Item {
    id: root

    // ── 形态 ─────────────────────────────────────────────────
    property bool mockFrame: false
    property int mockFrameWidth: 420
    property int mockFrameRadius: 38
    property int mockGutter: 10
    property int mockStatusBarHeight: 34
    property color backdropColor: "#E9ECF4"
    property color frameColor: NovaTheme.page
    property color frameBorder: "#C9CEDC"
    property string mockTime: "9:41"
    property string mockTitle: ""

    // ── 安全区（真机默认由系统窗口扣除；刘海/手势条由宿主显式设置）──
    property int safeTop: 0
    property int safeBottom: 0
    property int safeLeft: 0
    property int safeRight: 0

    // 业务内容 / 底部导航 / Toast 全部作为本组件的子项挂到 contentArea
    default property alias content: contentArea.data

    // ── 唯一几何事实源 ───────────────────────────────────────
    readonly property int frameWidth: mockFrame
        ? Math.max(0, Math.min(mockFrameWidth, root.width - 2 * mockGutter))
        : Math.max(0, root.width - safeLeft - safeRight)
    readonly property int frameHeight: mockFrame
        ? Math.max(0, root.height - 2 * mockGutter)
        : Math.max(0, root.height - safeTop - safeBottom)
    readonly property int statusBarHeight: mockFrame ? mockStatusBarHeight : 0
    readonly property int contentWidth: frameWidth
    readonly property int contentHeight: Math.max(0, frameHeight - statusBarHeight)

    // 外层底色：桌面是取景灰底，真机与内容同色（避免边缘色带）
    Rectangle {
        anchors.fill: parent
        color: root.mockFrame ? root.backdropColor : root.frameColor
    }

    Item {
        id: frame
        x: root.mockFrame ? root.mockGutter : root.safeLeft
        y: root.mockFrame ? root.mockGutter : root.safeTop
        width: root.frameWidth
        height: root.frameHeight
        clip: true

        Rectangle {
            anchors.fill: parent
            radius: root.mockFrame ? root.mockFrameRadius : 0
            color: root.frameColor
            border.width: root.mockFrame ? 1 : 0
            border.color: root.frameBorder
        }

        // 假状态栏：仅桌面模拟形态可见
        Item {
            id: statusBar
            width: parent.width
            height: root.statusBarHeight
            visible: root.mockFrame
            Text {
                x: 26; anchors.verticalCenter: parent.verticalCenter
                text: root.mockTime
                font.pixelSize: 13; font.bold: true
                font.family: "Microsoft YaHei"
                color: NovaTheme.textColor
            }
            Text {
                anchors.centerIn: parent
                text: root.mockTitle
                font.pixelSize: 11
                font.family: "Microsoft YaHei"
                color: NovaTheme.textMuted
            }
            Row {
                anchors.right: parent.right; anchors.rightMargin: 24
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5
                Repeater {
                    model: 4
                    Rectangle {
                        required property int index  // ComponentBehavior: Bound 下 index 必须显式声明
                        width: 3; height: 4 + index * 2
                        radius: 1; color: NovaTheme.textColor
                        anchors.bottom: parent.bottom
                    }
                }
                Rectangle {
                    width: 16; height: 9; radius: 2
                    border.width: 1; border.color: NovaTheme.textColor
                    color: "transparent"
                    Rectangle { x: 1.5; y: 1.5; width: 11; height: 6; radius: 1
                                color: NovaTheme.textColor }
                }
            }
        }

        Item {
            id: contentArea
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: statusBar.bottom
            anchors.bottom: parent.bottom
        }
    }
}
