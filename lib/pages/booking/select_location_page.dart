import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:location/location.dart' as loc;

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  GoogleMapController? mapController;

  LatLng selectedLocation = const LatLng(21.1702, 72.8311);

  Set<Marker> markers = {};

  String address = "Fetching address...";
  String area = "-";
  String pincode = "-";

  bool loading = false;

  final TextEditingController searchController = TextEditingController();
  Timer? debounce;

  final loc.Location location = loc.Location();

  @override
  void initState() {
    super.initState();
    _initCurrentLocation();
  }

  /// ================= CURRENT LOCATION =================
  Future<void> _initCurrentLocation() async {
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) return;
    }

    loc.PermissionStatus permissionGranted =
    await location.hasPermission();

    if (permissionGranted == loc.PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != loc.PermissionStatus.granted) return;
    }

    final locData = await location.getLocation();

    if (locData.latitude == null || locData.longitude == null) return;

    LatLng current = LatLng(locData.latitude!, locData.longitude!);

    setState(() {
      selectedLocation = current;
      _setMarker(current);
    });

    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(current, 16),
    );

    getAddress(current);
  }

  /// ================= MARKER =================
  void _setMarker(LatLng latLng) {
    markers = {
      Marker(
        markerId: const MarkerId("selected"),
        position: latLng,
      )
    };
  }


  /// ================= GET ADDRESS =================
  Future<void> getAddress(LatLng position) async {
    setState(() => loading = true);

    try {
      List<Placemark> placemarks =
      await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        setState(() {
          address = "No address found";
          area = "-";
          pincode = "-";
          loading = false;
        });
        return;
      }

      final place = placemarks.first;

      // 🔥 FULL ADDRESS
      String fullAddress =
          "${place.name}, ${place.street}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea}, ${place.postalCode}, ${place.country}";

      // 🔥 SMART AREA LOGIC (AREA → CITY → DISTRICT → STATE)
      String detectedArea = "-";

      if (place.subLocality != null && place.subLocality!.isNotEmpty) {
        detectedArea = place.subLocality!;
      }
      else if (place.locality != null && place.locality!.isNotEmpty) {
        detectedArea = place.locality!;
      }
      else if (place.subAdministrativeArea != null &&
          place.subAdministrativeArea!.isNotEmpty) {
        // ✅ DISTRICT (YOUR REQUIREMENT)
        detectedArea = place.subAdministrativeArea!;
      }
      else if (place.administrativeArea != null &&
          place.administrativeArea!.isNotEmpty) {
        detectedArea = place.administrativeArea!;
      }
      else if (place.name != null && place.name!.isNotEmpty) {
        detectedArea = place.name!;
      }
      else {
        detectedArea = "Unknown Area";
      }

      setState(() {
        address = fullAddress;
        area = detectedArea; // ✅ UPDATED HERE
        pincode = place.postalCode ?? "-";
        loading = false;
      });
    } catch (e) {
      setState(() {
        address = "Failed to fetch address";
        area = "-";
        pincode = "-";
        loading = false;
      });
    }
  }
  /// ================= MAP TAP =================
  void onMapTap(LatLng latLng) {
    selectedLocation = latLng;

    setState(() {
      _setMarker(latLng);
    });

    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(latLng, 17),
    );

    debounce?.cancel();
    debounce = Timer(
      const Duration(milliseconds: 400),
          () => getAddress(latLng),
    );
  }

  /// ================= SEARCH LOCATION =================
  Future<void> searchLocation() async {
    if (searchController.text.isEmpty) return;

    try {
      List<Location> locations =
      await locationFromAddress(searchController.text);

      if (locations.isNotEmpty) {
        LatLng newLocation = LatLng(
          locations.first.latitude,
          locations.first.longitude,
        );

        onMapTap(newLocation);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location not found")),
      );
    }
  }

  /// ================= ZOOM =================
  void zoomIn() {
    mapController?.animateCamera(CameraUpdate.zoomIn());
  }

  void zoomOut() {
    mapController?.animateCamera(CameraUpdate.zoomOut());
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pick Location")),
      body: Stack(
        children: [
          /// MAP
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: selectedLocation,
              zoom: 15,
            ),
            markers: markers,
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              mapController = controller;
            },
            onTap: onMapTap,
          ),

          /// 🔍 SEARCH BAR
          Positioned(
            top: 10,
            left: 15,
            right: 15,
            child: Card(
              elevation: 6,
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  const Icon(Icons.search),
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      decoration: const InputDecoration(
                        hintText: "Search location...",
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => searchLocation(),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: searchLocation,
                  ),
                ],
              ),
            ),
          ),

          /// ➕ ➖ ZOOM BUTTONS
          Positioned(
            right: 10,
            bottom: 200,
            child: Column(
              children: [
                FloatingActionButton(
                  mini: true,
                  heroTag: "zoom_in",
                  onPressed: zoomIn,
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 10),
                FloatingActionButton(
                  mini: true,
                  heroTag: "zoom_out",
                  onPressed: zoomOut,
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),

          /// 📍 ADDRESS CARD
          Positioned(
            bottom: 120,
            left: 15,
            right: 15,
            child: Card(
              elevation: 6,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (loading) const LinearProgressIndicator(),
                    Text(address,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text("Area: $area"),
                    Text("Pincode: $pincode"),
                  ],
                ),
              ),
            ),
          ),

          /// ✅ CONFIRM BUTTON
          Positioned(
            bottom: 25,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context, {
                  "lat": selectedLocation.latitude,
                  "lng": selectedLocation.longitude,
                  "address": address,
                  "area": area,
                  "pincode": pincode,
                });
              },
              child: const Text("Confirm Location"),
            ),
          ),
        ],
      ),
    );
  }
}