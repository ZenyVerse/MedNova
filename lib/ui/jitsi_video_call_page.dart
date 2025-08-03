import 'package:flutter/material.dart';
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';

/// A page that allows the user to join or create a video call using
/// Jitsi Meet.  If a channel ID is provided it will join that room;
/// otherwise it generates a unique room name at runtime.  This
/// eliminates the use of a single hard‑coded room and improves privacy.
class VideoCallPage extends StatelessWidget {
  /// The meeting room identifier.  When null, a new random room will be
  /// generated when the join button is pressed.
  final String? channelId;

  const VideoCallPage({super.key, this.channelId});

  /// Generates a pseudo‑random meeting room name based on the current
  /// timestamp.  This avoids collisions without requiring an external
  /// dependency such as `uuid`.
  String _generateRoomName() {
    final millis = DateTime.now().millisecondsSinceEpoch;
    final suffix = (millis % 100000).toRadixString(16);
    return 'mednova_$millis$suffix';
  }

  void _joinMeeting(BuildContext context) {
    final room = channelId ?? _generateRoomName();
    final jitsi = JitsiMeet();
    final options = JitsiMeetConferenceOptions(
      room: room,
      configOverrides: {
        'startWithAudioMuted': false,
        'startWithVideoMuted': false,
      },
      userInfo: JitsiMeetUserInfo(displayName: room),
      featureFlags: {
        FeatureFlags.welcomePageEnabled: false,
      },
    );
    try {
      jitsi.join(options);
    } catch (e, stack) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to join meeting: $e')),
      );
      print(stack);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video Call')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _joinMeeting(context),
          child: Text(channelId == null ? 'Create & Join Meeting' : 'Join Meeting'),
        ),
      ),
    );
  }
}