import 'dart:async';
import 'dart:convert';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:pusher_client_socket/pusher_client_socket.dart';
import 'package:http/http.dart' as http;

class WebRTCService {
  RTCPeerConnection? _peerConnection;
  PusherClient? _pusher;
  Channel? _channel;

  // ✅ Apna ngrok URL ya local IP yahan daalo
  final String baseUrl =
      'https://curtis-nonocclusive-rotatably.ngrok-free.dev/api';

  // ✅ Reverb credentials (.env se)
  final String _pusherKey = 'iyx0iavvn0iuwcwmj342';
  final String _pusherHost = '10.35.67.232';
  final int _pusherPort = 8080;

  // Xirsys TURN credentials
  final String _xirsysIdent = 'naushad';
  final String _xirsysSecret = 'dfc56880-13c5-11f1-9d55-0242ac140002';
  final String _xirsysChannel = 'azan-app';

  String? _roomId;
  String? _authToken;

  // Callback jab audio stream aaye
  Function(MediaStream)? onRemoteStream;

  // ========== ICE SERVERS ==========
  Future<Map<String, dynamic>> _getIceServers() async {
    try {
      final response = await http.put(
        Uri.parse('https://global.xirsys.net/_turn/$_xirsysChannel'),
        headers: {
          'Authorization':
              'Basic ${base64Encode(utf8.encode('$_xirsysIdent:$_xirsysSecret'))}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'format': 'urls'}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ ICE Servers loaded');
        return {'iceServers': data['v']['iceServers']};
      }
    } catch (e) {
      print('❌ Xirsys error: $e');
    }
    return {
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
      ],
    };
  }

  // ========== PUSHER CONNECT ==========
  Future<void> _connectPusher(String roomId) async {
    final options = PusherOptions(
      key: _pusherKey,
      host: _pusherHost,
      wsPort: _pusherPort,
      encrypted: false,
    );

    _pusher = PusherClient(options);
    _pusher!.connect();

    _channel = _pusher!.channel('room.$roomId');
    _channel!.bind('signal', (data) async {
      final payload = data is String ? jsonDecode(data) : data;
      await _handleSignal(payload is Map<String, dynamic>
          ? payload
          : jsonDecode(payload['data'] ?? '{}'));
    });

    print('✅ Pusher connected to room.$roomId');
  }

  // ========== SIGNAL SEND via HTTP ==========
  Future<void> _sendSignal(Map<String, dynamic> data) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/signal'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (_authToken != null) 'Authorization': 'Bearer $_authToken',
        },
        body: jsonEncode({
          'room_id': _roomId,
          'data': data,
        }),
      );
    } catch (e) {
      print('❌ Signal send error: $e');
    }
  }

  // ========== SIGNAL HANDLE ==========
  Future<void> _handleSignal(Map<String, dynamic> data) async {
    final type = data['type'];
    print('📩 Signal received: $type');

    if (type == 'offer') {
      // Host ne offer bheja — listener answer karega
      await _peerConnection?.setRemoteDescription(
        RTCSessionDescription(data['sdp'], 'offer'),
      );
      final answer = await _peerConnection?.createAnswer();
      await _peerConnection?.setLocalDescription(answer!);
      await _sendSignal({'type': 'answer', 'sdp': answer?.sdp});
      print('✅ Answer sent to host');
    } else if (type == 'candidate') {
      await _peerConnection?.addCandidate(
        RTCIceCandidate(
          data['candidate'],
          data['sdpMid'],
          data['sdpMLineIndex'],
        ),
      );
    }
  }

  // ========== LISTENER JOIN ==========
  Future<void> joinAsListener(String roomId, {String? token}) async {
    _roomId = roomId;
    _authToken = token;

    await _connectPusher(roomId);
    await _createPeerConnection();
  }

  // ========== PEER CONNECTION ==========
  Future<void> _createPeerConnection() async {
    final iceServers = await _getIceServers();
    _peerConnection = await createPeerConnection(iceServers);

    _peerConnection!.onIceCandidate = (candidate) {
      if (candidate.candidate != null) {
        _sendSignal({
          'type': 'candidate',
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid,
          'sdpMLineIndex': candidate.sdpMLineIndex,
        });
      }
    };

    _peerConnection!.onIceConnectionState = (state) {
      print('🔗 ICE State: $state');
    };

    // Audio receive karo host se
    _peerConnection!.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        print('✅ Audio stream received from host!');
        onRemoteStream?.call(event.streams[0]);
      }
    };

    // Listener ko audio receive karna hai, isliye transceivers add karo
    await _peerConnection!.addTransceiver(
      kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
      init: RTCRtpTransceiverInit(
        direction: TransceiverDirection.RecvOnly,
      ),
    );
  }

  // ========== TOGGLE SPEAKER ==========
  void toggleSpeaker(bool enabled) {
    // flutter_volume_controller se control karo
  }

  // ========== CLEANUP ==========
  Future<void> dispose() async {
    await _peerConnection?.close();
    _pusher?.disconnect();
    _peerConnection = null;
    _pusher = null;
    _channel = null;
    _roomId = null;
    print('✅ WebRTC disposed');
  }
}
