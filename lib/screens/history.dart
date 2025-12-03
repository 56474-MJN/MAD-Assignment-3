import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {

  @override
  void initState() {
    super.initState();
    Provider.of<ActivityProvider>(context, listen: false).fetchAll();
  }

  @override
  Widget build(BuildContext context) {
    var p = Provider.of<ActivityProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("History")),
      body: p.list.isEmpty
          ? const Center(child: Text("No activities"))
          : ListView.builder(
        itemCount: p.list.length,
        itemBuilder: (_, i) {
          var a = p.list[i];
          return Card(
            child: ListTile(
              leading: a.image != null
                  ? Image.network(a.image!, width: 50, height: 50)
                  : const Icon(Icons.location_on, size: 50),
              title: Text("${a.latitude}, ${a.longitude}"),
              subtitle: Text(a.time),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => p.delete(a.id),
              ),
            ),
          );
        },
      ),
    );
  }
}
