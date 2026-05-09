import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick.Layouts 1.1
import QtQuick.Controls 2.0
import QtQuick.Controls.Styles 1.4
import QtQuick 2.12
import QtQuick.VirtualKeyboard 2.4
import MyTcpserver 1.0
import QtQuick.VirtualKeyboard.Settings 2.1

Item {
    visible: false
    id: window
    property int bottomDistance: 0
    property string netWorkInfo: ""
    property string connectSate : "请先与客户端连接"

    onVisibleChanged: {
        formState.state == 'right' ? formState.state = '' : formState.state = 'right'
    }

    Component.onCompleted: {
        mainListview.model.insert(mainListview.model.count,{"detail":"请先与客户端连接",
                                      "messageBg":"qrc:/tcpserver/images/rightMessagebg.png",
                                      "fatherMirroring":false,"childrenMirroring":false,
                                      "headPhotoImage":"qrc:/tcpserver/images/boy.jpg",
                                      "messBackground":"#b8fa99"})
        mainListview.currentIndex = mainListview.count - 1
        netWorkInfo = tcpserver.getLocalIpAddress()
        window.x = parent.width
    }
    Item {
        id: formState
        states: State {
            name: "right"
            PropertyChanges {
                target: window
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
    Tcpserver{
        id: tcpserver
        onRecMessageChanged: {
            mainListview.model.insert(mainListview.model.count,{"detail":tcpserver.recMessage,
                                          "messageBg":"qrc:/tcpserver/images/leftMessagebg.png",
                                          "fatherMirroring":true,"childrenMirroring":true,
                                          "headPhotoImage":"qrc:/tcpserver/images/person.jpg",
                                          "messBackground":"#e3e3f8"})
            mainListview.currentIndex = mainListview.count - 1
        }
        onNewConnetChanged:{
            connectSate = "断开连接"
            mainListview.model.insert(mainListview.model.count,{"detail":tcpserver.newConnet,
                                          "messageBg":"qrc:/tcpserver/images/rightMessagebg.png",
                                          "fatherMirroring":false,"childrenMirroring":false,
                                          "headPhotoImage":"qrc:/tcpserver/images/boy.jpg",
                                          "messBackground":"#b8fa99"})
            mainListview.currentIndex = mainListview.count - 1
        }
    }

    ListView{
        add: Transition {
            // 设置增加Item时的动画 from 100,100  to不设置 就是默认在ListView
            NumberAnimation { properties: "x,y"; from: window.height; duration: 200 }
        }
        id: mainListview
        anchors.top: parent.top
        anchors.topMargin: 30
        anchors.bottom: bottomrect.top
        anchors.bottomMargin: 10
        anchors.left: parent.left
        anchors.right:parent.right
        highlightFollowsCurrentItem: true
        spacing: 30
        MouseArea{
            width: parent.width - 120
            height: parent.height
            anchors.centerIn: parent
            onClicked: textfield.focus = false
        }
        delegate: Component{
            Rectangle{
                LayoutMirroring.enabled: fatherMirroring
                LayoutMirroring.childrenInherit: childrenMirroring
                height: label1.lineCount * 12 + 35
                implicitWidth:  fitWidth(label1.text) > window.width * 0.2
                                ? Math.min(fitWidth(label1.text), window.width * 0.2) + 60 : label1.implicitWidth + 80
                color:"transparent"
                anchors.right: parent.right
                anchors.rightMargin: 0
                Image {
                    anchors.right: parent.right
                    width: 40
                    height: 40
                    id: headPhoto
                    source: headPhotoImage
                }
                Rectangle{
                    id: myMessbg
                    width: parent.width - 60
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    color: messBackground //"#b8fa99"
                    radius: 5
                    Item{
                        anchors.left: myMessbg.left
                        anchors.leftMargin: 10
                        anchors.right: myMessbg.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        Text{
                            id: label1
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            wrapMode: fitWidth(label1.text) >= window.width*0.2 ? Text.WrapAnywhere:Text.NoWrap
                            text: detail
                            font.pixelSize: 12
                        }
                    }
                }
                BorderImage{
                    id: mebg
                    source:  messageBg
                    anchors.left: myMessbg.right
                    anchors.leftMargin: 0
                    width: 5
                    height: 10
                    anchors.verticalCenter: myMessbg.verticalCenter
                    smooth: true
                }
            }
        }
        model:ListModel{
            id:listmodel
        }
    }

    function fitWidth(text){
        return fontMetrics.advanceWidth(text)
    }

    function qmlsendMessage(){
        if(textfield.text != ""){
            mainListview.model.insert(mainListview.model.count,{"detail":textfield.text,
                                          "messageBg":"qrc:/tcpserver/images/rightMessagebg.png",
                                          "fatherMirroring":false,"childrenMirroring":false,
                                          "headPhotoImage":"qrc:/tcpserver/images/boy.jpg",
                                          "messBackground":"#b8fa99"})
            mainListview.currentIndex = mainListview.count - 1
            tcpserver.sendMessage(textfield.text)
        }
        textfield.clear() // 清除输入栏
    }

    FontMetrics {
        id: fontMetrics
    }

    // 底部
    Rectangle{
        z: 55
        height: 40
        anchors.bottom: pannelbg.top
        id: bottomrect
        Row{
            TextField{
                id: textfield
                placeholderText: "输入内容"
                height: bottomrect.height
                width: window.width * 0.8
                Keys.enabled: true
                font.pixelSize: 13
                color: "white"
                Keys.onReturnPressed : qmlsendMessage()
                background: Rectangle{
                    color: "transparent"
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        color: textfield.focus ? "#27d7f0" : "gray"
                        height: textfield.focus ? 2 : 1
                    }
                }
            }

            Button {
                text:"发送"
                height: bottomrect.height
                width: window.width * 0.2
                background: Rectangle {
                    anchors.fill: parent
                    color: "grey"
                    radius: 8
                }
                onClicked: {
                    qmlsendMessage()
                }
            }
        }
    }
    Rectangle{
        z: 88
        id: pannelbg
        width: parent.width
        anchors.bottom: inputPanel.top
        height: inputPanel.state == "visible" ? bottomDistance = 30 * window.height / 480 : 0
        color: "black"
    }
    InputPanel { // 输入栏
        id: inputPanel
        z: 88
        y: window.height
        width: window.width
        visible: parent.visible
        states: State {
            name: "visible"
            when: inputPanel.active
            PropertyChanges {
                target: inputPanel
                y: window.height - inputPanel.height
            }
        }
        transitions: Transition {
            from: ""
            to: "visible"
            reversible: true
            ParallelAnimation {
                NumberAnimation {
                    properties: "y"
                    duration: 250
                    easing.type: Easing.InOutQuad
                }
            }
        }
    }
}
