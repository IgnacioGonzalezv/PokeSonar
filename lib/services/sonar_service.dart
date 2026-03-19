import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

class SonarService {
  final AudioPlayer _player = AudioPlayer();

  Future<Map<String, String>> obtenerDatosDelOceano() async {
    try {
      await _player.play(AssetSource('deapsonar.mp3'));

      
      List<int> idsOceano = [
        72, 73, 86, 87, 90, 91, 98, 99, 116, 117, 120, 121, 130, 131,
        170, 171, 211, 222, 223, 224, 226, 230,
        318, 319, 320, 321, 345, 346, 363, 364, 365, 366, 367, 368, 369, 370,
        456, 457, 489, 490, 564, 565, 594, 688, 689, 692, 693, 746, 751, 752, 771
      ];
      
      int randomId = idsOceano[Random().nextInt(idsOceano.length)];

      final response = await http.get(
        Uri.parse('https://pokeapi.co/api/v2/pokemon/$randomId'),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 && response.body.trim().startsWith('{')) {
        var data = jsonDecode(response.body);
        String nombreRaw = data['name'].toString().toUpperCase();
        
        
        List types = data['types'];
        List<String> listaTipos = types.map((t) => t['type']['name'].toString().toLowerCase()).toList();

        int longitud = data['height'] * 10;
        int masa = data['weight'] ~/ 10;
        String urlImagen = data['sprites']['other']['official-artwork']['front_default'];

        return {
          'nombre': 'BIO-FIRMA: $nombreRaw',
          'longitud': '$longitud cm',
          'masa': '$masa kg',
          'tipos': jsonEncode(listaTipos), 
          'imagen_url': urlImagen,
        };
      } else {
        throw "Error de red";
      }
    } catch (e) {
      
      return {
        'nombre': 'BIO-FIRMA: ENTIDAD NO IDENTIFICADA',
        'longitud': '250 cm',
        'masa': '220 kg',
        'tipos': jsonEncode(['water', 'ice']),
        'imagen_url': 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/131.png',
      };
    }
  }
}