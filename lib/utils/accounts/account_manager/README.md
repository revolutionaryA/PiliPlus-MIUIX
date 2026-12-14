# Account Cookie Manager (Vendored `dio_cookie_manager`)

> Used internally by **PiliPlus MIUIX** under `lib/utils/accounts/account_manager/` to manage multi-account session cookies with `dio` and `cookie_jar`.

## Overview

`CookieManager` is a `Dio` interceptor that automatically persists and attaches cookies across HTTP requests via `CookieJar` (in-memory) or `PersistCookieJar` (disk-backed).

## Basic Usage

```dart
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';

final dio = Dio();
final cookieJar = CookieJar();
dio.interceptors.add(CookieManager(cookieJar));
```

## Redirect Cookie Handling

When handling cookies across HTTP redirects:

- Set `followRedirects` to `false`.
- Accept `3xx` status codes in `validateStatus`.
- Follow `HttpHeaders.locationHeader` manually so intermediate `Set-Cookie` headers are captured.

## Upstream Attribution

Adapted from [dio_cookie_manager](https://pub.dev/packages/dio_cookie_manager) and [cookie_jar](https://github.com/flutterchina/cookie_jar).
