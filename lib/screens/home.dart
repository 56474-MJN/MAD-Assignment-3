import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';
import 'capture.dart';
import 'history.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LatLng? selected;
  GoogleMapController? map;

  // This function gets the current location and moves the map.
  Future<void> _goToMe() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permissions are denied.')),
          );
          return;
        }
      }

      // First, get a quick location fix if one is available.
      Position? lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null && map != null) {
        map!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(lastKnown.latitude, lastKnown.longitude),
            16,
          ),
        );
      }

      // Then, request the best possible accuracy for a precise location.
      var pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.best);
      if (map != null) {
        map!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(pos.latitude, pos.longitude),
            16,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not get location: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SmartTracker"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          )
        ],
      ),
      body: GoogleMap(
        myLocationButtonEnabled: false, // We are using our own button
        onMapCreated: (c) => map = c,
        onTap: (pos) {
          setState(() => selected = pos);
        },
        markers: selected == null
            ? {}
            : {
                Marker(
                  markerId: const MarkerId("picked"),
                  position: selected!,
                )
              },
        initialCameraPosition: const CameraPosition(
          target: LatLng(31.5204, 74.3587),
          zoom: 12,
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // The new GPS button
          FloatingActionButton(
            heroTag: 'gps_button',
            child: const Icon(Icons.my_location),
            onPressed: _goToMe, // It calls the new function
          ),
          const SizedBox(height: 16),
          // The existing buttons are now conditional
          if (selected != null)
            Column(
              children: [
                FloatingActionButton(
                  heroTag: 'location_button',
                  child: const Icon(Icons.location_on),
                  onPressed: () async {
                    var prov = Provider.of<ActivityProvider>(context, listen: false);
                    var success = await prov.uploadLocation(selected!.latitude, selected!.longitude);
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Location uploaded successfully!')),
                      );
                      setState(() => selected = null); // Clear selection
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Upload failed. Check console.')),
                      );
                    }
                  },
                ),
                const SizedBox(height: 16),
                FloatingActionButton(
                  heroTag: 'camera_button',
                  child: const Icon(Icons.camera_alt),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CaptureScreen(
                          lat: selected!.latitude,
                          lng: selected!.longitude,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }
}
