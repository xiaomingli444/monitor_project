#include "wireless.h"
#include <QDir>
#include <QDebug>
#include <QDirIterator>
wireless::wireless(QString title, int level) {
    m_level = level;
    m_title = title;
}

QUrl wireless::getpath() const { // 返回无线网络的路径
    return m_path;
}

int wireless::getlevel() const { // 返回无线网络的信号等级
    return m_level;
}

QString wireless::gettitle() const { // 返回无线网络的标题
    return m_title;
}

void wireless::settitle(QString title) {
    m_title = title;
}

wirelessList::wirelessList(QObject *parent) : QAbstractListModel(parent) {
    m_currentIndex = -1;
    m_readyFlag = false;
#if __arm__
//    system("killall wpa_supplicant"); // 防止一开机自动断开wifi
#endif
}

int wirelessList::currentIndex() const {
    return m_currentIndex;
}

int wirelessList::currentSate() const {
    return m_sate;
}

bool wirelessList::readyFlag() const {
    return  m_readyFlag;
}

int wirelessList::rowCount(const QModelIndex & parent) const { // 返回无线网络数据的行数
    Q_UNUSED(parent);
    return playListData.count();
}

QVariant wirelessList::data(const QModelIndex & index, int role) const { // 返回给定索引和角色的数据
    if (index.row() < 0 || index.row() >= playListData.count())
        return QVariant();
    const wireless &s = playListData.at(index.row());
    switch (role) {
    case pathRole:
        return s.getpath();
    case titleRole:
        return s.gettitle();
    case levelRole:
        return s.getlevel();
    default:
        return QVariant();
    }
}

int wirelessList::randomIndex() {
    int tmp;
    srand(time(NULL));
    do {
        tmp = qrand() % playListData.count();
    } while (tmp == m_currentIndex);
    setCurrentIndex(tmp);
    return tmp;
}

QString wirelessList::getcurrentTitle() const {
    return playListData.at(m_currentIndex).gettitle();
}

QUrl wirelessList::getcurrentPath() const {
    return playListData.at(m_currentIndex).getpath();
}

void wirelessList::wirelessInit() { // 扫描可用的无线网络，并将他们添加到列表中
    m_readyFlag = false;
#ifdef __arm__
    int count;
    QList<QString> pathList;
    count = pathList.count();
    if(count > 0){

    }else{

    }
    system("ifconfig wlan0 up");
    system("iwlist wlan0 scan > ./wifiinfo");
    QFile wifiinfo("./wifiinfo");
    if(!wifiinfo.open(QFile::ReadOnly)){
        return;
    }

    QString wifiinfo_buf = QString::fromUtf8(wifiinfo.readAll());
    wifiinfo.close();

    QString pattern_1 = "Address:\\s(\\S*)\\s+ESSID:\\s*(\\S*)";
    QString pattern_2 = "Quality=(\\S*)\\s*Signal level=(\\S*)";

    QRegularExpression reguE_1(pattern_1);
    QRegularExpression reguE_2(pattern_2);
    QRegularExpressionMatch match_1;
    QRegularExpressionMatch match_2;
    int index_1 = 0, index_2 = 0, dataLen = 1;

    //QStringList iconNameList ;
    //iconNameList<< "wifi_0"<< "wifi_1" <<"wifi_2" <<"wifi_3"<< "wifi_4"<< "wifi_5";


    do{
        match_1 = reguE_1.match(wifiinfo_buf, index_1);
        match_2 = reguE_2.match(wifiinfo_buf, index_2);
        if(match_1.hasMatch()&&match_2.hasMatch()){
            index_1 = match_1.capturedEnd();
            index_2 = match_2.capturedEnd();

            QString mySSD = get_ssid(match_1.captured(0));
            if(mySSD.size()){
                int SignalValue = get_Signallevel(match_2.captured(0)).toInt();
                int level =0;
                if (SignalValue > 60)
                     level = 5;
                else if (SignalValue <= 59 && SignalValue >= 50)
                     level = 4;
                else if (SignalValue <= 49 && SignalValue >= 40)
                     level = 3;
                else if (SignalValue <= 39 && SignalValue >= 30)
                     level = 2;
                else if (SignalValue <= 29  && SignalValue >= 10)
                     level = 1;
                else if (SignalValue <= 9)
                     level = 0;

                addwireless(mySSD, level);
            }

            dataLen++;
        }else{
            break;
        }
    }while(index_1 < wifiinfo_buf.size());

    system("rm ./wifiinfo");
#else
    for (int i = 0; i< 10; i++) {
        QString str("wifi_test" + QString::number(i));
        addwireless(str, i);
    }
#endif
    if (m_currentIndex < 0 && playListData.count()) {
        setCurrentIndex(0);
    }

    m_readyFlag = true;
    emit wirelessReadyChanged();
}

void wirelessList::wirelessClose() // 关闭无线网络接口
{
    system("ifconfig wlan0 down");
}

