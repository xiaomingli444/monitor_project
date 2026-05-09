#ifndef CAMERAMEDIA_H
#define CAMERAMEDIA_H
#include <QObject>
#include <QProcess>

class Camera : public QObject {
    Q_OBJECT
private:
    QProcess *process;
    qint8 fileID = 0;
public:
    explicit Camera(QObject *parent = 0);
    ~Camera();
    Q_INVOKABLE void setCameraState(bool str);
    Q_INVOKABLE void setRtmpState(bool str);
    Q_INVOKABLE void setRecordState(bool str);
};

#endif // CAMERAMEDIA
