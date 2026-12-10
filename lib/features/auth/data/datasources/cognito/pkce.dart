import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Par PKCE (RFC 7636) para el flujo authorization code.
class Pkce {
  const Pkce({required this.verifier, required this.challenge});

  factory Pkce.generate([Random? random]) {
    final verifier = randomUrlSafe(64, random);
    return Pkce(verifier: verifier, challenge: challengeFor(verifier));
  }

  final String verifier;
  final String challenge;

  /// `BASE64URL(SHA256(verifier))` sin relleno.
  static String challengeFor(String verifier) => base64Url
      .encode(sha256.convert(ascii.encode(verifier)).bytes)
      .replaceAll('=', '');

  /// Cadena aleatoria segura con caracteres «unreserved» de RFC 3986.
  static String randomUrlSafe(int length, [Random? random]) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final r = random ?? Random.secure();
    return List.generate(length, (_) => chars[r.nextInt(chars.length)]).join();
  }
}
