#include "file.h"

FileIO::FileIO(QObject *parent) :
    QObject(parent)
{
    process = new QProcess(this);
}

void FileIO::mediaPlay(const QString& filePath) {
#ifdef __arm__
    //QString command = QString("gst-play-1.0 %1").arg(filePath);
    QString command = QString("gst-play-1.0 --videosink=fbdevsink --audiosink=alsasink %1").arg(filePath);
    process->start(command);
#endif
}

void FileIO::mediaStop() {
#ifdef __arm__
    process->kill();
    process->start("killall gst-play-1.0");
#endif
}

void FileIO::setPlayState(bool state) {
    playState = state;
}

bool FileIO::getPlayState() {
    return playState;
}
