import QtQuick.Controls.Styles 1.2
import QtQuick.Layouts 1.1
import QtQuick.Dialogs 1.2
import QtQuick.Controls 1.1
import QtQuick.Controls.Styles 1.1
import QtQuick.Dialogs 1.1
import QtQuick 2.11
import QtQuick.Controls 2.4
import QtQuick.Layouts 1.11
import QtQuick.Window 2.11
import QtQuick.VirtualKeyboard 2.2
import MyWireless 1.0

Item {
    id: myWireless
    visible: false
    property int mystate
    property bool wirelessonFlag: false

    onVisibleChanged: {
        formState.state == 'right' ? formState.state = '' : formState.state = 'right'
    }
    Component.onCompleted: {
        myWireless.x = parent.width
    }
    Item {
        id: formState
        states: State {
            name: "right"
            PropertyChanges {
                target: myWireless
                x: 0
            }
        }
        transitions: Transition {
            NumberAnimation {
                property: "x"
                easing.type: Easing.InOutQuart
                duration: 500
            }
        }
    }

    WirelessList {
        id: myWirelessList
        onCurrentIndexChanged: {
            playList.currentIndex = currentIndex
        }
        onReturnMainWinWifiResult: {
            mystate = state
        }
        onWirelessReadyChanged: {
            if (readyFlag)
                wlanText.text = "WLAN"
        }
    }

    MyWifiKeyInput{
        id: wifiDialog
        x: 0
        y: 0
        height: parent.height
        width: parent.width
        onToggleConnet: {
            if (wifiDialog.pskValue !== "")
                myWirelessList.getMyWifiSSIDPSK(wifiDialog.ssidValue, wifiDialog.pskValue)
            else
                myWirelessList.passwordLessConnection(wifiDialog.ssidValue)
        }
    }

    Item {
        id: wlanControls
        anchors.top: parent.top
        anchors.bottom: playList.top
        anchors.right: parent.right
        anchors.left: parent.left

        Text {
            id: wlanText
            width: parent.width - 100
            anchors.top: parent.top
            anchors.topMargin: 20
            anchors.left: parent.left
            anchors.leftMargin: 20
            verticalAlignment: Text.AlignVCenter
            font.pointSize: 15
            text: qsTr("WLAN")
            color: "#27d7f0"
        }

        Text {
            id: refreshText
            width: 100
            anchors.verticalCenter: refreshBtn.verticalCenter
            anchors.left: wlanText.left
            verticalAlignment: Text.AlignVCenter
            font.pointSize: 15
            text: qsTr("附近WLAN")
            color: "#27d7f0"
        }

        RoundButton {
            id: refreshBtn
            width: 50
            height: 50
            enabled: wlanSwitch.checked
            opacity: wlanSwitch.checked ? 1 : 0
            anchors.top: wlanSwitch.bottom
            anchors.horizontalCenter: wlanSwitch.horizontalCenter
            Image {
                id: refreshImage
                width: 20
                height: 20
                anchors.centerIn: parent
                source: "qrc:/wireless/imges/refresh.png"
            }
            background: Rectangle {
                anchors.fill: parent
                color: "transparent"
            }

            onClicked: {
                refreshAnima.running = true
                wlanText.text = "Scanning..."
                if(playList.count != 0 && wlanSwitch.checked)
                    myWirelessList.remove(0, playList.count - 1)
            }
            RotationAnimator {
                id: refreshAnima
                target: refreshBtn
                from: 0
                to: 360
                duration: 1000
                running: false
                onRunningChanged: {
                    if (running === false) {
                        from = refreshBtn.rotation;
                        to = from+360;
                    }
                }
                onStopped: {
                    if (wlanSwitch.checked) {
                        myWirelessList.wirelessInit()
                    }
                }
            }
        }

        Switch{ // 开关控件
            id: wlanSwitch
            hoverEnabled: true
            anchors.verticalCenter: wlanText.verticalCenter
            anchors.left: wlanText.right
            checked: true // 默认打开
            onPressed: {
                if (wirelessonFlag)
                    wlanText.text = "Scanning..."
                else
                    wlanText.text = "WLAN"
                wirelessonFlag = !wirelessonFlag
            }
            onToggled: {
                if(checked){
                    myWirelessList.wirelessInit()
                }
                else {
                    if(playList.count != 0)
                        myWirelessList.remove(0, playList.count - 1)
                    if(!WINenv)
                        myWirelessList.wirelessClose()
                    mystate = 0
                }
            }
            Component.onCompleted: {
                myWirelessList.wirelessInit()
            }

            indicator: Rectangle {
                implicitWidth: 52
                implicitHeight: 28
                anchors.horizontalCenter: parent.horizontalCenter
                x: wlanSwitch.leftPadding

                radius: 13
                color: wlanSwitch.checked ? "lightgreen" : "grey"
                border.color: wlanSwitch.checked ? "lightgreen" : "#cccccc"

                Rectangle {
                    id : smallRect1
                    width: 24
                    height: 24
                    radius: 13
                    anchors.verticalCenter: parent.verticalCenter
                    color: wlanSwitch.down ? "#cccccc" : "#ffffff"
                    border.color: wlanSwitch.checked ? (wlanSwitch.down ? "#17a81a" : "#21be2b") : "#999999"

                    NumberAnimation on x{
                        to: 26
                        running: wlanSwitch.checked ? true : false
                        duration: 200
                    }

                    NumberAnimation on x{
                        to: 2
                        running: wlanSwitch.checked ? false : true
                        duration: 200
                    }
                }
            }
        }

        Rectangle {
            id: line
            height: 1
            color: "#27d7f0"
            anchors.top: refreshText.bottom
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.right: parent.right
            anchors.rightMargin: 20
        }
    }

    ListView  {
        id: playList
        visible: true
        anchors.top: parent.top
        anchors.topMargin: 105
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        width: parent.width
        orientation:ListView.Vertical
        clip: true
        z: 1
        spacing: 5
        model: myWirelessList
        delegate: Rectangle {
            id: itembg
            width: playList.width
            height: 50
            color: mouserArea.pressed ?  Qt.rgba(46, 46, 46, 0.1) : "transparent"
            MouseArea {
                id: mouserArea
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: {
                    mystate = 0
                    myWirelessList.currentIndex = index
                    wifiDialog.ssidValue = wifiName.text
                    wifiDialog.message = "请输入" + (wifiName.text + "的密码")
                    wifiDialog.open()
                }
            }
            Text {
                id: wifiName
                verticalAlignment: Text.AlignVCenter
                height: 50
                anchors.right: parent.right
                anchors.rightMargin: 150
                anchors.left: wifiLevelIcon.right
                anchors.leftMargin: 20
                text:  title
                elide: Text.ElideRight
                color: mouserArea.pressed ? "#0a7ad8" : "white"
                font.pixelSize: 20
            }

            Image {
                id: wifiLevelIcon
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: 22
                source: wifilevl(level)
                function wifilevl(arg){
                    var intArg = parseInt(arg)
                    switch (intArg){
                    case 0:
                        return "qrc:/wireless/imges/level0.png"
                    case 1:
                        return "qrc:/wireless/imges/level1.png"
                    case 2:
                        return "qrc:/wireless/imges/level2.png"
                    case 3:
                        return "qrc:/wireless/imges/level3.png"
                    case 4:
                        return "qrc:/wireless/imges/level4.png"
                    case 5:
                        return "qrc:/wireless/imges/level5.png"
                    default:
                        return "qrc:/wireless/imges/level5.png"
                    }
                }
            }

            Text {
                id: connectStateText
                text: connectsate()
                anchors.left: wifiName.right
                anchors.leftMargin: 5
                anchors.right: parent.right
                horizontalAlignment:Text.AlignHCenter
                anchors.verticalCenter: parent.verticalCenter
                color: "white"
                function connectsate(){
                    if (wifiDialog.ssidValue === wifiName.text) {
                        switch (mystate){
                        case 1:
                            return qsTr("已连接")
                        case 2:
                            return qsTr("密码错误/已断开")
                        case 3:
                            return qsTr("正在连接...")
                        default:
                            return qsTr("")
                        }
                    } else return qsTr("")
                }
            }
        }
    }
}
