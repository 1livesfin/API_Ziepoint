import 'package:flutter/material.dart';
import '../models/jenis_catatan.dart';
import '../services/api_services.dart';

class JenisCatatanPage extends StatefulWidget {
  const JenisCatatanPage({super.key});

  @override
  State<JenisCatatanPage> createState() => _JenisCatatanPageState();
}

class _JenisCatatanPageState extends State<JenisCatatanPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late Future<List<JenisCatatan>> pelanggaranData;
  late Future<List<JenisCatatan>> prestasiData;

  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    pelanggaranData = ApiService.getJenisCatatan("pelanggaran");
    prestasiData = ApiService.getJenisCatatan("prestasi");

    _tabController.addListener(() {
      setState(() {
        currentIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // 🔥 GRADIENT DINAMIS
  List<Color> getGradient() {
    return currentIndex == 0
        ? [const Color(0xfff85032), const Color(0xffe73827)]
        : [const Color(0xff11998e), const Color(0xff38ef7d)];
  }

  IconData getIcon() {
    return currentIndex == 0
        ? Icons.warning_amber_rounded
        : Icons.emoji_events;
  }

  Widget buildList(
    Future<List<JenisCatatan>> data,
    Color color,
    IconData icon,
  ) {
    return FutureBuilder<List<JenisCatatan>>(
      future: data,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error: ${snapshot.error}",
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final list = snapshot.data!;

        if (list.isEmpty) {
          return const Center(child: Text("Data kosong"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final item = list[index];

            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color),
                ),
                title: Text(
                  item.nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    Text(item.deskripsi),
                    const SizedBox(height: 8),
                    Text(
                      "Poin: ${item.poin}",
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final gradient = getGradient();

    return Scaffold(
      body: Column(
        children: [
          // 🔥 APPBAR CUSTOM PREMIUM + BACK BUTTON
          Container(
            padding: const EdgeInsets.only(
                top: 50, left: 8, right: 16, bottom: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
              boxShadow: [
                BoxShadow(
                  color: gradient.first.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    // 🔙 BACK BUTTON
                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Colors.white),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),

                    Icon(getIcon(), color: Colors.white, size: 28),
                    const SizedBox(width: 10),
                    const Text(
                      "Jenis Catatan",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 15),
                TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelStyle:
                      const TextStyle(fontWeight: FontWeight.bold),
                  tabs: const [
                    Tab(text: "Pelanggaran"),
                    Tab(text: "Prestasi"),
                  ],
                ),
              ],
            ),
          ),

          // 🔥 CONTENT
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                buildList(
                  pelanggaranData,
                  Colors.red,
                  Icons.warning_amber_rounded,
                ),
                buildList(
                  prestasiData,
                  Colors.green,
                  Icons.emoji_events,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}