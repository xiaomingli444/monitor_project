#include "tcpserver.h"
#include <QNetworkInterface>

Tcpserver::Tcpserver(QObject *parent) : QObject (parent)
{
    tcpServer = new QTcpServer(this);
    tcpServer->listen(QHostAddress::Any,888);
    tcpSocket = new QTcpSocket(this);

    connect(tcpServer,SIGNAL(newConnection()),this,SLOT(slot_tcp_connect()));
}
void Tcpserver::slot_tcp_connect()
{
    tcpSocket = tcpServer->nextPendingConnection();
    newConnetInfo = "已与客户端连接";
    emit newConnetChanged();

    connect(tcpSocket,SIGNAL(readyRead()),this,SLOT(slot_tcp_readData()));
}
void Tcpserver::slot_tcp_readData()
{
    message = tcpSocket->readAll();
    emit recMessageChanged();
}

void Tcpserver::setRecMessage(const QString str)
{
    message = str;
}

QString Tcpserver::recMessage()
{
    return message;
}

QString Tcpserver::newConnet()
{
    return newConnetInfo;
}
Tcpserver::~Tcpserver()
{

}

void Tcpserver::sendMessage(QString str)
{
    if(NULL == tcpSocket)
        return;

    if(tcpSocket->state() == tcpSocket->ConnectedState)
        tcpSocket->write( str.toUtf8().data());

}

void Tcpserver::disConnect()
{
    if(NULL == tcpSocket)
        return;

    tcpSocket->disconnectFromHost();
    tcpSocket->close();
    tcpSocket == NULL;
}

QString Tcpserver::getLocalIpAddress()
{
    QString str;
    QList<QNetworkInterface>list = QNetworkInterface::allInterfaces();
    foreach(QNetworkInterface interface,list){
        if (interface.hardwareAddress() =="" || interface.name().contains("tunnel_")){
            continue;
        }else{
            QList<QNetworkAddressEntry> entryList = interface.addressEntries();
            foreach(QNetworkAddressEntry entry,entryList){
                if (entry.broadcast().toString()=="" || entry.ip().toString().contains("127.0.")){
                    continue;
                } else {
                    str+= "网卡设备:" +  interface.name() + "\n";
                    str+= "IP 地址:" +  entry.ip().toString() + "\n\n";
                }
            }
        }
    }
    return str;
}

