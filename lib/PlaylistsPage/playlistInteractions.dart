import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:music_player/MainPage.dart';

import 'package:music_player/PlaylistsPage/PlaylistsPage.dart';

import 'package:music_player/consts/notifiers.dart';

import 'package:music_player/consts/styles.dart';

import 'package:music_player/sideFiles/changingSongProps.dart';
import 'package:music_player/sideFiles/savingPrefs.dart';

import '../sideFiles/playlists.dart';


// GETS A VALUE FROM AN INPUT FIELD (NAME OF AN ALBUM)
TextEditingController playlistNameController = TextEditingController();

// creates an empty playlist every time u run this class
Playlist playlist = Playlist(name: "", songsInside: []);

class CreatePlaylist extends StatefulWidget {
  final double screenWidth;
  final double screenHeight;
  final Color mainCardColour;

  const CreatePlaylist({
    super.key,
    required this.screenWidth,
    required this.screenHeight,
    required this.mainCardColour
    });

  @override
  State<CreatePlaylist> createState() => _CreatePlaylistState();
}

class _CreatePlaylistState extends State<CreatePlaylist> {

  @override
  void initState() {
    super.initState();

    playlistNameController  = TextEditingController();

    // creates an empty playlist
    playlist = Playlist(name: "", songsInside: []);
  }

  @override
  Widget build(BuildContext context) {

    return Center(
    child: Container(
      width: widget.screenWidth / 3,
      height: widget.screenWidth / 3,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cardColour,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: widget.screenWidth * 0.07),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // adding cover to a playlist (image)
            
            MouseRegion(
              cursor: SystemMouseCursors.click, // changing a cursor to a pointer
              child: GestureDetector(
                onTap:() async {
                  await changeAlbumCover(playlist, setState);
                },
                child: Container(
                  height: widget.screenWidth / 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: widget.mainCardColour,
                  ),
                  alignment: Alignment.center,
                        
                  child: displayAlbumCover(playlist, false, widget.screenHeight, widget.screenWidth / 10)
                ),
              ),
            ),


            // giving name of a playlist
            TextField(
              controller: playlistNameController,
              maxLength: 22,
              enableSuggestions: true,
              decoration: InputDecoration(
                hintText: "name of your playlist..",
                border: OutlineInputBorder(),
              )
            ),


            // submitting a ready playlist
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 100, 208, 96)
              ),
              onPressed: () async {
                playlist.name = playlistNameController.text;

                if (playlistNameController.text.isEmpty){ // checking whetehr there's a name given to a playlsit
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Center(child: Text("Provide a name to ur playlist")),
                      duration: Duration(milliseconds: 1500),
                    ),
                  );

                }
                else{
                  allPlaylistsNotifier.value = [...allPlaylistsNotifier.value, playlist];
                  await saveAllPlaylists();
                  
                  // going back to the menu with all the playlists
                  setState(() {
                    creatingPlaylist = false;
                  });

                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) {
                    return const PlaylistsPage(addingTo: false, songs: []);
                  },));

                  // incrementing the number of playlists in a catalogue
                  playlistsCount += 1;
                }
              },
              child: Text("Create a playlist")
            ),


            // a cancel button (stop creating a playlist)
            TextButton(onPressed: () {
              // going back to the menu with all the playlists
              setState(() {
                creatingPlaylist = false;
              });

              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) {
                return const PlaylistsPage(addingTo: false, songs: []);
              },));
            }, 
              child: Text("Cancel. Go back ->"))
            ],
        ),
      ),
    ),
  );
  }
}