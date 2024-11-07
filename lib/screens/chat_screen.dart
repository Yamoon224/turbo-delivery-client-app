import 'dart:ui';

import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:path_provider/path_provider.dart';

import '../routes/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/appcolors.dart';
import '../widgets/gradient_text.dart';
import '../widgets/primary_button.dart';
import '../widgets/secondary_button.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.shopName,
    required this.shopImage,
    required this.item,
    this.isCustomerService = false,
  });

  final String shopName;
  final String shopImage;
  final Map<String, dynamic> item;
  final bool isCustomerService;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool isRecording = false;
  bool isEmojiPickerVisible = false;
  String? audioPath;

  Map<String, String> formStates = {};
  bool _showActionButtons = false;

  @override
  void initState() {
    super.initState();

    if (widget.isCustomerService) {
      _messages.add({
        'type': 'text',
        'content':
            "Cher client, votre commande a été prise en compte vous allez recevoir votre repas dans pratiquement\n47 min. Vous pouvez suivre le progression de votre commande sur la carte.",
        'time': DateTime.now(),
        'isMe': false,
        'isAdmin': true,
      });
    } else {
      _messages.add({
        'type': 'text',
        'content':
            "Discuter via Turbo Delivery pour des raisons de sécurité\n• Exigez le paiement après livraison\n• Commandez via Turbo Delivery",
        'time': DateTime(2023, 1, 1, 13, 58),
        'isMe': false,
        'isAdmin': true,
      });

      // Ajout du message système
      _messages.add({
        'type': 'system',
        'content': "Formulaire de livraison à domicile",
        'time': DateTime.now(),
      });

      // Ajout du formulaire
      _messages.add({
        'type': 'form',
        'content': {
          'subtitle': 'Nouvelle commande',
          'details': '3 robe | 102 000 F',
          'fields': [
            {'icon': TablerIcons.map_pin_filled, 'label': 'Lieu de reception'},
            {'icon': TablerIcons.user, 'label': 'Destinataire', 'value': 'Moi'},
            {'icon': TablerIcons.phone, 'label': 'Numéro de téléphone'},
          ],
        },
        'time': DateTime.now(),
        'isMe': false,
      });
    }
  }

  String _formatTime(DateTime time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  void _sendMessage() {
    if (_messageController.text.isNotEmpty) {
      setState(() {
        // Vérifiez si c'est le premier message de l'utilisateur
        if (!_messages.any((message) => message['isMe'] == true)) {
          _messages.add({
            'type': 'system',
            'content': "La conversation avec votre vendeur a démarré",
            'time': DateTime.now(),
          });
        }
        _messages.add({
          'type': 'text',
          'content': _messageController.text,
          'time': DateTime.now(),
          'isMe': true,
        });
        _messageController.clear();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Future<void> _toggleRecording() async {
    if (!isRecording) {
      await _startRecording();
    } else {
      await _stopRecording();
    }
  }

  Future<void> _startRecording() async {
    try {
      Directory tempDir = await getTemporaryDirectory();
      audioPath =
          '${tempDir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.aac';
      setState(() {
        isRecording = true;
      });
    } catch (e) {
      print("Erreur lors du démarrage de l'enregistrement : $e");
    }
  }

  Future<void> _stopRecording() async {
    try {
      setState(() {
        isRecording = false;
      });
      if (audioPath != null) {
        _sendAudioMessage(audioPath!);
      }
    } catch (e) {
      print("Erreur lors de l'arrêt de l'enregistrement : $e");
    }
  }

  void _sendAudioMessage(String audioFilePath) {
    setState(() {
      _messages.add({
        'type': 'audio',
        'content': audioFilePath,
        'time': DateTime.now(),
        'isMe': true,
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _pickAndSendFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.image,
      );

      if (result != null) {
        List<PlatformFile> files = result.files;
        List<String> imagePaths = [];

        for (var file in files) {
          if (file.path != null) {
            imagePaths.add(file.path!);
          }
        }

        if (imagePaths.isNotEmpty) {
          setState(() {
            _messages.add({
              'type': 'multi_image',
              'content': imagePaths,
              'time': DateTime.now(),
              'isMe': true,
            });
          });

          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollController.animateTo(
              0.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          });
        }
      }
    } catch (e) {
      print("Erreur lors de la sélection des fichiers : $e");
    }
  }

  String _getMessageDate(DateTime messageTime) {
    final now = DateTime.now();
    if (messageTime.year == now.year &&
        messageTime.month == now.month &&
        messageTime.day == now.day) {
      return "Aujourd'hui";
    } else if (messageTime.year == now.year &&
        messageTime.month == now.month &&
        messageTime.day == now.day - 1) {
      return "Hier";
    } else {
      return "${messageTime.day}/${messageTime.month}/${messageTime.year}";
    }
  }

  void _handleFormAction(String formId, String action) {
    setState(() {
      formStates[formId] = action;
      if (action == 'cancel') {
        _messages.add({
          'type': 'system',
          'content': "Vous avez annulé la demande",
          'time': DateTime.now(),
        });
      } else if (action == 'confirm') {
        _messages.add({
          'type': 'system',
          'content':
              "Vous avez approuvé votre accord, un code vous sera envoyé en Inbox lorsque le coursier aura reçu du vendeur votre commande.\nBonne chance pour la suite",
          'time': DateTime.now(),
        });
        _showActionButtons = true; // Afficher les boutons après confirmation
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Stack(
          alignment: Alignment.center,
          children: [
            widget.isCustomerService
                ? const Text(
                    'Turbo Service',
                    style: TextStyle(
                      color: Color(0xFFEF4444),
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 23,
                        width: 23,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(widget.shopImage),
                            fit: BoxFit.cover,
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(widget.shopName),
                    ],
                  ),
          ],
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.zero,
                  itemCount: _messages.length,
                  reverse: true,
                  itemBuilder: (context, index) {
                    final message = _messages[_messages.length - 1 - index];
                    final messageDate = _getMessageDate(message['time']);
                    final showDate = index == _messages.length - 1 ||
                        _getMessageDate(_messages[_messages.length - 2 - index]
                                ['time']) !=
                            messageDate;

                    if (message['type'] == 'form') {
                      String formId = message['id'] ?? 'default';
                      return FormMessageBubble(
                        formData: message['content'],
                        time: _formatTime(message['time']),
                        shopImage: widget.shopImage,
                        shopName: widget.shopName,
                        actionTaken: formStates[formId],
                        onAction: (action) => _handleFormAction(formId, action),
                      );
                    }

                    return Column(
                      children: [
                        if (showDate)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.lightGrey.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                messageDate,
                                style: AppTextStyles.body(),
                              ),
                            ),
                          ),
                        if (message['type'] == 'audio')
                          AudioMessageBubble(
                            isMe: message['isMe'],
                            audioPath: message['content'],
                            time: _formatTime(message['time']),
                            userProfileImage: 'assets/images/profil.jpeg',
                          )
                        else if (message['type'] == 'file')
                          FileMessageBubble(
                            isMe: message['isMe'],
                            fileName: message['name'],
                            time: _formatTime(message['time']),
                            userProfileImage: 'assets/images/profil.jpeg',
                          )
                        else if (message['type'] == 'image')
                          ImageMessageBubble(
                            isMe: message['isMe'],
                            imagePath: message['content'],
                            time: _formatTime(message['time']),
                            userProfileImage: 'assets/images/profil.jpeg',
                          )
                        else if (message['type'] == 'system')
                          SystemMessage(message: message['content'])
                        else if (message['type'] == 'text' &&
                            message['isAdmin'] == true)
                          AdminMessageBubble(
                            message: message['content'],
                            time: _formatTime(message['time']),
                          )
                        else if (message['type'] == 'multi_image')
                          MultiImageMessageBubble(
                            isMe: message['isMe'],
                            imagePaths: message['content'],
                            time: _formatTime(message['time']),
                            userProfileImage: 'assets/images/profil.jpeg',
                          )
                        else
                          ChatBubble(
                            userProfileImage: 'assets/images/profil.jpeg',
                            isMe: message['isMe'],
                            message: message['content'],
                            time: _formatTime(message['time']),
                          ),
                      ],
                    );
                  },
                ),
              ),
              Container(
                height: 100,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        style: AppTextStyles.body(),
                        decoration: InputDecoration(
                          hintText: 'Message',
                          hintStyle:
                              AppTextStyles.body(color: AppColors.mediumGrey),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide:
                                const BorderSide(color: AppColors.lightGrey),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide:
                                const BorderSide(color: AppColors.lightGrey),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide:
                                const BorderSide(color: AppColors.lightGrey),
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(TablerIcons.plus),
                            onPressed: _pickAndSendFiles,
                          ),
                        ),
                        onSubmitted: (_) =>
                            _sendMessage(), // Permet d'envoyer avec la touche Entrée
                      ),
                    ),
                    IconButton(
                      icon: const Icon(TablerIcons.send),
                      onPressed: _sendMessage,
                    ),
                    IconButton(
                      icon: Icon(isRecording
                          ? TablerIcons.microphone_off
                          : TablerIcons.microphone),
                      onPressed: _toggleRecording,
                    ),
                  ],
                ),
              ),
            ],
          ),
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 63,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      margin: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.lightGrey.withOpacity(0.8),
                            offset: const Offset(0, 1),
                            spreadRadius: 1,
                            blurRadius: 1,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              image: DecorationImage(
                                image: AssetImage(widget.item['imagePath']),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(
                              widget.item['title'],
                              style: AppTextStyles.body(),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: !widget.isCustomerService
                                ? () {
                                    Navigator.pop(context);
                                  }
                                : () {
                                    print(widget.isCustomerService);
                                    Navigator.pushNamed(
                                        context, AppRoutes.racescreen,
                                        arguments: {
                                          "hasOrder": true,
                                          "orderItem": widget.item,
                                        });
                                  },
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 15),
                              backgroundColor: const Color(0xFFEF4444),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: Text(
                              widget.isCustomerService
                                  ? "Voir la course"
                                  : "Voir l'annonce",
                              style: AppTextStyles.body(color: AppColors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_showActionButtons)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  // Logique pour contacter le service client
                                },
                                style: ElevatedButton.styleFrom(
                                  elevation: 1,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Text(
                                  "Contacter le service client",
                                  style: AppTextStyles.body(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.cancelorderscreen,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  elevation: 1,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Text(
                                  "Annuler la commande",
                                  style: AppTextStyles.body(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatBubble extends StatelessWidget {
  final bool isMe;
  final String message;
  final String time;
  final String userProfileImage;

  const ChatBubble({
    Key? key,
    required this.isMe,
    required this.message,
    required this.time,
    required this.userProfileImage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe)
            CircleAvatar(
              backgroundImage: AssetImage(userProfileImage),
              radius: 20,
            ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.6,
            ),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xFFEF4444) : const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    message,
                    style: AppTextStyles.body(
                      color: isMe ? AppColors.white : AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: AppTextStyles.body(
                        color: isMe ? AppColors.white : AppColors.black),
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

class AudioMessageBubble extends StatefulWidget {
  final bool isMe;
  final String audioPath;
  final String time;
  final String userProfileImage;

  const AudioMessageBubble({
    Key? key,
    required this.isMe,
    required this.audioPath,
    required this.time,
    required this.userProfileImage,
  }) : super(key: key);

  @override
  _AudioMessageBubbleState createState() => _AudioMessageBubbleState();
}

class _AudioMessageBubbleState extends State<AudioMessageBubble> {
  //FlutterSoundPlayer _player = FlutterSoundPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    // _player.openPlayer().then((_) {
    //   _player.setSubscriptionDuration(const Duration(milliseconds: 50));
    //   _player.onProgress!.listen((e) {
    //     setState(() {
    //       _duration = e.duration;
    //       _position = e.position;
    //     });
    //   });
    // });
  }

  @override
  void dispose() {
    // _player.closePlayer();
    super.dispose();
  }

  // Future<void> _playPause() async {
  //   if (_player.isStopped) {
  //     await _player.startPlayer(fromURI: widget.audioPath);
  //     setState(() => _isPlaying = true);
  //   } else {
  //     await _player.stopPlayer();
  //     setState(() => _isPlaying = false);
  //   }
  // }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      child: Row(
        mainAxisAlignment:
            widget.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!widget.isMe)
            CircleAvatar(
              backgroundImage: AssetImage(widget.userProfileImage),
              radius: 20,
            ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.6,
            ),
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: widget.isMe ? Color(0xFFB3FCB1) : Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                            _isPlaying
                                ? TablerIcons.player_pause
                                : TablerIcons.player_play,
                            size: 24),
                        onPressed: () {},
                        //_playPause,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Audio', style: AppTextStyles.body()),
                            SizedBox(height: 4),
                            Container(
                              width: 150,
                              child: LinearProgressIndicator(
                                value: _duration.inMilliseconds > 0
                                    ? _position.inMilliseconds /
                                        _duration.inMilliseconds
                                    : 0.0,
                                backgroundColor: Colors.grey[300],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    widget.isMe
                                        ? AppColors.primaryOrange
                                        : Colors.blue),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_formatDuration(_position)} / ${_formatDuration(_duration)}',
                              style: AppTextStyles.body(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.time,
                    style: AppTextStyles.body(),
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

class FileMessageBubble extends StatelessWidget {
  final bool isMe;
  final String fileName;
  final String time;
  final String userProfileImage;

  const FileMessageBubble({
    Key? key,
    required this.isMe,
    required this.fileName,
    required this.time,
    required this.userProfileImage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe)
            CircleAvatar(
              backgroundImage: AssetImage(userProfileImage),
              radius: 20,
            ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.6,
            ),
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isMe ? Color(0xFFB3FCB1) : Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(TablerIcons.file, size: 24),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          fileName,
                          style: AppTextStyles.body(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: AppTextStyles.body(),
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

class ImageMessageBubble extends StatelessWidget {
  final bool isMe;
  final String imagePath;
  final String time;
  final String userProfileImage;

  const ImageMessageBubble({
    Key? key,
    required this.isMe,
    required this.imagePath,
    required this.time,
    required this.userProfileImage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe)
            CircleAvatar(
              backgroundImage: AssetImage(userProfileImage),
              radius: 20,
            ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.6,
            ),
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isMe ? Color(0xFFB3FCB1) : Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      _showImageDialog(context);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(imagePath),
                        fit: BoxFit.cover,
                        width: 200,
                        height: 200,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: AppTextStyles.body(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            width: double.infinity,
            height: double.infinity,
            child: Stack(
              children: [
                InteractiveViewer(
                  panEnabled: true,
                  boundaryMargin: EdgeInsets.all(20),
                  minScale: 0.5,
                  maxScale: 4,
                  child: Image.file(
                    File(imagePath),
                    fit: BoxFit.contain,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: IconButton(
                    icon: const Icon(TablerIcons.x, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AdminMessageBubble extends StatelessWidget {
  final String message;
  final String time;

  const AdminMessageBubble({
    super.key,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundImage: AssetImage('assets/images/turboicon.png'),
                radius: 15,
              ),
              const SizedBox(width: 5),
              Text(
                'Turbo Delivery',
                style: AppTextStyles.body(),
              ),
            ],
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 30),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.lightGrey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Text(
                  //   "Bonjour cher client !\nVeuillez suivre ces instructions pour une bonne transaction",
                  //   style: AppTextStyles.body(fontWeight: "bold"),
                  // ),
                  // const SizedBox(height: 4),
                  Text(
                    message,
                    style: AppTextStyles.body(color: AppColors.black),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      time,
                      style: AppTextStyles.body(color: AppColors.black),
                    ),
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

class SystemMessage extends StatelessWidget {
  final String message;

  const SystemMessage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 16.0),
      child: GradientText(
        message,
        style: AppTextStyles.body(size: "text7"),
      ),
    );
  }
}

class MultiImageMessageBubble extends StatelessWidget {
  final bool isMe;
  final List<String> imagePaths;
  final String time;
  final String userProfileImage;

  const MultiImageMessageBubble({
    Key? key,
    required this.isMe,
    required this.imagePaths,
    required this.time,
    required this.userProfileImage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe)
            CircleAvatar(
              backgroundImage: AssetImage(userProfileImage),
              radius: 20,
            ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.6,
            ),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xFFEF4444) : Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                    ),
                    itemCount: imagePaths.length > 4 ? 4 : imagePaths.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          _showImageDialog(context, imagePaths[index]);
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                File(imagePaths[index]),
                                fit: BoxFit.cover,
                              ),
                              if (index == 3 && imagePaths.length > 4)
                                Container(
                                  color: Colors.black.withOpacity(0.6),
                                  child: Center(
                                    child: Text(
                                      '+${imagePaths.length - 4}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: AppTextStyles.body(color: AppColors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageDialog(BuildContext context, String imagePath) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Stack(
              children: [
                InteractiveViewer(
                  panEnabled: true,
                  boundaryMargin: EdgeInsets.all(20),
                  minScale: 0.5,
                  maxScale: 4,
                  child: Image.file(
                    File(imagePath),
                    fit: BoxFit.contain,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: IconButton(
                    icon: const Icon(TablerIcons.x, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class FormMessageBubble extends StatelessWidget {
  final Map<String, dynamic> formData;
  final String time;
  final String shopImage;
  final String shopName;
  final String? actionTaken;
  final Function(String) onAction;

  const FormMessageBubble({
    Key? key,
    required this.formData,
    required this.time,
    required this.shopImage,
    required this.shopName,
    required this.actionTaken,
    required this.onAction,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundImage: AssetImage(shopImage),
                radius: 15,
              ),
              const SizedBox(width: 5),
              Text(
                shopName,
                style: AppTextStyles.body(),
              ),
            ],
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.95,
            ),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 30),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightGrey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset('assets/images/box.png',
                          width: 34, height: 34),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formData['subtitle'],
                            style: AppTextStyles.body(fontWeight: "bold"),
                          ),
                          Text(
                            formData['details'],
                            style:
                                AppTextStyles.body(color: AppColors.mediumGrey),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ...formData['fields'].map<Widget>((field) {
                    return Padding(
                        padding: const EdgeInsets.only(bottom: 8, left: 30),
                        child: SizedBox(
                          height: 40,
                          child: TextFormField(
                            enabled: actionTaken == null ||
                                field['label'] == 'Message',
                            decoration: InputDecoration(
                              prefixIcon: Icon(
                                field['icon'],
                                size: 20,
                                color: AppColors.mediumGrey.withOpacity(0.8),
                              ),
                              suffixIcon: field['value'] != null
                                  ? Container(
                                      height: 20,
                                      width: 20,
                                      margin: const EdgeInsets.only(
                                          right: 10, top: 10, bottom: 10),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryRed,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Center(
                                        child: Text(
                                          field['value'],
                                          style: AppTextStyles.body(
                                              size: 'text7',
                                              color: AppColors.white),
                                        ),
                                      ))
                                  : field['label'] == 'Lieu de reception'
                                      ? Image.asset(
                                          'assets/images/mapsmallicon.png',
                                          width: 20,
                                          height: 20,
                                        )
                                      : null,
                              hintText: field['label'],
                              hintStyle: AppTextStyles.body(
                                color: AppColors.mediumGrey.withOpacity(0.8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 12),
                              border: OutlineInputBorder(
                                borderSide: const BorderSide(
                                    color: AppColors.lightGrey),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                    color: AppColors.lightGrey),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                    color: AppColors.lightGrey),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                    color:
                                        AppColors.lightGrey.withOpacity(0.5)),
                              ),
                            ),
                            style: AppTextStyles.body(
                              color: actionTaken == null ||
                                      field['label'] == 'Message'
                                  ? AppColors.black
                                  : AppColors.mediumGrey,
                            ),
                          ),
                        ));
                  }).toList(),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.only(left: 30),
                    height: 30,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (actionTaken == null)
                          Expanded(
                            child: PrimaryButton(
                              fontSize: 'text7',
                              text: "Je suis d'accord",
                              onPressed: () => onAction('confirm'),
                            ),
                          ),
                        if (actionTaken == null) const SizedBox(width: 8),
                        if (actionTaken == null)
                          SecondaryButton(
                            fontSize: 'text7',
                            text: "Annuler",
                            onPressed: () => onAction('cancel'),
                          ),
                        if (actionTaken != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 5, horizontal: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF4444),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              actionTaken == 'cancel' ? "Annulé" : "Envoyé",
                              style: AppTextStyles.body(
                                  color: AppColors.white,
                                  fontWeight: "bold",
                                  size: 'text7'),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      time,
                      style: AppTextStyles.body(color: AppColors.mediumGrey),
                    ),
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
