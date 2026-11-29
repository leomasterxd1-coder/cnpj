import 'package:flutter_test/flutter_test.dart';
import 'package:cnpj/utils/documento_formatter.dart';

void main() {
  test('formata CNPJ', () {
    expect(formatCnpj('12345678000199'), '12.345.678/0001-99');
    expect(formatCnpj(null), '');
  });

  test('formata capital social', () {
    expect(formatCapitalSocial('1234567.89'), 'R\$ 1.234.567,89');
    expect(formatCapitalSocial('1234567,89'), 'R\$ 1.234.567,89');
    expect(formatCapitalSocial('1.234.567,89'), 'R\$ 1.234.567,89');
    expect(formatCapitalSocial(null), '');
  });

  test('formata CEP', () {
    expect(formatCep('59607330'), '59607-330');
    expect(formatCep(null), '');
  });

  test('formata IE por estado', () {
    expect(formatInscricaoEstadual('114814878119', 'SP'),
        '114.814.878.119');
    expect(formatInscricaoEstadual('20040041', 'RJ'), '20.040.04-1');
    expect(formatInscricaoEstadual('0018192630048', 'MG'),
        '001.819.263/0048');
    expect(formatInscricaoEstadual('12345678', 'BA'), '123456-78');
    expect(formatInscricaoEstadual('123456789', 'BA'), '1234567-89');
    expect(formatInscricaoEstadual('200400401', 'RN'), '20.040.040-1');
    expect(formatInscricaoEstadual('2004004011', 'RN'),
        '20.040.040-11');
  });
}
