#ifndef TCPSERVER_H
#define TCPSERVER_H

#include <QTcpServer>
#include <QTcpSocket>

namespace Ui {
class Tcpserver;
}

class Tcpserver : public QObject
{
    Q_OBJECT

public:
    explicit Tcpserver(QObject *parent = 0);
    ~Tcpserver();

    QString recMessage();
    QString newConnet();
    void setRecMessage(const QString str);
    Q_PROPERTY(QString recMessage READ recMessage WRITE setRecMessage NOTIFY recMessageChanged)
    Q_PROPERTY(QString newConnet READ newConnet NOTIFY newConnetChanged)
    Q_INVOKABLE QString getLocalIpAddress();
    Q_INVOKABLE void sendMessage(QString str);
    Q_INVOKABLE void disConnect();

private slots:
    void slot_tcp_connect();
    void slot_tcp_readData();

private:
    QTcpServer *tcpServer;
    QTcpSocket *tcpSocket;
    QString message;
    QString newConnetInfo;

signals:
    void recMessageChanged();
    void newConnetChanged();
};

#endif // TCPSERVER_H
