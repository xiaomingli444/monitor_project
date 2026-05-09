#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QDir>
#include <QApplication>
#include <QTextCodec>

#include "camera/camera.h"
#include "desktop/desktop.h"
#include "wireless/wireless.h"
#include "file/file.h"
#include "tcpserver/tcpserver.h"

int main(int argc, char *argv[])
{
    qputenv("QT_IM_MODULE", QByteArray("qtvirtualkeyboard")); // 输入使用qt的虚拟键盘
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);

//    QGuiApplication app(argc, argv);
    QApplication app(argc, argv); // 使用传统桌面
    QDir::setCurrent(QCoreApplication::applicationDirPath()); // 将当前工作目录设置为应用程序的目录
    QTextCodec::setCodecForLocale(QTextCodec::codecForName("UTF-8"));
#ifdef __arm__
    system("./start_wifi.sh"); // wifi初始化脚本
    system("./camera_mic_init.sh"); // 摄像头和麦克风初始化脚本
    system("./frpc.sh"); // 内网穿透
#endif

    // 将自定义的 C++ 类型注册到 QML 系统中
    qmlRegisterType<Desktop>("MyDesktop", 1, 0, "Desktop");
    qmlRegisterType<Camera, 1>("MyCamera", 1, 0, "Camera");
    qmlRegisterType<wirelessList>("MyWireless", 1, 0, "WirelessList");
    qmlRegisterType<FileIO, 1>("MyFile", 1, 0, "FileIO");
    qmlRegisterType<Tcpserver>("MyTcpserver", 1, 0, "Tcpserver");

    QQmlApplicationEngine engine;

#if WIN32
    engine.rootContext()->setContextProperty("WINenv", true);
#else
    engine.rootContext()->setContextProperty("WINenv", false);
#endif
    engine.rootContext()->setContextProperty("WINStyle", true);
    engine.rootContext()->setContextProperty("appCurrtentDir", QCoreApplication::applicationDirPath());

    Desktop *myDesktop = new Desktop();
    engine.rootContext()->setContextProperty("MyDesktop", myDesktop);

    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
