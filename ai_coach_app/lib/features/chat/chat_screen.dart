import 'package:flutter/material.dart';
import 'chat_api.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  
  final ChatApi _chatApi = ChatApi();

  final List<_Message> _messages = [];

  bool _isLoading = false;

  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    // We use postFrameCallback to wait for the UI to finish drawing the new bubble
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_Message(text: text, isUser: true));
      _isLoading = true; // Start loading
    });
    _controller.clear();

    // SCROLL AFTER USER MSG
    _scrollToBottom();

    try {
      final reply = await _chatApi.sendMessage(text);
      setState(() {
        _messages.add(_Message(text: reply, isUser: false));
        _isLoading = false; // Stop loading
      });
    } catch (e) {
      setState(() {
        _messages.add(_Message(text: 'Error contacting server.', isUser: false));
        _isLoading = false; // Stop loading
      });
    }
  }


@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: const Text('Coach Chat')),
    body: Column(
      children: [
        Expanded(

          child: ListView.builder(

            controller: _scrollController, // Attach controller here

            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            
            padding: const EdgeInsets.all(12),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final msg = _messages[index];
              return Align(
                alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: msg.isUser 
                        ? Colors.indigo  // Deep indigo for you
                        : Colors.grey[200], // Soft grey for the AI
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(msg.isUser ? 16 : 0), // Point for AI
                      bottomRight: Radius.circular(msg.isUser ? 0 : 16), // Point for User
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  // decoration: BoxDecoration(
                  //   color: msg.isUser
                  //       ? Colors.indigo.withOpacity(0.15)
                  //       : Colors.grey.withOpacity(0.2),
                  //   borderRadius: BorderRadius.circular(12),

                  // ),

                  child: MarkdownBody(
                    data: msg.text,
                    styleSheet: MarkdownStyleSheet(
                      p: TextStyle(
                        color: msg.isUser ? const Color.fromARGB(255, 250, 250, 250) : Colors.black87,
                        fontSize: 16,
                      ),
                      // This part handles technical code formatting for your CS projects
                      code: TextStyle(
                        backgroundColor: msg.isUser 
                            ? Colors.indigo.shade100 
                            : Colors.grey.shade300,
                        fontFamily: 'monospace',
                        fontSize: 14,
                      ),
                      codeblockDecoration: BoxDecoration(
                        color: msg.isUser ? Colors.indigo.shade50 : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        //  THE SPINNER ISSSS HEREEE 
        
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),


        // INPUT BAR ISSSS HEREEE 

          // Input Bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Type your message...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _sendMessage,
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class _Message {
  final String text;
  final bool isUser;

  _Message({required this.text, required this.isUser});
}
