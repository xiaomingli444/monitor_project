import QtQuick 2.9
import QtQuick.Window 2.3
import QtQuick.Controls 2.0
import QtQuick.Controls 2.2
import QtQuick.Controls.Styles 1.4
import QtGraphicalEffects 1.12
import QtQuick.Controls 1.2
import MyDesktop 1.0

import "./camera"
import "./desktop"
import "./wireless"
import "./file"
import "./tcpserver"
import "./setting"

Window {
    id: mainWindow
    property bool rebootFlag: false
    property bool poweroffFlag: false
    visible: true
    visibility: Window.FullScreen
    flags: Qt.FramelessWindowHint
    width: Screen.width
    height: Screen.height

    signal handlePopup()

    Popup { // 使整个界面渐变
        id: startPopup
        width: parent.width
        height: parent.height
        background: Rectangle {
            anchors.fill: parent
            color: "#1f1e58"
        }
        focus: true // 使 Popup 获取焦点，以便关闭

        enter: Transition { // 渐入动画
            NumberAnimation {
                property: "opacity"
                from: 0
                to: 1.0
                duration: 1000
            }
        }
        exit: Transition { // 渐出动画
            NumberAnimation {
                property: "opacity"
                from: 1.0
                to: 0
                duration: 1000
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: handlePopup() // 发送信号
        }
    }

    Desktop {
        id: myDesktop
        onSysVolumeChanged: {
            system_volume_slider.value = Number(sysVolume)
        }
        onCpuTempChanged: {
            displayCpuTemp.text = "CPU:" + cpuTemp + "℃"
        }
    }

    Rectangle { // 桌面背景
        anchors.fill: parent
        color: "#1f1e58"
    }

    Rectangle { // 上面一栏的内容
        id: topMenu
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: rightControl.left
        height: 30
        color: "transparent" // 透明
        Rectangle {
            anchors.top: topMenu.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: topMenu.height - 1
            color: "transparent"
            Text {
                id: netText
                text: qsTr("Monitor")
                color: "white"
                font.bold: true
                font.pixelSize: 20
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                id: displayCpuTemp
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: netText.right
                anchors.leftMargin: 10
                text: qsTr("CPU:50℃")
                color: "white"
                font.bold: true
                font.pixelSize: 20
            }
        }

        Rectangle { // 分隔线
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: "#bbbbbbbb"
        }
    }

    Rectangle { // 左边展示内容区域
        id: leftMenu
        anchors.top: topMenu.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: rightControl.left
        color: "transparent"

        SwipeView { // TODO 有点bug 需要从第一个开始点击实现从右往左的动画
            id: mainSwipeView
            anchors.fill: parent
            interactive: false
            currentIndex: 6 // 初始化为不存在的值

            Component.onCompleted: { // 动画时间
                contentItem.highlightMoveDuration = 2000
            }

            MyDesktop{}
            MyWireless{}
            MyCamera{}
            MyFile{}
            MyTcpserver{}
            Setting{}

            onCurrentIndexChanged : {
                mainSwipeView.currentItem.visible = true
                for (var i = 0; i < mainSwipeView.count; i++){
                    if (i !== mainSwipeView.currentIndex)
                        mainSwipeView.itemAt(i).visible = false
                }
            }
        }
    }

    Rectangle { // 右侧控件区域
        id: rightControl
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 90
        color: "#1f1e58"
        Rectangle { // 分隔线
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: "#bbbbbbbb"
        }
        Flickable { // 侧面的控件 可滑动
            id: rightFlick
            anchors.fill: parent
            interactive: true
            contentHeight: parent.height - 1 // 为了让界面可动
            function moveCoverTo(btn) {
                // Map button position to Flickable content coordinates.
                var p = btn.mapToItem(contentItem, 0, 0)
                coverButton.y = p.y
            }

            Column { // 垂直排列
                id: rightColumn
                anchors.centerIn: parent
                spacing: 10 // 按钮之间的间距
                Button { // WIFI按钮
                    id: wifi_app
                    width: 80
                    height: 80
                    onClicked: {
                        mainSwipeView.setCurrentIndex(1)
                        rightFlick.moveCoverTo(wifi_app)
                    }
                    style: ButtonStyle {
                        background: Rectangle {
                            radius: 10
                            color: "#108840"
                            border.color: "#bbbbbbbb"
                            border.width: control.hovered ? 1 : 0
                        }
                    }
                    Image {
                        width: 100
                        height: 102
                        anchors.centerIn: parent
                        source: "qrc:/desktop/images/wirless_app.png"
                    }
                    Text {
                        text: qsTr("WIFI")
                        color: "white"
                        font.pixelSize: 12
                        font.bold: true
                        anchors.leftMargin: 3
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                    }
                }

                Button { // 监控按钮
                    id: camera_app
                    width: 80
                    height: 80
                    onClicked: {
                        mainSwipeView.setCurrentIndex(2)
                        rightFlick.moveCoverTo(camera_app)
                    }
                    style: ButtonStyle {
                        background: Rectangle {
                            radius: 10
                            color: "#4a419c"
                            border.color: "#bbbbbbbb"
                            border.width: control.hovered ? 1 : 0
                        }
                    }
                    Image {
                        anchors.centerIn: parent
                        source: "qrc:/desktop/images/camera_app.png"
                    }
                    Text {
                        text: qsTr("监控")
                        color: "white"
                        font.pixelSize: 12
                        font.bold: true
                        anchors.leftMargin: 3
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                    }
                }

                Button { // 回放查看按钮
                    id: file_app
                    width: 80
                    height: 80
                    onClicked: {
                        mainSwipeView.setCurrentIndex(3)
                        rightFlick.moveCoverTo(file_app)
                    }
                    Text {
                        text: qsTr("回放")
                        color: "white"
                        font.pixelSize: 12
                        font.bold: true
                        anchors.left: parent.left
                        anchors.leftMargin: 3
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                    }
                    style: ButtonStyle {
                        background: Rectangle {
                            radius: 10
                            color: "#cd2930"
                            border.color: "#bbbbbbbb"
                            border.width: control.hovered ? 1 : 0
                        }
                    }

                    Image {
                        anchors.centerIn: parent
                        source: "qrc:/desktop/images/file_app.png"
                    }
                }

                Button { // 聊天按钮
                    id: tcpServer_app
                    width: 80
                    height: 80
                    onClicked: {
                        mainSwipeView.setCurrentIndex(4)
                        rightFlick.moveCoverTo(tcpServer_app)
                    }
                    Text {
                        text: qsTr("聊天")
                        color: "white"
                        font.pixelSize: 12
                        font.bold: true
                        anchors.left: parent.left
                        anchors.leftMargin: 3
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                    }
                    style: ButtonStyle {
                        background: Rectangle {
                            radius: 10
                            color: "#5dacee"
                            border.color: "#bbbbbbbb"
                            border.width: control.hovered ? 1 : 0
                        }
                    }
                    Image {
                        anchors.centerIn: parent
                        source: "qrc:/desktop/images/tcp.png"
                    }
                }

                Button { // 设置按钮
                    id: settings_app
                    width: 80
                    height: 80
                    style: ButtonStyle {
                        background: Rectangle {
                            radius: 10
                            color: "#80397b"
                            border.color: "#bbbbbbbb"
                            border.width: control.hovered ? 1 : 0
                        }
                    }
                    Image {
                        anchors.centerIn: parent
                        source: "qrc:/desktop/images/settings_app.png"
                    }
                    onClicked: {
                        mainSwipeView.setCurrentIndex(5)
                        rightFlick.moveCoverTo(settings_app)
                    }
                    Text {
                        text: qsTr("设置")
                        color: "white"
                        font.pixelSize: 12
                        font.bold: true
                        anchors.leftMargin: 3
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                    }
                }
            }

            Rectangle {
                id: coverButton
                anchors.horizontalCenter: parent.horizontalCenter
                width: 80
                height: 80
                radius: 10
                color: "transparent"
                y: -100 // 超出范围消失
                Behavior on y{PropertyAnimation{duration: 500}}
                Image {
                    anchors.fill: parent
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    source: "qrc:/desktop/images/selected.png"
                }
            }
        }
    }
}
