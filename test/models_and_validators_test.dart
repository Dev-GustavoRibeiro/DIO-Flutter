import 'package:flutter_test/flutter_test.dart';
import 'package:dio_flutter_labs/core/utils/validators.dart';
import 'package:dio_flutter_labs/modules/cep/models/cep_model.dart';
import 'package:dio_flutter_labs/modules/contacts/models/contact_model.dart';
import 'package:dio_flutter_labs/modules/tasks/models/task_model.dart';

void main() {
  group('Validators Unit Tests', () {
    test('validateRequired returns error on empty string', () {
      final res1 = Validators.validateRequired('');
      final res2 = Validators.validateRequired('   ');
      final res3 = Validators.validateRequired(null);

      expect(res1, isNotNull);
      expect(res2, isNotNull);
      expect(res3, isNotNull);
    });

    test('validateRequired returns null on valid string', () {
      final res = Validators.validateRequired('Flutter');
      expect(res, isNull);
    });

    test('validateEmail validates format', () {
      expect(Validators.validateEmail(''), isNull); // Optional field
      expect(Validators.validateEmail('invalid-email'), isNotNull);
      expect(Validators.validateEmail('email@domain.com'), isNull);
    });

    test('validateCep validates 8 digits requirement', () {
      expect(Validators.validateCep(''), isNotNull);
      expect(Validators.validateCep('01001'), isNotNull);
      expect(Validators.validateCep('01001-000'), isNull);
      expect(Validators.validateCep('01001000'), isNull);
    });
  });

  group('Models Serialization Unit Tests', () {
    test('CepModel fromJson & toJson matches standard patterns', () {
      final json = {
        'objectId': '12345',
        'cep': '01001-000',
        'logradouro': 'Praça da Sé',
        'complemento': 'lado ímpar',
        'bairro': 'Sé',
        'localidade': 'São Paulo',
        'uf': 'SP',
        'ibge': '3550308',
        'gia': '1004',
        'ddd': '11',
        'siafi': '7107',
      };

      final model = CepModel.fromJson(json);

      expect(model.objectId, '12345');
      // Normalize CEP should remove hyphen
      expect(model.cep, '01001000');
      expect(model.logradouro, 'Praça da Sé');

      final backToJson = model.toJson();
      expect(backToJson['cep'], '01001000');
      expect(backToJson['objectId'], '12345');
    });

    test('ContactModel fromJson & toJson serialization', () {
      final json = {
        'objectId': 'abcde',
        'name': 'Gustavo Ribeiro',
        'phone': '75999999999',
        'email': 'gustavo@email.com',
        'imagePath': '/path/to/profile.jpg',
        'notes': 'Portfólio',
      };

      final model = ContactModel.fromJson(json);

      expect(model.objectId, 'abcde');
      expect(model.name, 'Gustavo Ribeiro');
      expect(model.imagePath, '/path/to/profile.jpg');

      final backToJson = model.toJson();
      expect(backToJson['name'], 'Gustavo Ribeiro');
      expect(backToJson['objectId'], 'abcde');
    });

    test('TaskModel fromJson & toJson handling Parse Dates', () {
      final json = {
        'objectId': 'task123',
        'title': 'Estudar Flutter',
        'description': 'Finalizar desafio',
        'isDone': false,
        'priority': 'alta',
        'dueDate': {
          '__type': 'Date',
          'iso': '2026-05-29T12:00:00.000Z',
        },
      };

      final model = TaskModel.fromJson(json);

      expect(model.objectId, 'task123');
      expect(model.isDone, false);
      expect(model.dueDate, isNotNull);
      expect(model.dueDate!.toUtc().year, 2026);

      final backToJson = model.toJson();
      expect(backToJson['dueDate']['__type'], 'Date');
      expect(backToJson['dueDate']['iso'], '2026-05-29T12:00:00.000Z');
    });
  });
}
