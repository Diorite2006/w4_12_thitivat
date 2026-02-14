import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // ปิดป้าย Debug มุมขวาบน
      title: 'Snack Shop',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey.shade100,
        ),
      ),
      home: const MyHomePage(title: 'ร้านขนมของฉัน'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  final _snackNameCtrl = TextEditingController();
  final _snackTypeCtrl = TextEditingController();
  final _snackPriceCtrl = TextEditingController();

  void addSnack() async {
    String _name = _snackNameCtrl.text;
    String _type = _snackTypeCtrl.text;
    String _price = _snackPriceCtrl.text;

    if (_name.isEmpty || _type.isEmpty || _price.isEmpty) return; // ป้องกันการบันทึกค่าว่าง

    try {
      await FirebaseFirestore.instance.collection("snack").add({
        "snackName" : _name,
        "snacktype" : _type,
        "snackPrice" : _price,
        "createAt" : DateTime.now(),
      });

      // แจ้งเตือนเมื่อบันทึกสำเร็จ
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('บันทึกข้อมูลเรียบร้อย!'), backgroundColor: Colors.green),
      );

      _snackNameCtrl.clear();
      _snackTypeCtrl.clear();
      _snackPriceCtrl.clear();
      FocusScope.of(context).unfocus(); // หุบคีย์บอร์ดลง

    } catch(e) {
      print("error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- ส่วนฟอร์มกรอกข้อมูล ---
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _snackNameCtrl,
                      decoration: const InputDecoration(
                        labelText: "ชื่อขนม",
                        prefixIcon: Icon(Icons.cake),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _snackTypeCtrl,
                            decoration: const InputDecoration(
                              labelText: "ประเภท",
                              prefixIcon: Icon(Icons.category),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _snackPriceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "ราคา",
                              prefixIcon: Icon(Icons.attach_money),
                              suffixText: "บาท",
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: addSnack,
                          icon: const Icon(Icons.save),
                          label: const Text("บันทึกรายการ", style: TextStyle(fontSize: 16))
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Align(
                alignment: Alignment.centerLeft,
                child: Text("รายการขนมทั้งหมด", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))
            ),
            const SizedBox(height: 10),

            // --- ส่วนแสดงผล GridView ---
            Expanded(
                child: StreamBuilder(
                    stream: FirebaseFirestore.instance.collection("snack").orderBy("createAt", descending: true).snapshots(),
                    builder: (context, snapShort) {
                      if(snapShort.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if(snapShort.hasError) {
                        return Center(child: Text("เกิดข้อผิดพลาด: ${snapShort.error}"));
                      }

                      final doc = snapShort.data!.docs;

                      if (doc.isEmpty) {
                        return const Center(child: Text("ยังไม่มีข้อมูลขนม", style: TextStyle(color: Colors.grey)));
                      }

                      return GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85, // ปรับสัดส่วนการ์ดให้สูงขึ้นนิดนึง
                        ),
                        itemCount: doc.length,
                        itemBuilder: (context, index) {
                          final snacks = doc[index];
                          final s = snacks.data();

                          return InkWell(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(
                                  builder: (_) => SnacksDetaillPage(snack: s)),
                              );
                            },
                            child: Card(
                                elevation: 3,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                color: Colors.white,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.shade50,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(Icons.fastfood, size: 40, color: Colors.orange.shade400),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      s["snackName"],
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                        s["snacktype"],
                                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12)
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                          color: Theme.of(context).colorScheme.primaryContainer,
                                          borderRadius: BorderRadius.circular(20)
                                      ),
                                      child: Text(
                                        "${s["snackPrice"]} ฿",
                                        style: TextStyle(
                                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                                            fontWeight: FontWeight.bold
                                        ),
                                      ),
                                    ),
                                  ],
                                )),
                          );
                        },
                      );
                    }
                ))
          ],
        ),
      ),
    );
  }
}

class SnacksDetaillPage extends StatelessWidget {
  final Map<String, dynamic> snack; // กำหนด Type ให้ชัดเจน

  const SnacksDetaillPage({super.key, required this.snack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("รายละเอียดขนม"),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.grey.shade300, blurRadius: 15, offset: const Offset(0, 5))
                    ]
                ),
                child: Column(
                  children: [
                    const Icon(Icons.storefront, size: 80, color: Colors.deepOrange),
                    const SizedBox(height: 20),
                    Text(
                      snack["snackName"],
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
                      textAlign: TextAlign.center,
                    ),
                    const Divider(height: 40),
                    _buildDetailRow(Icons.category, "ประเภท", snack["snacktype"]),
                    const SizedBox(height: 15),
                    _buildDetailRow(Icons.price_change, "ราคา", "${snack["snackPrice"]} บาท"),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("กลับหน้าหลัก")
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
          ],
        )
      ],
    );
  }
}