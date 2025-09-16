import 'package:flutter/material.dart';
import 'login_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  final List<Map<String, dynamic>> _messages = [];

  final List<String> _popularTopics = [
    "Our Services",
    "Pricing Plans",
    "Schedule a Call",
    "Getting Started",
    "Live Support",
  ];

  final Map<String, String> _faqAnswers = {
    "Our Services":
    "We provide:\n• Flutter App Development 📱\n• Web Development 🌐\n• UI/UX Design 🎨\n• Backend Solutions ⚙️\nWould you like details on any one?",
    "Pricing Plans":
    "💰 Our pricing plans:\n• Basic: \$99/month\n• Standard: \$199/month\n• Premium: \$299/month\nWhich one should I explain more?",
    "Schedule a Call":
    "📅 Great! You can schedule a free consultation call here: https://calendly.com/ourteam",
    "Getting Started":
    "🚀 To get started:\n1. Sign up on our website\n2. Choose a plan\n3. Our team will onboard you within 24 hours!",
    "Live Support":
    "💬 Our live support is available 24/7. You can chat with a real agent anytime!",
  };

  void _sendMessage([String? preset]) {
    String message;
    if (preset != null) {
      message = preset;
    } else {
      if (_controller.text.trim().isEmpty) return;
      message = _controller.text.trim();
    }

    setState(() {
      _messages.add({
        "sender": "user",
        "text": message,
        "likes": 0,
        "liked": false
      });
    });

    if (preset == null) _controller.clear();

    Future.delayed(const Duration(milliseconds: 600), () {
      setState(() {
        _messages.add({
          "sender": "bot",
          "text": _faqAnswers[message] ?? "You said: \"$message\" 🤖",
          "likes": 0,
          "liked": false
        });
      });
    });
  }

  void _toggleLike(int index) {
    setState(() {
      bool alreadyLiked = _messages[index]["liked"] as bool;
      if (alreadyLiked) {
        _messages[index]["likes"] = (_messages[index]["likes"] as int) - 1;
      } else {
        _messages[index]["likes"] = (_messages[index]["likes"] as int) + 1;
      }
      _messages[index]["liked"] = !alreadyLiked;
    });
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Clear Chat"),
        content: const Text("Are you sure you want to clear all messages?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Clear"),
            onPressed: () {
              setState(() {
                _messages.clear();
              });
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Unihox Assistant"),
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                bool isUser = msg["sender"] == "user";
                bool liked = msg["liked"] as bool;
                int likes = msg["likes"] as int;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment:
                  isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                  children: [
                    if (!isUser) ...[
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/logo.png', // bot logo
                            width: 32,
                            height: 32,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 14),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: isUser ? Colors.blueAccent : Colors.grey,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg["text"],
                              style: TextStyle(
                                color: isUser ? Colors.white : Colors.white,
                                fontSize: 15,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    liked
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: liked ? Colors.red : Colors.grey,
                                    size: 20,
                                  ),
                                  onPressed: () => _toggleLike(index),
                                ),
                                Text(
                                  likes > 0 ? likes.toString() : '',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: liked ? Colors.red : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // Popular Topics Section
          Container(
            padding: const EdgeInsets.all(10),
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Popular Topics:",
                    style:
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _popularTopics.map((topic) {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        foregroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        textStyle: const TextStyle(fontSize: 14),
                      ),
                      onPressed: () => _sendMessage(topic),
                      child: Text(topic),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Input box + Clear Chat button
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              color: Colors.grey,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: "Type a message...",
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.deepPurple),
                    onPressed: _sendMessage,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    tooltip: "Clear Chat",
                    onPressed: _clearChat,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
