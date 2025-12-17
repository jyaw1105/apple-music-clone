import 'package:apple_music_clone/core/app_export.dart';
import 'package:apple_music_clone/data/AppleMusicToken.dart';
import 'package:apple_music_clone/data/DioClient.dart';
import 'package:apple_music_clone/model/Albums/Albums.dart';
import 'package:apple_music_clone/model/ChartItem.dart';
import 'package:apple_music_clone/model/ChartResponse.dart';
import 'package:apple_music_clone/model/Genre.dart';
import 'package:apple_music_clone/model/Playlists.dart';
import 'package:apple_music_clone/model/PlaylistsAttribute.dart';
import 'package:apple_music_clone/model/SearchResult.dart';
import 'package:apple_music_clone/model/Songs.dart';
import 'package:apple_music_clone/model/common/Artwork.dart';

abstract class AppleMusicService {
  Future<Playlists> getStorefrontPlaylist();
  Future<ChartResponse> getEditorial({int? limit});
  Future<List<Playlists>> getMostPlayedPlaylist({int limit = 10});
  Future<List<Albums>> getMostPlayedAlbums({int limit = 10});
  Future<List<Songs>> get100TopSongs();
  Future<List<Genre>> getGenres({int? limit});
  Future<List<Playlists>> getPlaylistsByChart(
    String chart, {
    int? limit,
    int? offset,
  });
  Future<Playlists> getDataByHref(String href);
  Future<Map<String, SearchParam>> searchTerm(String term);
}

class AppleMusicServiceImpl extends AppleMusicService {
  final AppleMusicToken _appleMusicToken = Get.find<AppleMusicToken>();
  final AppleMusicDio appleMusicDio = AppleMusicDio();

  Uri _generateUrl(String url, [Map<String, String>? queryParameters]) {
    String _ = '$url?${Uri.http('bb', '', queryParameters).query}';
    return Uri.parse(_);
  }

  @override
  Future<Playlists> getStorefrontPlaylist() async {
    final Map<String, String> queryParameters = {
      "filter[storefront-chart]": _appleMusicToken.countryCode
    };
    final uri = _generateUrl(
        '/v1/catalog/${_appleMusicToken.countryCode}/playlists',
        queryParameters);

    return await appleMusicDio.dio.getUri(uri).then((value) {
      return Playlists.fromJson(value.data['data'][0]);
    });
  }

  @override
  Future<ChartResponse> getEditorial({int? limit}) async {
    final Map<String, String> queryParameters = {
      "types": "playlists,albums",
      "with": "cityCharts,dailyGlobalTopCharts",
    };
    if (limit != null) {
      queryParameters.addAll({'limit': "$limit"});
    }

    final uri = _generateUrl(
        '/v1/catalog/${_appleMusicToken.countryCode}/charts', queryParameters);
    return await appleMusicDio.dio.getUri(uri).then((value) {
      return ChartResponse.fromJson(value.data['results']);
    });
  }

  @override
  Future<List<Playlists>> getMostPlayedPlaylist({int limit = 10}) async {
    final String url =
        "/v1/catalog/${_appleMusicToken.countryCode}/charts?chart=most-played&limit=$limit&types=playlists";
    return await appleMusicDio.dio
        .getUri(
      Uri.parse(url),
    )
        .then((value) {
      return value.data['results']['playlists'][0]['data']
          .map<Playlists>((x) => Playlists.fromJson(x))
          .toList();
    });
  }

  @override
  Future<List<Albums>> getMostPlayedAlbums({int limit = 10}) async {
    final String url =
        "/v1/catalog/${_appleMusicToken.countryCode}/charts?chart=most-played&limit=$limit&types=albums";
    return await appleMusicDio.dio
        .getUri(
      Uri.parse(url),
    )
        .then((value) {
      return value.data['results']['albums'][0]['data']
          .map<Albums>((x) => Albums.fromJson(x))
          .toList();
    });
  }

  @override
  Future<List<Songs>> get100TopSongs() async {
    //albums, music-videos, playlists, songs
    final String url =
        "/v1/catalog/${_appleMusicToken.countryCode}/charts?types=songs&limit=100";
    return await appleMusicDio.dio
        .getUri(
      Uri.parse(url),
    )
        .then((value) {
      return value.data['results']['songs'][0]['data']
          .map<Songs>((x) => Songs.fromJson(x))
          .toList();
    });
  }

