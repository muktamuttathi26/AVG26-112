import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const MyApp());
}

// ======================================================
// MAIN APP
// ======================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RescueAIApp(),
    );
  }
}

// ======================================================
// RESCUE AI APP
// ======================================================

class RescueAIApp extends StatefulWidget {
  const RescueAIApp({super.key});

  @override
  State<RescueAIApp> createState() => _RescueAIAppState();
}

class _RescueAIAppState extends State<RescueAIApp> {
  final Random random = Random();

  final LatLng cityCenter = LatLng(13.0827, 80.2707);

  bool simulationRunning = false;

  Timer? disasterTimer;
  Timer? movementTimer;

  // ======================================================
  // TEAM RESCUE COUNTS
  // ======================================================

  int alphaRescued = 0;
  int betaRescued = 0;

  String currentMode = "NORMAL";

  // ======================================================
  // RESCUE TEAMS
  // ======================================================

  final List<Map<String, dynamic>> teams = [
    {
      "name": "Alpha Team",
      "base": LatLng(13.1100, 80.2900),
      "position": LatLng(13.1100, 80.2900),
      "color": Colors.greenAccent,
      "assigned": false,
      "target": null,
      "returning": false,
    },
    {
      "name": "Beta Team",
      "base": LatLng(13.0500, 80.2300),
      "position": LatLng(13.0500, 80.2300),
      "color": Colors.cyanAccent,
      "assigned": false,
      "target": null,
      "returning": false,
    },
  ];

  // ======================================================
  // DISASTERS
  // ======================================================

  final List<Map<String, dynamic>> disasters = [];

  // ======================================================
  // BLOCKED ROADS
  // ======================================================

  final List<LatLng> blockedRoads = [];

  // ======================================================
  // SHELTERS
  // ======================================================

  final List<Map<String, dynamic>> shelters = [
    {
      "name": "School Shelter",
      "position": LatLng(13.0600, 80.3000),
    },
    {
      "name": "Hospital",
      "position": LatLng(13.0900, 80.2800),
    },
    {
      "name": "Stadium",
      "position": LatLng(13.1000, 80.2500),
    },
  ];

  final List<String> areaNames = [
    "Adyar",
    "Velachery",
    "Tambaram",
    "Guindy",
    "OMR",
    "Anna Nagar",
    "T Nagar",
  ];

  final List<String> disasterTypes = [
    "Flood",
    "Cyclone",
    "Fire",
    "Earthquake",
  ];

  final List<String> logs = [
    "🚨 Rescue AI System Started",
  ];

  // ======================================================
  // START SIMULATION
  // ======================================================

  void startSimulation() {
    if (simulationRunning) return;

    simulationRunning = true;

    disasterTimer = Timer.periodic(
      const Duration(seconds: 6),
          (_) {
        if (disasters.length < 2) {
          createDisaster();
        }
      },
    );

    movementTimer = Timer.periodic(
      const Duration(milliseconds: 300),
          (_) {
        moveTeams();
      },
    );

    logs.insert(0, "▶ Simulation Started");

    setState(() {});
  }

  // ======================================================
  // STOP SIMULATION
  // ======================================================

  void stopSimulation() {
    disasterTimer?.cancel();
    movementTimer?.cancel();

    simulationRunning = false;

    logs.insert(0, "⏹ Simulation Stopped");

    setState(() {});
  }

  // ======================================================
  // CREATE DISASTER
  // ======================================================

  void createDisaster() {
    final disaster = {
      "id": DateTime.now().millisecondsSinceEpoch,
      "position": LatLng(
        13.05 + random.nextDouble() * 0.08,
        80.23 + random.nextDouble() * 0.08,
      ),
      "type":
      disasterTypes[random.nextInt(disasterTypes.length)],
      "people": random.nextInt(20) + 5,
      "area": areaNames[random.nextInt(areaNames.length)],
    };

    disasters.add(disaster);

    logs.insert(
      0,
      "🚨 ${disaster["type"]} at ${disaster["area"]}",
    );

    assignTeam(disaster);

    setState(() {});
  }

