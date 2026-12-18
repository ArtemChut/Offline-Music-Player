import 'dart:io';

import 'package:flutter/material.dart';
import 'package:music_player/consts/notifiers.dart';
import 'package:music_player/sideFiles/loadNotifiers.dart';
import 'package:music_player/sideFiles/songs.dart';

import 'removingFaultyPaths.dart';
import '../SongsCataloguePage.dart';

import '../../sideFiles/savingPrefs.dart';


Future<void> changeSong(int index, ValueNotifier songsValueNotifier, scrollController) async {  

  int direction = 1;
  if (currentSongIndex != null){
    direction = index > currentSongIndex! ? 1 : -1;
  }


  double x = scrollController.offset + direction * cardWidth/2; // x coordinate that a carousel should move to
  // go back to the very start of the carousel if a user went from the very last son to the very first song by pressing on a "next song" button
  if (index == 0 && currentSongIndex == songsCount-1) x = 0;

  
  // scrolling our songs carousel 
  if (index != currentSongIndex){ // don't scroll the carousel if the song currently playing is the same as a song that was playing before that
    scrollController.jumpTo(
      (x).clamp(
        0.0,
        scrollController.position.maxScrollExtent,
      ),
    );
  }



  // stopping the previous song
  if (currentSongIndex != null){
    if (songPlayingIn.value == null){
      songsValueNotifier.value[currentSongIndex!].isPlaying = false;
    }
    else{
      allPlaylistsNotifier.value[songPlayingIn.value!].songsInside[currentSongIndex!].isPlaying = false;
    }
  }

  // saving a new song that's currently playing
  currentSongIndex = index;
  await saveCurrSong(currentSongIndex);


  final song = songsValueNotifier.value[songsCount-1-index]; // opposite side of a list as we display songs right to left
  song.isPlaying = true;

  try{
    if (await File(song.path).exists()){
      await audioPlayer.setFilePath(song.path);

      await audioPlayer.play();
      await audioPlayer.play(); // prevents a bug when launching a song for the very first time 
    }
    
    // deletes a song from out storage if the path is faulty
    // GOTTA ADD A POP UP ERROR NOTIF THAT PATH WAS DESTROYED
    else{
      await deleteSong(song, index, songsValueNotifier);
    }
  } 
  on Exception{
    // ignore if too many songs are being skipped in 1 second
  }
}


void playPauseSong(song, bool playing, int index, ValueNotifier songsValueNotifier) async {
  if (await File(song.path).exists()){
    if (playing){
      await audioPlayer.play();
    }
    else{
      await audioPlayer.pause();
    }
  }

  // deletes a song from out storage if the path is faulty
  // GOTTA ADD A POP UP ERROR NOTIF THAT PATH WAS DESTROYED
  else{
    await deleteSong(song, index, songsValueNotifier);
  }
}

void prevNextSong(String type, void Function(VoidCallback) setState, scrollController, ValueNotifier songsValueNotifier) async {
  // if skipping to the next song
  if (type == "next"){
    await changeSong((currentSongIndex! + 1) % songsCount, songsValueNotifier, scrollController);
    await saveCurrSong(currentSongIndex);

    // update the visuals (pause/play buttons + current song card)
    setState(() { });
  }

  // if going back to the previous song
  else{
    if (currentSongIndex! > 0){ // dont allow to go out of bounds (-1...)
      await changeSong(currentSongIndex! - 1, songsValueNotifier, scrollController);
      await saveCurrSong(currentSongIndex);
      
      // update the visuals (pause/play buttons + current song card)
      setState(() { });
    }

    // if a user clicks on a "previous song" button when it's already the first song then just re-start it
    else{
      await changeSong(currentSongIndex!, songsValueNotifier, scrollController);

      // update the visuals (pause/play button)
      setState(() { });
    }
  }
}



// formats time that a song's been played for so it looks e.g. like 01.00
String formatDuration(String time){
  final String seconds = time.substring(5,7);
  final String minutes = time.substring(2,4);
  return "${minutes}.${seconds}";
}


// when a user purposefuly deletes a song
Future<void> deleteSong(Song song, int index, ValueNotifier songsValueNotifier) async {
  final List<Song> songs = List.of(songsValueNotifier.value);
  songs.remove(song);
  songsValueNotifier.value = songs;

  await saveAllSongs();

  if (songPlayingIn.value != null){
    allPlaylistsNotifier.value[songPlayingIn.value!].songsInside = songs;
    await saveAllPlaylists();
  }
  
  songsCount -= 1; // so it doesnt go out of range when re-building

  adjustCurrSongIndex(index);
}



Future<void> restoreScrollPosition(scrollController) async {
  await initLoadScrollBarPos();

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (scrollController.hasClients) {
      scrollController.jumpTo(
        scrollBarPosNotifier.value.clamp(
          0.0,
          scrollController.position.maxScrollExtent,
        ),
      );
    }
  });
}
