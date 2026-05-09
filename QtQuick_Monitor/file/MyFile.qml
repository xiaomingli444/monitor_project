import QtQuick 2.9
import QtQuick.Window 2.2
import QtQuick 2.3
import Qt.labs.folderlistmodel 2.1
import QtQuick.Controls.Styles 1.2
import QtQuick.Controls 1.2
import QtQuick.Controls 2.5
import MyFile 1.0

Item {
    visible: false
    id : fileView

    onVisibleChanged: {
        formState.state == 'right' ? formState.state = '' : formState.state = 'right'
    }
    Component.onCompleted: {
        fileView.x = parent.width
    }
    Item {
        id: formState
        states: State {
            name: "right"
            PropertyChanges {
                target: fileView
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

    FileIO {
        id: myFile
        Component.onCompleted: { // 关联main.qml的信号
            mainWindow.handlePopup.connect(onHandlePopup)
        }
    }

    function onHandlePopup() {
        if (myFile.getPlayState() === true) {
            myFile.setPlayState(false)
            startPopup.close()
            myFile.mediaStop()
        }
    }

    Rectangle {
        anchors.fill: parent
        id: myFileView
        color: "transparent"

        property string folderPathName: "file:/usr/local/monitor_records/" // 文件路径

        Rectangle {
            id: pathIndex
            anchors.top: parent.top
            anchors.left: parent.left
            width: parent.width
            height: 40
            color: "transparent"

            Text{
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 10
                color: "#25cfea"
                text: "录像文件"
                font.pixelSize: 20
                font.bold: true
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                  myFileView.folderPathName = "file:/usr/local/monitor_records/"
                }
            }
        }

        ListView{
            id: listFileView
            spacing: 2
            ScrollBar.vertical: ScrollBar {
                id: scrollBar
                z: 20
                width: 8
                hoverEnabled: true
                background: Rectangle {color: "#33bbbbbb"}
                onActiveChanged: {
                    active = true;
                }
                Component.onCompleted: {
                    scrollBar.active = true;
                }
                contentItem: Rectangle{
                    implicitWidth: 5
                    implicitHeight: 100
                    radius: 2
                    color: scrollBar.hovered ? "#25cfea" : "#25cfea"
                }
            }
            anchors{
                bottom: parent.bottom
                bottomMargin: 4
                right: myFileView.right
                left: myFileView.left
                top: pathIndex.bottom
            }
            clip: true
            delegate:Rectangle{
                height: 60
                width: myFileView.width
                color: "transparent"
                Image {
                    id: folderIcon
                    anchors.left: parent.left
                    anchors.leftMargin: 15
                    anchors.verticalCenter: parent.verticalCenter
                    width: 59
                    height: 48
                    opacity: 0.8
                    source: folderModel.get(index, "fileIsDir") ? "qrc:/file/images/folder.png"  : "qrc:/file/images/other_file.png.png"
                }

                Text {
                    id: textfileName
                    text: fileName
                    width: parent.width - 40
                    color: "#25cfea"
                    font.pixelSize: 18
                    font.bold: true
                    anchors.top: parent.top
                    anchors.topMargin: 10
                    anchors.left: folderIcon.right
                    anchors.leftMargin: 10
                }
                Text {
                    id: textModify
                    text: fileModified
                    anchors.top: textfileName.bottom
                    anchors.topMargin: 10
                    anchors.left: textfileName.left
                    color: "white"
                    font.bold: true
                    font.pixelSize: 13
                }
                Rectangle{
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.leftMargin: 15
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    height: 1
                    z: -1
                    color: "#90333333"
                }
                Image {
                    id: next
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    anchors.topMargin: 30
                    source: folderModel.get(index, "fileIsDir") ? "qrc:/file/images/next.png" : ""
                    width: 20
                    height: 20
                    opacity: 0.6
                }
                MouseArea{
                    anchors.fill: parent
                    onClicked: {
                        if(folderModel.isFolder(index)){
                            myFileView.folderPathName = folderModel.get(index, "fileURL")
                        } else {
                            var size = folderModel.get(index, "fileSize")
                            switch (folderModel.get(index, "fileSuffix")) {
                            case "avi":
                                break;
                            default:
                                warningDialog.open()
                                return;
                            }
                            startPopup.open()
                            myFile.setPlayState(true)
                            myFile.mediaPlay(folderModel.get(index, "filePath")) // 播放视频
                        }
                    }
                }
            }
            model: FolderListModel{
                id:folderModel
                objectName: "folderModel"
                showDirs: true
                showFiles: true
                showDirsFirst: true
                showDotAndDotDot :false
                nameFilters: ["*"]
                folder: myFileView.folderPathName
                onFolderChanged: {

                }
            }
        }

        Dialog { // 警告窗口
            id: warningDialog
            modal: true
            width: 400
            height: 100
            anchors.centerIn: parent
            background: Rectangle {anchors.fill: parent;color: "#1f1e58"}
            Text {
                anchors.centerIn: parent
                width: parent.width
                color: "white"
                font.bold: true
                font.pixelSize: 15
                text: "Warning: File is too large or abnormal!"
                wrapMode: Text.WordWrap
            }
            Button {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -10
                anchors.right: parent.right
                anchors.rightMargin: -18
                background: Rectangle {
                    color: "transparent"
                }
                width: 50
                height: 40
                Text {
                    id: closeWarningDialog
                    anchors.centerIn: parent
                    text: qsTr("关闭")
                    font.bold: true
                    color: "white"
                    font.pixelSize: 18
                }
                onClicked: {
                    warningDialog.close()
                }
            }
        }
    }
}