  // ======================================================
  // ASSIGN TEAM
  // ======================================================

  void assignTeam(Map<String, dynamic> disaster) {
    for (final team in teams) {
      if (team["assigned"] == false) {
        team["assigned"] = true;

        team["target"] = disaster["position"];

        team["returning"] = false;

        logs.insert(
          0,
          "🚑 ${team["name"]} dispatched",
        );

        break;
      }
    }
  }

  // ======================================================
  // MOVE TEAMS
  // ======================================================

  void moveTeams() {
    for (final team in teams) {
      if (team["assigned"] == false) {
        continue;
      }

      LatLng current = team["position"];

      LatLng target = team["target"];

      double latDiff =
          target.latitude - current.latitude;

      double lngDiff =
          target.longitude - current.longitude;

      double distance = sqrt(
        latDiff * latDiff +
            lngDiff * lngDiff,
      );

      // ======================================================
      // REACHED TARGET
      // ======================================================

      if (distance < 0.001) {
        if (team["returning"] == false) {
          team["returning"] = true;

          team["target"] = team["base"];

          int rescuedNow =
              random.nextInt(15) + 5;

          if (team["name"] == "Alpha Team") {
            alphaRescued += rescuedNow;
          } else {
            betaRescued += rescuedNow;
          }

          logs.insert(
            0,
            "✅ ${team["name"]} rescued $rescuedNow people",
          );
        } else {
          team["assigned"] = false;

          team["returning"] = false;

          logs.insert(
            0,
            "🏠 ${team["name"]} returned to base",
          );
        }

        continue;
      }

      // ======================================================
      // ROAD BLOCK DETECTION
      // ======================================================

      bool rerouting = false;

      for (final road in blockedRoads) {
        double roadDistance = sqrt(
          pow(current.latitude - road.latitude, 2) +
              pow(current.longitude - road.longitude, 2),
        );

        if (roadDistance < 0.01) {
          rerouting = true;

          logs.insert(
            0,
            "🛣 ${team["name"]} changed route",
          );

          break;
        }
      }

      // ======================================================
      // MOVE SPEED
      // ======================================================

      double step =
      currentMode == "EVACUATION"
          ? 0.0012
          : 0.0008;

      // ======================================================
      // REROUTE MOVEMENT
      // ======================================================

      double moveLat =
          (latDiff / distance) * step;

      double moveLng =
          (lngDiff / distance) * step;

      if (rerouting) {
        moveLng += 0.0008;
      }

      team["position"] = LatLng(
        current.latitude + moveLat,
        current.longitude + moveLng,
      );
    }

    setState(() {});
  }

  // ======================================================
  // BLOCK ROAD
  // ======================================================

  void blockRoad() {
    final blockedPoint = LatLng(
      13.05 + random.nextDouble() * 0.08,
      80.23 + random.nextDouble() * 0.08,
    );

    blockedRoads.add(blockedPoint);

    logs.insert(
      0,
      "🚧 Road Blocked - Teams rerouting",
    );

    setState(() {});
  }

  // ======================================================
  // EVACUATION MODE
  // ======================================================

  void evacuationMode() {
    currentMode = "EVACUATION";

    logs.insert(
      0,
      "🚨 Evacuation Mode Activated",
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          "Emergency Evacuation",
        ),
        content: const Text(
          "Citizens are being evacuated to safe shelters",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );

    setState(() {});
  }

  // ======================================================
  // CLEAR
  // ======================================================

  void clearDisasters() {
    disasters.clear();

    blockedRoads.clear();

    logs.insert(
      0,
      "🧹 System Cleared",
    );

    setState(() {});
  }

  // ======================================================
  // DISASTER COLORS
  // ======================================================

