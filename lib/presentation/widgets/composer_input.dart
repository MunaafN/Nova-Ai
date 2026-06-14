import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/app_theme.dart';

class ComposerInput extends StatefulWidget {
  final Function(String) onSend;
  final bool isSending;
  final String hintText;

  const ComposerInput({
    super.key,
    required this.onSend,
    required this.isSending,
    this.hintText = 'Ask Nova anything...',
  });

  @override
  State<ComposerInput> createState() => _ComposerInputState();
}

class _ComposerInputState extends State<ComposerInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isTextEmpty = true;
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_textListener);
    _focusNode.addListener(_focusListener);
  }

  void _textListener() {
    setState(() {
      _isTextEmpty = _controller.text.trim().isEmpty;
    });
  }

  void _focusListener() {
    setState(() {
      _hasFocus = _focusNode.hasFocus;
    });
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isNotEmpty && !widget.isSending) {
      widget.onSend(text);
      _controller.clear();
      _focusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_textListener);
    _focusNode.removeListener(_focusListener);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startVoiceInput() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _VoiceInputSheet(),
    ).then((result) {
      if (result is String && result.isNotEmpty) {
        setState(() {
          _controller.text = result;
          _isTextEmpty = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 16.0),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.bgDark : AppTheme.bgLight,
        border: Border(
          top: BorderSide(
            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
            width: 1.0,
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF121214) : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _hasFocus
                        ? (isDark ? Colors.white54 : Colors.black54)
                        : (isDark ? AppTheme.borderDark : AppTheme.borderLight),
                    width: 1.0,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 1,
                        maxLines: 5,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? AppTheme.textPrimaryDark
                              : AppTheme.textPrimaryLight,
                        ),
                        decoration: InputDecoration(
                          hintText: widget.hintText,
                          hintStyle: TextStyle(
                            color: isDark
                                ? AppTheme.textSecondaryDark
                                : AppTheme.textSecondaryLight,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12.0,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.mic_none_rounded,
                        color: isDark
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                        size: 20,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      constraints: const BoxConstraints(),
                      onPressed: _startVoiceInput,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _isTextEmpty || widget.isSending ? null : _handleSend,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _isTextEmpty || widget.isSending
                      ? (isDark
                            ? const Color(0xFF1E1E20)
                            : Colors.grey.shade100)
                      : (isDark ? Colors.white : Colors.black),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _isTextEmpty || widget.isSending
                        ? (isDark ? AppTheme.borderDark : Colors.grey.shade200)
                        : Colors.transparent,
                    width: 1.0,
                  ),
                ),
                child: Center(
                  child: widget.isSending
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isDark
                                  ? AppTheme.textSecondaryDark
                                  : Colors.grey.shade400,
                            ),
                          ),
                        )
                      : Icon(
                          Icons.arrow_upward_rounded,
                          color: _isTextEmpty || widget.isSending
                              ? (isDark
                                    ? AppTheme.textSecondaryDark
                                    : Colors.grey.shade400)
                              : (isDark ? Colors.black : Colors.white),
                          size: 18,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceWaveform extends StatefulWidget {
  const _VoiceWaveform();

  @override
  State<_VoiceWaveform> createState() => _VoiceWaveformState();
}

class _VoiceWaveformState extends State<_VoiceWaveform>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _baseHeights = [10, 20, 26, 14, 22];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(5, (index) {
            final double heightFactor = 0.4 + (_controller.value * 0.6);
            final double currentHeight = _baseHeights[index] * heightFactor;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              width: 3.0,
              height: currentHeight,
              decoration: BoxDecoration(
                color: isDark ? Colors.white70 : Colors.black87,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }
}

class _VoiceInputSheet extends StatefulWidget {
  const _VoiceInputSheet();

  @override
  State<_VoiceInputSheet> createState() => _VoiceInputSheetState();
}

class _VoiceInputSheetState extends State<_VoiceInputSheet> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _transcript = '';
  String _statusMessage = 'Initializing microphone...';
  bool _isSpeechAvailable = false;
  bool _isSimulatedMode = false;
  bool _isPermissionDenied = false;

  final String _fullText =
      'Can you help me design a premium SaaS dashboard UI in Flutter?';
  int _charIndex = 0;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
  }

  void _initSpeech() async {
    if (!mounted) return;
    setState(() {
      _statusMessage = 'Requesting microphone permission...';
      _isPermissionDenied = false;
      _isSimulatedMode = false;
    });

    try {
      // 1. Request microphone permission explicitly
      var status = await Permission.microphone.status;
      if (!status.isGranted) {
        status = await Permission.microphone.request();
      }

      if (!status.isGranted) {
        if (mounted) {
          setState(() {
            _isSpeechAvailable = false;
            _isPermissionDenied = true;
            _statusMessage = 'Microphone permission denied.';
          });
        }
        return;
      }

      if (mounted) {
        setState(() {
          _statusMessage = 'Initializing speech recognizer...';
        });
      }

      // 2. Initialize speech to text
      bool available = await _speech.initialize(
        onStatus: (val) {
          debugPrint('Speech status: $val');
          if (val == 'notListening' && mounted) {
            setState(() {
              _isListening = false;
              _statusMessage = _transcript.isNotEmpty
                  ? 'Speech recognized'
                  : 'Tap visualizer to talk';
            });
          }
        },
        onError: (val) {
          debugPrint('Speech error: $val');
          if (mounted) {
            setState(() {
              _isSpeechAvailable = false;
              _isSimulatedMode = true;
              _statusMessage = 'Demo mode active.';
            });
            _startSimulatedTranscription();
          }
        },
      );

      if (mounted) {
        setState(() {
          _isSpeechAvailable = available;
          if (available) {
            _statusMessage = 'Listening...';
            _startListening();
          } else {
            _isSimulatedMode = true;
            _statusMessage = 'Speech recognition not available. Demo mode.';
            _startSimulatedTranscription();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSimulatedMode = true;
          _statusMessage = 'Demo mode active.';
        });
        _startSimulatedTranscription();
      }
    }
  }

  void _startListening() async {
    if (_isSpeechAvailable && !_isListening) {
      setState(() {
        _isListening = true;
        _transcript = '';
      });
      await _speech.listen(
        onResult: (val) {
          if (mounted) {
            setState(() {
              _transcript = val.recognizedWords;
              if (val.finalResult) {
                _isListening = false;
                _statusMessage = 'Speech recognized';
              }
            });
          }
        },
      );
    }
  }

  void _stopListening() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) {
        setState(() {
          _isListening = false;
          _statusMessage = 'Stopped';
        });
      }
    }
  }

  void _startSimulatedTranscription() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    for (int i = 0; i < _fullText.length; i++) {
      await Future.delayed(const Duration(milliseconds: 30));
      if (!mounted) return;
      setState(() {
        _charIndex++;
        _transcript = _fullText.substring(0, _charIndex);
      });
    }
    if (mounted) {
      setState(() {
        _statusMessage = 'Demo speech recognized';
      });
    }
  }

  @override
  void dispose() {
    if (_isSpeechAvailable) {
      _speech.stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18181B) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[700] : Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _isSimulatedMode ? 'Demo Mode (Simulated Input)' : _statusMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          if (_isSimulatedMode) ...[
            const SizedBox(height: 4),
            Text(
              'No physical microphone detected on emulator',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.grey[500] : Colors.grey[600],
              ),
            ),
          ],
          const SizedBox(height: 16),
          // Visualizer & microphone interactive toggle
          GestureDetector(
            onTap: () {
              if (_isSpeechAvailable) {
                if (_isListening) {
                  _stopListening();
                } else {
                  _startListening();
                }
              } else if (_isPermissionDenied) {
                _initSpeech();
              }
            },
            child: Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF121214)
                    : const Color(0xFFF4F4F5),
                shape: BoxShape.circle,
                border: Border.all(
                  color: _isListening
                      ? (isDark ? Colors.white54 : Colors.black54)
                      : (isDark
                            ? const Color(0xFF27272A)
                            : const Color(0xFFE4E4E7)),
                  width: 1.0,
                ),
              ),
              child: Center(
                child: _isListening || _isSimulatedMode
                    ? const SizedBox(height: 30, child: _VoiceWaveform())
                    : Icon(
                        _isSpeechAvailable
                            ? Icons.mic_rounded
                            : Icons.mic_off_rounded,
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                        size: 24,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Transcript display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF09090B) : const Color(0xFFF4F4F5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF27272A)
                    : const Color(0xFFE4E4E7),
              ),
            ),
            constraints: const BoxConstraints(minHeight: 80),
            child: Text(
              _transcript.isEmpty
                  ? (_isPermissionDenied
                        ? 'Microphone permission denied. Please allow mic permissions in system settings.'
                        : 'Listening for voice input...')
                  : _transcript,
              style: TextStyle(
                fontSize: 14,
                color: _transcript.isEmpty
                    ? (isDark ? Colors.grey[600] : Colors.grey[400])
                    : (isDark ? Colors.white : Colors.black),
                fontStyle: _transcript.isEmpty
                    ? FontStyle.italic
                    : FontStyle.normal,
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Option for simulator demo fallback
          if (!_isSpeechAvailable && !_isSimulatedMode) ...[
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('Use Simulated Demo Input'),
                style: TextButton.styleFrom(
                  foregroundColor: isDark ? Colors.white70 : Colors.black87,
                ),
                onPressed: () {
                  setState(() {
                    _isSimulatedMode = true;
                    _statusMessage = 'Demo Mode (Simulated Input)';
                  });
                  _startSimulatedTranscription();
                },
              ),
            ),
            const SizedBox(height: 12),
          ],
          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: isDark ? Colors.white : Colors.black,
                    side: BorderSide(
                      color: isDark
                          ? const Color(0xFF27272A)
                          : const Color(0xFFE4E4E7),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _transcript.isEmpty
                      ? null
                      : () => Navigator.of(context).pop(_transcript),
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : Colors.black,
                    foregroundColor: isDark ? Colors.black : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Insert text'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
