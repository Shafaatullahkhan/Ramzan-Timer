import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AudioCubit extends Cubit<bool> {
  AudioCubit() : super(false);

  final AudioPlayer _player = AudioPlayer();

  Future<void> toggleAzan() async {
    if (state) {
      await _player.stop();
      emit(false);
      return;
    }

    await _player.play(AssetSource('sounds/azan.mp3'));
    emit(true);
    _player.onPlayerComplete.listen((_) => emit(false));
  }

  @override
  Future<void> close() async {
    await _player.dispose();
    return super.close();
  }
}
