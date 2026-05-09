import 'package:flutter/material.dart';
import 'package:fijkplayer/fijkplayer.dart';
import '../common/secret.dart';

class MonitorPage extends StatefulWidget {
  const MonitorPage({super.key});

  @override
  State<MonitorPage> createState() => _RtmpPlayerPageState();
}

class _RtmpPlayerPageState extends State<MonitorPage> {
  final FijkPlayer player = FijkPlayer();
  IconData _iconData = Icons.pause; // 按键图标

  @override
  void initState() {
    super.initState();
    // 设置这些会降低延迟和打开速度变快
    player.setOption(1, "analyzemaxduration", 100);
    player.setOption(1, "probesize", 10240);
    player.setOption(1, "flush_packets", 1);
    player.setOption(4, "packet-buffering", 0);
    player.setOption(4, "framedrop", 1);
    player.setDataSource(rtmpUrl, autoPlay: true);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        child: FijkView(
          player: player,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            if (player.value.state == FijkState.started) {
              player.pause();
            }
            else {
              player.start();
            }
          });
          _iconData = (_iconData == Icons.pause)
              ? Icons.play_arrow
              : Icons.pause;
        },
        child: Icon(_iconData)
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    player.release();
  }
}
