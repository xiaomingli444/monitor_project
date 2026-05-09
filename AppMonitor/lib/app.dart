import 'package:flutter/material.dart';
import './pages/message_page.dart';
import './pages/record_page.dart';
import './pages/monitor_page.dart';
import './pages/me_page.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  MainState createState() => MainState();
}

class MainState extends State<App> {
  var _currentIndex = 0;

  MonitorPage monitor = const MonitorPage();
  MessagePage message = const MessagePage();
  RecordPage record = const RecordPage();
  MePage me = const MePage();

  //根据当前索引返回不同的页面
  currentPage() {
    switch (_currentIndex) {
      case 0:
        return monitor;
      case 1:
        return message;
      case 2:
        return record;
      case 3:
        return me;
      default:
    }
  }

  //渲染某个菜单项 传入菜单标题 图片路径或图标
  _popupMenuItem(String title, {String? imagePath, IconData? icon}) {
    return PopupMenuItem(
      child: Row(
        children: <Widget>[
          //判断是使用图片路径还是图标
          imagePath != null
              ? Image.asset(
            imagePath,
            width: 32.0,
            height: 32.0,
          )
              : SizedBox(
            width: 32.0,
            height: 32.0,
            child: Icon(
              icon,
              color: Colors.grey,
            ),
          ),
          //显示菜单项文本内容
          Container(
            padding: const EdgeInsets.only(left: 20.0),
            child: Text(
              title,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold (

      appBar: AppBar(
        title: const Text('APPMonitor'),
        actions: <Widget> [
          Padding(
            //左右内边距
            padding: const EdgeInsets.only(left: 30.0, right: 20.0),
            child: GestureDetector(
              onTap: () {
                //弹出菜单
                showMenu(
                  context: context,
                  //定位在界面的右上角
                  position: const RelativeRect.fromLTRB(500.0, 76.0, 10.0, 0.0),
                  //展示所有菜单项
                  items: <PopupMenuEntry>[
                    _popupMenuItem('添加设备', imagePath: "images/monitor_normal.png"),
                  ],
                );
              },
              //菜单按钮
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar (
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: ((index) {
          setState(() {
            _currentIndex = index;
          });
        }),
        items: [
          BottomNavigationBarItem (
              label: '监控',
              icon: _currentIndex == 0
                  ? Image.asset(
                'images/monitor_pressed.png', width: 32.0, height: 28.0, color: const Color(0xFF46c01b),
              )
                  : Image.asset (
                'images/monitor_normal.png', width: 32.0, height: 28.0, color: const Color(0xff999999),
              )
          ),
          BottomNavigationBarItem (
              label: '聊天',
              icon: _currentIndex == 1
                  ? Image.asset(
                'images/chat_pressed.png', width: 32.0, height: 28.0, color: const Color(0xFF46c01b),
              )
                  : Image.asset (
                'images/chat_normal.png', width: 32.0, height: 28.0, color: const Color(0xff999999),
              )
          ),
          BottomNavigationBarItem (
              label: '回放',
              icon: _currentIndex == 2
                  ? Image.asset(
                'images/record_pressed.png', width: 32.0, height: 28.0, color: const Color(0xFF46c01b),
              )
                  : Image.asset (
                'images/record_normal.png', width: 32.0, height: 28.0, color: const Color(0xff999999),
              )
          ),
          BottomNavigationBarItem (
              label: '我的',
              icon: _currentIndex == 3
                  ? Image.asset(
                'images/me_pressed.png', width: 32.0, height: 28.0, color: const Color(0xFF46c01b),
              )
                  : Image.asset (
                'images/me_normal.png', width: 32.0, height: 28.0, color: const Color(0xff999999),
              )
          ),
        ],
        selectedItemColor: const Color(0xFF46c01b),
        unselectedItemColor: const Color(0xff999999),
      ),
      body: currentPage(),
    );
  }
}