  @override
  Future<List<Genre>> getGenres({int? limit}) async {
    final Map<String, String> queryParameters = {};
    if (limit != null) {
      queryParameters.addAll({'limit': "$limit"});
    }
    final uri = _generateUrl(
        '/v1/catalog/${_appleMusicToken.countryCode}/genres', queryParameters);

    return await appleMusicDio.dio.getUri(uri).then((value) {
      return value.data['data'].map<Genre>((x) => Genre.fromJson(x)).toList();
    });
  }

  @override
  Future<List<Playlists>> getPlaylistsByChart(
    String chart, {
    int? limit,
    int? offset,
  }) async {
    final Map<String, String> queryParameters = {
      "types": "playlists",
      "chart": chart // "city-top" // daily-global-top
    };
    if (limit != null) {
      queryParameters.addAll({'limit': "$limit"});
    }
    if (offset != null) {
      queryParameters.addAll({'offset': "$offset"});
    }
    final uri = _generateUrl(
        '/v1/catalog/${_appleMusicToken.countryCode}/charts', queryParameters);
    return await appleMusicDio.dio.getUri(uri).then((value) {
      return value.data['results']['cityCharts'][0]['data']
          .map<Playlists>((x) => Playlists.fromJson(x))
          .toList();
    });
  }

  @override
  Future<Playlists> getDataByHref(String href) async {
    return await appleMusicDio.dio.getUri(Uri.parse(href)).then((value) {
      return Playlists.fromJson(value.data['data'][0]);
    });
  }

  @override
  Future<Map<String, SearchParam>> searchTerm(String term) async {
    String url =
        "/v1/catalog/MY/search?types=playlists,albums,songs&with=topResults&limit=25&term=$term";
    return await appleMusicDio.dio.getUri(Uri.parse(url)).then((value) {
      return (value.data['results'] as Map<String, dynamic>).map((key, value) {
        return MapEntry(key, SearchParam.fromJsonMixed(value));
      });
    });
  }
}

class AppleMusicServiceMock extends AppleMusicService {
  @override
  Future<List<Songs>> get100TopSongs() async {
    /// types: albums, playlists, songs
    return [
      Songs(id: "id", type: 'songs', href: 'songs'),
    ];
  }

