import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import 'firebase_options.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart'; // 1. Added Import for managing hidden keys
import 'login_screen.dart'; // for jumping into the login screen

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Initialized dotenv to read configuration assets securely before booting the layout
  await dotenv.load(fileName: ".env");
  
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SmartAmbulanceApp());
}

class SmartAmbulanceApp extends StatelessWidget {
  const SmartAmbulanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B192E),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
          primary: Colors.redAccent,
        ),
        useMaterial3: true,
      ),
      home: const ResponsiveLoginScreen(),
    );
  }
}

// --- 1. ROLE SELECTION ---
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B192E),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: _roleCard(
                    context,
                    "AMBULANCE",
                    Icons.emergency,
                    Colors.red,
                    const DriverDashboard(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _roleCard(
                    context,
                    "POLICE",
                    Icons.local_police,
                    const Color(0xFF0D47A1),
                    const PoliceRequestList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    Widget next,
  ) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => next),
      ),
      child: Container(
        height: 220,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF162A49), Color(0xFF1E3A5F)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: color.withOpacity(0.4), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 50, color: color),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 16,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 2. DRIVER DASHBOARD ---
// --- 2. DRIVER DASHBOARD (CONSISTENT DESIGN WORK) ---
class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});
  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  String _severity = "Medium";
  final TextEditingController _contactController = TextEditingController(text: "+91 ");

  @override
  void dispose() {
    _contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B192E), // Explicit consistency background
      appBar: AppBar(
        title: const Text("Emergency Setup", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF112240),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 450), // Matches Login Screen width limit
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF162A49), // Login screen card color
              borderRadius: BorderRadius.circular(12), // Enforced radius rules
              border: Border.all(color: Colors.redAccent.withOpacity(0.2), width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emergency_share, size: 70, color: Colors.redAccent),
                const SizedBox(height: 16),
                const Text(
                  "PREPARE MISSION",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white),
                ),
                const Divider(height: 32, color: Color(0xFF1E3A5F)),
                
                const Text(
                  "SELECT EMERGENCY LEVEL",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: ["Low", "Medium", "Critical"].map((s) {
                    final isSelected = _severity == s;
                    return ChoiceChip(
                      label: Text(s, style: TextStyle(color: isSelected ? Colors.white : Colors.grey)),
                      selected: isSelected,
                      selectedColor: s == "Critical" ? Colors.redAccent : Colors.orangeAccent,
                      backgroundColor: const Color(0xFF0B192E),
                      onSelected: (val) => setState(() => _severity = s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                
                TextFormField(
                  controller: _contactController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: "Driver Contact Number",
                    labelStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(Icons.phone, color: Colors.grey),
                    enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF1E3A5F))),
                    focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.redAccent)),
                  ),
                ),
                const SizedBox(height: 32),
                
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MissionDetailsScreen(
                          severity: _severity,
                          contact: _contactController.text,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "PROCEED TO DESTINATION",
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class MissionDetailsScreen extends StatefulWidget {
  final String severity;
  final String contact;

  const MissionDetailsScreen({
    super.key,
    required this.severity,
    required this.contact,
  });

  @override
  State<MissionDetailsScreen> createState() => _MissionDetailsScreenState();
}

class _MissionDetailsScreenState extends State<MissionDetailsScreen> {
  bool _isLive = false;
  Timer? _timer;
  Map<String, dynamic>? _selectedHospital;

  void _openSearch() async {
    final result = await showSearch(
      context: context,
      delegate: HospitalSearchDelegate(),
    );
    if (result != null) {
      setState(() {
        _selectedHospital = result;
      });
    }
  }

  void _startMission() {
    if (_selectedHospital == null) return;
    setState(() {
      _isLive = true;
    });
    _timer = Timer.periodic(
      const Duration(seconds: 3),
      (timer) => _sendLocationUpdate(),
    );
  }

  void _stopMission() {
    setState(() {
      _isLive = false;
      _timer?.cancel();
    });
    FirebaseFirestore.instance
        .collection('live_locations')
        .doc('AMB_PUNE_01')
        .update({'status': 'STANDBY'});
    Navigator.pop(context);
  }

  Future<void> _sendLocationUpdate() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      await FirebaseFirestore.instance
          .collection('live_locations')
          .doc('AMB_PUNE_01')
          .set({
            'ambulanceId': 'AMB_PUNE_01',
            'lat': pos.latitude,
            'lng': pos.longitude,
            'destLat': _selectedHospital?['lat'],
            'destLng': _selectedHospital?['lng'],
            'hospitalName': _selectedHospital?['name'],
            'severity': widget.severity,
            'contact': widget.contact,
            'lastUpdated': FieldValue.serverTimestamp(),
            'status': 'ON_MISSION',
          });
    } catch (e) {
      debugPrint("Location Error: $e");
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Destination"),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            ListTile(
              tileColor: const Color(0xFF162A49),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              leading: const Icon(Icons.local_hospital, color: Colors.red),
              title: Text(
                _selectedHospital == null
                    ? "No Hospital Selected"
                    : _selectedHospital!['name'],
              ),
              subtitle: const Text("Tap to search for a hospital"),
              onTap: _isLive ? null : _openSearch,
              trailing: const Icon(Icons.search),
            ),
            const Spacer(),
            if (_selectedHospital != null) ...[
              Card(
                color: const Color(0xFF1E3A5F),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        "Mission Summary",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade100,
                        ),
                      ),
                      const Divider(),
                      Text("Severity: ${widget.severity}"),
                      Text("Contact: ${widget.contact}"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _isLive ? Colors.black : Colors.green,
                minimumSize: const Size(double.infinity, 65),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: _selectedHospital == null
                  ? null
                  : (_isLive ? _stopMission : _startMission),
              child: Text(
                _isLive ? "END MISSION" : "START MISSION",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HospitalSearchDelegate extends SearchDelegate<Map<String, dynamic>?> {
  // 3. SECURED KEY: Reading dynamically from your root `.env` layout file
  final String apiKey = dotenv.env['MAPS_API_KEY'] ?? "";

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ""),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, null),
  );

  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(child: Text("Search for a hospital..."));
    }

    return FutureBuilder(
      future: http.get(
        Uri.parse(
          "https://maps.googleapis.com/maps/api/place/textsearch/json?query=$query+hospital&key=$apiKey",
        ),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.hasError) {
          return const Center(child: Text("Error fetching hospitals"));
        }

        final data = json.decode(snapshot.data!.body);
        final List results = data['results'] ?? [];

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final h = results[index];
            return ListTile(
              leading: const Icon(Icons.local_hospital, color: Colors.red),
              title: Text(h['name']),
              subtitle: Text(h['formatted_address'] ?? ""),
              onTap: () {
                close(context, {
                  "name": h['name'],
                  "lat": h['geometry']['location']['lat'],
                  "lng": h['geometry']['location']['lng'],
                });
              },
            );
          },
        );
      },
    );
  }
}

