import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: TawsilaColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const TawsilaApp());
}

class TawsilaColors {
  static const background = Color(0xFF0B1220);
  static const surface = Color(0xFF121D2E);
  static const surface2 = Color(0xFF1A2940);
  static const primary = Color(0xFF16C784);
  static const text = Color(0xFFF4F7FB);
  static const muted = Color(0xFF91A0B5);
  static const danger = Color(0xFFFF5B62);
  static const warning = Color(0xFFFFB547);
}

class TawsilaApp extends StatelessWidget {
  const TawsilaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'توصيلة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: TawsilaColors.background,
        colorScheme: const ColorScheme.dark(
          primary: TawsilaColors.primary,
          surface: TawsilaColors.surface,
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  final LatLng _iraqCenter = const LatLng(33.3152, 44.3661);
  LatLng? _myLocation;
  int _selectedTab = 0;
  bool _locating = false;
  String _status = 'جاهز للانطلاق';

  Future<void> _goToMyLocation() async {
    setState(() => _locating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _status = 'فعّل خدمة الموقع GPS أولاً');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _status = 'نحتاج إذن الموقع حتى نحدد مكانك');
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      final point = LatLng(position.latitude, position.longitude);
      setState(() {
        _myLocation = point;
        _status = 'تم تحديد موقعك';
      });
      _mapController.move(point, 16);
    } catch (_) {
      setState(() => _status = 'تعذر تحديد الموقع، حاول مرة ثانية');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _showReportSheet() {
    final reports = [
      ('ازدحام مروري', Icons.traffic, TawsilaColors.warning),
      ('حادث', Icons.car_crash, TawsilaColors.danger),
      ('سيطرة / نقطة تفتيش', Icons.local_police, Colors.lightBlueAccent),
      ('طريق مغلق', Icons.block, TawsilaColors.danger),
      ('أعمال صيانة', Icons.construction, Colors.orangeAccent),
      ('خطر بالطريق', Icons.warning_amber_rounded, Colors.amber),
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: TawsilaColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: TawsilaColors.muted, borderRadius: BorderRadius.circular(8)))),
              const SizedBox(height: 18),
              const Text('شنو تشوف بالطريق؟', textAlign: TextAlign.right, style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('ساعد السائقين الآخرين بتنبيه سريع', textAlign: TextAlign.right, style: TextStyle(color: TawsilaColors.muted)),
              const SizedBox(height: 18),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reports.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.6),
                itemBuilder: (context, index) {
                  final item = reports[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(content: Text('تم اختيار بلاغ: ${item.$1}. ربط البلاغات بالخادم سيضاف بالمرحلة القادمة.')),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(color: TawsilaColors.surface2, borderRadius: BorderRadius.circular(14)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(item.$2, color: item.$3, size: 21),
                        const SizedBox(width: 8),
                        Flexible(child: Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                      ]),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final center = _myLocation ?? _iraqCenter;
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: center, initialZoom: 6.2, minZoom: 4, maxZoom: 18),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.tawsila.app',
              ),
              if (_myLocation != null)
                MarkerLayer(markers: [
                  Marker(
                    point: _myLocation!,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(color: TawsilaColors.primary.withValues(alpha: 0.2), shape: BoxShape.circle, border: Border.all(color: TawsilaColors.primary, width: 2)),
                      child: const Icon(Icons.navigation_rounded, color: TawsilaColors.primary, size: 24),
                    ),
                  ),
                ]),
              const RichAttributionWidget(
                attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
              ),
            ],
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      _roundButton(Icons.menu, () => _showInfo('القائمة', 'إعدادات التطبيق والملف الشخصي ستضاف ضمن المرحلة التالية.')),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          height: 54,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(color: TawsilaColors.surface, borderRadius: BorderRadius.circular(17), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 14)]),
                          child: Row(children: [
                            const Icon(Icons.search, color: TawsilaColors.primary),
                            const SizedBox(width: 10),
                            const Expanded(child: Text('وين تريد تروح؟', style: TextStyle(color: TawsilaColors.text, fontSize: 15))),
                            IconButton(onPressed: () => _showInfo('البحث', 'البحث عن العناوين والأماكن وربطه بالمسارات قيد التطوير.'), icon: const Icon(Icons.tune, color: TawsilaColors.muted)),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 14),
                    child: Column(children: [
                      _roundButton(Icons.add, () => _mapController.move(center, _mapController.camera.zoom + 1)),
                      const SizedBox(height: 8),
                      _roundButton(Icons.remove, () => _mapController.move(center, _mapController.camera.zoom - 1)),
                      const SizedBox(height: 8),
                      _roundButton(_locating ? Icons.hourglass_top : Icons.my_location, _goToMyLocation, active: true),
                    ]),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 15, 18, 10),
                  decoration: const BoxDecoration(color: TawsilaColors.background, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                  child: Column(
                    children: [
                      Row(children: [
                        Container(width: 9, height: 9, decoration: const BoxDecoration(color: TawsilaColors.primary, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_status, style: const TextStyle(color: TawsilaColors.muted, fontSize: 12))),
                        const Text('توصيلة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(width: 7),
                        const Icon(Icons.route, color: TawsilaColors.primary),
                      ]),
                      const SizedBox(height: 13),
                      Row(children: [
                        Expanded(child: _actionTile(Icons.local_gas_station, 'محطات وقود', () => _showInfo('محطات الوقود', 'سيتم عرض محطات الوقود القريبة بعد إضافة خدمة الأماكن.'))),
                        const SizedBox(width: 9),
                        Expanded(child: _actionTile(Icons.report, 'بلّغ عن الطريق', _showReportSheet, primary: true)),
                      ]),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _navItem(Icons.person_outline, 'حسابي', 3),
                          _navItem(Icons.bookmark_border, 'المحفوظات', 2),
                          _navItem(Icons.place_outlined, 'قريب مني', 1),
                          _navItem(Icons.map_outlined, 'الخريطة', 0),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap, {bool active = false}) {
    return Material(
      color: active ? TawsilaColors.primary : TawsilaColors.surface,
      borderRadius: BorderRadius.circular(15),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: SizedBox(width: 46, height: 46, child: Icon(icon, color: active ? TawsilaColors.background : TawsilaColors.text)),
      ),
    );
  }

  Widget _actionTile(IconData icon, String label, VoidCallback onTap, {bool primary = false}) {
    return Material(
      color: primary ? TawsilaColors.primary : TawsilaColors.surface2,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(height: 48, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: primary ? TawsilaColors.background : TawsilaColors.primary, size: 19),
          const SizedBox(width: 7),
          Text(label, style: TextStyle(color: primary ? TawsilaColors.background : TawsilaColors.text, fontWeight: FontWeight.bold, fontSize: 13)),
        ])),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final selected = _selectedTab == index;
    return InkWell(
      onTap: () {
        setState(() => _selectedTab = index);
        if (index != 0) _showInfo(label, 'قسم $label سيتم تفعيله ضمن مراحل التطوير القادمة.');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: selected ? TawsilaColors.primary : TawsilaColors.muted, size: 22),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(color: selected ? TawsilaColors.primary : TawsilaColors.muted, fontSize: 10, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
        ]),
      ),
    );
  }

  void _showInfo(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: TawsilaColors.surface,
        title: Text(title, textAlign: TextAlign.right),
        content: Text(message, textAlign: TextAlign.right),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('تمام'))],
      ),
    );
  }
}