  @override
  Future<Playlists> getDataByHref(String href) async {
    if(href == 'playlists') {
      return Playlists(
        id: 'id',
        type: 'playlists',
        href: href,
        attributes: PlaylistsAttribute(
          artwork: Artwork(
              height: 100,
              width: 100,
              url:
                  'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
          curatorName: '',
          isChart: false,
          name: 'Album',
          playlistType: 'editorial',
          url:
              'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp',
        ),
      );
    }

    if(href == 'albums') {
      return Playlists(
        id: 'id',
        type: 'albums',
        href: href,
        attributes: PlaylistsAttribute(
          artwork: Artwork(
              height: 100,
              width: 100,
              url:
                  'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
          curatorName: '',
          isChart: false,
          name: 'Album',
          playlistType: 'editorial',
          url:
              'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp',
        ),
      );
    }
    return Playlists(
      id: 'id',
      type: 'albums',
      href: href,
      attributes: PlaylistsAttribute(
        artwork: Artwork(
            height: 100,
            width: 100,
            url:
                'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
        curatorName: '',
        isChart: false,
        name: 'Album',
        playlistType: 'editorial',
        url:
            'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp',
      ),
    );
  }

  @override
  Future<ChartResponse> getEditorial({int? limit}) async {
    return ChartResponse(
      songs: [
        ChartItem(
            name: 'Top 10 Pop Songs',
            data: [Songs(id: 'id', type: 'songs', href: 'songs')])
      ],
      cityCharts: [
        ChartItem(
          name: 'Top 10 Playlist',
          data: [
            Playlists(
              id: 'id',
              type: 'playlists',
              href: 'playlists',
              attributes: PlaylistsAttribute(
                  artwork: Artwork(
                      height: 100,
                      width: 100,
                      url:
                          'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
                  curatorName: 'curatorName',
                  isChart: true,
                  name: 'name',
                  playlistType: 'editorial',
                  url:
                      'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
            )
          ],
        )
      ],
      dailyGlobalTopCharts: [
        ChartItem(
          name: 'Top 10 Playlist',
          data: [
            Playlists(
              id: 'id',
              type: 'playlists',
              href: 'playlists',
              attributes: PlaylistsAttribute(
                  artwork: Artwork(
                      height: 100,
                      width: 100,
                      url:
                          'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
                  curatorName: 'curatorName',
                  isChart: true,
                  name: 'name',
                  playlistType: 'editorial',
                  url:
                      'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
            )
          ],
        ),
      ],
      playlists: [
        ChartItem(
          name: 'Top 10 Playlist',
          data: [
            Playlists(
              id: 'id',
              type: 'playlists',
              href: 'playlists',
              attributes: PlaylistsAttribute(
                  artwork: Artwork(
                      height: 100,
                      width: 100,
                      url:
                          'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
                  curatorName: 'curatorName',
                  isChart: true,
                  name: 'name',
                  playlistType: 'editorial',
                  url:
                      'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
            )
          ],
        )
      ],
      albums: [
        ChartItem(
          name: 'Top Album',
          data: [
            Albums(id: 'id', type: 'albums', href: 'albums'),
          ],
        )
      ],
    );
  }

  @override
  Future<List<Genre>> getGenres({int? limit}) async {
    return [
      Genre(id: 'id', href: 'href', attributes: GenreAttribute(name: 'Pop')),
      Genre(
          id: 'id', href: 'href', attributes: GenreAttribute(name: 'Country')),
      Genre(id: 'id', href: 'href', attributes: GenreAttribute(name: 'Rock')),
      Genre(id: 'id', href: 'href', attributes: GenreAttribute(name: 'R&B')),
    ];
  }

  @override
  Future<List<Albums>> getMostPlayedAlbums({int limit = 10}) {
    // TODO: implement getMostPlayedAlbums
    throw UnimplementedError();
  }

  @override
  Future<List<Playlists>> getMostPlayedPlaylist({int limit = 10}) async {
    return [
      Playlists(
        id: 'id',
        type: 'playlists',
        href: 'playlists',
        attributes: PlaylistsAttribute(
            artwork: Artwork(
                height: 100,
                width: 100,
                url:
                    'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
            curatorName: 'curatorName',
            isChart: true,
            name: 'name',
            playlistType: 'editorial',
            url:
                'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
      ),
    ];
  }

  @override
  Future<List<Playlists>> getPlaylistsByChart(String chart,
      {int? limit, int? offset}) async {
    return [
      Playlists(
        id: 'id',
        type: 'playlists',
        href: 'playlists',
        attributes: PlaylistsAttribute(
            artwork: Artwork(
                height: 100,
                width: 100,
                url:
                    'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
            curatorName: 'curatorName',
            isChart: true,
            name: 'name',
            playlistType: 'editorial',
            url:
                'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
      ),
    ];
  }

  @override
  Future<Playlists> getStorefrontPlaylist() async {
    return Playlists(
      id: 'id',
      type: 'songs',
      href: 'songs',
      attributes: PlaylistsAttribute(
        artwork: Artwork(
            height: 100,
            width: 100,
            url:
                'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
        curatorName: '',
        isChart: false,
        name: 'name',
        playlistType: 'editorial',
        url:
            'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp',
      ),
    );
  }

  @override
  Future<Map<String, SearchParam>> searchTerm(String term) async {
    return {
      term: SearchParam(
        data: [
          Playlists(
            id: 'id',
            type: 'playlists',
            href: 'playlists',
            attributes: PlaylistsAttribute(
                artwork: Artwork(
                    height: 100,
                    width: 100,
                    url:
                        'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
                curatorName: 'curatorName',
                isChart: true,
                name: 'name',
                playlistType: 'editorial',
                url:
                    'https://is1-ssl.mzstatic.com/image/thumb/Video115/v4/56/dc/0a/56dc0a5a-2d40-8c3a-a10e-a0fda1898b94/Job4aa95986-4595-4d7d-b439-07c0e2a679d6-124458662-PreviewImage_preview_image_nonvideo_sdr-Time1633041459287.png/400x400cc.webp'),
          ),
          // Albums(id: 'albums', type: 'albums', href: 'href'),
          // Songs(id: "songs", type: 'songs', href: 'href'),
        ],
        href: 'playlists',
      ),
    };
  }
}
