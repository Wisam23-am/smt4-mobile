import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gmaps/map_type_google.dart';
import 'package:gmaps/services/places_service.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapsV2Page extends StatefulWidget {
  const MapsV2Page({super.key});

  @override
  State<MapsV2Page> createState() => MapsV2PageState();
}

class MapsV2PageState extends State<MapsV2Page> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  double latitude = -6.198415050563709;
  double longitude = 106.79999550685112;
  var mapType = MapType.normal;
  Position? devicePosition;
  String address = "";
  Set<Marker> markers = {};
  
  Timer? _debounce;
  List<dynamic> _suggestions = [];
  
  bool is3DMode = true; // Mode default 3D aktif
  CameraPosition? _currentCameraPosition;
  String activeCategory = ""; // Mencatat kategori mana yang sedang nyala
  
  BitmapDescriptor? restaurantIcon;
  BitmapDescriptor? schoolIcon;

  @override
  void initState() {
    super.initState();
    Geolocator.requestPermission();
    _loadCustomIcons();
  }

  void _loadCustomIcons() async {
    restaurantIcon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(48, 48)),
      'assets/icons/restaurant.png',
    );
    schoolIcon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(48, 48)),
      'assets/icons/school.png',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Google Maps V2", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white.withOpacity(0.9),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          PopupMenuButton<Type>(
            icon: const Icon(Icons.layers, color: Colors.blue),
            onSelected: onSelectedMapType,
            itemBuilder: (context) {
              return googleMapTypes.map((typeGoogle) {
                return PopupMenuItem<Type>(
                  value: typeGoogle.type,
                  child: Text(typeGoogle.type.name),
                );
              }).toList();
            },
          ),
        ],
      ),
      body: Stack(
        children: [_buildGoogleMaps(), _buildFloatingUI()],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Tombol 2D / 3D
            FloatingActionButton(
              heroTag: "btn3d", // Penting jika ada 2 FAB
              onPressed: _toggle3DMode,
              backgroundColor: is3DMode ? Colors.blue : Colors.white,
              foregroundColor: is3DMode ? Colors.white : Colors.black87,
              elevation: 4,
              child: Text(
                is3DMode ? '3D' : '2D',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            // Tombol Lokasi Saat Ini
            FloatingActionButton(
              heroTag: "btnLoc",
              onPressed: _locateMe,
              backgroundColor: Colors.white,
              foregroundColor: Colors.blue,
              elevation: 6,
              child: const Icon(Icons.my_location, size: 28),
            ),
          ],
        ),
      ),
    );
  }

  void _toggle3DMode() async {
    setState(() {
      is3DMode = !is3DMode;
    });
    if (_currentCameraPosition != null) {
      GoogleMapController controller = await _controller.future;
      controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(
          target: _currentCameraPosition!.target,
          zoom: _currentCameraPosition!.zoom,
          bearing: is3DMode ? 45.0 : 0.0, // Kembalikan pandangan tegak lurus jika 2D
          tilt: is3DMode ? 60.0 : 0.0,
        ),
      ));
    }
  }

  Widget _buildGoogleMaps() {
    return GoogleMap(
      mapType: mapType,
      initialCameraPosition: CameraPosition(
        target: LatLng(latitude, longitude),
        zoom: 17,
      ),
      onMapCreated: (GoogleMapController controller) {
        _controller.complete(controller);
      },
      onCameraMove: (position) {
        _currentCameraPosition = position;
      },
      myLocationEnabled: true,
      myLocationButtonEnabled: false, // Kita sembunyikan bawaan agar pakai FAB custom
      zoomControlsEnabled: false, // Menghilangkan kontrol zoom bawaan agar UI lebih luas
      markers: markers,
      onTap: (LatLng coord) async {
        Fluttertoast.showToast(msg: "Mengidentifikasi lokasi...");
        final placeId = await PlacesService.getPlaceIdFromCoordinate(coord.latitude, coord.longitude);
        
        if (placeId != null) {
          setState(() {
            // Hapus penanda lama (jika ada) saat ngeklik sembarang agar peta tidak penuh
            markers.removeWhere((m) => m.markerId.value == "tap_location"); 
            
            markers.add(
              Marker(
                markerId: const MarkerId("tap_location"),
                position: coord,
                infoWindow: const InfoWindow(title: "Lokasi Teridentifikasi"),
                consumeTapEvents: true,
                onTap: () => _showPlaceDetails(placeId),
              ),
            );
          });
          // Langsung dorong kamera dan buka detail panel
          _showPlaceDetails(placeId);
        } else {
          Fluttertoast.showToast(msg: "Tempat tidak teridentifikasi.");
        }
      },
    );
  }

  void onSelectedMapType(Type value) {
    setState(() {
      switch (value) {
        case Type.Normal:
          mapType = MapType.normal;
          break;
        case Type.Hybrid:
          mapType = MapType.hybrid;
          break;
        case Type.Terrain:
          mapType = MapType.terrain;
          break;
        case Type.Satellite:
          mapType = MapType.satellite;
          break;
      }
    });
  }

  void _locateMe() async {
    final pos = await getCurrentPosition();
    if (pos != null) {
      setState(() {
        devicePosition = pos;
      });
      GoogleMapController controller = await _controller.future;
      final cameraPosition = CameraPosition(
        target: LatLng(pos.latitude, pos.longitude),
        zoom: 18,
        tilt: is3DMode ? 60.0 : 0.0,
        bearing: is3DMode ? 45.0 : 0.0,
      );
      controller.animateCamera(CameraUpdate.newCameraPosition(cameraPosition));
      Fluttertoast.showToast(msg: "Berhasil mendapatkan lokasi GPS!");
    } else {
      Fluttertoast.showToast(msg: "Gagal mendapatkan lokasi GPS.");
    }
  }

  Widget _buildFloatingUI() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search Bar Modern (Glass/Card Effect)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                    offset: Offset(0, 5),
                  )
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Cari tempat atau alamat...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  border: InputBorder.none,
                  prefixIcon: const Icon(Icons.search, color: Colors.blue),
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  suffixIcon: IconButton(
                    onPressed: () {
                      if (address.isNotEmpty) {
                        searchLocation();
                      }
                    },
                    icon: const Icon(Icons.send, color: Colors.blue),
                  ),
                ),
                onChanged: (value) {
                  address = value;
                  _onSearchChanged(value);
                },
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    setState(() { _suggestions = []; });
                    searchLocation();
                  }
                },
              ),
            ),
            // --- DROPDOWN SUGGESTIONS ---
            if (_suggestions.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 4),
                constraints: const BoxConstraints(maxHeight: 250),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: _suggestions.length,
                  itemBuilder: (context, index) {
                    final suggestion = _suggestions[index];
                    final mainText = suggestion['structured_formatting']['main_text'];
                    final secondaryText = suggestion['structured_formatting']['secondary_text'] ?? '';
                    final placeId = suggestion['place_id'];

                    return ListTile(
                      leading: const Icon(Icons.location_on, color: Colors.blue),
                      title: Text(mainText, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: secondaryText.isNotEmpty ? Text(secondaryText, maxLines: 1, overflow: TextOverflow.ellipsis) : null,
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        setState(() {
                          _suggestions = [];
                        });
                        _goToPlaceAuto(placeId, suggestion['description']);
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            // Action Chips Modern (Restoran, Sekolah)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip("Restoran", Icons.restaurant, Colors.orange, "restaurant"),
                  const SizedBox(width: 10),
                  _buildFilterChip("Sekolah", Icons.school, Colors.blue, "school"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon, Color color, String type) {
    bool isActive = activeCategory == type;

    return ActionChip(
      elevation: isActive ? 6 : 3,
      pressElevation: 6,
      shadowColor: color.withOpacity(0.4),
      avatar: CircleAvatar(
        backgroundColor: isActive ? Colors.white.withOpacity(0.3) : color.withOpacity(0.15),
        child: Icon(icon, size: 16, color: isActive ? Colors.white : color),
      ),
      label: Text(
        label, 
        style: TextStyle(
          fontWeight: FontWeight.w600, 
          fontSize: 14, 
          color: isActive ? Colors.white : Colors.black87,
        )
      ),
      backgroundColor: isActive ? color : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isActive ? color : Colors.grey.withOpacity(0.2)),
      ),
      onPressed: () {
        if (isActive) {
          // Jika ditekan lagi saat sedang aktif: Matikan mode & hapus marker di peta
          setState(() {
            activeCategory = "";
            markers.clear();
          });
        } else {
          // Jika ditekan saat mati: Nyalakan mode & cari tempat
          setState(() {
            activeCategory = type;
          });
          scanNearbyPlaces(type);
        }
      },
    );
  }

  Future<void> scanNearbyPlaces(String type) async {
    Fluttertoast.showToast(msg: "Mencari $type terdekat...");
    
    // Gunakan devicePosition jika ada, jika tidak gunakan latitude dan longitude default/saat ini
    final searchLat = devicePosition?.latitude ?? latitude;
    final searchLng = devicePosition?.longitude ?? longitude;

    final places = await PlacesService.getNearbyPlaces(
      searchLat,
      searchLng,
      type,
    );

    if (places.isEmpty) {
      Fluttertoast.showToast(msg: "Tidak ada $type terdekat yang ditemukan.");
      return;
    }

    Set<Marker> newMarkers = {};
    for (var place in places) {
      final lat = place['geometry']['location']['lat'];
      final lng = place['geometry']['location']['lng'];
      final name = place['name'];
      final placeId = place['place_id'];

      newMarkers.add(
        Marker(
          markerId: MarkerId(placeId),
          position: LatLng(lat, lng),
          icon: type == 'restaurant'
              ? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange)
              : BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          consumeTapEvents: true,
          onTap: () {
            _showPlaceDetails(placeId);
          },
        ),
      );
    }

    setState(() {
      markers = newMarkers;
    });

    GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(
        target: LatLng(searchLat, searchLng),
        zoom: 16,
        tilt: is3DMode ? 50.0 : 0.0,
        bearing: is3DMode ? 90.0 : 0.0,
      ),
    ));
  }

  void _showPlaceDetails(String placeId) {
    Fluttertoast.showToast(msg: "Memuat info tempat...");
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Transparan agar RoundedCorner murni terpakai
      builder: (context) {
        return FutureBuilder<Map<String, dynamic>?>(
          future: PlacesService.getPlaceDetails(placeId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container(
                height: 350,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
                ),
                child: const Center(child: CircularProgressIndicator()),
              );
            }

            if (!snapshot.hasData || snapshot.data == null) {
              return Container(
                height: 350,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
                ),
                child: const Center(child: Text("Gagal memuat detail tempat")),
              );
            }

            final data = snapshot.data!;
            final name = data['name'] ?? 'Tanpa Nama';
            final addressDetail = data['formatted_address'] ?? 'Tanpa Alamat';
            final rating = data['rating']?.toString() ?? '-';
            final reviewsCount = data['user_ratings_total']?.toString() ?? '0';
            final photos = data['photos'] as List<dynamic>?;
            String? photoUrl;
            if (photos != null && photos.isNotEmpty) {
              photoUrl = PlacesService.getPhotoUrl(photos[0]['photo_reference']);
            }

            return Container(
              height: 450,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Image
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(25.0)),
                      color: Colors.grey[200],
                      image: photoUrl != null
                          ? DecorationImage(
                              image: NetworkImage(photoUrl),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: photoUrl == null 
                      ? const Center(child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey))
                      : null,
                  ),
                  
                  // Detail Info
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.orange, size: 24),
                            const SizedBox(width: 4),
                            Text(rating, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            Text("($reviewsCount ulasan)", style: TextStyle(fontSize: 14, color: Colors.grey[600], fontWeight: FontWeight.w500)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on, color: Colors.blue, size: 22),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                addressDetail,
                                style: const TextStyle(fontSize: 14, height: 1.4),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text("Tutup Peta Detail", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600)),
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<Position?> getCurrentPosition() async {
    Position? currentPosition;
    try {
      currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );
    } catch (e) {
      currentPosition = null;
    }
    return currentPosition;
  }

  Future searchLocation() async {
    try {
      await GeocodingPlatform.instance?.locationFromAddress(address).then((
        value,
      ) async {
        GoogleMapController controller = await _controller.future;
        LatLng target = LatLng(value[0].latitude, value[0].longitude);
        
        setState(() {
          markers.clear();
          markers.add(
            Marker(
              markerId: const MarkerId("search_result"),
              position: target,
              infoWindow: InfoWindow(title: "Titik Pencarian", snippet: address),
              consumeTapEvents: true,
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  builder: (context) {
                    return Container(
                      height: 250,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            address.toUpperCase(),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: Colors.red),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  "Koordinat: ${target.latitude.toStringAsFixed(4)}, ${target.longitude.toStringAsFixed(4)}",
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Text("Tutup", style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          )
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          );
        });

        CameraPosition cameraPosition = CameraPosition(
          target: target,
          zoom: 18,
          tilt: is3DMode ? 55.0 : 0.0,
          bearing: is3DMode ? 192.0 : 0.0,
        );
        CameraUpdate cameraUpdate = CameraUpdate.newCameraPosition(
          cameraPosition,
        );
        controller.animateCamera(cameraUpdate);
      });
    } catch (e) {
      Fluttertoast.showToast(msg: "Alamat tidak ditemukan");
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.length > 2) {
        final results = await PlacesService.getAutocompleteSuggestions(query);
        setState(() {
          _suggestions = results;
        });
      } else {
        setState(() {
          _suggestions = [];
        });
      }
    });
  }

  void _goToPlaceAuto(String placeId, String desc) async {
    Fluttertoast.showToast(msg: "Membidik koordinat lokasi...");
    final data = await PlacesService.getPlaceDetails(placeId);
    
    if (data != null && data['geometry'] != null) {
      final lat = data['geometry']['location']['lat'];
      final lng = data['geometry']['location']['lng'];
      
      GoogleMapController controller = await _controller.future;
      LatLng target = LatLng(lat, lng);
      
      setState(() {
        markers.clear();
        markers.add(
          Marker(
            markerId: MarkerId(placeId),
            position: target,
            infoWindow: InfoWindow(title: "Titik Spesifik", snippet: desc),
            consumeTapEvents: true,
            onTap: () {
              _showPlaceDetails(placeId);
            },
          ),
        );
      });

      controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: 18,
          tilt: is3DMode ? 65.0 : 0.0, // Mengikuti toggle mode
          bearing: is3DMode ? 135.0 : 0.0,
        ),
      ));
      // Otomatis buka bottom sheet juga agar elegan!
      _showPlaceDetails(placeId);
    } else {
      Fluttertoast.showToast(msg: "Gagal memuat detail dari server.");
    }
  }
}
