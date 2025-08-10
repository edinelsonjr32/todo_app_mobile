import 'dart:io';

final String baseUrl = Platform.isAndroid
    // Emulador Android acessa o host (sua máquina) por 10.0.2.2
    ? 'http://10.0.2.2:8000'
    // iOS simulator/desktop usam localhost/127.0.0.1
    : 'http://127.0.0.1:8000';
