import 'dart:convert';
import 'dart:io';

import 'package:PiliPlus/utils/accounts.dart';
import 'package:dio/dio.dart';

class UploadResult {
  const UploadResult({required this.ok, this.message, this.bvid, this.aid});
  final bool ok;
  final String? message;
  final String? bvid;
  final dynamic aid;
}

/// B 站 Web 投稿流程（自己的账号传自己的视频）。
///
/// preupload → init(uploads) → 分片 PUT → finish(parts) → add/v3 提交。
/// **独立 Dio**：不复用 Request.dio（避免 B 站拦截器与 WBI 签名影响
/// member.bilibili.com / upos CDN 的请求），只从当前账号取 Cookie 与 csrf。
/// 不伪造任何身份、不绕过任何审核或权限。
abstract final class CreativeUpload {
  static const String _ua =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

  static const int defaultChunkSize = 8 * 1024 * 1024;

  static Dio _dio() => Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(minutes: 10),
        sendTimeout: const Duration(minutes: 10),
        validateStatus: (s) => s != null && s < 500,
      ));

  static String _cookie() {
    try {
      final jar = Accounts.main.cookieJar;
      final out = <String>[];
      for (final d in jar.domainCookies.entries) {
        for (final p in (d.value as Map).entries) {
          for (final c in (p.value as Map).entries) {
            try {
              final v = (c.value as dynamic).cookie.value;
              out.add('${c.key}=$v');
            } catch (_) {}
          }
        }
      }
      return out.join('; ');
    } catch (_) {
      return '';
    }
  }

  static String _csrf() {
    try {
      return Accounts.main.csrf;
    } catch (_) {
      final m = RegExp(r'bili_jct=([^;]+)').firstMatch(_cookie());
      return m?.group(1) ?? '';
    }
  }

  static Map<String, dynamic> _map(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    if (v is String) {
      try {
        final d = jsonDecode(v);
        if (d is Map) return Map<String, dynamic>.from(d);
      } catch (_) {}
    }
    return <String, dynamic>{};
  }

  static Future<UploadResult> upload({
    required String filePath,
    required String fileName,
    required String title,
    required int tid,
    required String desc,
    required String tag,
    required int copyright,
    required void Function(double) onProgress,
  }) async {
    final cookie = _cookie();
    if (cookie.isEmpty) {
      return const UploadResult(ok: false, message: '未登录或缺少 Cookie，请先登录');
    }
    final csrf = _csrf();
    if (csrf.isEmpty) {
      return const UploadResult(ok: false, message: '缺少 bili_jct(csrf)，请重新登录');
    }

    final file = File(filePath);
    if (!await file.exists()) {
      return const UploadResult(ok: false, message: '文件不存在');
    }
    final size = await file.length();
    if (size == 0) {
      return const UploadResult(ok: false, message: '文件为空');
    }

    final dio = _dio();
    final common = <String, dynamic>{
      'User-Agent': _ua,
      'Referer': 'https://member.bilibili.com/platform/upload/video/frame',
      'Origin': 'https://member.bilibili.com',
      'Cookie': cookie,
    };

    try {
      // ① preupload
      final pre = await dio.get<dynamic>(
        'https://member.bilibili.com/preupload',
        queryParameters: <String, dynamic>{
          'name': fileName,
          'size': size,
          'r': 'upos',
          'profile': 'ugcupos/bup',
          'ssl': 0,
          'version': '2.10.4',
          'build': 2100400,
          'upcdn': 'bda2',
          'probe_version': 20221109,
        },
        options: Options(headers: common, responseType: ResponseType.json),
      );
      final pd = _map(pre.data);
      final url0 = (pd['url'] ?? '').toString();
      if (url0.isEmpty) {
        return UploadResult(
            ok: false, message: 'preupload 未返回地址：${pd['message'] ?? pre.data}');
      }
      final chunkSize =
          (pd['chunk_size'] as num?)?.toInt() ?? defaultChunkSize;
      final auth = (pd['auth'] ?? '').toString();
      final bizId = pd['biz_id'];
      final uposUri = (pd['upos_uri'] ?? '').toString();
      final base = url0.split('?').first;

      onProgress(0.02);

      // ② 初始化分片上传，拿 upload_id
      final initUrl = url0.contains('uploads')
          ? url0
          : '$base?uploads&output=json';
      final init = await dio.post<dynamic>(
        initUrl,
        options: Options(
          headers: <String, dynamic>{...common, 'X-Upos-Auth': auth},
          responseType: ResponseType.json,
        ),
      );
      final idata = _map(init.data);
      final uploadId =
          (idata['upload_id'] ?? pd['upload_id'] ?? '').toString();
      if (uploadId.isEmpty) {
        return UploadResult(
            ok: false, message: '未取得 upload_id：${idata['message'] ?? init.data}');
      }

      // ③ 分片 PUT
      final chunks = (size / chunkSize).ceil();
      final parts = <Map<String, dynamic>>[];
      final raf = await file.open();
      try {
        for (var i = 0; i < chunks; i++) {
          final start = i * chunkSize;
          final end = (start + chunkSize > size) ? size : start + chunkSize;
          await raf.setPosition(start);
          final bytes = await raf.read(end - start);
          final q = 'partNumber=${i + 1}'
              '&uploadId=${Uri.encodeComponent(uploadId)}'
              '&chunk=${i + 1}&chunks=$chunks&size=${end - start}'
              '&start=$start&end=$end&total=$size';
          final resp = await dio.put<dynamic>(
            '$base?$q',
            data: bytes,
            options: Options(
              headers: <String, dynamic>{
                ...common,
                'X-Upos-Auth': auth,
                'Content-Type': 'application/octet-stream',
              },
              responseType: ResponseType.plain,
            ),
          );
          String etag = 'etag';
          try {
            final hv = resp.headers.value('etag');
            if (hv != null && hv.isNotEmpty) etag = hv.replaceAll('"', '');
          } catch (_) {}
          parts.add(<String, dynamic>{
            'partNumber': i + 1,
            'eTag': etag,
          });
          onProgress(0.05 + 0.85 * (i + 1) / chunks);
        }
      } finally {
        await raf.close();
      }

      // ④ 合并分片
      final finishUrl = '$base?output=json'
          '&name=${Uri.encodeComponent(fileName)}'
          '&profile=ugcupos/bup'
          '&uploadId=${Uri.encodeComponent(uploadId)}'
          '&biz_id=${Uri.encodeComponent('$bizId')}';
      await dio.post<dynamic>(
        finishUrl,
        data: jsonEncode(<String, dynamic>{'parts': parts}),
        options: Options(
          headers: <String, dynamic>{
            ...common,
            'X-Upos-Auth': auth,
            'Content-Type': Headers.jsonContentType,
          },
          responseType: ResponseType.json,
        ),
      );

      onProgress(0.94);

      // ⑤ 提交稿件
      final filename = uposUri.isNotEmpty
          ? uposUri.split('/').last.split('.').first
          : fileName.split('.').first;
      final videos = jsonEncode(<Map<String, dynamic>>[
        <String, dynamic>{
          'filename': filename,
          'title': title,
          'desc': '',
          'cid': bizId,
        }
      ]);
      final submit = await dio.post<dynamic>(
        'https://member.bilibili.com/x/vu/web/add/v3',
        queryParameters: <String, dynamic>{'csrf': csrf},
        data: <String, dynamic>{
          'copyright': copyright,
          'source': '',
          'title': title,
          'tid': tid,
          'tag': tag,
          'desc': desc,
          'cover': '',
          'videos': videos,
          'no_reprint': copyright == 1 ? 1 : 0,
        },
        options: Options(
          headers: common,
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.json,
        ),
      );
      final sd = _map(submit.data);
      final code = (sd['code'] as num?)?.toInt() ?? -1;
      if (code != 0) {
        return UploadResult(
            ok: false, message: '提交失败($code)：${sd['message'] ?? submit.data}');
      }
      final data = _map(sd['data']);
      onProgress(1.0);
      return UploadResult(
        ok: true,
        bvid: (data['bvid'] ?? '').toString(),
        aid: data['aid'],
        message: '投稿已提交',
      );
    } catch (e) {
      return UploadResult(ok: false, message: '上传出错：$e');
    }
  }
}
