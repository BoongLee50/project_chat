import '../../../../core/network/dio_client.dart';
import '../models/my_post.dart';

/// 오늘의 포스트 REST 호출. (docs/01-protocol-api-spec.md §1.3)
class PostApi {
  const PostApi(this._client);

  final DioClient _client;

  /// 오늘의 포스트 상태(사진·대표 사진·제한).
  Future<MyPost> myPost() async {
    final data = await _client.get('/posts/me');
    return MyPost.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// 사진 업로드: 업로드 URL 발급 → 바이트 직접 전송 → 메타 등록(맨 뒤 칸에 붙는다).
  Future<void> uploadPhoto({
    required List<int> bytes,
    String contentType = 'image/jpeg',
  }) async {
    final key = await uploadFile(bytes: bytes, contentType: contentType);
    await _client.post('/posts/photos', body: {'storageKey': key});
  }

  /// 파일만 올리고 저장 키를 돌려준다 — 등록은 [saveAlbum]이 한꺼번에 한다.
  Future<String> uploadFile({
    required List<int> bytes,
    String contentType = 'image/jpeg',
  }) async {
    final issued = await _client.post(
      '/posts/photos:upload-url',
      query: {'contentType': contentType},
    );
    final map = Map<String, dynamic>.from(issued as Map);
    await _client.putBytes(
      map['uploadUrl'] as String,
      bytes: bytes,
      contentType: contentType,
    );
    return map['storageKey'] as String;
  }

  /// [포스트 앨범 관리] [등록하기] — 등록 뒤의 앨범 전체를 슬롯 순서대로(기획서 261207 3-1).
  /// 칸마다 `{'photoId': …}`(남길 기존 사진) 또는 `{'storageKey': …}`(새로 올린 사진). 첫 칸이 TOP.
  Future<void> saveAlbum(List<Map<String, String>> items) =>
      _client.put('/posts/album', body: {'items': items});

  Future<void> deletePhoto(String photoId) =>
      _client.delete('/posts/photos/$photoId');

  /// 대표 사진 지정([TOP]) — 그 사진이 1번 칸으로 옮겨 가고 달빛가든에 노출된다.
  Future<void> setMainPhoto(String photoId) =>
      _client.post('/posts/photos/$photoId:main');

}
