import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:roka_moka_app/core/network/api_exception.dart';

class ViaCepAddress {
  final String logradouro;
  final String bairro;
  final String localidade;
  final String uf;

  ViaCepAddress({
    required this.logradouro,
    required this.bairro,
    required this.localidade,
    required this.uf,
  });

  factory ViaCepAddress.fromJson(Map<String, dynamic> json) {
    return ViaCepAddress(
      logradouro: json['logradouro'] as String? ?? '',
      bairro: json['bairro'] as String? ?? '',
      localidade: json['localidade'] as String? ?? '',
      uf: json['uf'] as String? ?? '',
    );
  }
}

class ViaCepService {
  final http.Client _client;

  ViaCepService({http.Client? client}) : _client = client ?? http.Client();

  Future<ViaCepAddress> fetchAddress(String cep) async {
    final digits = cep.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) {
      throw const ApiException(
        'CEP inválido: deve conter exatamente 8 dígitos.',
      );
    }

    final uri = Uri.parse('https://viacep.com.br/ws/$digits/json/');
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiException.network('A busca do CEP demorou demais.');
    } on SocketException {
      throw const ApiException.network();
    } on http.ClientException {
      throw const ApiException.network();
    }

    if (response.statusCode != 200) {
      throw const ApiException('CEP inválido ou serviço indisponível.');
    }

    final Object? data;
    try {
      data = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('CEP inválido ou serviço indisponível.');
    }
    if (data is! Map<String, dynamic>) {
      throw const ApiException('CEP inválido ou serviço indisponível.');
    }
    if (data['erro'] == true || data['erro'] == 'true') {
      throw const ApiException('CEP não encontrado.');
    }

    return ViaCepAddress.fromJson(data);
  }
}
