import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class MusicPlayScreen extends StatefulWidget {
  const MusicPlayScreen({super.key});

  @override
  State<MusicPlayScreen> createState() => _MusicPlayScreenState();
}

class _MusicPlayScreenState extends State<MusicPlayScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<Song> _playlist = [
    Song(songName: "3-second Synth melody", artistName: "Sample MP3", songUrl: "https://samplelib.com/lib/preview/mp3/sample-3s.mp3", durationSecond: 3),
    Song(songName: "6-second Synth melody", artistName: "Sample MP3", songUrl: "https://samplelib.com/lib/preview/mp3/sample-6s.mp3", durationSecond: 6),
    Song(songName: "9-second", artistName: "Sample MP3", songUrl: "https://samplelib.com/lib/preview/mp3/sample-9s.mp3", durationSecond: 9),
    Song(songName: "12-second", artistName: "Sample MP3", songUrl: "https://samplelib.com/lib/preview/mp3/sample-12s.mp3", durationSecond: 12),
    Song(songName: "15-second", artistName: "Sample MP3", songUrl: "https://samplelib.com/lib/preview/mp3/sample-15s.mp3", durationSecond: 15),
  ];

  int _currentIndex = 0;
  bool _isPlaying = false;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    _listenToPlayer();
    _playSong(_currentIndex);
    super.initState();
  }

  void _listenToPlayer() {
    _audioPlayer.onDurationChanged.listen((duration) {
      setState(() => _duration = duration);
    });

    _audioPlayer.onPositionChanged.listen((position) {
      setState(() => _position = position);
    });

    _audioPlayer.onPlayerStateChanged.listen((state) {
      setState(() => _isPlaying = state == PlayerState.playing);
    });

    _audioPlayer.onPlayerComplete.listen((_) => _next());
  }

  Future<void> _playSong(int index) async {
    _currentIndex = index;
    final song = _playlist[index];

    setState(() {
      _position = Duration.zero;
      _duration = Duration(seconds: song.durationSecond);
    });

    await _audioPlayer.stop();
    await _audioPlayer.play(UrlSource(song.songUrl));
  }

  Future<void> _next() async {
    final int next = (_currentIndex + 1) % _playlist.length;
    await _playSong(next);
  }

  Future<void> _previous() async {
    final int previous =
        (_currentIndex - 1 + _playlist.length) % _playlist.length;
    await _playSong(previous);
  }

  Future<void> _togglePlayer() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.resume();
    }
  }

  @override
  Widget build(BuildContext context) {
    final song = _playlist[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          const SizedBox(height: 50),

          /// -------- PLAYER UI --------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Text(
                  song.songName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  song.artistName,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white54,
                  ),
                ),

                const SizedBox(height: 25),

                /// Fake album image
                Container(
                  height: 220,
                  width: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.deepPurple.withOpacity(0.25),
                  ),
                  child: const Icon(Icons.music_note, size: 90, color: Colors.white70),
                ),

                const SizedBox(height: 25),

                Slider(
                  min: 0,
                  max: _duration.inSeconds.toDouble(),
                  value: _position.inSeconds.toDouble().clamp(0, _duration.inSeconds.toDouble()),
                  activeColor: Colors.deepPurpleAccent,
                  inactiveColor: Colors.white24,
                  onChanged: (value) async {
                    await _audioPlayer.seek(Duration(seconds: value.toInt()));
                  },
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${_position.inMinutes}:${(_position.inSeconds % 60).toString().padLeft(2, '0')}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      "${_duration.inMinutes}:${(_duration.inSeconds % 60).toString().padLeft(2, '0')}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous, size: 40, color: Colors.white),
                      onPressed: _previous,
                    ),
                    const SizedBox(width: 20),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.deepPurpleAccent,
                      ),
                      child: IconButton(
                        icon: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          size: 40,
                          color: Colors.white,
                        ),
                        onPressed: _togglePlayer,
                      ),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: const Icon(Icons.skip_next, size: 40, color: Colors.white),
                      onPressed: _next,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// ---------- PLAYLIST BELOW ----------
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xff121212),
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: ListView.builder(
                itemCount: _playlist.length,
                itemBuilder: (context, index) {
                  final s = _playlist[index];
                  final bool isCurrent = index == _currentIndex;

                  return ListTile(
                    leading: Icon(
                      Icons.music_note,
                      color: isCurrent ? Colors.deepPurpleAccent : Colors.white54,
                    ),
                    title: Text(
                      s.songName,
                      style: TextStyle(
                        color: isCurrent ? Colors.deepPurpleAccent : Colors.white,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(
                      s.artistName,
                      style: const TextStyle(color: Colors.white54),
                    ),
                    trailing: isCurrent
                        ? const Icon(Icons.equalizer, color: Colors.deepPurpleAccent)
                        : null,
                    onTap: () => _playSong(index),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Song {
  final String songName;
  final String artistName;
  final String songUrl;
  final int durationSecond;

  Song({
    required this.songName,
    required this.artistName,
    required this.songUrl,
    required this.durationSecond,
  });
}
