import 'package:flutter/material.dart';
import 'package:dart_openai/dart_openai.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat Screen'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessage(message);
              },
            ),
          ),
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 8),
                  Text("Thinking..."),
                ],
              ),
            ),
          _buildInputField(),
        ],
      ),
    );
  }

  Widget _buildMessage(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: message.isUser ? Colors.blue[100] : Colors.grey[300],
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Text(message.text),
      ),
    );
  }

  Widget _buildInputField() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: const InputDecoration(
                hintText: 'Type your prompt here...',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (value) => _sendMessage(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }

  void _sendMessage() async {
    if (_textController.text.isEmpty) return;

    final userMessage = ChatMessage(text: _textController.text, isUser: true);

    setState(() {
      _messages.add(userMessage);
      _isTyping = true;
    });

    _textController.clear();

    final systemMessage = OpenAIChatCompletionChoiceMessageModel(
      content: [
        OpenAIChatCompletionChoiceMessageContentItemModel.text(
            ""
        ),
      ],
      role: OpenAIChatMessageRole.system,
    );

    final openAIMessages = [
      systemMessage,
      ..._messages.map((message) {
        return OpenAIChatCompletionChoiceMessageModel(
          content: [
            OpenAIChatCompletionChoiceMessageContentItemModel.text(message.text),
          ],
          role: message.isUser
              ? OpenAIChatMessageRole.user
              : OpenAIChatMessageRole.assistant,
        );
      }),
    ];

    try {
      // Create a chat completion request
      final chatCompletion = await OpenAI.instance.chat.create(
        model: "gpt-3.5-turbo",
        messages: openAIMessages,
      );

      // Get the response from the API
      final assistantResponse =
          chatCompletion.choices.first.message.content?.first.text ??
              "Sorry, I couldn't get a response.";

      final assistantMessage =
      ChatMessage(text: assistantResponse, isUser: false);

      setState(() {
        _messages.add(assistantMessage);
        _isTyping = false;
      });
    } catch (e) {
      final errorMessage = ChatMessage(
          text: "An error occurred: ${e.toString()}", isUser: false);
      setState(() {
        _messages.add(errorMessage);
        _isTyping = false;
      });
    }
  }
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}