void wirelessList::getMyWifiSSIDPSK(QString ssid, QString psk) // 配置指定SSID和密码的无线网络连接
{
#ifdef __arm__
    system("sed -i /ssid/d /etc/wpa_supplicant.conf"); // 删除文件中所有的ssid行，-i表示直接修改文件，/d表示删除匹配的行
    system("sed -i /psk/d /etc/wpa_supplicant.conf"); // 删除文件中所有的psk行
    system("sed -i /key_mgmt/d /etc/wpa_supplicant.conf"); // 删除包含key_mgmt的行，密钥管理协议
    system("killall wpa_supplicant");
    system("killall udhcpc");
    QString wifiMessage = tr("echo \"ctrl_interface=/var/run/wpa_supplicant\nctrl_interface_group=0"
                             "\nupdate_config=1\n\nnetwork={\npsk=\\\"%1\\\"\nssid=\\\"%2\\\"\n}\" "
                             "> /etc/wpa_supplicant.conf").arg(psk).arg(ssid);
    system(wifiMessage.toStdString().c_str()); // 更新WIFI的网络配置信息

    ConnetWifi = new QProcess;
    connect(ConnetWifi,&QProcess::readyReadStandardOutput,this,&wirelessList::standardOutput_WifiConnectSta);
    connect(ConnetWifi,&QProcess::readyReadStandardError,this,&wirelessList::standardError_WifiConnectSta);
    ConnetWifi->waitForStarted();
    ConnetWifi->start("wpa_supplicant -D wext -c /etc/wpa_supplicant.conf -i wlan0 &\n"); // usb wifi
    ConnetWifi->waitForStarted();
#endif
}

void wirelessList::passwordLessConnection(QString ssid) // 建立一个无须密码的无线网络连接
{
#ifdef __arm__
    system("sed -i /ssid/d /etc/wpa_supplicant.conf");
    system("sed -i /psk/d /etc/wpa_supplicant.conf");
    system("sed -i /key_mgmt/d /etc/wpa_supplicant.conf");
    system("killall wpa_supplicant");
    system("killall udhcpc");
    QString wifiMessage = tr("echo \"ctrl_interface=/var/run/wpa_supplicant\nctrl_interface_group=0"
                             "\nupdate_config=1\n\nnetwork={\n\nssid=\\\"%1\\\"\nkey_mgmt=NONE\n}\" "
                             "> /etc/wpa_supplicant.conf").arg(ssid);
    system(wifiMessage.toStdString().c_str());

    ConnetWifi = new QProcess;
    connect(ConnetWifi,&QProcess::readyReadStandardOutput,this,&wirelessList::standardOutput_WifiConnectSta);
    connect(ConnetWifi,&QProcess::readyReadStandardError,this,&wirelessList::standardError_WifiConnectSta);
    ConnetWifi->waitForStarted();
    ConnetWifi->write("wpa_supplicant -D wext -c /etc/wpa_supplicant.conf -i wlan0 &\n"); // usb wifi
    //ConnetWifi->start("wpa_supplicant -Dnl80211 -c /etc/wpa_supplicant.conf -i wlan0 &\n"); // sdio wifi
    ConnetWifi->waitForStarted();
#endif
}

void wirelessList::standardOutput_WifiConnectSta() // 处理无线连接的标准输出，根据输出判断连接状态
{
    QString pattern = "wlan0: CTRL-(\\S*)";

    QString str = "";
    QString str1 = str.append(ConnetWifi->readAllStandardOutput());
    QString str2 = "wlan0: CTRL-EVENT-CONNECTED";
    QString str3 = "wlan0: CTRL-EVENT-DISCONNECTED";
    QString str4 = "wlan0: CTRL-EVENT-SUBNET-STATUS-UPDATE";

    QRegularExpression regularExpression(pattern);
    QRegularExpressionMatch  match = regularExpression.match(str1, 0);
    if(match.hasMatch()){
        if(match.captured(0) == str2){ // suceess
            system("udhcpc -b -i wlan0");
            m_sate = 1;

        }else if(match.captured(0) == str3) { // fail
            m_sate = 2;
            system("killall wpa_supplicant");
        }else if(match.captured(0) == str4) { // connectting
            m_sate = 3;
        }
        emit returnMainWinWifiResult();
    }
}

void wirelessList::standardError_WifiConnectSta()
{

}

void wirelessList::move(int from, int to) { // 在列表中移动一个无线网络项
    beginMoveRows(QModelIndex(), from, from, QModelIndex(), to);
    playListData.move(from, to);
    endMoveRows();
}

void wirelessList::remove(int first, int last) { // 设置当前选中无线网络的新标题
    if ((first < 0) && (first >= playListData.count()))
        return;
    if ((last < 0) && (last >= playListData.count()))
        return;
    if (first > last) {
        first ^= last;
        last ^= first;
        first ^= last;
    }
    beginRemoveRows(QModelIndex(), first, last);
    while (first <= last) {
        playListData.removeAt(first);
        last --;
    }
    endRemoveRows();
    if (m_currentIndex >= playListData.count()) {
        setCurrentIndex(playListData.count() - 1);
    }
}

void wirelessList::setCurrentTitle(QString title) { // 设置当前选中的无线网络索引
    wireless s = playListData.at(m_currentIndex);
    s.settitle(title);
    playListData.replace(m_currentIndex, s);
}

void wirelessList::setCurrentIndex(const int & i) {
    if (i >= playListData.count() && m_currentIndex != 0) {
        m_currentIndex = 0;
        emit currentIndexChanged();
    } else if ((i >= 0) && (i < playListData.count()) && (m_currentIndex != i)) {
        m_currentIndex = i;
        emit currentIndexChanged();
    }
}

QHash<int, QByteArray> wirelessList::roleNames() const {
    QHash<int, QByteArray> role;
    role[pathRole] = "path";
    role[titleRole] = "title";
    role[levelRole] = "level";
    return role;
}

void wirelessList::addwireless(QString title, int level) { // 向列表中添加新的无线网络项
    beginInsertRows(QModelIndex(), playListData.count(), playListData.count());
    playListData.append(wireless(title, level));
    endInsertRows();
}
