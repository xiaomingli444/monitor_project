#ifndef FILEVIEW_H
#define FILEVIEW_H

#include <QObject>
#include <QProcess>

class FileIO : public QObject {
    Q_OBJECT
public:
    explicit FileIO(QObject *parent = 0);

    Q_INVOKABLE void mediaPlay(const QString& filePath);
    Q_INVOKABLE void mediaStop();
    Q_INVOKABLE void setPlayState(bool state);
    Q_INVOKABLE bool getPlayState();

private:
    QProcess *process;
    bool playState = false;
};

#endif // FILEVIEW_H
