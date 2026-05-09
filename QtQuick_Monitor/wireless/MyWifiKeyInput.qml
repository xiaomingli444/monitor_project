import QtQuick 2.9
import QtQuick.Window  2.2
import QtQuick.VirtualKeyboard 2.2
import QtQuick 2.6
import QtQuick.Controls 2.2
import QtQuick.Controls.Styles 1.4

Dialog {
    id: dialog
    x: 0
    y: 0
    background: Rectangle{
        color:"#cc404040"
    }
    height: parent.height
    width: parent.width
    modal: true

    property string pskValue: " "
    property string ssidValue: " "
    property string message: " "
    signal toggleConnet
    signal toggleCancel

    Rectangle{
        id: bg
        anchors.bottom: inputPanel.top
        anchors.bottomMargin: 50
        width: 300
        height: 200
        anchors.horizontalCenter: parent.horizontalCenter
        color: "transparent"

        TextField { // 输入栏
            id: input

            property color checkedColor: "#D5DBDB"
            signal doubleClicked(var event)

            placeholderText: qsTr("请输入内容")
            font.pixelSize: 15
            font.weight: Font.Thin
            antialiasing: true

            anchors.top:bg.top
            anchors.topMargin: 100

            anchors.horizontalCenter: parent.horizontalCenter
            color: "white"

            background: Rectangle {
                implicitWidth: 213
                implicitHeight: 42
                radius: 8
                color: input.enabled ? "transparent" : "#F4F6F6"
                border.color: input.enabled ? input.checkedColor : "#D5DBDB"
                border.width: 2
                opacity: input.enabled ? 1 : 0.7
            }

            cursorDelegate: Rectangle { // 光标
                width: 1
                height: parent.height * 0.4
                color: input.checkedColor
                visible: input.focus

                Timer {
                    interval: 600
                    repeat: true
                    running: input.focus
                    onRunningChanged: parent.visible = running
                    onTriggered: parent.visible = !parent.visible
                }
            }

            onDoubleClicked: selectAll()

            onPressed: {
                _private.mouseEvent = event
                _private.isCheckDoubleClickedEvent++

                if (! _checkDoubleClickedEventTimer.running)
                    _checkDoubleClickedEventTimer.restart()
            }

            Item {
                id: _private
                property int isCheckDoubleClickedEvent: 0
                property var mouseEvent

                Timer {
                    id: _checkDoubleClickedEventTimer
                    running: false
                    repeat: false
                    interval: 180
                    onTriggered: {
                        if (_private.isCheckDoubleClickedEvent >= 2) {
                            input.doubleClicked(_private.mouseEvent)
                        }

                        stop()
                        _private.isCheckDoubleClickedEvent = 0
                    }
                }
            }
        }

        Button{
            Text {
                id: cancel
                text: qsTr("取消")
                anchors.centerIn: parent
                font.pixelSize: 15
            }
            anchors.top: input.bottom
            anchors.topMargin: 5
            anchors.left: input.left
            height: input.height
            width: input.width/2-5
            onClicked: {
                toggleCancel()
                dialog.close()
            }
            background: Rectangle{
                radius: 20
                height: parent.height
                width: parent.width
                color: "#eeeeeeee"
            }
        }

        Button{
            Text {
                id: enter
                text: qsTr("连接")
                anchors.centerIn: parent
                color: input.text.length < 8 ? "black" : "#0490f6"
                font.pixelSize: 15
            }
            anchors.top: input.bottom
            anchors.topMargin: 5
            anchors.right: input.right
            height: input.height
            width: input.width/2-5
            onClicked: {
                if(input.text.length >= 0){
                    pskValue = input.text
                    toggleConnet()
                    dialog.close()
                }
            }

            background: Rectangle{
                radius: 20
                height: parent.height
                width: parent.width
                color: "#eeeeeeee"
            }
        }
    }

    InputPanel { // 键盘
        id: inputPanel
        z: 50
        x: -24
        y: dialog.height // 初始化时是不可见的
        width: dialog.width
        visible: myWireless.visible
        states: State {
            name: "visible"
            when: inputPanel.active // 触发状态
            PropertyChanges {
                target: inputPanel
                y: dialog.height - inputPanel.height
            }
        }
        transitions: Transition {
            from: ""
            to: "visible"
            reversible: true
            ParallelAnimation { // 上升动画
                NumberAnimation {
                    properties: "y"
                    duration: 250
                    easing.type: Easing.InOutQuad
                }
            }
        }
    }
}
