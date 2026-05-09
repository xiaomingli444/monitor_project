#include "desktop.h"
#include <QDebug>
#include <stdio.h>
#include <string.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <unistd.h>
#include <QDir>

Desktop::Desktop(QObject *parent) : QObject (parent)
{
    timer = new QTimer();
    connect(timer,SIGNAL(timeout()),this,SLOT(getCpuTemp()));
#ifdef __arm__
    getSystemVolume();
    timer->start(1000);
#endif
}

Desktop::~Desktop()
{

}

void Desktop::systemReboot()
{
    system("reboot");
    system("kill -9 $(pidof QDesktop)");
}

void Desktop::systemPoweroff()
{
    // 已禁用可能存在问题
//    system("poweroff");
//    system("kill -9 $(pidof QDesktop)");
}

QString Desktop::sysVolume()
{
    return sysvolume;
}
void Desktop::getSystemVolume()
{
#ifdef __arm__
    myProcess = new QProcess;
    connect(myProcess,&QProcess::readyReadStandardOutput,this,&Desktop::standardOutput_ReadVolume);
    system("echo $(amixer get Speaker |grep -E \"Left:\" |awk '{print $4}') >./volume.tmp");
    myProcess->start("cat ./volume.tmp");
    myProcess->waitForStarted();
#endif
}

void Desktop::setSystemVolume(QString value)
{
    //value += 80;
    if(value == "80")
        value = "0";
#ifdef __arm__
    QString cmdStr = tr("amixer set Speaker '%1','%1'").arg(value);
    system(cmdStr.toStdString().c_str());
#endif
}

void Desktop::standardOutput_ReadVolume()
{
    sysvolume = myProcess->readAllStandardOutput();
    //qDebug()<<"音量是" + sysvolume<<endl;
    sysvolume.remove(QChar('\n'), Qt::CaseInsensitive);
    //    if (sysvolume.toInt() <= 80)
    //        sysvolume = "0";
    //    else {
    //        sysvolume = QString::number(sysvolume.toInt() - 80);
    //    }
    emit sysVolumeChanged();
}

QString Desktop::cpuTemp()
{
    return cputemp;
}

QString Desktop::readCpuTemp()
{
    char const *filename = "/sys/class/hwmon/hwmon0/temp1_input";
    int err = 0;
    int fd;
    char buf[10];

    fd = open(filename, O_RDONLY);
    if(fd < 0){
        close(fd);
        timer->stop();
        return "open file error!";
    }

    err = read(fd, buf, sizeof(buf));
    if (err < 0){
        timer->stop();
        close(fd);
        return "read data error!";
    }
    close(fd);

    QString tempValue = buf;
    QStringList list = tempValue.split("\n");
    return list[0];
}

void Desktop::getCpuTemp()
{
    cputemp = readCpuTemp();
    double temp_data = cputemp.toDouble() / 1000;
    cputemp = QString::number(temp_data,'f',2);
    emit cpuTempChanged();
}

bool Desktop::getCoreBoardInfo()
{
    QFile file("/dev/mtd0");
    if (!file.exists())
        return true;
    else
        return false;
}

void Desktop::restoreMixerSettings()
{
    /* 由于某些原因需要重新设置耳机音量 */
#ifdef __arm__
    system("/usr/sbin/alsactl -f /var/lib/alsa/asound.state restore &");
#endif
}
