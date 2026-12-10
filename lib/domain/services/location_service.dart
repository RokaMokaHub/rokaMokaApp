import 'package:http/http.dart' as http;
import 'package:roka_moka_app/constants/webservice.dart';
import 'package:roka_moka_app/core/network/api_client.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';

import 'auth_service.dart';

class Location {
  final String id;
  final String name;
  final String street;
  final String number;
  final String zipCode;
  final String complement;

  const Location({
    required this.id,
    required this.name,
    required this.street,
    required this.number,
    required this.zipCode,
    required this.complement,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    final endereco =
        (json['endereco'] as Map<String, dynamic>?) ??
        (json['enderecoDTO'] as Map<String, dynamic>?) ??
        (json['address'] as Map<String, dynamic>?) ??
        <String, dynamic>{};

    return Location(
      id: '${json['id'] ?? json['locationId'] ?? ''}',
      name: '${json['name'] ?? json['nome'] ?? ''}',
      street: '${endereco['rua'] ?? endereco['street'] ?? json['rua'] ?? ''}',
      number:
          '${endereco['numero'] ?? endereco['number'] ?? json['numero'] ?? ''}',
      zipCode: '${endereco['cep'] ?? endereco['zipCode'] ?? json['cep'] ?? ''}',
      complement:
          '${endereco['complemento'] ?? endereco['complement'] ?? json['complemento'] ?? ''}',
    );
  }
}

class LocationPayload {
  final String name;
  final String street;
  final String number;
  final String zipCode;
  final String complement;

  const LocationPayload({
    required this.name,
    required this.street,
    required this.number,
    required this.zipCode,
    this.complement = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'nome': name,
      'endereco': {'rua': street, 'numero': number, 'cep': zipCode},
    };
  }

  Map<String, dynamic> toUpdateJson(String id) {
    return {
      'id': id,
      'nome': name,
      'endereco': {
        'rua': street,
        'numero': number,
        'cep': zipCode,
        'complemento': complement,
      },
    };
  }
}

class LocationService {
  final ApiClient _api;

  LocationService({AuthService? authService, http.Client? client})
    : _api = ApiClient(authService: authService, client: client);

  Future<List<Location>> listLocations() async {
    final response = await _api.get(Uri.parse(listLocationsEndpoint));
    response.ensureSuccess('Erro ao listar locais.');
    final rawList = response.body;
    if (rawList is! List) {
      throw const ApiException('Resposta inválida ao listar locais.');
    }
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(Location.fromJson)
        .toList();
  }

  Future<Location> createLocation(LocationPayload payload) async {
    final response = await _api.post(
      Uri.parse(createLocationEndpoint),
      json: payload.toJson(),
    );
    return Location.fromJson(response.bodyMap('Erro ao criar local.'));
  }

  Future<Location> updateLocation(String id, LocationPayload payload) async {
    final response = await _api.patch(
      Uri.parse(updateLocationEndpoint),
      json: payload.toUpdateJson(id),
    );
    return Location.fromJson(response.bodyMap('Erro ao editar local.'));
  }

  Future<void> deleteLocation(String id) async {
    final response = await _api.delete(Uri.parse(deleteLocationEndpoint(id)));
    response.ensureSuccess('Erro ao excluir local.');
  }
}
