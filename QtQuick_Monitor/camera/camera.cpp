#include "camera.h"
#include "secret.h"

#include <QFile>
#include <QString>
#include <QStringList>
#include <QDebug>

namespace {
QString detectVideoDevice()
{
    return QFile::exists("/dev/video1") ? QString("/dev/video1")
                                        : QString("/dev/video0");
}
}

Camera::Camera(QObject *parent) : QObject(parent)
{
    process = new QProcess(this);
}

Camera::~Camera()
{
}

void Camera::setCameraState(bool str)
{
#ifdef __arm__
    if (str) {
        qDebug() << "[Record] enter setCameraState" << str;
        // videoDev：先得到设备路径（/dev/video1 或 /dev/video0），
        // 然后 .arg(videoDev) 相当于把 videoDev 的值插入到 %1 位置

        const videoDev videoDev = detectVideoDevice(); //归属于 videoDev 的 videoDev
        const QString command = QString(           //归属于 QString 的 command
            // "gst-launch-1.0 -v v4l2src device=%1 ! "
            // "'video/x-raw,format=YUY2,width=640,height=480,framerate=25/1' ! "
            // "videoconvert ! fbdevsink sync=false").arg(videoDev);
            "gst-launch-1.0 -v v4l2src device=%1 ! "
            "'video/x-raw,format=YUY2,width=640,height=480,framerate=25/1' ! "
            "videoconvert ! "
            "videobox left=-192 right=-192 top=-60 bottom=-60 ! "
            "'video/x-raw,width=1024,height=600,framerate=25/1' ! "
            "fbdevsink device=/dev/fb0 sync=false").arg(videoDev);

            // "gst-launch-1.0 -v v4l2src device=%1 ! "
            // "'image/jpeg,width=640,height=480,framerate=25/1' ! "
            // "jpegdec ! videoconvert ! fbdevsink sync=false").arg(videoDev);

            // " gst-launch-1.0 -v v4l2src device=%1 ! "
            // "'video/x-raw,format=YUY2,width=640,height=480,framerate=25/1' ! "
            // "videoconvert ! videoscale ! "
            // "'video/x-raw,width=800,height=600,framerate=25/1' ! "
            // "videobox left=-112 right=-112 top=0 bottom=0 ! "
            // "'video/x-raw,width=1024,height=600,framerate=25/1' ! "
            // "videoconvert ! "
            // "fbdevsink device=/dev/fb0 sync=false").arg(videoDev);

            // "gst-launch-1.0 -v v4l2src device=%1 ! "
            // "'image/jpeg,width=1280,height=720,framerate=25/1' ! "
            // "jpegdec ! videoconvert ! videoscale ! "
            // "'video/x-raw,width=1024,height=576,framerate=25/1' ! "
            // "videobox top=-12 bottom=-12 left=0 right=0 ! "
            // "'video/x-raw,width=1024,height=600,framerate=25/1' ! "
            // "fbdevsink device=/dev/fb0 sync=false").arg(videoDev);

        process->start("sh", QStringList() << "-c" << command);
    } else {
        process->kill();
        process->start("killall gst-launch-1.0");
    }
#else
    Q_UNUSED(str)
#endif
}










// void Camera::setRtmpState(bool str)
// {
// #ifdef __arm__
//     if (str) {
//         const QString videoDev = detectVideoDevice();
//         const QString command = QString(
//             "ffmpeg -f v4l2 -input_format mjpeg -video_size 640x360 -framerate 25 -i %1 "
//             "-vcodec h264 -preset ultrafast -f flv %2 || "
//             "ffmpeg -f v4l2 -input_format yuyv422 -video_size 640x360 -framerate 25 -i %1 "
//             "-vcodec h264 -preset ultrafast -f flv %2").arg(videoDev, QString(rtmpUrl));
//         process->start("sh", QStringList() << "-c" << command);
//     } else {
//         process->kill();
//         process->start("killall ffmpeg");
//     }
// #else
//     Q_UNUSED(str)
// #endif
// }
void Camera::setRtmpState(bool str)
{
#ifdef __arm__
    if (str) {
        const QString videoDev = detectVideoDevice();
        const QString command = QString(
            "ffmpeg -hide_banner -loglevel warning "
            "-f v4l2 -input_format mjpeg -video_size 320x240 -framerate 10 -i %1 "
            "-an -c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 -f flv %2 || "
            "ffmpeg -hide_banner -loglevel warning "
            "-f v4l2 -input_format yuyv422 -video_size 320x240 -framerate 10 -i %1 "
            "-an -c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 -f flv %2"
        ).arg(videoDev, QString(rtmpUrl));
        process->start("sh", QStringList() << "-c" << command);
    } else {
        process->kill();
        process->start("killall ffmpeg");
    }
#else
    Q_UNUSED(str)
#endif
}











