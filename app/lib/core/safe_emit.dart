import 'package:flutter_bloc/flutter_bloc.dart';

/// Lets a cubit finish async work after its screen has closed without
/// throwing "Cannot emit new states after calling close".
mixin SafeEmit<S> on Cubit<S> {
  void safeEmit(S state) {
    if (!isClosed) emit(state);
  }
}
