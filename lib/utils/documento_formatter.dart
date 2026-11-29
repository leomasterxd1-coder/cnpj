/// Formatação de CNPJ e Inscrição Estadual por UF.
library;

String _digitos(String? value) => (value ?? '').replaceAll(RegExp(r'\D'), '');

String _aplicarMascara(String value, String mask) {
  final digits = _digitos(value);
  if (digits.isEmpty) return value?.trim() ?? '';
  final buffer = StringBuffer();
  var index = 0;
  for (final ch in mask.split('')) {
    if (index >= digits.length) break;
    if (ch == '#') {
      buffer.write(digits[index]);
      index++;
    } else {
      buffer.write(ch);
    }
  }
  if (index < digits.length) buffer.write(digits.substring(index));
  return buffer.toString();
}

String formatCnpj(String? value) {
  final digits = _digitos(value);
  if (digits.length != 14) return (value ?? '').trim();
  return _aplicarMascara(digits, '##.###.###/####-##');
}

/// Retorna a IE formatada conforme a UF. Quando a UF não é conhecida ou o
/// tamanho não é o esperado, devolve a IE como veio (somente normalizada).
String formatCep(String? value) {
  final digits = _digitos(value);
  if (digits.length != 8) return (value ?? '').trim();
  return _aplicarMascara(digits, '#####-###');
}

String formatInscricaoEstadual(String? value, String? uf) {
  final original = (value ?? '').trim();
  final digits = _digitos(original);
  if (digits.isEmpty) return original;
  final estado = (uf ?? '').trim().toUpperCase();

  String mask;
  switch (estado) {
    case 'AC':
      mask = '##.###.###/###-##';
      break;
    case 'AL':
      mask = '#########';
      break;
    case 'AM':
      mask = '##.###.###-#';
      break;
    case 'AP':
      mask = '#########';
      break;
    case 'BA':
      mask = digits.length <= 8 ? '######-##' : '#######-##';
      break;
    case 'CE':
      mask = '##.######-#';
      break;
    case 'DF':
      mask = '## ###### ###-##';
      break;
    case 'ES':
      mask = '###.###.##-#';
      break;
    case 'GO':
      mask = '##.###.###-#';
      break;
    case 'MA':
      mask = '##.###.###-#';
      break;
    case 'MG':
      mask = '###.###.###/####';
      break;
    case 'MS':
      mask = '#########';
      break;
    case 'MT':
      mask = '##########-#';
      break;
    case 'PA':
      mask = '##-######-#';
      break;
    case 'PB':
      mask = '########-#';
      break;
    case 'PE':
      mask = '#######-##';
      break;
    case 'PI':
      mask = '##.###.###-#';
      break;
    case 'PR':
      mask = '########-##';
      break;
    case 'RJ':
      mask = '##.###.##-#';
      break;
    case 'RN':
      mask = digits.length <= 9 ? '##.###.###-#' : '##.###.###-##';
      break;
    case 'RO':
      mask = digits.length <= 9 ? '###.#####-#' : '#############-#';
      break;
    case 'RR':
      mask = '########-#';
      break;
    case 'RS':
      mask = '###/#######';
      break;
    case 'SC':
      mask = '###.###.###';
      break;
    case 'SE':
      mask = '########-#';
      break;
    case 'SP':
      mask = digits.length <= 12
          ? '###.###.###.###'
          : '###.######.###-#';
      break;
    case 'TO':
      mask = digits.length <= 9 ? '#########' : '## ## #######';
      break;
    default:
      return original;
  }
  return _aplicarMascara(digits, mask);
}


/// Formata valores monetários do CNPJ (ex.: 1234567.89 -> R$ 1.234.567,89).
String formatCapitalSocial(String? value) {
  final original = (value ?? '').trim();
  if (original.isEmpty) return original;
  var texto = original.replaceAll('R\$', '').trim();
  if (texto.contains(',')) {
    texto = texto.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(texto)) {
    texto = texto.replaceAll('.', '');
  }
  final numero = double.tryParse(texto);
  if (numero == null) return original;
  final partes = numero.toStringAsFixed(2).split('.');
  final inteiro = partes[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  return 'R\$ $inteiro,${partes[1]}';
}
