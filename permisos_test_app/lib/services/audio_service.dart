import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class AudioService {
  final AudioRecorder _recorder = AudioRecorder();
  bool _estaGrabando = false;

  bool get estaGrabando => _estaGrabando;

  Future<void> iniciarGrabacion() async {
    if (_estaGrabando) return;

    final directory = await getTemporaryDirectory();
    final path =
        '${directory.path}/nota_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );
    _estaGrabando = true;
  }

  Future<String?> detenerGrabacion() async {
    if (!_estaGrabando) return null;

    try {
      return await _recorder.stop();
    } finally {
      _estaGrabando = false;
    }
  }

  Future<void> dispose() async {
    _estaGrabando = false;
    await _recorder.dispose();
  }
}
