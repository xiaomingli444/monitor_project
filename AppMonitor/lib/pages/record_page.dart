import 'package:flutter/material.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fijkplayer/fijkplayer.dart';
import '../common/secret.dart';

int _extractIndex(String name) {
  final matches = RegExp(r'(\d+)').allMatches(name);
  if (matches.isEmpty) return -1;
  return int.tryParse(matches.last.group(0) ?? '') ?? -1;
}

void _sortNames(List<String> paths) {
  paths.sort((a, b) {
    final ia = _extractIndex(a);
    final ib = _extractIndex(b);
    if (ia >= 0 && ib >= 0) return ib.compareTo(ia); // 新文件在前
    return b.compareTo(a);
  });
}


class RecordPage extends StatefulWidget {
  const RecordPage({super.key});

  @override
  _ReplaceWidgetState1 createState() => _ReplaceWidgetState1();
}

class _ReplaceWidgetState1 extends State<RecordPage> {
  String _showPage = "folderPage";

  Future fetchJsonData(String httpURL) async {
    final response = await http.get(Uri.parse(httpURL));

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      return jsonResponse;
      // return jsonDecode(response.body);
    }
    else { // 抛出异常
      throw Exception('Failed to load data');
    }
  }

  // 替换widget的函数
  void _replaceWidget(var showPage, {String? folderName, String? fileName}) {
    setState(() {
      if (folderName != null) {
        setFileUrl(folderName);
      }
      else if (fileName != null) {
        setFileRtmpUrl(fileName);
      }
      // 切换状态变量的值，这会触发重建并显示新的widget
      _showPage = showPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showPage == "folderPage") {
      return  Scaffold(
        body: Center(
          child: FutureBuilder(
            future: fetchJsonData(folderUrl),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                var dataMap = snapshot.data['data'] as Map<String, dynamic>;
                var pathsList = dataMap['paths'] as List<dynamic>;
                List<String> paths = pathsList.cast<String>();

                // 移除文件扩展名并按照时间排序 防止返回时报错
                // paths.sort((a, b) {
                //   // 提取时间字符串
                //   final String timeA = a.split('.mp4').first;
                //   final String timeB = b.split('.mp4').first;

                //   // 分离小时、分钟和秒
                //   final List<int> partsA = timeA.split('-').map(int.parse).toList();
                //   final List<int> partsB = timeB.split('-').map(int.parse).toList();

                //   // 比较小时、分钟和秒
                //   for (int i = 0; i < 3; i++) {
                //     if (partsA[i] != partsB[i]) {
                //       return partsA[i] - partsB[i];
                //     }
                //   }
                //   return 0; // 时间相同，返回0
                // });
                _sortNames(paths);

                return ListView.builder (
                    itemCount: paths.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 5.0),
                        child: ListTile(
                          leading: const Icon(Icons.folder),
                          title: Text(paths[index]),
                          tileColor: Colors.lightBlue,
                          splashColor: Colors.lightBlueAccent,
                          onTap: () {
                            _replaceWidget("filePage", folderName: paths[index]);
                          },
                        ),
                      );
                    }
                );
              }
              else if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }
              return const CircularProgressIndicator(); // 显示加载中指示器
            },
          ),
        ),
      );
    }
    else if (_showPage == "filePage") {
      return  Scaffold(
        body: Center(
          child: FutureBuilder(
            future: fetchJsonData(fileUrl),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                var dataMap = snapshot.data['data'] as Map<String, dynamic>;
                var pathsList = dataMap['paths'] as List<dynamic>;
                List<String> paths = pathsList.cast<String>();

                // 移除文件扩展名并按照时间排序
                // paths.sort((a, b) {
                //   // 提取时间字符串
                //   final String timeA = a.split('.mp4').first;
                //   final String timeB = b.split('.mp4').first;

                //   // 分离小时、分钟和秒
                //   final List<int> partsA = timeA.split('-').map(int.parse).toList();
                //   final List<int> partsB = timeB.split('-').map(int.parse).toList();

                //   // 比较小时、分钟和秒
                //   for (int i = 0; i < 3; i++) {
                //     if (partsA[i] != partsB[i]) {
                //       return partsA[i] - partsB[i];
                //     }
                //   }
                //   return 0; // 时间相同，返回0
                // });
                _sortNames(paths);

                return ListView.builder (
                    itemCount: paths.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 5.0),
                        child: ListTile(
                          leading: const Icon(Icons.file_open),
                          title: Text(paths[index]),
                          tileColor: Colors.lightBlueAccent,
                          splashColor: Colors.lightBlue,
                          onTap: () {
                            _replaceWidget("videoPage", fileName: paths[index]);
                          },
                        ),
                      );
                    }
                );
              }
              else if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }
              return const CircularProgressIndicator(); // 显示加载中指示器
            },
          ),
        ),
        floatingActionButton: FloatingActionButton(
            onPressed: () {
              _replaceWidget("folderPage");
            },
            child: const Icon(Icons.arrow_back)
        ),
      );
    }
    else {
      final FijkPlayer player = FijkPlayer();
      // 设置这些会降低延迟和打开速度变快
      player.setOption(1, "analyzemaxduration", 100);
      player.setOption(1, "probesize", 10240);
      player.setOption(1, "flush_packets", 1);
      player.setOption(4, "packet-buffering", 0);
      player.setOption(4, "framedrop", 1);
      player.setDataSource(fileRtmpUrl, autoPlay: true); // 设置rtmp源
      return Scaffold(
        body: Container(
          alignment: Alignment.center,
          child: FijkView(
            player: player,
          ),
        ),
        floatingActionButton: FloatingActionButton(
            onPressed: () {
              player.release(); // 销毁
              _replaceWidget("filePage");
            },
            child: const Icon(Icons.arrow_back)
        ),
      );
    }
  }
}

