import 'package:flutter/material.dart';
import 'dart:io'; // IO操作
import 'dart:convert'; // 编码库
import '../common/secret.dart';


class MessagePage extends StatefulWidget {
  const MessagePage({super.key});

  @override
  _MessagePageState createState() => _MessagePageState();
}

class _MessagePageState extends State<MessagePage> {
  final List<ChatMessage> _messages = [
    ChatMessage("尝试发送消息开始聊天", isMe: true),
  ];

  final TextEditingController _textController = TextEditingController();
  final String _serverHost = serverIP;
  final int _serverPort = serverPort;
  late Socket socket;

  @override
  void initState() { // 进入界面就开始连接
    super.initState();
    _connectToServer();
  }

  void _connectToServer() async { // 异步连接服务器函数
    try {
      socket = await Socket.connect(_serverHost, _serverPort);
      socket.listen((List<int> data) {
        setState(() { // 检测到socket更新
          _messages.add(ChatMessage(utf8.decode(data), isMe: false));
        });
      },
        onError: (error) { // 表示异常
          print('Error: $error');
        },
      );
    }
    catch (e) {
      print('Disconnect from server'); // 连接服务器报错
    }
  }

  void _handleSendMessage() {
    socket.write(_textController.text);
    setState(() {
      _messages.add(ChatMessage(_textController.text, isMe: true));
      _textController.clear();
    });
  }

  Widget _buildMessageWidget(ChatMessage message) { // 显示消息内容的控件
    if (message.isMe) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 2.0),
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Text(
                message.content,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 2.0),
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Text(
                message.content,
              ),
            ),
          ),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          Flexible(
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              reverse: false, // 在顶部显示消息
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageWidget(_messages[index]);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _textController,
                    onSubmitted: (text) {
                      _handleSendMessage();
                    },
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: Color(0xCBADCBFF),
                      hintText: 'Send a message',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  color: const Color(0xCB61738F),
                  onPressed: () {
                    _handleSendMessage();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChatMessage { // 消息类
  final String content;
  final bool isMe;

  ChatMessage(this.content, {this.isMe = false});
}
