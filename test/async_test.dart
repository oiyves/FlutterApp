import 'package:flutter_test/flutter_test.dart';

Future<int> process() async {
  await Future.delayed(Duration(seconds: 5));
  return 0;
}

Map<String, List<double>> alunos = {
  'Maria': [8.0, 9.0],
  'Bruna': [7.0, 7.0],
  'Carla': [10.0, 9.0],
};

Future<List<double>?> search(String key) async {
  return Future.delayed(Duration(seconds: 2), () {
    if (alunos.containsKey(key)) {
      return alunos[key]!;
    }
    throw ArgumentError('Aluno não encontrado.');
  });
  }

Stream<int> count() async* {
  for (int i = 1; i <= 3; i++) {
    await Future.delayed(Duration(seconds: 1));
    yield i;
  }
}

Stream<double> calcularMediasStream(List<String> nomes) async* {
  for (var nome in nomes) {
    try {
      List<double>? notas = await search(nome);

      if (notas != null && notas.isNotEmpty) {
        double soma = notas.reduce((a, b) => a + b);
        double media = soma / notas.length;
        yield media; }
    } catch (e) {
      print('Erro ao processar $nome: $e');
    }
  }
}

void main() {
  group('Testes de programação assíncrona', () {
    late Future<int> result;
    setUp(() => result = process());
    test('Aguardando...', () => expect(result, isNotNull));
    test('Testando o resultado', () async {
      int num = await result;
      expect(num, 0);
    });
    test('Testando busca sem erros em Future', () {
      search('Maria').then((notas) => expect(notas, [8.0, 9.0]));
    });
    test('Testando busca com erros em Future', () {
      search('Paula').then((notas) {}).catchError((error) {
        expect(error, isA<ArgumentError>());
      });
    });
    test('Testando contagem em Stream', () {
      List<int> resultados = [];
      count().listen(
        (resultado) {
          resultados.add(resultado);
        },
        onDone: () {
          expect(resultados, [1, 2, 3]);
        },
        onError: (error) => expect(error, isNotNull),
      );
    });
    test('Testando cálculo de médias de alunos', () async {
      List<String> ListaBusca = ['Maria', 'Bruna', 'Carla'];
      List<double> mediasEsperadas = [8.5, 7.0, 9.5];
      List<double> resultadosColhidos = [];

      await for (double media in calcularMediasStream(ListaBusca)) {
        resultadosColhidos.add(media);
      }
      expect(resultadosColhidos, mediasEsperadas);
           });
     });
  }

