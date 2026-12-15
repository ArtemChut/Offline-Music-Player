import 'dart:typed_data';
import 'package:music_player/sideFiles/songs.dart';

class Playlist {
  String name;
  Uint8List? cover;
  String? alteredAlbumCoverPath;
  List<Song> songsInside;

  Playlist({
    required this.name,
    this.cover,
    this.alteredAlbumCoverPath,
    required this.songsInside,
  });

  // CONVERT PLAYLIST INTO JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'cover': cover?.toList(),
      'alteredAlbumCoverPath': alteredAlbumCoverPath,
      'songsInside': songsInside.map((song) => song.toJson()).toList(),
    };
  }

  // CREATE PLAYLIST FROM JSON
  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      name: json['name'] as String,
      cover: json['cover'] != null
          ? Uint8List.fromList(List<int>.from(json['cover']))
          : null,
      alteredAlbumCoverPath: json['alteredAlbumCoverPath'] as String?,
      songsInside: (json['songsInside'] as List<dynamic>)
          .map((songJson) => Song.fromJson(
                Map<String, dynamic>.from(songJson),
              ))
          .toList(),
    );
  }
}