void Camera::setRecordState(bool str)
{
#ifdef __arm__
    if (str) {
        const QString videoDev = detectVideoDevice();
        const QString audioDev = QFile::exists("/dev/snd/pcmC1D0c")
                                 ? QString("hw:1,0")
                                 : QString("hw:0,0");
        qDebug() << "[Record] enter setRecordState" << str;
        const QString command = QString(
            "ffmpeg -hide_banner -loglevel info -y "
            "-f v4l2 -thread_queue_size 64 -input_format mjpeg -video_size 320x240 -framerate 10 -i %1 "
            "-f alsa -thread_queue_size 64 -ar 16000 -ac 1 -i %2 "
            "-c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 "
            "-c:a pcm_s16le "
            "/usr/local/monitor_records/videoRecord%3.avi || "
            "ffmpeg -hide_banner -loglevel info -y "
            "-f v4l2 -thread_queue_size 64 -input_format yuyv422 -video_size 320x240 -framerate 10 -i %1 "
            "-f alsa -thread_queue_size 64 -ar 16000 -ac 1 -i %2 "
            "-c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 "
            "-c:a pcm_s16le "
            "/usr/local/monitor_records/videoRecord%3.avi"
        ).arg(videoDev, audioDev, QString::number(fileID));
        process->start("sh", QStringList() << "-c" << command);
        fileID++;
    } else {
        process->kill();
        process->start("killall ffmpeg");
    }
#else
    Q_UNUSED(str)
#endif
}

            // "ffmpeg -hide_banner -loglevel warning "
            // "-f v4l2 -input_format mjpeg -video_size 320x240 -framerate 10 -i %1 "
            // "-an -c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 -f flv %2 || "
            // "ffmpeg -hide_banner -loglevel warning "
            // "-f v4l2 -input_format yuyv422 -video_size 320x240 -framerate 10 -i %1 "
            // "-an -c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 -f flv %2"



































































// #include "camera.h"
// #include "secret.h"

// #include <QFile>
// #include <QString>
// #include <QStringList>
// #include <QDebug>

// namespace {
// QString detectVideoDevice()
// {
//     if (QFile::exists("/dev/video1")) return "/dev/video1"; // A31R50
//     if (QFile::exists("/dev/video2")) return "/dev/video2"; // 备用
//     return QString("/dev/video0");
// }
// }

// Camera::Camera(QObject *parent) : QObject(parent)
// {
//     process = new QProcess(this);
// }

// Camera::~Camera()
// {
// }

// void Camera::setCameraState(bool str)
// {
// #ifdef __arm__
//     if (str) {
//         qDebug() << "[Record] enter setCameraState" << str;
//         const QString videoDev = detectVideoDevice();
//         const QString command = QString(
//             // "gst-launch-1.0 -v v4l2src device=%1 ! "
//             // "'video/x-raw,format=YUY2,width=640,height=480,framerate=25/1' ! "
//             // "videoconvert ! fbdevsink sync=false").arg(videoDev);
//             "gst-launch-1.0 -v v4l2src device=%1 ! "
//             "'video/x-raw,format=GRAY8,width=640,height=960,framerate=25/1' ! "
//             "videoconvert ! videoscale ! "
//             "'video/x-raw,width=1024,height=600,framerate=25/1' ! "
//             "fbdevsink device=/dev/fb0 sync=false"
//         ).arg(videoDev);

//             // "gst-launch-1.0 -v v4l2src device=%1 ! "
//             // "'image/jpeg,width=640,height=480,framerate=25/1' ! "
//             // "jpegdec ! videoconvert ! fbdevsink sync=false").arg(videoDev);

//             // " gst-launch-1.0 -v v4l2src device=%1 ! "
//             // "'video/x-raw,format=YUY2,width=640,height=480,framerate=25/1' ! "
//             // "videoconvert ! videoscale ! "
//             // "'video/x-raw,width=800,height=600,framerate=25/1' ! "
//             // "videobox left=-112 right=-112 top=0 bottom=0 ! "
//             // "'video/x-raw,width=1024,height=600,framerate=25/1' ! "
//             // "videoconvert ! "
//             // "fbdevsink device=/dev/fb0 sync=false").arg(videoDev);

