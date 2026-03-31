import 'package:flutter_test/flutter_test.dart';

abstract class Pessoa {
  late int _id;
  String nome;

  Pessoa(this.nome);

  int get id => _id;

  set id(int id) {
    if (id > 0) {
      _id = id;
    } else {
      throw ArgumentError('Identificador deve ser não negativo.');
    }
  }
}

mixin Ano {
  late int _ano;

  int get ano => _ano;

  set ano(int ano) {
    if (ano > 0) {
      _ano = ano;
    } else {
      throw ArgumentError('Ano deve ser não negativo.');
    }
  }
}

class Aluno extends Pessoa with Ano {
  Aluno(super.nome, int ano) {
    this.ano = ano;
  }
}

class Professor extends Pessoa {
  Professor(super.nome);
}

class Disciplina {
  String nome;
  Disciplina(this.nome);
}

class Turma with Ano {
  Disciplina disciplina;
  Professor professor;
  final List<Aluno> _alunos = [];

  Turma(this.disciplina, this.professor, int ano) {
    this.ano = ano;
  }

  void matricular(Aluno aluno) {
    if (aluno.ano == ano) {
      _alunos.add(aluno);
    } else {
      throw ArgumentError('Ano deve ser mesmo.');
    }
  }
}

class Historico extends Turma {
  Map<Aluno, List<double>> notas = {};

  Historico(super.disciplina, super.professor, super.ano);

  @override
  void matricular(Aluno aluno) {
    super.matricular(aluno);
    notas[aluno] = [];
  }

  // metodo para inserir notas
  void adicionarNota(Aluno aluno, double nota) {
    if (!notas.containsKey(aluno)) {
      throw ArgumentError('Aluno não matriculado.');
    }
    notas[aluno]!.add(nota);
  }

  double media(Aluno aluno) {
    List<double> notasAluno = notas[aluno]!;
    if (notasAluno.isEmpty) return 0.0; // adicionado para evitar dividir por 0
    double soma = 0;
    for (double nota in notasAluno) {
      soma += nota;
    }
    return soma /
        notasAluno
            .length; // alterado para dividir pelas notas do aluno (estava dividindo pelas notas da turma)
  }

  bool isAprovado(Aluno aluno) {
    return media(aluno) >= 6;
  }
}

void main() {
  test('Testar matrícula de alunos', () {
    Professor professor1 = Professor('Carlos');
    professor1.id = 1; // professor adicionado
    Disciplina disciplina1 = Disciplina('Flutter');
    Historico historico1 = Historico(
      disciplina1,
      professor1,
      2023,
    ); // professor adicionado aqui tbm
    // Cadastrar primeiro aluno sem erros
    Aluno aluno1 = Aluno('Maria', 2023);
    aluno1.id = 1;
    historico1.matricular(aluno1);
    expect(historico1.media(aluno1), 0.0);
    // Cadastrar segundo aluno com erros
    Aluno aluno2 = Aluno('Paula', 2022);
    try {
      aluno2.id = 0;
    } catch (error) {
      expect(error, isA<ArgumentError>());
    }
    try {
      historico1.matricular(aluno2);
    } catch (error) {
      expect(error, isA<ArgumentError>());
    }
  });

  // teste para testar aprovação do aluno
  test('Testar aprovação de alunos', () {
    Professor professor2 = Professor('Lucas');
    professor2.id = 2;
    Disciplina disciplina2 = Disciplina('Java');
    Historico historico2 = Historico(disciplina2, professor2, 2023);
    Aluno aluno3 = Aluno('João', 2023);
    aluno3.id = 3;
    historico2.matricular(aluno3);
    historico2.adicionarNota(aluno3, 8.5);
    historico2.adicionarNota(aluno3, 9.0);
    expect(historico2.isAprovado(aluno3), isTrue);
    Aluno aluno4 = Aluno('Pedro', 2023);
    aluno4.id = 4;
    historico2.matricular(aluno4);
    historico2.adicionarNota(aluno4, 5.0);
    historico2.adicionarNota(aluno4, 6.5);
    //testando resultado no console
    print('Média Aluno: ${historico2.media(aluno4)}');
    print('Aluno Aprovado: ${historico2.isAprovado(aluno4)}');    
    expect(historico2.isAprovado(aluno4), isFalse);


  });
}
