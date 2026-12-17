import 'dart:convert';
import 'package:music_player/sideFiles/playlists.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../consts/constants.dart';
import '../consts/notifiers.dart';

import 'songs.dart';


// GETTING A LIST OF SONGS FROM A CONST VALUENOTIFIER
Future<void> initLoadSongsList() async {
  final prefs = await SharedPreferences.getInstance();

  final jsonString = prefs.getString(KConstant.loadedSongsKey);
  if (jsonString == null) return;

  final List<dynamic> decoded = jsonDecode(jsonString);

  loadedSongsNotifier.value = decoded.map((e) => Song.fromJson(e)).toList();
}


Future<void> initLoadCurrSong() async {
  final prefs = await SharedPreferences.getInstance();
  currentSongNotifier.value = prefs.getInt(KConstant.currentSongKey);
}


// loading time in ms that a song has been played for
Future<void> initLoadTimePlayed() async {
  final prefs = await SharedPreferences.getInstance();
  timePlayedNotifier.value = prefs.getInt(KConstant.timePlayedKey) ?? 0;
}


// loading the x position of our carousel
Future<void> initLoadScrollBarPos() async {
  final prefs = await SharedPreferences.getInstance();
  scrollBarPosNotifier.value = prefs.getDouble(KConstant.scrollBarPosKey) ?? 0;
}

// all the plalists 
Future<void> initLoadPlaylists() async {
  final prefs = await SharedPreferences.getInstance();

  final jsonString = prefs.getString(KConstant.allPlaylistsKey);

  if (jsonString == null) return;

  final List<dynamic> decoded = jsonDecode(jsonString);

  allPlaylistsNotifier.value = decoded
      .map((playlist) => Playlist.fromJson(playlist))
      .toList();
}

// loading indexes of all the songs inside a playlist
Future<void> loadAllSongsInPlaylist() async {
  final prefs = await SharedPreferences.getInstance();

  final songsJson = prefs.getStringList(
    KConstant.songsInsidePlaylistKey,
  );

  if (songsJson == null) return;

  songsInsidePlaylist.value = songsJson
      .map((song) => Song.fromJson(jsonDecode(song)))
      .toList();
}

// loading the index of a playlist that a currently currently playing is playing in
Future<void> loadSongPlayingIn() async {
  final prefs = await SharedPreferences.getInstance();
  songPlayingIn.value = prefs.getInt(KConstant.songPlayingInKey);
}