  Color getDisasterColor(String type) {
    switch (type) {
      case "Flood":
        return Colors.blueAccent;

      case "Cyclone":
        return Colors.purpleAccent;

      case "Fire":
        return Colors.orange;

      case "Earthquake":
        return Colors.brown;

      default:
        return Colors.red;
    }
  }

  // ======================================================
  // DISASTER ICONS
  // ======================================================

  IconData getDisasterIcon(String type) {
    switch (type) {
      case "Flood":
        return Icons.water;

      case "Cyclone":
        return Icons.cyclone;

      case "Fire":
        return Icons.local_fire_department;

      case "Earthquake":
        return Icons.landslide;

      default:
        return Icons.warning;
    }
  }

  // ======================================================
  // DISPOSE
  // ======================================================

  @override
  void dispose() {
    disasterTimer?.cancel();
    movementTimer?.cancel();
    super.dispose();
  }

  // ======================================================
  // UI
  // ======================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      currentMode == "EVACUATION"
          ? Colors.red.shade900
          : const Color(0xff0B1020),

      appBar: AppBar(
        backgroundColor: Colors.black,

        title: Row(
          children: [
            const Text(
              "🚨 Rescue Route AI",
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),

            if (currentMode == "EVACUATION")
              const Padding(
                padding: EdgeInsets.only(left: 10),
                child: Icon(
                  Icons.warning,
                  color: Colors.yellow,
                ),
              ),
          ],
        ),
      ),

