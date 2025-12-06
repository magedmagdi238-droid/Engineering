import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // مكتبة الصور
import 'package:qr_flutter/qr_flutter.dart';   // مكتبة الـ QR

void main() {
  runApp(const EngineeringApp());
}

// --- التطبيق الرئيسي ---
class EngineeringApp extends StatelessWidget {
  const EngineeringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Engineering',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF5F5F7),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 4,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: const DashboardScreen(),
    );
  }
}

// --- نماذج البيانات ---

class MeterReading {
  final double value;
  final DateTime date;
  final String unit;

  MeterReading({
    required this.value,
    required this.date,
    this.unit = 'ساعة',
  });
}

class MaintenanceTask {
  final String title;
  final String description;
  final DateTime date;
  final String technician;
  final bool isPeriodic;

  MaintenanceTask({
    required this.title,
    required this.description,
    required this.date,
    required this.technician,
    this.isPeriodic = true,
  });
}

class Asset {
  final String id;
  String name;
  String location;
  String model;
  String? imagePath; // مسار صورة المعدة
  List<MaintenanceTask> maintenanceHistory;
  List<MeterReading> readings;

  Asset({
    required this.id,
    required this.name,
    required this.location,
    required this.model,
    this.imagePath,
    List<MaintenanceTask>? maintenanceHistory,
    List<MeterReading>? readings,
  })  : maintenanceHistory = maintenanceHistory ?? [],
        readings = readings ?? [];
}

// --- بيانات وهمية للتجربة ---
List<Asset> assetsList = [
  Asset(
    id: '101',
    name: 'مولد كاتربيلر C18',
    location: 'محطة الطاقة - منطقة B',
    model: 'CAT-C18-2022',
    maintenanceHistory: [
      MaintenanceTask(
        title: 'صيانة 500 ساعة',
        description: 'تغيير زيت، فلتر زيت، فلتر ديزل',
        date: DateTime.now().subtract(const Duration(days: 15)),
        technician: 'م. أحمد علي',
        isPeriodic: true,
      ),
    ],
    readings: [
      MeterReading(value: 450, date: DateTime.now().subtract(const Duration(days: 30))),
    ],
  ),
];

// --- الشاشة الرئيسية ---
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // دالة إضافة معدة جديدة
  void _addNewAssetDialog() {
    final nameCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    String? pickedImagePath;
    final ImagePicker picker = ImagePicker();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateSB) {
          
          Future<void> pickImage(ImageSource source) async {
            final XFile? image = await picker.pickImage(source: source);
            if (image != null) {
              setStateSB(() {
                pickedImagePath = image.path;
              });
            }
          }

          return AlertDialog(
            title: const Text('إضافة معدة جديدة'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // منطقة اختيار الصورة
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(context: context, builder: (c) => Container(
                        height: 120,
                        color: Colors.white,
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.camera_alt),
                              title: const Text('الكاميرا'),
                              onTap: () { Navigator.pop(c); pickImage(ImageSource.camera); },
                            ),
                            ListTile(
                              leading: const Icon(Icons.photo),
                              title: const Text('المعرض'),
                              onTap: () { Navigator.pop(c); pickImage(ImageSource.gallery); },
                            ),
                          ],
                        ),
                      ));
                    },
                    child: Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade400),
                        image: pickedImagePath != null 
                          ? DecorationImage(image: FileImage(File(pickedImagePath!)), fit: BoxFit.cover)
                          : null
                      ),
                      child: pickedImagePath == null 
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                              Text('أضف صورة للمعدة', style: TextStyle(color: Colors.grey)),
                            ],
                          )
                        : null,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildTextField(nameCtrl, 'اسم المعدة', Icons.precision_manufacturing),
                  const SizedBox(height: 10),
                  _buildTextField(locCtrl, 'الموقع', Icons.location_on),
                  const SizedBox(height: 10),
                  _buildTextField(modelCtrl, 'الموديل / الرقم التسلسلي', Icons.qr_code),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.isNotEmpty) {
                    setState(() {
                      assetsList.add(Asset(
                        id: DateTime.now().millisecondsSinceEpoch.toString(), // ID فريد للـ QR
                        name: nameCtrl.text,
                        location: locCtrl.text,
                        model: modelCtrl.text,
                        imagePath: pickedImagePath,
                      ));
                    });
                    Navigator.pop(ctx);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                child: const Text('حفظ'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إدارة الأصول الهندسية')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewAssetDialog,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('معدة جديدة'),
      ),
      body: assetsList.isEmpty
          ? const Center(child: Text('لا توجد معدات مسجلة'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: assetsList.length,
              itemBuilder: (context, index) {
                final asset = assetsList[index];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(8),
                    leading: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(8),
                        image: asset.imagePath != null
                            ? DecorationImage(image: FileImage(File(asset.imagePath!)), fit: BoxFit.cover)
                            : null,
                      ),
                      child: asset.imagePath == null
                          ? const Icon(Icons.settings_suggest, color: Colors.indigo, size: 30)
                          : null,
                    ),
                    title: Text(asset.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${asset.location}\n${asset.model}'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => AssetDetailsScreen(asset: asset)),
                      );
                      setState(() {});
                    },
                  ),
                );
              },
            ),
    );
  }
}

