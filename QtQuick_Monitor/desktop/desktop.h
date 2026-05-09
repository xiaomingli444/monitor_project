#ifndef DESKTOP_H
#define DESKTOP_H

#include <QObject>
#include <QProcess>
#include <QTimer>

class Desktop : public QObject
{
    Q_OBJECT

public:
    explicit Desktop(QObject *parent = 0);
    ~Desktop();

    Q_INVOKABLE void systemReboot();
    Q_INVOKABLE void systemPoweroff();
    Q_INVOKABLE void getSystemVolume();
    Q_INVOKABLE void setSystemVolume(QString value);
    Q_INVOKABLE void getCpuTemp();
    Q_INVOKABLE bool getCoreBoardInfo();
    Q_INVOKABLE void restoreMixerSettings();
    QString readCpuTemp();
    QString sysvolume;
    QString sysVolume();
    QString cputemp;
    QString cpuTemp();
    Q_PROPERTY(QString sysVolume READ sysVolume NOTIFY sysVolumeChanged)
    Q_PROPERTY(QString cpuTemp READ cpuTemp NOTIFY cpuTempChanged)
private:
    QProcess *myProcess;
    QTimer *timer;
private slots:
    void standardOutput_ReadVolume();

signals:
    void sysVolumeChanged();
    void cpuTempChanged();
};

#endif // DESKTOP_H