//             // "gst-launch-1.0 -v v4l2src device=%1 ! "
//             // "'image/jpeg,width=1280,height=720,framerate=25/1' ! "
//             // "jpegdec ! videoconvert ! videoscale ! "
//             // "'video/x-raw,width=1024,height=576,framerate=25/1' ! "
//             // "videobox top=-12 bottom=-12 left=0 right=0 ! "
//             // "'video/x-raw,width=1024,height=600,framerate=25/1' ! "
//             // "fbdevsink device=/dev/fb0 sync=false").arg(videoDev);

//         process->start("sh", QStringList() << "-c" << command);
//     } else {
//         process->kill();
//         process->start("killall gst-launch-1.0");
//     }
// #else
//     Q_UNUSED(str)
// #endif
// }










// // void Camera::setRtmpState(bool str)
// // {
// // #ifdef __arm__
// //     if (str) {
// //         const QString videoDev = detectVideoDevice();
// //         const QString command = QString(
// //             "ffmpeg -f v4l2 -input_format mjpeg -video_size 640x360 -framerate 25 -i %1 "
// //             "-vcodec h264 -preset ultrafast -f flv %2 || "
// //             "ffmpeg -f v4l2 -input_format yuyv422 -video_size 640x360 -framerate 25 -i %1 "
// //             "-vcodec h264 -preset ultrafast -f flv %2").arg(videoDev, QString(rtmpUrl));
// //         process->start("sh", QStringList() << "-c" << command);
// //     } else {
// //         process->kill();
// //         process->start("killall ffmpeg");
// //     }
// // #else
// //     Q_UNUSED(str)
// // #endif
// // }
// void Camera::setRtmpState(bool str)
// {
// #ifdef __arm__
//     if (str) {
//         const QString videoDev = detectVideoDevice();
//         const QString command = QString(
//             "ffmpeg -hide_banner -loglevel warning "
//             "-f v4l2 -input_format mjpeg -video_size 320x240 -framerate 10 -i %1 "
//             "-an -c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 -f flv %2 || "
//             "ffmpeg -hide_banner -loglevel warning "
//             "-f v4l2 -input_format yuyv422 -video_size 320x240 -framerate 10 -i %1 "
//             "-an -c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 -f flv %2"
//         ).arg(videoDev, QString(rtmpUrl));
//         process->start("sh", QStringList() << "-c" << command);
//     } else {
//         process->kill();
//         process->start("killall ffmpeg");
//     }
// #else
//     Q_UNUSED(str)
// #endif
// }











// void Camera::setRecordState(bool str)
// {
// #ifdef __arm__
//     if (str) {
//         const QString videoDev = detectVideoDevice();
//         const QString audioDev = QFile::exists("/dev/snd/pcmC1D0c")
//                                  ? QString("hw:1,0")
//                                  : QString("hw:0,0");
//         qDebug() << "[Record] enter setRecordState" << str;
//         const QString command = QString(
//             "ffmpeg -hide_banner -loglevel info -y "
//             "-f v4l2 -thread_queue_size 64 -input_format mjpeg -video_size 320x240 -framerate 10 -i %1 "
//             "-f alsa -thread_queue_size 64 -ar 16000 -ac 1 -i %2 "
//             "-c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 "
//             "-c:a pcm_s16le "
//             "/usr/local/monitor_records/videoRecord%3.avi || "
//             "ffmpeg -hide_banner -loglevel info -y "
//             "-f v4l2 -thread_queue_size 64 -input_format yuyv422 -video_size 320x240 -framerate 10 -i %1 "
//             "-f alsa -thread_queue_size 64 -ar 16000 -ac 1 -i %2 "
//             "-c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 "
//             "-c:a pcm_s16le "
//             "/usr/local/monitor_records/videoRecord%3.avi"
//         ).arg(videoDev, audioDev, QString::number(fileID));
//         process->start("sh", QStringList() << "-c" << command);
//         fileID++;
//     } else {
//         process->kill();
//         process->start("killall ffmpeg");
//     }
// #else
//     Q_UNUSED(str)
// #endif
// }

//             // "ffmpeg -hide_banner -loglevel warning "
//             // "-f v4l2 -input_format mjpeg -video_size 320x240 -framerate 10 -i %1 "
//             // "-an -c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 -f flv %2 || "
//             // "ffmpeg -hide_banner -loglevel warning "
//             // "-f v4l2 -input_format yuyv422 -video_size 320x240 -framerate 10 -i %1 "
//             // "-an -c:v h264 -pix_fmt yuv420p -b:v 300k -g 20 -f flv %2"