// --- شاشة تفاصيل المعدة ---
class AssetDetailsScreen extends StatefulWidget {
  final Asset asset;
  const AssetDetailsScreen({super.key, required this.asset});

  @override
  State<AssetDetailsScreen> createState() => _AssetDetailsScreenState();
}

class _AssetDetailsScreenState extends State<AssetDetailsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  void _showQRCode() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('QR Code للمعدة', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 200,
              width: 200,
              child: QrImageView(
                data: widget.asset.id, // البيانات داخل الـ QR هي معرف المعدة
                version: QrVersions.auto,
                size: 200.0,
              ),
            ),
            const SizedBox(height: 10),
            Text('ID: ${widget.asset.id}', style: const TextStyle(color: Colors.grey)),
            const Text('امسح الكود للوصول لبيانات المعدة سريعاً', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.asset.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_2),
            onPressed: _showQRCode,
            tooltip: 'عرض QR Code',
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.amber,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.history), text: 'سجل الصيانة'),
            Tab(icon: Icon(Icons.speed), text: 'القراءات'),
          ],
        ),
      ),
      body: Column(
        children: [
          // عرض صورة المعدة الكبيرة في الأعلى إذا وجدت
          if (widget.asset.imagePath != null)
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: FileImage(File(widget.asset.imagePath!)),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                MaintenanceTab(asset: widget.asset),
                ReadingsTab(asset: widget.asset),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- تبويب الصيانة (كما هو) ---
class MaintenanceTab extends StatefulWidget {
  final Asset asset;
  const MaintenanceTab({super.key, required this.asset});

  @override
  State<MaintenanceTab> createState() => _MaintenanceTabState();
}

class _MaintenanceTabState extends State<MaintenanceTab> {
  void _addMaintenanceDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final techCtrl = TextEditingController();
    bool isPeriodic = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateSB) {
          return AlertDialog(
            title: const Text('تسجيل صيانة'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTextField(titleCtrl, 'نوع الصيانة', Icons.build),
                  const SizedBox(height: 10),
                  _buildTextField(descCtrl, 'التفاصيل', Icons.description, maxLines: 3),
                  const SizedBox(height: 10),
                  _buildTextField(techCtrl, 'الفني', Icons.person),
                  SwitchListTile(
                    title: const Text('صيانة دورية؟'),
                    value: isPeriodic,
                    activeTrackColor: Colors.indigo,
                    onChanged: (val) => setStateSB(() => isPeriodic = val),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () {
                  if (titleCtrl.text.isNotEmpty) {
                    setState(() {
                      widget.asset.maintenanceHistory.insert(0, MaintenanceTask(
                        title: titleCtrl.text,
                        description: descCtrl.text,
                        technician: techCtrl.text,
                        date: DateTime.now(),
                        isPeriodic: isPeriodic,
                      ));
                    });
                    Navigator.pop(ctx);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                child: const Text('حفظ'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addMaintenanceDialog,
        backgroundColor: Colors.indigo,
        mini: true,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: widget.asset.maintenanceHistory.isEmpty
          ? const Center(child: Text('لا يوجد سجل صيانة'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80, top: 10, left: 10, right: 10),
              itemCount: widget.asset.maintenanceHistory.length,
              itemBuilder: (ctx, i) {
                final task = widget.asset.maintenanceHistory[i];
                return Card(
                  child: ExpansionTile(
                    leading: Icon(
                      task.isPeriodic ? Icons.cached : Icons.warning,
                      color: task.isPeriodic ? Colors.green : Colors.orange,
                    ),
                    title: Text(task.title),
                    subtitle: Text(task.date.toString().split(' ')[0]),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text('${task.description}\nبواسطة: ${task.technician}'),
                      )
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// --- تبويب القراءات (كما هو) ---
class ReadingsTab extends StatefulWidget {
  final Asset asset;
  const ReadingsTab({super.key, required this.asset});

  @override
  State<ReadingsTab> createState() => _ReadingsTabState();
}

class _ReadingsTabState extends State<ReadingsTab> {
  void _addReadingDialog() {
    final valCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('قراءة جديدة'),
        content: _buildTextField(valCtrl, 'القراءة', Icons.speed, isNumber: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              if (valCtrl.text.isNotEmpty) {
                setState(() {
                  widget.asset.readings.insert(0, MeterReading(
                    value: double.parse(valCtrl.text),
                    date: DateTime.now(),
                  ));
                });
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade700, foregroundColor: Colors.white),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addReadingDialog,
        backgroundColor: Colors.amber.shade700,
        mini: true,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: widget.asset.readings.isEmpty
          ? const Center(child: Text('لا توجد قراءات'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: widget.asset.readings.length,
              separatorBuilder: (ctx, i) => const Divider(),
              itemBuilder: (ctx, i) {
                final reading = widget.asset.readings[i];
                return ListTile(
                  leading: const Icon(Icons.access_time),
                  title: Text('${reading.value} ${reading.unit}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Text(reading.date.toString().substring(0, 16)),
                );
              },
            ),
    );
  }
}

// --- Helper ---
Widget _buildTextField(TextEditingController controller, String label, IconData icon,
    {bool isNumber = false, int maxLines = 1}) {
  return TextField(
    controller: controller,
    keyboardType: isNumber ? TextInputType.number : TextInputType.text,
    maxLines: maxLines,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    ),
  );
}