// --- 3. POLICE REQUEST LIST ---
class PoliceRequestList extends StatelessWidget {
  const PoliceRequestList({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Active Missions"),
        backgroundColor: const Color(0xFF112240),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('live_locations')
            .where('status', isEqualTo: 'ON_MISSION')
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Text("No active missions at the moment"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              String severity = data['severity'] ?? 'Low';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: const Color(0xFF162A49),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(
                    color: severity == 'Critical' ? Colors.red : Colors.blue,
                    width: 1,
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: severity == 'Critical'
                        ? Colors.red
                        : Colors.blue,
                    child: const Icon(Icons.emergency, color: Colors.white),
                  ),
                  title: Text(data['ambulanceId'] ?? "Unknown ID"),
                  subtitle: Text("Heading to: ${data['hospitalName']}"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            PoliceDashboard(ambulanceId: data['ambulanceId']),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// --- 4. POLICE DASHBOARD (MAP) ---
class PoliceDashboard extends StatefulWidget {
  final String ambulanceId;
  const PoliceDashboard({super.key, required this.ambulanceId});
  @override
  State<PoliceDashboard> createState() => _PoliceDashboardState();
}

class _PoliceDashboardState extends State<PoliceDashboard> {
  final Completer<GoogleMapController> _mapController = Completer();
  BitmapDescriptor? _ambulanceIcon;
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _loadIcon();
  }

  void _loadIcon() async {
    final icon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(
        size: Size(30, 30),
      ),
      'assets/ambulance_icon.png',
    );
    if (mounted) {
      setState(() {
        _ambulanceIcon = icon;
      });
    }
  }

  Future<void> _updateRoadPath(
    LatLng start,
    LatLng end,
    String severity,
  ) async {
    PolylinePoints polylinePoints = PolylinePoints();

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(start.latitude, start.longitude),
        destination: PointLatLng(end.latitude, end.longitude),
        mode: TravelMode.driving,
      ),
      // 4. SECURED KEY: Pulling the map API configuration token securely from background environmental parameters
      googleApiKey: dotenv.env['MAPS_API_KEY'] ?? "",
    );

    if (result.points.isNotEmpty) {
      List<LatLng> roadCoords = result.points
          .map((p) => LatLng(p.latitude, p.longitude))
          .toList();

      if (mounted) {
        setState(() {
          _polylines = {
            Polyline(
              polylineId: const PolylineId("road_route"),
              points: roadCoords,
              color: severity == 'Critical' ? Colors.red : Colors.blueAccent,
              width: 10,
              jointType: JointType.round,
              startCap: Cap.roundCap,
              endCap: Cap.roundCap,
            ),
          };
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Tracking: ${widget.ambulanceId}"),
        backgroundColor: const Color(0xFF112240),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('live_locations')
            .doc(widget.ambulanceId)
            .snapshots(),
        builder: (context, AsyncSnapshot<DocumentSnapshot> snapshot) {
          if (!snapshot.hasData || snapshot.data?.data() == null) {
            return const Center(child: CircularProgressIndicator());
          }

          var data = snapshot.data!.data() as Map<String, dynamic>;

          if (data['lat'] == null || data['lng'] == null) {
            return const Center(child: Text("Waiting for GPS signal..."));
          }

          LatLng ambPos = LatLng(data['lat'], data['lng']);

          if (data['destLat'] != null && data['destLng'] != null) {
            LatLng destPos = LatLng(data['destLat'], data['destLng']);
            _updateRoadPath(ambPos, destPos, data['severity'] ?? 'Medium');
          }

          return GoogleMap(
            initialCameraPosition: CameraPosition(target: ambPos, zoom: 15),
            onMapCreated: (controller) => _mapController.complete(controller),
            polylines: _polylines,
            myLocationEnabled: true,
            markers: {
              Marker(
                markerId: const MarkerId('amb_marker'),
                position: ambPos,
                icon:
                    _ambulanceIcon ??
                    BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueRed,
                    ),
                infoWindow: InfoWindow(
                  title: "Ambulance Status: ${data['severity']}",
                  snippet: "Driver: ${data['contact']}",
                ),
              ),
              if (data['destLat'] != null)
                Marker(
                  markerId: const MarkerId('dest_marker'),
                  position: LatLng(data['destLat'], data['destLng']),
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueBlue,
                  ),
                  infoWindow: InfoWindow(title: data['hospitalName']),
                ),
            },
          );
        },
      ),
    );
  }
}