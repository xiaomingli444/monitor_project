import QtQuick 2.12
import QtQuick.Window 2.2
import QtQuick.Controls 2.5
import QtQuick.Controls.Styles 1.4
import MyCamera 1.0

Item {
    visible: false
    id: camera

    onVisibleChanged: {
        formState.state == "right" ? formState.state = "" : formState.state = "right"
    }

    Component.onCompleted: {
        camera.x = parent.width
    }

    Item {
        id: formState
        states: State { // 状态
            name: "right"
            PropertyChanges { // 状态变化时腰修改的属性
                target: camera
                x: 0
            }
        }
        transitions: Transition { // 状态转换
            NumberAnimation { // 数字动画
                property: "x"
                easing.type: Easing.InOutQuart // 缓动动画
                duration: 500
            }
        }
    }

    Camera {
        id: myCamera

        Component.onCompleted: { // 关联main.qml的信号
            mainWindow.handlePopup.connect(onHandlePopup)
        }
    }

    function onHandlePopup() {
        if (key2.checked == true) {
            key2.checked = false
            startPopup.close()
            myCamera.setCameraState(false)
        }
    }

    Flickable { // 支持水平或垂直滚动
        anchors.fill: parent
        contentHeight: parent.height + 1

        Button {
            id: key0
            width: 300
            height: 60
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.verticalCenter
            anchors.bottomMargin: 30
            Text {
                text: qsTr("推流视频到服务器")
                color: "white"
                anchors.centerIn: parent
                font.pixelSize: 20
                font.bold: true
            }

            background: Rectangle {
                id: button1
                anchors.fill: parent
                color: "#0195de"
                radius: 8
            }
            onClicked: {
                radioButton0.checked = !radioButton0.checked
            }
        }

        RadioButton {
            id: radioButton0
            anchors.left: key0.right
            anchors.leftMargin: 20
            anchors.verticalCenter: key0.verticalCenter
            enabled: false // 不能手动切换
            checked: false

            indicator: Rectangle {
                implicitWidth: 28
                implicitHeight: 28
                x: radioButton0.leftPadding
                y: parent.height / 2 - height / 2
                radius: 15
                color: radioButton0.checked ? "white" : "grey"
                border.color: radioButton0.checked ? "lightgreen" : "grey"

                Rectangle {
                    width: 22
                    height: 22
                    x: 3
                    y: 3
                    radius: 15
                    color: radioButton0.checked ? "lightgreen" : "#cccccc"
                }
            }

            onCheckedChanged: {
                if (radioButton0.checked) { // 开始摄像头推流
                    radioButton1.checked = false
                    myCamera.setRtmpState(true)
                }
                else {
                    myCamera.setRtmpState(false)
                }
            }
        }

        Button {
            id: key1
            width: 300
            height: 60
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.verticalCenter
            anchors.topMargin: 30
            Text {
                text: qsTr("录制音视频到本地")
                color: "white"
                anchors.centerIn: parent
                font.pixelSize: 20
                font.bold: true
            }
            background: Rectangle {
                anchors.fill: parent
                color: "#0195de"
                radius: 8
            }
            onClicked: {
                radioButton1.checked = !radioButton1.checked
            }
        }

        RadioButton {
            id: radioButton1
            anchors.left: key1.right
            anchors.leftMargin: 20
            anchors.verticalCenter: key1.verticalCenter
            enabled: false // 不能手动切换
            checked: false

            indicator: Rectangle {
                implicitWidth: 28
                implicitHeight: 28
                x: radioButton1.leftPadding
                y: parent.height / 2 - height / 2
                radius: 15
                color: radioButton1.checked ? "white" : "grey"
                border.color: radioButton1.checked ? "lightgreen" : "grey"

                Rectangle {
                    width: 22
                    height: 22
                    x: 3
                    y: 3
                    radius: 15
                    color: radioButton1.checked ? "lightgreen" : "#cccccc"
                }
            }

            onCheckedChanged: {
                if (radioButton1.checked) { // 开始视频录制
                    radioButton0.checked = false
                    myCamera.setRecordState(true)
                }
                else {
                    myCamera.setRecordState(false)
                }
            }
        }

        Button {
            id: key2
            width: 150
            height: 40
            anchors.right: parent.right
            anchors.rightMargin: 30
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 30
            checked: false
            Text {
                text: qsTr("摄像头测试")
                color: "white"
                anchors.centerIn: parent
                font.pixelSize: 20
                font.bold: true
            }
            background: Rectangle {
                anchors.fill: parent
                color: "#5595de"
                radius: 8
            }
            onClicked: {
                if (radioButton0.checked || radioButton1.checked){}
                else { // 防止访问摄像头冲突
                    key2.checked = true
                    startPopup.open()
                    myCamera.setCameraState(true)
                }
            }
        }
    }
}








































