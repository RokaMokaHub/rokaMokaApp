// SERVERS
import 'package:flutter/foundation.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';

const String devServer = 'http://10.0.2.2:8080';
const String servidorRokaMoka = 'https://rokamoka.inf.ufpel.edu.br';
const String activeserver = kReleaseMode ? servidorRokaMoka : devServer;

/// Codifica um valor para uso seguro como UM segmento de path.
///
/// Valores como o conteúdo de um QR code vêm de fora do app: sem codificar,
/// `../../evaluation/permission/accept/5` seria normalizado pelo `Uri.parse`
/// e o app enviaria a requisição autenticada a outro endpoint.
String pathSegment(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty || trimmed == '.' || trimmed == '..') {
    throw const ApiException('Identificador inválido.');
  }
  return Uri.encodeComponent(trimmed);
}

// LOGIN
const String loginEndpoint = '$activeserver/auth/login';
// RESET PASSWORD
const String resetPasswordEndpoint = '$activeserver/auth/reset-password';
// CREATE NORMAL USER
const String createUserEndpoint = '$activeserver/user/normal/create';
// CREATE ANON USER
const String createAnonUserEndpoint = '$activeserver/user/anonymous/create';
// RECUPERA INFORMAÇÕES DO USUÁRIO
const String getUserInfoEndpoint = '$activeserver/user/me';
// GET ARTWORK BY ID
String getArtworkByIdEndpoint(String artworkId) =>
    '$activeserver/artwork/${pathSegment(artworkId)}';
// GET ARTWORK BY QRCODE
String getArtworkByQrcodeEndpoint(String qrcode) =>
    '$activeserver/artwork/qrcode/${pathSegment(qrcode)}';
// COLLECT STAR (mokadex)
String collectStarEndpoint(String qrcode) =>
    '$activeserver/mokadex/collect/${pathSegment(qrcode)}';
// CREATE ARTWORK
String createArtworkEndpoint(String exhibitionId) =>
    '$activeserver/artwork/${pathSegment(exhibitionId)}';
// CREATE EXHIBITION
const String createExhibitionEndpoint = '$activeserver/exhibition';
// UPDATE EXHIBITION
const String updateExhibitionEndpoint = '$activeserver/exhibition';
// UPDATE ARTWORK
const String updateArtworkEndpoint = '$activeserver/artwork';
// LIST EXHIBITIONS
const String listExhibitionsEndpoint = '$activeserver/exhibition/all';
// GET EXHIBITION BY ID
String getExhibitionByIdEndpoint(String id) =>
    '$activeserver/exhibition/${pathSegment(id)}';
// DELETE EXHIBITION
String deleteExhibitionEndpoint(String id) =>
    '$activeserver/exhibition/${pathSegment(id)}';
// DELETE ARTWORK
String deleteArtworkEndpoint(String id) =>
    '$activeserver/artwork/${pathSegment(id)}';
// LIST ARTWORKS BY EXHIBITION
String listArtworksByExhibitionEndpoint(String exhibitionId) =>
    '$activeserver/artwork/exposicao/${pathSegment(exhibitionId)}';
// GET MISSING ARTWORKS (mokadex)
String getMissingArtworksEndpoint(String exhibitionId) =>
    '$activeserver/mokadex/missing/${pathSegment(exhibitionId)}';
// LOCATIONS
const String listLocationsEndpoint = '$activeserver/location/all';
const String createLocationEndpoint = '$activeserver/location';
const String updateLocationEndpoint = '$activeserver/location';
String deleteLocationEndpoint(String id) =>
    '$activeserver/location/${pathSegment(id)}';
// REQUEST ACCESS
// requests access as a researcher
const String requestAccessResearcherEndpoint =
    '$activeserver/request/permission/researcher';
// requests access as a curator
const String requestAccessCuratorEndpoint =
    '$activeserver/request/permission/curator';
// status request access
const statusRequestAccessEndpoint =
    '$activeserver/request/permission/me/status';
// lista de permissao para o admin
const listPermissionsEndPoint = '$activeserver/evaluation/permission/list';
// admin accept permission
String acceptPermissionEndpoint(int permissionId) =>
    '$activeserver/evaluation/permission/accept/$permissionId';
// admin reject permission
String rejectPermissionEndpoint(int permissionId) =>
    '$activeserver/evaluation/permission/deny/$permissionId';
// send email forgot password
Uri sendEmailForgotPasswordEndpoint(String email) => Uri.parse(
  '$activeserver/auth/forgot-password/send',
).replace(queryParameters: {'email': email});
// forgot password
const forgotPasswordEndpoint = '$activeserver/auth/forgot-password/reset';
// MOKADEX SUMMARY
const String mokadexSummaryEndpoint = '$activeserver/mokadex/summary';
// EMBLEM
const String createEmblemEndpoint = '$activeserver/emblems/create';

String getEmblemByIdEndpoint(String id) =>
    '$activeserver/emblems/${pathSegment(id)}';

String emblemsByExhibitionEndpoint(int exhibitionId) =>
    '$activeserver/emblems?exhibitionId=$exhibitionId';

String deleteEmblemEndpoint(String id) =>
    '$activeserver/emblems/${pathSegment(id)}';
