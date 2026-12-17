import 'package:flutter/material.dart';

import '../sideFiles/songs.dart';
import '../sideFiles/playlists.dart';


ValueNotifier<bool> isLightModeNotifier = ValueNotifier(false); // whether the theme mode is light or dark
ValueNotifier<bool> isFirstView = ValueNotifier(true); // whether to open a main menu page or a catalogue page
ValueNotifier<List<Song>> loadedSongsNotifier = ValueNotifier<List<Song>>([]); // saving all the songs loaded by a user
ValueNotifier<int?> currentSongNotifier = ValueNotifier<int?>(null); // index of a song currently playing
ValueNotifier<int> timePlayedNotifier = ValueNotifier(0); // time in ms that a song's been played for
ValueNotifier<double> scrollBarPosNotifier = ValueNotifier(0); // x coordinate of our carousel
ValueNotifier<List<Playlist>> allPlaylistsNotifier = ValueNotifier([]); // saved indexes of all the songs that r put inside playlists
ValueNotifier<List<Song>> songsInsidePlaylist = ValueNotifier([]); // all songs inside a playlist that's currently open
ValueNotifier<int?> songPlayingIn = ValueNotifier(null); // shows what playlist a song's currently playing in (null=all loaded songs)
