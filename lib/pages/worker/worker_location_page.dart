import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geocoding/geocoding.dart';

class WorkerLocationMap extends StatefulWidget {
  final double latitude;
  final double longitude;

  const WorkerLocationMap({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<WorkerLocationMap> createState() => _WorkerLocationMapState();
}

class _WorkerLocationMapState extends State<WorkerLocationMap> {

  GoogleMapController? mapController;

  LatLng? workerLocation;
  late LatLng customerLocation;

  Set<Marker> markers = {};
  Set<Polyline> polylines = {};

  String? customerAddress;

  final String googleApiKey = "AIzaSyC-EAzaQeFrfECdB_2W_qNaIzY62I6TmBk";

  final TextEditingController latController = TextEditingController();
  final TextEditingController lngController = TextEditingController();

  @override
  void initState() {
    super.initState();

    customerLocation = LatLng(widget.latitude, widget.longitude);

    setCustomerMarker();
    getCustomerAddress();
  }

  /// SET CUSTOMER MARKER
  void setCustomerMarker() {
    markers.add(
      Marker(
        markerId: const MarkerId("customer"),
        position: customerLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(title: "Customer Location"),
      ),
    );
  }

  /// CUSTOMER ADDRESS
  Future<void> getCustomerAddress() async {

    List<Placemark> placemarks = await placemarkFromCoordinates(
      customerLocation.latitude,
      customerLocation.longitude,
    );

    if (placemarks.isNotEmpty) {

      Placemark p = placemarks.first;

      customerAddress =
      "${p.name}, ${p.street}, ${p.locality}, ${p.administrativeArea}";

      setState(() {});
    }
  }

  /// ASK WORKER LOCATION
  void askWorkerLocation() {

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(

          title: const Text("Enter Your Location"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: latController,
                decoration: const InputDecoration(
                  labelText: "Latitude",
                ),
              ),

              TextField(
                controller: lngController,
                decoration: const InputDecoration(
                  labelText: "Longitude",
                ),
              ),
            ],
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {

                double lat = double.parse(latController.text);
                double lng = double.parse(lngController.text);

                workerLocation = LatLng(lat, lng);

                Navigator.pop(context);

                updateWorkerRoute();
              },
              child: const Text("Show Route"),
            )
          ],
        );
      },
    );
  }

  /// UPDATE WORKER ROUTE
  Future<void> updateWorkerRoute() async {

    if (workerLocation == null) return;

    markers.removeWhere((m) => m.markerId.value == "worker");

    markers.add(
      Marker(
        markerId: const MarkerId("worker"),
        position: workerLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueBlue),
        infoWindow: const InfoWindow(title: "Worker Location"),
      ),
    );

    await getRoute();

    moveCamera();

    setState(() {});
  }

  /// GET ROUTE
  Future<void> getRoute() async {

    final url =
        "https://maps.googleapis.com/maps/api/directions/json?"
        "origin=${workerLocation!.latitude},${workerLocation!.longitude}"
        "&destination=${customerLocation.latitude},${customerLocation.longitude}"
        "&key=$googleApiKey";

    final response = await http.get(Uri.parse(url));

    final data = jsonDecode(response.body);

    if (data["routes"].isEmpty) return;

    final points = data["routes"][0]["overview_polyline"]["points"];

    PolylinePoints polylinePoints = PolylinePoints();

    List<PointLatLng> decodedPoints =
    polylinePoints.decodePolyline(points);

    List<LatLng> routeCoords =
    decodedPoints.map((p) => LatLng(p.latitude, p.longitude)).toList();

    polylines.clear();

    polylines.add(
      Polyline(
        polylineId: const PolylineId("route"),
        points: routeCoords,
        width: 6,
        color: Colors.blue,
      ),
    );
  }

  /// MOVE CAMERA
  void moveCamera() {

    if (mapController == null || workerLocation == null) return;

    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(
        workerLocation!.latitude < customerLocation.latitude
            ? workerLocation!.latitude
            : customerLocation.latitude,
        workerLocation!.longitude < customerLocation.longitude
            ? workerLocation!.longitude
            : customerLocation.longitude,
      ),
      northeast: LatLng(
        workerLocation!.latitude > customerLocation.latitude
            ? workerLocation!.latitude
            : customerLocation.latitude,
        workerLocation!.longitude > customerLocation.longitude
            ? workerLocation!.longitude
            : customerLocation.longitude,
      ),
    );

    mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 80),
    );
  }

  /// UI
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Customer Location"),
      ),

      body: Stack(
        children: [

          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: customerLocation,
              zoom: 14,
            ),
            markers: markers,
            polylines: polylines,
            onMapCreated: (controller) {
              mapController = controller;
            },
          ),

          /// DIRECTION BUTTON
          Positioned(
            bottom: 120,
            right: 20,
            child: FloatingActionButton(
              onPressed: askWorkerLocation,
              child: const Icon(Icons.directions),
            ),
          ),

          /// ADDRESS CARD
          if (customerAddress != null)
            Positioned(
              bottom: 20,
              left: 15,
              right: 15,
              child: Card(
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Text(customerAddress!),
                ),
              ),
            )
        ],
      ),
    );
  }
}