      body: Column(
        children: [
          // ======================================================
          // BUTTONS
          // ======================================================

          Padding(
            padding: const EdgeInsets.all(10),

            child: Wrap(
              spacing: 15,
              runSpacing: 10,
              alignment: WrapAlignment.center,

              children: [
                ElevatedButton(
                  onPressed: () {
                    if (simulationRunning) {
                      stopSimulation();
                    } else {
                      startSimulation();
                    }
                  },

                  child: Text(
                    simulationRunning
                        ? "STOP"
                        : "START",
                  ),
                ),

                ElevatedButton(
                  onPressed: blockRoad,
                  child: const Text(
                    "BLOCK ROAD",
                  ),
                ),

                ElevatedButton(
                  onPressed: evacuationMode,
                  child: const Text(
                    "EVACUATION",
                  ),
                ),

                ElevatedButton(
                  onPressed: clearDisasters,
                  child: const Text(
                    "CLEAR",
                  ),
                ),
              ],
            ),
          ),

          // ======================================================
          // MAP
          // ======================================================

          Expanded(
            flex: 3,

            child: FlutterMap(
              options: MapOptions(
                initialCenter: cityCenter,
                initialZoom: 12.4,
              ),

              children: [
                TileLayer(
                  urlTemplate:
                  "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                ),

                // ======================================================
                // EVACUATION ROUTES
                // ======================================================

                if (currentMode == "EVACUATION")
                  PolylineLayer(
                    polylines: shelters.map((shelter) {
                      return Polyline(
                        points: [
                          disasters.isNotEmpty
                              ? disasters.first["position"]
                              : cityCenter,
                          shelter["position"],
                        ],
                        strokeWidth: 4,
                        color: Colors.greenAccent,
                      );
                    }).toList(),
                  ),

                // ======================================================
                // DISASTER CIRCLES
                // ======================================================

                CircleLayer(
                  circles: disasters.map((d) {
                    return CircleMarker(
                      point: d["position"],
                      radius: 35,

                      color: getDisasterColor(
                        d["type"],
                      ).withOpacity(0.35),

                      borderColor:
                      getDisasterColor(
                        d["type"],
                      ),

                      borderStrokeWidth: 4,
                    );
                  }).toList(),
                ),

                // ======================================================
                // DISASTER LABELS
                // ======================================================

                MarkerLayer(
                  markers: disasters.map((d) {
                    return Marker(
                      point: d["position"],

                      width: 120,
                      height: 80,

                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,

                        children: [
                          Icon(
                            getDisasterIcon(
                                d["type"]),
                            color: Colors.white,
                            size: 30,
                          ),

                          Container(
                            padding:
                            const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),

                            color: Colors.black,

                            child: Text(
                              d["type"],

                              style:
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                // ======================================================
                // SHELTERS
                // ======================================================

                if (currentMode == "EVACUATION")
                  MarkerLayer(
                    markers: shelters.map((shelter) {
                      return Marker(
                        point: shelter["position"],

                        width: 100,
                        height: 80,

                        child: Column(
                          children: [
                            const Icon(
                              Icons.home,
                              color: Colors.green,
                              size: 35,
                            ),

                            Container(
                              color: Colors.black,
                              padding:
                              const EdgeInsets.all(3),

                              child: Text(
                                shelter["name"],
                                style:
                                const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                // ======================================================
                // BLOCKED ROADS
                // ======================================================

                MarkerLayer(
                  markers:
                  blockedRoads.map((road) {
                    return Marker(
                      point: road,

                      width: 70,
                      height: 70,

                      child: Column(
                        children: [
                          const Icon(
                            Icons.block,
                            color: Colors.red,
                            size: 35,
                          ),

                          Container(
                            color: Colors.black,
                            padding:
                            const EdgeInsets.all(3),

                            child: const Text(
                              "BLOCK",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                // ======================================================
                // TEAMS
                // ======================================================

                MarkerLayer(
                  markers: teams.map((team) {
                    return Marker(
                      point: team["position"],

                      width: 100,
                      height: 80,

                      child: Column(
                        children: [
                          Icon(
                            Icons.local_hospital,
                            color: team["color"],
                            size: 38,
                          ),

                          Container(
                            color: Colors.black,
                            padding:
                            const EdgeInsets.all(4),

                            child: Text(
                              team["name"],

                              style:
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // ======================================================
          // BOTTOM PANELS
          // ======================================================

          Expanded(
            flex: 2,

            child: Row(
              children: [
                // ======================================================
                // SYSTEM STATUS
                // ======================================================

                Expanded(
                  child: Container(
                    margin:
                    const EdgeInsets.all(10),

                    padding:
                    const EdgeInsets.all(15),

                    decoration: BoxDecoration(
                      color:
                      const Color(0xff151C2C),

                      borderRadius:
                      BorderRadius.circular(
                          15),
                    ),

                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [
                        const Text(
                          "SYSTEM STATUS",

                          style: TextStyle(
                            color:
                            Colors.cyanAccent,
                            fontWeight:
                            FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),

                        const SizedBox(height: 20),

                        Text(
                          "🚑 Teams: ${teams.length}",
                          style:
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          "🚨 Disasters: ${disasters.length}",
                          style:
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          "🚧 Blocked Roads: ${blockedRoads.length}",
                          style:
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          "🟢 Alpha Rescued: $alphaRescued",
                          style:
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          "🔵 Beta Rescued: $betaRescued",
                          style:
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          "📡 Mode: $currentMode",

                          style:
                          const TextStyle(
                            color:
                            Colors.orangeAccent,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ======================================================
                // LIVE LOGS
                // ======================================================

                Expanded(
                  child: Container(
                    margin:
                    const EdgeInsets.all(10),

                    padding:
                    const EdgeInsets.all(15),

                    decoration: BoxDecoration(
                      color:
                      const Color(0xff151C2C),

                      borderRadius:
                      BorderRadius.circular(
                          15),
                    ),

                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [
                        const Text(
                          "LIVE LOGS",

                          style: TextStyle(
                            color:
                            Colors.orangeAccent,
                            fontWeight:
                            FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Expanded(
                          child: ListView.builder(
                            itemCount: logs.length,

                            itemBuilder:
                                (context, index) {
                              return Padding(
                                padding:
                                const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),

                                child: Text(
                                  logs[index],

                                  style:
                                  const TextStyle(
                                    color:
                                    Colors.white,
                                    fontSize: 15,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}